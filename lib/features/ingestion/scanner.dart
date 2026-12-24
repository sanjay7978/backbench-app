// Two-phase gallery scan (SORTING_RULES.md R-O1).
//
// Phase 1 (metadata only, seconds): A -> B source -> C excludes -> D time
// candidates for every asset; every asset gets a row, so a rescan can skip
// unchanged ones (R-C7). Phase 2 (pixels, background): R-E quality on 512 px
// thumbnails in batches of 25, newest first, and the duplicate check (R-E4/R-E5) after phase 3.
// Phase 3 (M3a, "Reading photos"): OCR + image labels + faces for rows that
// survived C and E (R-O2), batches of 10, newest first, stored for M3b.
// Pure orchestration: all gallery access goes through [GallerySource].

import 'dart:convert';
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
import '../subjects/syllabus/course_profile_store.dart';
import '../timetable/data/timetable_repository.dart';
import '../timetable/domain/schedule.dart';
import 'board/board_reading.dart';
import 'content/content_analyzer.dart';
import 'content/text_normalizer.dart';
import 'content/visual_hint.dart';
import 'decide/class_scoring.dart';
import 'decide/course_match.dart';
import 'decide/doc_type.dart';
import 'decide/fusion.dart' show PhotoBucket;
import 'decide/sorting_pipeline.dart';
import 'gallery/gallery_source.dart';
import 'evidence_rows.dart';
import 'ingestion_config.dart';
import 'ingestion_repository.dart';
import 'model/gallery_asset.dart';
import 'quality/image_quality.dart';
import 'rules/duplicate_rules.dart';
import 'never_scan.dart';
import 'rules/exclude_rules.dart';
import 'rules/exif_rules.dart';
import 'rules/quality_rules.dart';
import 'rules/source_rules.dart';
import 'rules/time_rules.dart';
import 'scene/scene_classifier.dart';

const kvConsentVersion = 'consent_version';
const kvLastScanAt = 'last_scan_at'; // newest photo date seen (data cursor)
const kvLastScanRunAt = 'last_scan_run_at'; // wall-clock time of the last scan
const kvPipelineVersion = 'pipeline_version';

/// Fingerprint of everything phase 1 reads besides the asset itself
/// (timetable, periods, overrides, cancelled sessions, never-scan list). When
/// it changes, unchanged assets are re-evaluated too (section N).
const kvScanContextHash = 'scan_context_hash';

/// '1' while phase 2 has saved quality results whose duplicate pass has not
/// finished (app killed mid-way): the next run then re-checks everything.
const kvDupCheckPending = 'dup_check_pending';

/// Key used before M2.5 (value 2). Still read, so a phone that scanned with
/// the old rules is seen as stale (2 != IngestionConfig.pipelineVersion).
const kvLegacySortingRulesVersion = 'sorting_rules_version';

/// `scanning` = phase 1 (metadata), `quality` = phase 2 (pixels).
/// `reading` = phase 3 (OCR, labels, faces; R-O2).
/// `sorting` = phase 4 (M3b: F, D2, H, I, J decisions).
enum ScanPhase { counting, scanning, cleaning, quality, reading, sorting, done }

