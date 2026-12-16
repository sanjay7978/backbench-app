// Walks the gallery (metadata only) and files photos using the timetable.
// Pure orchestration: all gallery access goes through [GallerySource].

import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:timezone/timezone.dart' as tz;

import '../../core/db/app_database.dart';
import '../../core/db/app_kv.dart';
import '../../core/db/enums.dart';
import '../../core/time/ist.dart';
import '../timetable/data/timetable_repository.dart';
import '../timetable/domain/schedule.dart';
import 'gallery/gallery_source.dart';
import 'ingestion_config.dart';
import 'ingestion_repository.dart';
import 'model/gallery_asset.dart';
import 'quality/image_quality.dart';
import 'rules/exclude_rules.dart';
import 'rules/source_rules.dart';
import 'rules/time_rules.dart';

const kvConsentVersion = 'consent_version';
const kvLastScanAt = 'last_scan_at'; // newest photo date seen (data cursor)
const kvLastScanRunAt = 'last_scan_run_at'; // wall-clock time of the last scan
const kvPipelineVersion = 'pipeline_version';

/// Key used before M2.5 (value 2). Still read, so a phone that scanned with
/// the old rules is seen as stale (2 != IngestionConfig.pipelineVersion).
const kvLegacySortingRulesVersion = 'sorting_rules_version';

enum ScanPhase { counting, scanning, cleaning, quality, done }

/// Thumbnails fetched per isolate round trip in the quality pass.
const qualityBatchSize = 32;

class ScanProgress {
  const ScanProgress({
    required this.phase,
    this.processed = 0,
    this.total = 0,
    this.autoFiled = 0,
    this.inbox = 0,
    this.pending = 0,
  });

  final ScanPhase phase;
  final int processed;
  final int total;
  final int autoFiled;
  final int inbox;
  final int pending;

  @override
  String toString() =>
      'ScanProgress($phase $processed/$total auto=$autoFiled inbox=$inbox pending=$pending)';
}

class Scanner {
  Scanner({
    required this.gallery,
    required this.db,
    required this.repo,
    required this.timetable,
    DateTime Function()? clock,
    this.deviceSize,
    this.pageSize = 500,
  }) : _now = clock ?? DateTime.now,
       _kv = AppKvStore(db);

  final GallerySource gallery;
  final AppDatabase db;
  final IngestionRepository repo;
  final TimetableRepository timetable;
  final DateTime Function() _now;
  final AppKvStore _kv;

  /// The phone's own screen size (screenshots match it exactly).
  final Size? deviceSize;
  final int pageSize;

  /// First scan, or a re-scan after the timetable changed: everything since
  /// the semester start. Safe to repeat (no duplicates).
  // `async*` + `yield` make a Stream that emits progress as work happens.
  Stream<ScanProgress> fullScan() async* {
    final ctx = await _loadContext();
    if (ctx == null) {
      yield const ScanProgress(phase: ScanPhase.done);
      return;
    }
    yield* _scan(ctx, ctx.fullAfter);
  }

  /// Only photos newer than the last scan. Falls back to a full scan the
  /// first time.
  Stream<ScanProgress> incrementalScan() async* {
    final last = await _kv.getDateTime(kvLastScanAt);
    if (last == null) {
      yield* fullScan();
      return;
    }
    final ctx = await _loadContext();
    if (ctx == null) {
      yield const ScanProgress(phase: ScanPhase.done);
      return;
    }
    yield* _scan(ctx, last);
  }

  /// True when rows were sorted by older rules and need a full re-evaluation.
  Future<bool> sortingRulesStale() async {
    final stored =
        await _kv.getString(kvPipelineVersion) ??
        await _kv.getString(kvLegacySortingRulesVersion);
    return stored != '${IngestionConfig.pipelineVersion}';
  }

  Future<void> markSortingRulesCurrent() =>
      _kv.setString(kvPipelineVersion, '${IngestionConfig.pipelineVersion}');

