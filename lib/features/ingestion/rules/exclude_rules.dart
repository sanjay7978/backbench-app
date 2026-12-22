// R-C: hard excludes (status = excluded, never OCR'd). Pure Dart, metadata
// only. Needs `tz.initializeTimeZones()` for the IST date checks.

import 'package:timezone/timezone.dart' as tz;

import '../../../core/db/enums.dart';
import '../../../core/time/ist.dart';
import '../ingestion_config.dart';
import '../model/gallery_asset.dart';
import 'source_rules.dart';

/// Inclusive date range, compared by calendar date (the asset time is
/// converted to IST first).
class DateRange {
  const DateRange(this.start, this.end);
  final DateTime start;
  final DateTime end;

  bool contains(DateTime t) {
    final d = DateTime(t.year, t.month, t.day);
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    return !d.isBefore(s) && !d.isAfter(e);
  }
}

/// A row of the `periods` table, reduced to what the rules need.
class PeriodSpan {
  const PeriodSpan(
    this.range, {
    this.kind = PeriodKind.pause,
    this.scope = PeriodScope.academic,
  });
  final DateRange range;
  final PeriodKind kind;
  final PeriodScope scope;
}

class ExcludeDecision {
  const ExcludeDecision.keep() : excluded = false, rule = null, reason = null;
  const ExcludeDecision.exclude(this.rule, this.reason) : excluded = true;

  final bool excluded;

  /// e.g. 'R-C3'; null when not excluded.
  final String? rule;
  final String? reason;

  @override
  String toString() => excluded ? 'Exclude($rule, $reason)' : 'Keep';
}

/// Evaluates R-C1..R-C6 in order of cost. [source] comes from [detectSource]
/// (or the entry route). [semesterStart]/[semesterEnd] are date-only values;
/// with a start but no end, the semester is assumed to run
/// [IngestionConfig.semesterFallbackMonths] months (R-C4 fallback). With no
/// start, R-C4 is skipped.
///
/// R-C7 (skip unchanged) and R-C8 (deleted from gallery) are scanner
/// concerns; see [isUnchanged].
ExcludeDecision evaluateExcludes(
  GalleryAsset a,
  IngestSource source, {
  DateTime? semesterStart,
  DateTime? semesterEnd,
  List<PeriodSpan> periods = const [],
  List<String> neverScanFolders = IngestionConfig.defaultNeverScanFolders,
}) {
  const keep = ExcludeDecision.keep();
  final folder = normalizeFolder(a.relativePath);
  final title = (a.title ?? '').toLowerCase();
  final mime = (a.mimeType ?? '').toLowerCase();

  // R-C1 video / audio
  if (a.isVideo || mime.startsWith('video/') || mime.startsWith('audio/')) {
    return const ExcludeDecision.exclude('R-C1', 'video or audio');
  }

  // R-C2 GIF, or WebP sticker (WhatsApp Stickers / Animated Gifs folders)
  if (mime == 'image/gif' || title.endsWith('.gif')) {
    return const ExcludeDecision.exclude('R-C2', 'gif');
  }
  if (folder.contains('animated gifs') ||
      ((mime == 'image/webp' || title.endsWith('.webp')) &&
          folder.contains('sticker'))) {
    return const ExcludeDecision.exclude('R-C2', 'whatsapp sticker');
  }

  // R-C3 tiny
  final shortSide = a.width < a.height ? a.width : a.height;
  if (shortSide < IngestionConfig.minShortSidePx) {
    return ExcludeDecision.exclude(
      'R-C3',
      'shortest side $shortSide < ${IngestionConfig.minShortSidePx}',
    );
  }

  // R-C6 never-scan folders (checked before the date rules: it is free)
  final segments = folder.split('/').where((s) => s.isNotEmpty).toList();
  // Entries ending in '/' are full relative paths (a folder and what is
  // under it); the others are folder names matching any path segment.
  final names = [
    for (final n in neverScanFolders)
      if (!n.endsWith('/')) n.toLowerCase(),
  ];
  for (final n in neverScanFolders) {
    if (n.endsWith('/') && folder.startsWith(normalizeFolder(n))) {
      return ExcludeDecision.exclude('R-C6', 'never-scan folder "$n"');
    }
  }
  for (final seg in segments) {
    if (seg.startsWith('.') &&
        names.contains(IngestionConfig.neverScanHidden)) {
      return ExcludeDecision.exclude('R-C6', 'hidden folder "$seg"');
    }
    if (names.contains(seg)) {
      return ExcludeDecision.exclude('R-C6', 'never-scan folder "$seg"');
    }
  }
  // Kept from the M2 rules: game captures under Screenshots/ are not study
  // material.
  final shotAt = segments.indexOf('screenshots');
  if (shotAt >= 0 && segments.skip(shotAt + 1).any((s) => s.contains('game'))) {
    return ExcludeDecision.exclude('R-C6', 'game screenshots folder');
  }

  final t = tz.TZDateTime.from(a.createdAt, ist);

  // R-C4 outside the semester (with margins)
  if (semesterStart != null) {
    final d = DateTime(t.year, t.month, t.day);
    final start = DateTime(
      semesterStart.year,
      semesterStart.month,
      semesterStart.day,
    );
    final end = semesterEnd != null
        ? DateTime(semesterEnd.year, semesterEnd.month, semesterEnd.day)
        : DateTime(
            start.year,
            start.month + IngestionConfig.semesterFallbackMonths,
            start.day,
          );
    final from = start.subtract(
      const Duration(days: IngestionConfig.semesterMarginBeforeDays),
    );
    final to = end.add(
      const Duration(days: IngestionConfig.semesterMarginAfterDays),
    );
    if (d.isBefore(from)) {
      return const ExcludeDecision.exclude(
        'R-C4',
        'before semester start - 7 d',
      );
    }
    if (d.isAfter(to)) {
      return const ExcludeDecision.exclude('R-C4', 'after semester end + 30 d');
    }
  }

  // R-C5 / R-D2.7 / R-K8: pause, personal leave and exam
  // periods (no classes on exam days) apply to camera photos only; screenshots inside them are still processed
  // (exam schedules arrive then).
  if (source == IngestSource.camera) {
    for (final p in periods) {
      if (!p.range.contains(t)) continue;
      // Academic-calendar holidays no longer exclude camera photos (pipeline
      // v12): the photo is read and sorted by content, only the timetable
      // prior is switched off (SortContext.holidays).
      if (p.kind == PeriodKind.holiday && p.scope == PeriodScope.academic) {
        continue;
      }
      if (p.kind == PeriodKind.exam) {
        return const ExcludeDecision.exclude('R-K8', 'inside exam period');
      }
      if (p.kind == PeriodKind.holiday) {
        return const ExcludeDecision.exclude('R-D2.3', 'holiday');
      }
      if (p.scope == PeriodScope.personal) {
        return const ExcludeDecision.exclude('R-D2.7', 'personal leave');
      }
      return const ExcludeDecision.exclude('R-C5', 'inside pause period');
    }
  }
  return keep;
}

/// R-C7: the asset was processed before and has not been edited since.
bool isUnchanged(DateTime? existingModifiedAt, DateTime? assetModifiedAt) =>
    existingModifiedAt != null &&
    assetModifiedAt != null &&
    existingModifiedAt.toUtc().isAtSameMomentAs(assetModifiedAt.toUtc());