/// Thumbnails fetched and analysed per isolate round trip (R-O1: 25).
const qualityBatchSize = 25;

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

  /// Phase 1: assets read. Phase 2: photos checked.
  final int processed;

  /// Phase 1: assets in range. Phase 2: photos to check.
  final int total;
  final int autoFiled;

  /// Likely class photos found by phase 1 ("Found N likely class photos").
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
    this.analyzer,
    this.sessions = true,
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

  /// Reads OCR/labels/faces (phase 3). Null = phase 3 is skipped.
  final ContentAnalyzer? analyzer;

  /// Session propagation on/off; only the eval turns it off (ablation).
  final bool sessions;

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
  /// first time, and when the timetable/periods changed since the last scan
  /// (old photos then need re-evaluating, section N).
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
    final changed = ctx.hash != await _kv.getString(kvScanContextHash);
    yield* _scan(ctx, changed ? ctx.fullAfter : last);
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

  /// Removes our rows for photos deleted from the gallery (R-C8). Returns how
  /// many.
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
    final slots = t.classSlots();
    final titleByCode = {for (final c in t.courses) c.code: c.title};
    await ensureCourseProfiles(db, t.semester.id, now: _now());
    final profileRows = {
      for (final p in await db.select(db.courseProfiles).get()) p.classId: p,
    };
    final shared = facultyShared([
      for (final c in t.classSections)
        (classId: c.classId, courseCode: c.courseCode, faculty: c.faculty),
    ]);
    final classes = [
      for (final c in t.classSections)
        ClassInfo(
          classId: c.classId,
          courseCode: c.courseCode,
          title: titleByCode[c.courseCode] ?? c.courseCode,
          faculty: c.faculty,
          slots: c.slots,
          venue: c.venue,
          facultyShared:
              profileRows[c.classId]?.facultyShared ??
              shared.contains(c.classId),
        ),
    ];
    final periodSpans = [
      for (final p in periods)
        // Exam periods are part of the fingerprint again (R-K8: camera photos
        // on exam days are not time-matched), so editing the exam dates
        // re-sorts camera photos once.
        PeriodSpan(
          DateRange(p.startDate, p.endDate),
          kind: p.kind,
          scope: p.scope,
        ),
    ];
    final overrideSpecs = [
      for (final o in overrides)
        SlotOverrideSpec(o.weekday, o.startMin, o.classId),
    ];
    final cancelled = [
      for (final e in exceptions)
        if (e.kind == 'cancelled') CancelledSession(e.classId, e.date),
    ];
    // R-C6: the user's list (Settings), or the defaults.
    final neverScan = await readNeverScanFolders(_kv);
    final parts = <String>[
      'sem=${t.semester.id}|${start?.toIso8601String()}|'
          '${t.semester.endDate?.toIso8601String()}',
      for (final c in classes)
        'class=${c.classId}|${c.courseCode}|${c.title}|${c.faculty}|'
            '${c.slots.join('+')}',
      // Saving or editing a syllabus changes this, so the next scan re-sorts
      // (learned words are left out: they change with every scan).
      for (final c in classes)
        if (profileRows[c.classId] != null)
          'profile=${profileFingerprint(profileRows[c.classId]!)}',
      for (final s in slots)
        'slot=${s.classId}|${s.weekday}|${s.startMin}|${s.endMin}|${s.kind}',
      for (final p in periodSpans)
        'period=${p.kind.name}|${p.scope.name}|'
            '${p.range.start.toIso8601String()}|${p.range.end.toIso8601String()}',
      for (final o in overrideSpecs)
        'override=${o.weekday}|${o.startMin}|${o.classId}',
      for (final c in cancelled)
        'cancel=${c.classId}|${c.date.toIso8601String()}',
      'never=${neverScan.join(',')}',
    ]..sort();
    return _Context(
      slots: slots,
      classes: classes,
      semesterStart: start,
      semesterEnd: t.semester.endDate,
      periods: periodSpans,
      overrides: overrideSpecs,
      exceptions: cancelled,
      neverScan: neverScan,
      holidays: [
        for (final p in periodSpans)
          if (p.kind == PeriodKind.holiday && p.scope == PeriodScope.academic)
            p.range,
      ],
      fullAfter: fullAfter,
      hash: _fnv1a(parts.join('\n')),
    );
  }

  Stream<ScanProgress> _scan(_Context ctx, DateTime after) async* {
    yield const ScanProgress(phase: ScanPhase.counting);
    final total = await gallery.countImages(after: after);
    final device = deviceSize == null
        ? null
        : (deviceSize!.width.round(), deviceSize!.height.round());
    // Timetable/periods changed since the last scan: unchanged assets too.
    final reevaluate = ctx.hash != await _kv.getString(kvScanContextHash);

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

    // ---- Phase 1: metadata only (R-O1) ----
    final sw1 = Stopwatch()..start();
    for (var page = 0; ; page++) {
      final assets = await gallery.page(
        page: page,
        size: pageSize,
        after: after,
      );
      if (assets.isEmpty) break;
      await _readCameraStamps(assets, device);
      // One transaction per page: fast, and a crash never leaves half a page.
      await repo.inTransaction(() async {
        final prev = await repo.mediaByIds(assets.map((a) => a.id));
        final touched = <String>[];
        for (final a in assets) {
          // A wrong phone clock (R-D6) must not push the cursor into the
          // future, or later photos would never be scanned.
          if (!a.createdAt.isAfter(_now().add(const Duration(days: 1))) &&
              (newest == null || a.createdAt.isAfter(newest!))) {
            newest = a.createdAt;
          }
          final status = await _process(
            a,
            prev[a.id],
            ctx,
            device,
            reevaluate,
            touched,
          );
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
        await repo.touchSeen(touched, _now().toUtc());
      });
      processed += assets.length;
      yield progress();
      if (assets.length < pageSize) break;
      // Give the UI a turn to draw between pages.
      await Future<void>.delayed(Duration.zero);
    }
    if (kDebugMode) {
      final secs = sw1.elapsedMicroseconds / 1e6;
      debugPrint(
        'Scan phase 1: $processed assets in ${sw1.elapsedMilliseconds} ms '
        '(${secs > 0 ? (processed / secs).toStringAsFixed(0) : '-'} assets/s)',
      );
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
    await _kv.setString(kvScanContextHash, ctx.hash);
    await _kv.setDateTime(kvLastScanRunAt, _now());

    // A pass that stopped before the duplicate check leaves this flag set.
    final dupWasPending = await _kv.getString(kvDupCheckPending) == '1';
    // ---- Phase 2: quality (slow, resumable) ----
    // "Found N likely class photos" is already known (inbox); the UI shows
    // it next to the quality progress.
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
    // ---- Phase 3: reading photos (R-O2) ----
    await for (final r in _readingPass()) {
      yield ScanProgress(
        phase: ScanPhase.reading,
        processed: r.$1,
        total: r.$2,
        autoFiled: auto,
        inbox: inbox,
        pending: pending,
      );
    }
    // ---- Duplicates: after reading, before sorting (R-E4, R-E5, S9) ----
    await _duplicatePass(dupWasPending);
    // ---- Phase 4: sorting (F, D2, H, I, J) ----
    var sortedAny = false;
    await for (final r in _sortingPass(ctx)) {
      sortedAny = true;
      yield ScanProgress(
        phase: ScanPhase.sorting,
        processed: r.$1,
        total: r.$2,
        autoFiled: auto,
        inbox: inbox,
        pending: pending,
      );
    }
    if (sortedAny) {
      // The decisions changed the numbers phase 1 reported.
      final c = await repo.countsByStatus();
      auto = c[MediaStatus.auto] ?? 0;
      inbox = c[MediaStatus.inbox] ?? 0;
      pending = c[MediaStatus.pending] ?? 0;
    }
    yield progress(ScanPhase.done);
  }

  /// Phase 4 (M3b): decides rows without a current decision, one IST day at
  /// a time (the day-level presence rules and the neighbour signals need the
  /// whole day). Yields (days done, days total). Rows the user owns (R-00)
  /// are only read as context. Unread photos are waited for when an analyser
  /// exists (phase 3 has just run); camera photos in a class window are still
  /// decidable without content (R-F3, R-I4).
  Stream<(int, int)> _sortingPass(_Context ctx) async* {
    const version = IngestionConfig.pipelineVersion;
    final stale = <String, MediaItem>{};
    for (final r in await repo.rowsNeedingSorting(version)) {
      final neverTried =
          analyzer != null && r.ocrText == null && r.tags.isEmpty;
      if (neverTried) continue; // phase 3 has not read it yet
      stale[r.assetId] = r;
    }
    if (stale.isEmpty) return;

    // IST day -> rows. A photo without a taken time is its own day.
    String dayKey(DateTime? t) {
      if (t == null) return 'none';
      final d = tz.TZDateTime.from(t.toUtc(), ist);
      return '${d.year}-${d.month}-${d.day}';
    }

    final days = <String, List<MediaItem>>{};
    for (final r in stale.values) {
      days.putIfAbsent(dayKey(r.takenAt), () => []).add(r);
    }
    final sw = Stopwatch()..start();
    final sctx = SortContext(
      classes: ctx.classes,
      slots: ctx.slots,
      cancelled: ctx.exceptions,
      overrides: ctx.overrides,
      holidays: ctx.holidays,
      profiles: await _courseProfiles(ctx.classes),
      now: _now(),
    );
    var done = 0;
    yield (0, days.length);
    for (final e in days.entries) {
      final first = e.value.first;
      List<MediaItem> rows;
      if (first.takenAt == null) {
        rows = e.value;
      } else {
        final d = tz.TZDateTime.from(first.takenAt!.toUtc(), ist);
        final from = tz.TZDateTime(ist, d.year, d.month, d.day).toUtc();
        final to = tz.TZDateTime(ist, d.year, d.month, d.day + 1).toUtc();
        rows = await repo.rowsInRange(from, to);
        // Rows that are stale but not in range (never): keep them anyway.
        final have = {for (final r in rows) r.assetId};
        rows = [
          ...rows,
          for (final r in e.value)
            if (!have.contains(r.assetId)) r,
        ];
      }
      final outcomes = sortDay(
        [for (final r in rows) _sortItem(r)],
        sctx,
        sessions: sessions,
      );
      await repo.inTransaction(() async {
        for (final r in rows) {
          final o = outcomes[r.assetId];
          if (o == null) continue;
          final isStale = stale.containsKey(r.assetId);
          await _saveOutcome(r, o, force: isStale);
        }
      });
      done++;
      yield (done, days.length);
      await Future<void>.delayed(Duration.zero);
    }
    await repo.refreshKeywordProfiles([for (final c in ctx.classes) c.classId]);
    if (kDebugMode) {
      debugPrint(
        'Scan phase 4 (sorting): ${stale.length} photos / ${days.length} '
        'days in ${sw.elapsedMilliseconds} ms',
      );
    }
  }

  /// What the sorter knows about each class besides its timetable row: the
  /// syllabus modules and learned words of its course profile. A class with
  /// no profile row yet (timetable not re-imported since schema 8) falls back
  /// to the words in `class_keywords`.
  Future<Map<String, CourseProfileData>> _courseProfiles(
    List<ClassInfo> classes,
  ) async {
    final rows = {
      for (final p in await db.select(db.courseProfiles).get()) p.classId: p,
    };
    final kw = await repo.loadKeywordProfiles();
    return {
      for (final c in classes)
        c.classId: rows[c.classId] != null
            ? profileData(rows[c.classId]!)
            : CourseProfileData(
                learned: kw[c.classId] == null
                    ? const {}
                    : learnedFrom(kw[c.classId]!),
              ),
    };
  }

  SortItem _sortItem(MediaItem r) {
    final locked =
        r.userCorrected ||
        r.status == MediaStatus.user ||
        r.source == MediaSource.shared ||
        r.source == MediaSource.inApp;
    var labels = <ImageLabelResult>[];
    if (r.labels != null) {
      try {
        labels = [
          for (final l in jsonDecode(r.labels!) as List)
            ImageLabelResult(
              (l as Map)['label'] as String,
              (l['conf'] as num).toDouble(),
            ),
        ];
      } catch (_) {}
    }
    double? tallest;
    String? header, footer;
    if (r.ocrBlocks != null && (r.height ?? 0) > 0) {
      try {
        final zoneBlocks = <({String text, double top, double bottom})>[];
        for (final b in jsonDecode(r.ocrBlocks!) as List) {
          final h = ((b as Map)['b'] as num) - (b['tp'] as num);
          final ratio = h.abs() / r.height!;
          if (tallest == null || ratio > tallest) tallest = ratio;
          zoneBlocks.add((
            text: '${b['t']}',
            top: (b['tp'] as num).toDouble(),
            bottom: (b['b'] as num).toDouble(),
          ));
        }
        // Header / footer strips of the image (S5 zones).
        final z = zoneTexts(zoneBlocks, r.height!.toDouble());
        header = z.header;
        footer = z.footer;
      } catch (_) {}
    }
    final dbg = _decodeMap(r.assignDebug);
    final rules = dbg['rules'];
    // Phase 3 keeps the TinyCLIP result under assign_debug.clip.
    BoardReading? board;
    final storedBoard = dbg['board'];
    if (storedBoard is Map) {
      try {
        board = BoardReading.fromJson(storedBoard.cast<String, Object?>());
      } catch (_) {}
    }
    SceneResult? clip;
    final storedClip = dbg['clip'];
    if (storedClip is Map) {
      try {
        clip = SceneResult.fromJson(storedClip.cast<String, Object?>());
      } catch (_) {}
    }
    return SortItem(
      clip: clip,
      board: board,
      id: r.assetId,
      takenAt: r.takenAt,
      source: IngestSource.fromMediaSource(r.source),
      ocrText: r.ocrText,
      ocrConf: r.ocrConf,
      faceRatio: r.faceRatio ?? 0,
      labels: labels,
      width: r.width,
      height: r.height,
      tallestBlockRatio: tallest,
      headerText: header,
      footerText: footer,
      tags: r.tags,
      keepInInbox: rules is List && rules.contains('N-reimport'),
      locked: locked,
      lockedClassId: locked ? r.classId : null,
      lockedByUser: r.userCorrected || r.status == MediaStatus.user,
      blur: r.blurScore,
      // Brightness is only kept in assign_debug (JSON number: int or double).
      brightness:
          ((_decodeMap(r.assignDebug)['quality'] as Map?)?['brightness']
                  as num?)
              ?.toDouble(),
    );
  }

  /// Writes one outcome. Unless [force] (the row had no current decision),
  /// an unchanged decision is not rewritten, so a day re-sort stays quiet.
  Future<void> _saveOutcome(
    MediaItem r,
    SortOutcome o, {
    required bool force,
  }) async {
    final d = o.decision;
    final prevDbg = _decodeMap(r.assignDebug);
    final tags = [
      for (final t in r.tags)
        if (!docTags.contains(t)) t,
      ...o.tags,
    ];
    final suggested = d.status == MediaStatus.inbox ? d.suggested : null;
    final second = d.status == MediaStatus.inbox ? d.second : null;
    final classId = d.status == MediaStatus.auto ? d.classId : null;
    final changed =
        r.status != d.status ||
        r.classId != classId ||
        r.suggestedClassId != suggested ||
        r.secondSuggestedClassId != second ||
        r.docType != o.docType ||
        !_sameTags(r.tags, tags);
    final evidence = evidenceFromOutcome(
      o,
      pipelineVersion: IngestionConfig.pipelineVersion,
      at: _now(),
    );
    if (!force && !changed) {
      // The decision stands, but the evidence (session key, scores) is
      // refreshed so it always matches the latest day-level view.
      await repo.replaceEvidence(evidence);
      return;
    }

    final prevRules = prevDbg['rules'];
    final rules = <String>{
      if (prevRules is List) ...prevRules.whereType<String>(),
      ...(o.debug['study'] as Map)['rules'] as List<String>,
      d.rule,
    }.toList();
    final debug = {...prevDbg, ...o.debug, 'rules': rules};
    final json = jsonEncode(debug);
    final saved = await repo.saveSorting(
      r.assetId,
      status: d.status,
      classId: classId,
      suggestedClassId: suggested,
      secondSuggestedClassId: second,
      confidence: d.confidence,
      assignSource: d.source,
      docType: o.docType,
      visualType: o.visualType,
      tags: tags,
      assignDebugJson: json,
      links: d.links,
      evidence: evidence,
    );
    // Section Q: log every change of class, status or suggestions (never
    // user rows). The signals of an unchanged decision are in assign_debug.
    final moved =
        r.status != d.status ||
        r.classId != classId ||
        r.suggestedClassId != suggested ||
        r.secondSuggestedClassId != second;
    if (saved && moved) {
      await repo.logEvent(
        assetId: r.assetId,
        fromClassId: r.classId,
        toClassId: classId,
        source: d.source,
        confidence: d.confidence,
        at: _now(),
        signalsJson: jsonEncode({
          'stage': 'content',
          'previousStatus': r.status.name,
          'status': d.status.name,
          'tags': tags,
          ...debug,
        }),
      );
    }
  }

  /// Phase 3: OCR + labels + faces for rows that survived C and E, newest
  /// first, [IngestionConfig.contentBatchSize] at a time. Each photo is saved
  /// as soon as it is read, so cancelling loses nothing. A photo that throws
  /// is logged and counted (tags `read_fail_N`, then `read_failed`); it keeps
  /// ocr_text null so the next scan retries, up to the cap. Statuses are not
  /// changed here (the decision is M3b).
  Stream<(int, int)> _readingPass() async* {
    final a = analyzer;
    if (a == null) return;
    final ids = await repo.assetIdsNeedingContent(
      IngestionConfig.pipelineVersion,
    );
    if (ids.isEmpty) return;
    final sw = Stopwatch()..start();
    var done = 0, ok = 0, facesRun = 0;
    // Summed per step over the current batch / whole phase (ms).
    var bDown = 0,
        bDec = 0,
        bLab = 0,
        bOcr = 0,
        bFace = 0,
        bScene = 0,
        bBoard = 0,
        bN = 0;
    yield (0, ids.length);
    try {
      for (var i = 0; i < ids.length; i += IngestionConfig.contentBatchSize) {
        final batch = ids
            .skip(i)
            .take(IngestionConfig.contentBatchSize)
            .toList();
        final rows = await repo.mediaByIds(batch);
        // Small worker pool: each slot takes the next id until none is left.
        // (Dart is single-threaded, so `next++` needs no lock; drift queues
        // the DB writes, so they stay serialized.) Each slot has its own
        // downscaled temp file.
        var next = 0;
        Future<void> worker(int slot) async {
          while (next < batch.length) {
            final id = batch[next++];
            try {
              final t0 = sw.elapsedMilliseconds;
              final path = await gallery.analysisImagePath(
                id,
                maxSide: IngestionConfig.readMaxSide,
                slot: slot,
              );
              final down = sw.elapsedMilliseconds - t0;
              if (path != null) {
                final row = rows[id];
                final c = await a.analyze(
                  path,
                  runBoard:
                      row == null ||
                      boardStageFor(IngestSource.fromMediaSource(row.source)),
                );
                await _storeContent(id, c);
                _dupAffected.add(id);
                ok++;
                bN++;
                bDown += down;
                bDec += c.timings.decodeMs;
                bLab += c.timings.labelMs;
                bOcr += c.timings.ocrMs;
                bFace += c.timings.faceMs;
                bScene += c.timings.sceneMs;
                bBoard += c.timings.boardMs;
                if (c.faceRatio != null) facesRun++;
              }
            } catch (e) {
              debugPrint('Reading photo $id failed: $e');
              await repo.recordReadFailure(
                id,
                IngestionConfig.contentMaxAttempts,
              );
            }
            done++;
          }
        }

        await Future.wait([
          for (var w = 0; w < IngestionConfig.readConcurrency; w++) worker(w),
        ]);
        if (bN > 0) {
          _logTiming(
            'Scan phase 3 batch: $bN photos, avg ms/photo: '
            'decode+downscale ${((bDown + bDec) / bN).round()}, '
            'labeling ${(bLab / bN).round()}, OCR ${(bOcr / bN).round()}, '
            'faces ${(bFace / bN).round()}, scene (parallel) '
            '${(bScene / bN).round()}, board (parallel) '
            '${(bBoard / bN).round()}',
          );
        }
        bDown = bDec = bLab = bOcr = bFace = bScene = bBoard = bN = 0;
        if (_dupAffected.isNotEmpty) {
          await _kv.setString(kvDupCheckPending, '1');
        }
        yield (done, ids.length);
        // ML Kit runs natively; still give the UI a turn between batches.
        await Future<void>.delayed(Duration.zero);
      }
    } finally {
      await gallery.disposeAnalysisFiles();
    }
    final secs = sw.elapsedMilliseconds / 1000;
    _logTiming(
      'Read $ok photos in ${secs.toStringAsFixed(1)} s '
      '(${ok == 0 ? 0 : (sw.elapsedMilliseconds / ok).round()} ms/photo, '
      'faces run on ${ok == 0 ? 0 : (100 * facesRun / ok).round()}%)',
    );
  }

  /// Timing lines: debugPrint in debug, plain `print` otherwise when
  /// [IngestionConfig.logTimings] is on (so release builds report too).
  void _logTiming(String line) {
    if (kDebugMode) {
      debugPrint(line);
    } else if (IngestionConfig.logTimings) {
      // ignore: avoid_print
      print(line);
    }
  }

  Future<void> _storeContent(String id, ContentResult c) {
    final hint = visualHint(c.labels);
    return repo.saveContent(
      id,
      ocrText: c.ocrText,
      ocrBlocksJson: c.blocks.isEmpty
          ? null
          : jsonEncode([
              for (final b in c.blocks)
                {
                  't': b.text,
                  'c': ?b.confidence,
                  'l': b.box.left.round(),
                  'tp': b.box.top.round(),
                  'r': b.box.right.round(),
                  'b': b.box.bottom.round(),
                },
            ]),
      ocrConf: c.ocrConf,
      labelsJson: jsonEncode([
        for (final l in c.labels) {'label': l.label, 'conf': l.conf},
      ]),
      faceRatio: c.faceRatio, // null = face detection skipped
      textNorm: normalizeText(c.ocrText).upper,
      visualType: hint.visualType,
      visualConf: hint.visualType == null ? null : hint.conf,
      pipelineVersion: IngestionConfig.pipelineVersion,
      clipJson: c.scene == null ? null : jsonEncode(c.scene!.toJson()),
      boardJson: c.board == null ? null : jsonEncode(c.board!.toJson()),
      width: c.imageWidth,
      height: c.imageHeight,
    );
  }

  /// R-E for stored rows that lack a score, newest first, [qualityBatchSize]
  /// at a time. Yields (done, total) after each batch; cancelling the stream
  /// stops between batches and loses nothing (each batch is saved before the
  /// next). The duplicate pass runs after phase 3 (it needs the text).
  Stream<(int, int)> _qualityPass() async* {
    final ids = await repo.assetIdsNeedingQuality(
      IngestionConfig.pipelineVersion,
    );
    if (ids.isEmpty) return;
    final sw = Stopwatch()..start();
    var fetchMs = 0, analyseMs = 0;
    var done = 0;
    yield (0, ids.length);
    for (var i = 0; i < ids.length; i += qualityBatchSize) {
      final batch = ids.skip(i).take(qualityBatchSize).toList();
      // Thumbnails come from the platform plugin, so fetch on this isolate.
      final t0 = sw.elapsedMilliseconds;
      final thumbs = await gallery.thumbnails(
        batch,
        size: IngestionConfig.analysisLongSide,
      );
      final t1 = sw.elapsedMilliseconds;
      // ONE isolate per batch (spawning one per image would cost more than
      // the work). Only plain bytes cross the boundary.
      final keys = thumbs.keys.toList();
      final blobs = [for (final k in keys) thumbs[k]!];
      final res = await _analyseInIsolate(blobs);
      fetchMs += t1 - t0;
      analyseMs += sw.elapsedMilliseconds - t1;
      final out = <String, QualityResult>{};
      for (var j = 0; j < keys.length; j++) {
        final r = res[j];
        if (r != null) out[keys[j]] = r;
      }
      if (out.isNotEmpty) await _kv.setString(kvDupCheckPending, '1');
      await _applyQuality(out);
      _dupAffected.addAll(out.keys);
      done += batch.length;
      yield (done, ids.length);
    }
    if (kDebugMode && ids.isNotEmpty) {
      final per100 = sw.elapsedMilliseconds * 100 / ids.length;
      debugPrint(
        'Scan phase 2 (quality): ${ids.length} photos in '
        '${sw.elapsedMilliseconds} ms (${per100.toStringAsFixed(0)} ms per 100; '
        'thumbnail fetch $fetchMs ms, analysis $analyseMs ms)',
      );
    }
  }

  /// Stores blur score + hash for each analysed row and tags blurry / dark
  /// camera photos (they are still read and sorted). The numbers also go into
  /// `assign_debug`.
  Future<void> _applyQuality(Map<String, QualityResult> results) async {
    if (results.isEmpty) return;
    await repo.inTransaction(() async {
      final rows = await repo.mediaByIds(results.keys);
      for (final e in results.entries) {
        final row = rows[e.key];
        if (row == null) continue; // deleted meanwhile
        final q = e.value;
        final base = MediaItemsCompanion(
          blurScore: Value(q.blurScore),
          phash: Value(q.dhash),
        );
        // The user may have moved it while we were reading pixels.
        if (row.userCorrected || row.status == MediaStatus.user) {
          await repo.updateRow(e.key, base);
          continue;
        }
        final v = qualityVerdict(
          q.blurScore,
          q.brightness,
          isCamera:
              row.source == MediaSource.camera ||
              row.source == MediaSource.inApp,
        );
        // Quality only tags the photo now; the fusion step weighs it.
        // (R-E1/R-E3 tags of older pipeline versions are dropped too.)
        final tags = [
          for (final t in row.tags)
            if (t != 'blurry' && t != 'dark' && t != 'R-E1' && t != 'R-E3') t,
          if (v.blurry) 'blurry',
          if (v.dark) 'dark',
        ];
        final debug = _decodeMap(row.assignDebug)
          ..['quality'] = {
            'blur': q.blurScore,
            'brightness': q.brightness,
            'blurry': v.blurry,
            'dark': v.dark,
          };
        final wasBlurry = row.tags.contains('blurry');
        final wasDark = row.tags.contains('dark');
        await repo.updateRow(
          e.key,
          base.copyWith(
            tags: Value(tags),
            assignDebug: Value(jsonEncode(debug)),
          ),
        );
        if ((v.blurry && !wasBlurry) || (v.dark && !wasDark)) {
          await repo.logEvent(
            assetId: e.key,
            fromClassId: row.classId,
            source: AssignSource.rule,
            at: _now(),
            signalsJson: jsonEncode({
              'stage': 'quality',
              'pipeline': IngestionConfig.pipelineVersion,
              'source': row.source.name,
              'blur': q.blurScore,
              'brightness': q.brightness,
              'blurry': v.blurry,
              'dark': v.dark,
            }),
          );
        }
      }
    });
  }

  /// Rows whose quality or text arrived in this run: the duplicate pass
  /// looks at them and whatever they could match.
  final _dupAffected = <String>{};

  /// Phase 3b: R-E4/R-E5 once the text is known (docs/pipeline.md S9). After
  /// an interrupted run we cannot tell which rows are new: check all.
  Future<void> _duplicatePass(bool wasPending) async {
    if (_dupAffected.isEmpty && !wasPending) return;
    final sw = Stopwatch()..start();
    final n = await _markDuplicates(wasPending ? null : {..._dupAffected});
    _dupAffected.clear();
    await _kv.setString(kvDupCheckPending, '0');
    if (kDebugMode) {
      debugPrint(
        'Scan phase 3 (duplicates): $n copies in ${sw.elapsedMilliseconds} ms',
      );
    }
  }

  /// R-E4/R-E5 over [affected] rows (null = all) and whatever they could
  /// match: same-day neighbours within the R-E4 gap, plus the other source
  /// for camera vs WhatsApp (any gap). Non-primaries become `duplicate` with
  /// `duplicate_of`; the primary keeps its status. User-owned rows are never
  /// made duplicates (R-00): they win the primary slot instead. Returns the
  /// number of copies marked.
  Future<int> _markDuplicates(Set<String>? affected) async {
    final rows = await repo.rowsForDuplicates();
    final byId = {for (final r in rows) r.assetId: r};
    final hit = affected == null
        ? rows
        : [
            for (final r in rows)
              if (affected.contains(r.assetId)) r,
          ];
    if (hit.isEmpty || rows.length < 2) return 0;

    bool isCam(MediaItem r) =>
        r.source == MediaSource.camera || r.source == MediaSource.inApp;
    final pool = <String>{for (final r in hit) r.assetId};
    if (affected == null) {
      pool.addAll(byId.keys);
    } else {
      // R-E4 neighbours: rows are sorted by takenAt, so use a sliding scan.
      final timed = [
        for (final r in rows)
          if (r.takenAt != null) r,
      ];
      var lo = 0;
      for (final r in hit.where((r) => r.takenAt != null)) {
        final gap = IngestionConfig.dupMaxGap;
        while (lo < timed.length &&
            timed[lo].takenAt!.isBefore(r.takenAt!.subtract(gap))) {
          lo++;
        }
        // `hit` is in takenAt order too, so `lo` only moves forward.
        for (
          var k = lo;
          k < timed.length && !timed[k].takenAt!.isAfter(r.takenAt!.add(gap));
          k++
        ) {
          pool.add(timed[k].assetId);
        }
      }
      // R-E5: camera originals vs WhatsApp copies, any time gap.
      final hitWa = hit.any((r) => r.source == MediaSource.whatsapp);
      final hitCam = hit.any(isCam);
      for (final r in rows) {
        if ((hitWa && isCam(r)) ||
            (hitCam && r.source == MediaSource.whatsapp)) {
          pool.add(r.assetId);
        }
      }
    }
    final items = [
      for (final id in pool)
        DupItem(
          id: id,
          source: IngestSource.fromMediaSource(byId[id]!.source),
          takenAt: byId[id]!.takenAt,
          phash: byId[id]!.phash,
          blurScore: byId[id]!.blurScore,
          width: byId[id]!.width,
          height: byId[id]!.height,
          // Unread photos are not candidates. Without an analyser nothing is
          // ever read, so the image alone decides (empty text).
          text: byId[id]!.ocrText ?? (analyzer == null ? '' : null),
        ),
    ];
    if (items.length < 2) return 0;
    final groups = await _findDuplicatesInIsolate(items);
    if (groups.isEmpty) return 0;

    var marked = 0;
    await repo.inTransaction(() async {
      final repoint = <String, String>{};
      for (final g in groups) {
        final members = [g.primaryId, ...g.duplicateIds];
        bool owned(String id) =>
            byId[id]!.userCorrected || byId[id]!.status == MediaStatus.user;
        final mine = members.where(owned).toList();
        // R-00: a user-filed photo is never demoted.
        final primary = mine.isNotEmpty && !mine.contains(g.primaryId)
            ? mine.first
            : g.primaryId;
        final rules = g.rules.toList()..sort();
        for (final id in members) {
          if (id == primary || owned(id)) continue;
          final row = byId[id]!;
          final tags = {...row.tags, ...rules}.toList();
          await repo.updateRow(
            id,
            MediaItemsCompanion(
              status: const Value(MediaStatus.duplicate),
              duplicateOf: Value(primary),
              tags: Value(tags),
            ),
          );
          await repo.logEvent(
            assetId: id,
            fromClassId: row.classId,
            source: AssignSource.rule,
            at: _now(),
            signalsJson: jsonEncode({
              'stage': 'duplicate',
              'pipeline': IngestionConfig.pipelineVersion,
              'source': row.source.name,
              'rules': rules,
              'primary': primary,
              'previousStatus': row.status.name,
            }),
          );
          await repo.markEvidenceDuplicate(
            id,
            evidenceWithoutScores(
              assetId: id,
              source: IngestSource.fromMediaSource(row.source),
              hasTime: row.takenAt != null,
              bucket: PhotoBucket.duplicate,
              pipelineVersion: IngestionConfig.pipelineVersion,
              at: _now(),
            ),
          );
          repoint[id] = primary;
          marked++;
        }
      }
      // Copies of a demoted primary follow it to the new primary.
      await repo.repointDuplicates(repoint);
    });
    return marked;
  }

  /// Phase 1 for one asset (A-D). Returns the status the row ends up with
  /// (null if not stored). [touched] collects ids that only need `lastSeenAt`.
  Future<MediaStatus?> _process(
    GalleryAsset a,
    MediaItem? prev,
    _Context ctx,
    (int, int)? device,
    bool reevaluate,
    List<String> touched,
  ) async {
    const version = IngestionConfig.pipelineVersion;
    if (prev != null) {
      // R-00: rows the user touched are theirs; scans never re-assign them.
      if (prev.userCorrected ||
          prev.status == MediaStatus.user ||
          // Shared / in-app items are not gallery-scan rows.
          prev.source == MediaSource.shared ||
          prev.source == MediaSource.inApp) {
        touched.add(a.id);
        return prev.status;
      }
      // R-C7: same asset, same edit time, same rules, same timetable.
      if (!reevaluate &&
          prev.pipelineVersion == version &&
          isUnchanged(prev.modifiedAt, a.modifiedAt)) {
        touched.add(a.id);
        return prev.status;
      }
    }
    // The pixels are the same when the rules and the edit time are (an
    // unknown edit time counts as "same"): quality results stay valid.
    final pixelSame =
        prev != null &&
        prev.pipelineVersion == version &&
        (a.modifiedAt == null ||
            prev.modifiedAt == null ||
            isUnchanged(prev.modifiedAt, a.modifiedAt));
    if (pixelSame) {
      // Duplicate verdicts of an unchanged image stand (R-E4/R-E5).
      if (prev.status == MediaStatus.duplicate) {
        touched.add(a.id);
        return prev.status;
      }
    }

    final d = _decide(a, prev, ctx, device, reevaluate, pixelSame);
    await repo.upsertMedia(
      MediaItemsCompanion.insert(
        assetId: a.id,
        source: d.source.toMediaSource(),
        takenAt: Value(a.createdAt),
        relativePath: Value(a.relativePath),
        isScreenshot: Value(d.source == IngestSource.screenshot),
        width: Value(a.width),
        height: Value(a.height),
        classId: const Value(null),
        suggestedClassId: Value(d.suggested),
        secondSuggestedClassId: Value(d.second),
        assignConfidence: Value(d.confidence),
        assignSource: Value(d.assignSource),
        status: Value(d.status),
        lastSeenAt: Value(_now().toUtc()),
        modifiedAt: Value(a.modifiedAt),
        pipelineVersion: const Value(version),
        assignDebug: Value(jsonEncode(d.debug)),
        tags: Value(d.tags),
        // An edited image needs a fresh quality pass (phase 2).
        blurScore: pixelSame
            ? const Value<double?>.absent()
            : const Value<double?>(null),
        phash: pixelSame
            ? const Value<String?>.absent()
            : const Value<String?>(null),
        duplicateOf: pixelSame
            ? const Value<String?>.absent()
            : const Value<String?>(null),
      ),
    );
    // Hard excludes get an evidence row too (bucket `excluded`).
    if (d.status == MediaStatus.excluded && !(prev?.userCorrected ?? false)) {
      await repo.replaceEvidence(
        evidenceWithoutScores(
          assetId: a.id,
          source: d.source,
          hasTime: true,
          bucket: PhotoBucket.excluded,
          pipelineVersion: version,
          at: _now(),
        ),
      );
    }
    // Log new rows and changed decisions only (a rescan stays silent).
    final changed =
        prev == null ||
        prev.status != d.status ||
        prev.classId != null ||
        prev.suggestedClassId != d.suggested ||
        prev.secondSuggestedClassId != d.second ||
        prev.source != d.source.toMediaSource() ||
        !_sameTags(prev.tags, d.tags);
    if (changed) {
      await repo.logEvent(
        assetId: a.id,
        fromClassId: prev?.classId,
        // An inbox item has no class yet; its guess is in signals_json.
        toClassId: null,
        source: d.assignSource ?? AssignSource.rule,
        confidence: d.confidence,
        at: _now(),
        signalsJson: jsonEncode({
          'stage': 'metadata',
          'previousStatus': prev?.status.name,
          'status': d.status.name,
          'tags': d.tags,
          ...d.debug,
        }),
      );
    }
    return d.status;
  }

  /// Photos in unrecognised folders whose EXIF says a camera took them (R-B2).
  final _cameraStamped = <String>{};

  /// Reads the EXIF of the few photos no folder or name rule recognises.
  Future<void> _readCameraStamps(
    List<GalleryAsset> assets,
    (int, int)? device,
  ) async {
    for (final a in assets) {
      if (detectSource(a, deviceSize: device).source != IngestSource.other) {
        continue;
      }
      final head = await gallery.fileHead(a.id, exifHeadBytes);
      if (head != null && exifSaysCamera(head, a.createdAt)) {
        _cameraStamped.add(a.id);
      }
    }
  }

  /// A -> D: source (R-B), excludes (R-C), time candidates (R-D).
  _Decision _decide(
    GalleryAsset a,
    MediaItem? prev,
    _Context ctx,
    (int, int)? device,
    bool reevaluate,
    bool pixelSame,
  ) {
    var det = detectSource(a, deviceSize: device);
    if (_cameraStamped.contains(a.id)) {
      det = SourceDetection(
        IngestSource.camera,
        'R-B2',
        'camera EXIF, saved by another app: ${a.relativePath}',
      );
    }
    final rules = <String>[det.rule];
    final debug = <String, Object?>{
      'pipeline': IngestionConfig.pipelineVersion,
      'source': det.source.name,
      'sourceReason': det.reason,
    };
    // What was measured and read from an unchanged image survives a
    // re-evaluation (new timetable or syllabus). After an app update nothing is
    // carried, so phase 3 reads the photo again.
    if (pixelSame) {
      final old = _decodeMap(prev?.assignDebug);
      for (final k in const ['quality', 'clip', 'board', 'read']) {
        if (old[k] != null) debug[k] = old[k];
      }
    }
    final carried = [
      if (pixelSame && (prev?.tags.contains('blurry') ?? false)) 'blurry',
      if (pixelSame && (prev?.tags.contains('dark') ?? false)) 'dark',
    ];

    final ex = evaluateExcludes(
      a,
      det.source,
      semesterStart: ctx.semesterStart,
      semesterEnd: ctx.semesterEnd,
      periods: ctx.periods,
      neverScanFolders: ctx.neverScan,
    );
    if (ex.excluded) {
      // R-C: stored (cheap) so R-C7 can skip it next time; tag = rule id.
      rules.add(ex.rule!);
      debug['rules'] = rules;
      debug['excludeReason'] = ex.reason;
      return _Decision(
        status: MediaStatus.excluded,
        source: det.source,
        tags: [ex.rule!],
        debug: debug,
      );
    }

    // R-B9: only camera photos use time on its own. Screenshots keep the
    // weak R-D7 bonus in the debug data for M3's scorer.
    final trust = timeTrustOf(det.source);
    // Academic holidays: no class, so no timetable prior (the photo is still
    // read and sorted by its content).
    final onHoliday = ctx.holidays.any(
      (h) => h.contains(tz.TZDateTime.from(a.createdAt, ist)),
    );
    final cands = trust == TimeTrust.none || onHoliday
        ? const <TimeCandidate>[]
        : timeCandidates(
            a.createdAt,
            ctx.slots,
            source: det.source,
            cancelled: ctx.exceptions,
            slotOverrides: ctx.overrides,
            now: _now(),
          );
    final live = cands.where((c) => c.score > 0).toList();
    debug['time'] = [
      for (final c in cands)
        {
          'classId': c.classId,
          'course': c.slot.courseCode,
          'zone': c.zone.name,
          'score': c.score,
          'overlap': c.overlap,
        },
    ];
    final tags = [
      ...carried,
      if (cands.any((c) => c.clockSuspect)) 'clock_suspect', // R-D6
    ];

    if (det.source == IngestSource.camera && live.isNotEmpty) {
      rules.add('R-D1');
      if (live.length > 1) rules.add('R-D3');
      final best = live.first;
      final second = live.length > 1 ? live[1] : null;
      // R-I4: time alone files only after the presence gate (D2), which
      // needs the photo's content: phase 4 decides. Until then it waits in
      // the Inbox with the time suggestion.
      debug['rules'] = rules;
      return _Decision(
        status: MediaStatus.inbox,
        source: det.source,
        suggested: best.classId,
        second: second?.classId,
        confidence: best.score,
        assignSource: AssignSource.time,
        tags: tags,
        debug: debug,
      );
    }

    // Content-only from here (M3 decides): screenshot, WhatsApp, download,
    // other chats, other folders, and camera photos outside any class window.
    if (det.source == IngestSource.camera) {
      rules.add('R-D4');
      // Section N: a photo that used to point at a class, whose class or
      // time slot is gone after a timetable change, goes to the Inbox for
      // the user to decide (it is not deleted and not silently demoted).
      // (The foreign key has already cleared the class ids of a class that
      // was removed, so the old status is the evidence.)
      if (reevaluate &&
          prev != null &&
          (prev.status == MediaStatus.auto ||
              prev.status == MediaStatus.inbox)) {
        rules.add('N-reimport');
        debug['rules'] = rules;
        return _Decision(
          status: MediaStatus.inbox,
          source: det.source,
          tags: tags,
          debug: debug,
        );
      }
    }
    debug['rules'] = rules;
    return _Decision(
      status: MediaStatus.pending,
      source: det.source,
      tags: tags,
      debug: debug,
    );
  }
}

/// What phase 1 decided for one asset.
class _Decision {
  _Decision({
    required this.status,
    required this.source,
    this.suggested,
    this.second,
    this.confidence,
    this.assignSource,
    this.tags = const [],
    required this.debug,
  });
  final MediaStatus status;
  final IngestSource source;
  final String? suggested;
  final String? second;
  final double? confidence;
  final AssignSource? assignSource;
  final List<String> tags;

  /// Becomes `assign_debug` and the event's `signals_json`.
  final Map<String, Object?> debug;
}

bool _sameTags(List<String> a, List<String> b) =>
    a.length == b.length && a.toSet().containsAll(b);

Map<String, Object?> _decodeMap(String? json) {
  if (json == null) return {};
  try {
    final v = jsonDecode(json);
    if (v is Map) return v.cast<String, Object?>();
  } catch (_) {}
  return {};
}

/// 32-bit FNV-1a: a small, stable fingerprint (String.hashCode may change
/// between Dart versions).
String _fnv1a(String s) {
  var h = 0x811c9dc5;
  for (final u in s.codeUnits) {
    h ^= u;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h.toRadixString(16);
}

// Top-level so the Isolate.run closures capture nothing but their argument
// (a closure inside a method would drag `this`, i.e. the database, along).
Future<List<DuplicateGroup>> _findDuplicatesInIsolate(List<DupItem> items) =>
    Isolate.run(() => findDuplicates(items));

Future<List<QualityResult?>> _analyseInIsolate(List<Uint8List> blobs) =>
    Isolate.run(() => _analyseAll(blobs));

List<QualityResult?> _analyseAll(List<Uint8List> blobs) => [
  for (final b in blobs) analyzeBytes(b),
];

class _Context {
  _Context({
    required this.slots,
    required this.classes,
    required this.semesterStart,
    required this.semesterEnd,
    required this.periods,
    required this.overrides,
    required this.exceptions,
    required this.neverScan,
    required this.holidays,
    required this.fullAfter,
    required this.hash,
  });
  final List<ClassSlot> slots;
  final List<ClassInfo> classes;
  final DateTime? semesterStart;
  final DateTime? semesterEnd;
  final List<PeriodSpan> periods;
  final List<SlotOverrideSpec> overrides;
  final List<CancelledSession> exceptions;
  final List<String> neverScan;

  /// Academic-calendar holidays: no timetable prior on these days.
  final List<DateRange> holidays;
  final DateTime fullAfter;
  final String hash;
}