  /// Removes our rows for photos deleted from the gallery. Returns how many.
  Future<int> cleanup() async {
    // With "selected photos only" access, unselected photos look deleted.
    // Never delete rows on that guess.
    if (await gallery.permission() != GalleryPermission.granted) return 0;
    final stored = await repo.allAssetIds();
    final missing = <String>[];
    for (var i = 0; i < stored.length; i += 500) {
      final chunk = stored.skip(i).take(500).toList();
      final alive = await gallery.existingIds(chunk);
      missing.addAll(chunk.where((id) => !alive.contains(id)));
      await Future<void>.delayed(Duration.zero);
    }
    if (missing.isNotEmpty) await repo.deleteByIds(missing);
    return missing.length;
  }

  Future<_Context?> _loadContext() async {
    final t = await timetable.loadActive();
    if (t == null) return null;
    final periods = await (db.select(
      db.periods,
    )..where((p) => p.semesterId.equals(t.semester.id))).get();
    final start = t.semester.startDate;
    final DateTime fullAfter;
    if (start != null) {
      // Midnight IST of (start - R-C4 margin), minus 1 s (the gallery filter
      // is exclusive), so photos on the first day are included.
      fullAfter = tz.TZDateTime(
        ist,
        start.year,
        start.month,
        start.day - IngestionConfig.semesterMarginBeforeDays,
      ).toUtc().subtract(const Duration(seconds: 1));
    } else {
      fullAfter = _now().subtract(
        const Duration(days: IngestionConfig.fallbackScanDays),
      );
    }
    final overrides = await (db.select(
      db.slotOverrides,
    )..where((o) => o.semesterId.equals(t.semester.id))).get();
    final exceptions = await db.select(db.sessionExceptions).get();
    return _Context(
      slots: t.classSlots(),
      semesterStart: start,
      semesterEnd: t.semester.endDate,
      periods: [
        for (final p in periods)
          PeriodSpan(
            DateRange(p.startDate, p.endDate),
            kind: p.kind,
            scope: p.scope,
          ),
      ],
      overrides: [
        for (final o in overrides)
          SlotOverrideSpec(o.weekday, o.startMin, o.classId),
      ],
      exceptions: [
        for (final e in exceptions)
          if (e.kind == 'cancelled') CancelledSession(e.classId, e.date),
      ],
      fullAfter: fullAfter,
    );
  }

  Stream<ScanProgress> _scan(_Context ctx, DateTime after) async* {
    yield const ScanProgress(phase: ScanPhase.counting);
    final total = await gallery.countImages(after: after);
    final device = deviceSize == null
        ? null
        : (deviceSize!.width.round(), deviceSize!.height.round());

    var processed = 0, auto = 0, inbox = 0, pending = 0;
    DateTime? newest;
    ScanProgress progress([ScanPhase phase = ScanPhase.scanning]) =>
        ScanProgress(
          phase: phase,
          processed: processed,
          total: total,
          autoFiled: auto,
          inbox: inbox,
          pending: pending,
        );
    yield progress();

    for (var page = 0; ; page++) {
      final assets = await gallery.page(
        page: page,
        size: pageSize,
        after: after,
      );
      if (assets.isEmpty) break;
      // One transaction per page: fast, and a crash never leaves half a page.
      await repo.inTransaction(() async {
        final prev = await repo.mediaByIds(assets.map((a) => a.id));
        for (final a in assets) {
          if (newest == null || a.createdAt.isAfter(newest!)) {
            newest = a.createdAt;
          }
          final status = await _process(a, prev[a.id], ctx, device);
          switch (status) {
            case MediaStatus.auto:
              auto++;
            case MediaStatus.inbox:
              inbox++;
            case MediaStatus.pending:
              pending++;
            case _:
              break;
          }
        }
      });
      processed += assets.length;
      yield progress();
      if (assets.length < pageSize) break;
      // Give the UI a turn to draw between pages.
      await Future<void>.delayed(Duration.zero);
    }

    // Move the cursor only now: an interrupted scan is simply redone.
    // It is the newest *photo* date, not the wall clock, so photos that
    // arrive later with older dates are not skipped by mistake.
    if (newest != null) {
      final old = await _kv.getDateTime(kvLastScanAt);
      await _kv.setDateTime(
        kvLastScanAt,
        old != null && old.isAfter(newest!) ? old : newest!,
      );
    }
    await _kv.setDateTime(kvLastScanRunAt, _now());

    // Quality pass last: it is slow and resumable, so an interrupted app
    // simply continues from the rows still lacking a score next time.
    await for (final q in _qualityPass()) {
      yield ScanProgress(
        phase: ScanPhase.quality,
        processed: q.$1,
        total: q.$2,
        autoFiled: auto,
        inbox: inbox,
        pending: pending,
      );
    }
    yield ScanProgress(
      phase: ScanPhase.done,
      processed: processed,
      total: total,
      autoFiled: auto,
      inbox: inbox,
      pending: pending,
    );
  }

  /// Computes blur score + dHash for stored rows that lack them. Yields
  /// (done, total) after each batch; cancelling the stream stops between
  /// batches and loses nothing (each batch is saved before the next).
  Stream<(int, int)> _qualityPass() async* {
    final ids = await repo.assetIdsNeedingQuality();
    if (ids.isEmpty) return;
    final sw = Stopwatch()..start();
    var done = 0;
    yield (0, ids.length);
    for (var i = 0; i < ids.length; i += qualityBatchSize) {
      final batch = ids.skip(i).take(qualityBatchSize).toList();
      // Thumbnails come from the platform plugin, so fetch on this isolate.
      final thumbs = <String, Uint8List>{};
      for (final id in batch) {
        final t = await gallery.thumbnail(
          id,
          size: IngestionConfig.analysisLongSide,
        );
        if (t != null) thumbs[id] = t;
      }
      // ONE isolate per batch (spawning one per image would cost more than
      // the work). Only plain bytes cross the boundary.
      final keys = thumbs.keys.toList();
      final blobs = [for (final k in keys) thumbs[k]!];
      final res = await Isolate.run(
        () => [for (final b in blobs) analyzeBytes(b)],
      );
      final out = <String, QualityResult>{};
      for (var j = 0; j < keys.length; j++) {
        final r = res[j];
        if (r != null) out[keys[j]] = r;
      }
      await repo.saveQuality(out);
      done += batch.length;
      yield (done, ids.length);
    }
    if (kDebugMode) {
      final per100 = sw.elapsedMilliseconds * 100 / ids.length;
      debugPrint(
        'Quality pass: ${ids.length} photos in ${sw.elapsedMilliseconds} ms '
        '(${per100.toStringAsFixed(0)} ms per 100)',
      );
    }
  }

  /// Handles one asset; returns the status it ends up with (null if not stored).
  Future<MediaStatus?> _process(
    GalleryAsset a,
    MediaItem? prev,
    _Context ctx,
    (int, int)? device,
  ) async {
    // Rows the user touched are theirs: scans never re-assign them.
    if (prev != null &&
        (prev.userCorrected ||
            prev.status == MediaStatus.ignored ||
            // Shared / in-app items are not gallery-scan rows.
            prev.source == MediaSource.shared ||
            prev.source == MediaSource.inApp)) {
      return prev.status;
    }

    final det = detectSource(a, deviceSize: device);
    final ex = evaluateExcludes(
      a,
      det.source,
      semesterStart: ctx.semesterStart,
      semesterEnd: ctx.semesterEnd,
      periods: ctx.periods,
    );
    // M2.5a: excluded rows are simply not stored (as before). M2.5b stores
    // them with status `excluded` for R-C7 and evals. Sources outside
    // camera/screenshot/WhatsApp are not sorted yet (M2.5b widens this).
    final sorted = const {
      IngestSource.camera,
      IngestSource.screenshot,
      IngestSource.whatsapp,
    };
    if (ex.excluded || !sorted.contains(det.source)) {
      await _dropDerived(prev);
      return null;
    }

    if (det.source != IngestSource.camera) {
      // Screenshot / WhatsApp: pending until OCR sorting (M3).
      final source = det.source.toMediaSource();
      // A row of the same source may carry OCR results, so leave it alone.
      // A row filed under another source (old rules) is parked again.
      if (prev != null && prev.source == source) return prev.status;
      await repo.upsertMedia(
        _companion(a, source: source, status: MediaStatus.pending),
      );
      return MediaStatus.pending;
    }

    final cands = timeCandidates(
      a.createdAt,
      ctx.slots,
      source: IngestSource.camera,
      cancelled: ctx.exceptions,
      slotOverrides: ctx.overrides,
      now: _now(),
    ).where((c) => c.score > 0).toList();
    if (cands.isEmpty) {
      await _dropDerived(prev);
      return null;
    }
    final best = cands.first;
    // TODO(M3): auto-file when the R-I4 presence gate passes. Until then a
    // time match is only a suggestion (see IngestionConfig.autoFileByTimeOnly).
    final isAuto =
        IngestionConfig.autoFileByTimeOnly &&
        cands.length == 1 &&
        best.zone == TimeZoneKind.core;
    final status = isAuto ? MediaStatus.auto : MediaStatus.inbox;
    final classId = isAuto ? best.classId : null;
    final suggested = isAuto ? null : best.classId;
    final unchanged =
        prev != null &&
        prev.status == status &&
        prev.classId == classId &&
        prev.suggestedClassId == suggested;
    if (unchanged) return status;

    await repo.upsertMedia(
      _companion(
        a,
        source: MediaSource.camera,
        status: status,
        classId: classId,
        suggestedClassId: suggested,
        confidence: best.score,
        assignSource: AssignSource.time,
      ),
    );
    await repo.logEvent(
      assetId: a.id,
      fromClassId: prev?.classId,
      // An inbox item has no class yet; its guess lives on the media row.
      toClassId: classId,
      source: AssignSource.time,
      confidence: best.score,
      at: _now(),
    );
    return status;
  }

  /// A scan-made row that no longer qualifies (timetable or pause period
  /// changed) is removed, and the change logged.
  Future<void> _dropDerived(MediaItem? prev) async {
    if (prev == null) return;
    await repo.deleteByIds([prev.assetId]);
    if (prev.classId != null || prev.suggestedClassId != null) {
      await repo.logEvent(
        assetId: prev.assetId,
        fromClassId: prev.classId,
        source: AssignSource.time,
        at: _now(),
      );
    }
  }

  MediaItemsCompanion _companion(
    GalleryAsset a, {
    required MediaSource source,
    required MediaStatus status,
    String? classId,
    String? suggestedClassId,
    double? confidence,
    AssignSource? assignSource,
  }) => MediaItemsCompanion.insert(
    assetId: a.id,
    source: source,
    takenAt: Value(a.createdAt),
    relativePath: Value(a.relativePath),
    isScreenshot: Value(source == MediaSource.screenshot),
    width: Value(a.width),
    height: Value(a.height),
    classId: Value(classId),
    suggestedClassId: Value(suggestedClassId),
    assignConfidence: Value(confidence),
    assignSource: Value(assignSource),
    status: Value(status),
    lastSeenAt: Value(_now().toUtc()),
    modifiedAt: Value(a.modifiedAt),
    pipelineVersion: const Value(IngestionConfig.pipelineVersion),
  );
}

class _Context {
  _Context({
    required this.slots,
    required this.semesterStart,
    required this.semesterEnd,
    required this.periods,
    required this.overrides,
    required this.exceptions,
    required this.fullAfter,
  });
  final List<ClassSlot> slots;
  final DateTime? semesterStart;
  final DateTime? semesterEnd;
  final List<PeriodSpan> periods;
  final List<SlotOverrideSpec> overrides;
  final List<CancelledSession> exceptions;
  final DateTime fullAfter;
}
