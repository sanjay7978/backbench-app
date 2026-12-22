// R-D: which class was running when the photo was taken? Pure Dart.
// Needs `tz.initializeTimeZones()` for the IST conversion.

import 'package:timezone/timezone.dart' as tz;

import '../../../core/time/ist.dart';
import '../../timetable/domain/schedule.dart';
import '../ingestion_config.dart';
import '../pipeline_config.dart';
import 'source_rules.dart';

enum TimeZoneKind { core, early, late }

/// One class that may own the photo, with its R-D time score.
class TimeCandidate {
  const TimeCandidate({
    required this.slot,
    required this.zone,
    required this.score,
    this.overlap = false,
    this.clockSuspect = false,
  });

  final ClassSlot slot;
  String get classId => slot.classId!;

  /// Where the photo fell relative to this class's block.
  final TimeZoneKind zone;

  /// R-D1 score, after the R-D3 tie-break and R-D7 factor; 0 when the time
  /// cannot be trusted ([clockSuspect]).
  final double score;

  /// R-D3: another class's window overlaps; never auto-file on time alone.
  final bool overlap;

  /// R-D6: phone clock is wrong (before 2020 or in the future).
  final bool clockSuspect;

  @override
  String toString() =>
      'TimeCandidate(${slot.courseCode} $zone $score overlap=$overlap'
      '${clockSuspect ? ' clock_suspect' : ''})';
}

/// R-D2.6 a session instance that did not happen ("Cancelled today").
class CancelledSession {
  const CancelledSession(this.classId, this.date);
  final String classId;

  /// IST calendar day (only year/month/day are used).
  final DateTime date;
}

/// R-M3 learned override: the class at this weekday+start is really
/// [classId].
class SlotOverrideSpec {
  const SlotOverrideSpec(this.weekday, this.startMin, this.classId);
  final int weekday;
  final int startMin;
  final String classId;
}

/// Applies R-M3: blocks whose weekday+start match an override get that
/// class (title/venue/etc. copied from another block of that class if any).
List<ClassSlot> applySlotOverrides(
  List<ClassSlot> slots,
  List<SlotOverrideSpec> overrides,
) {
  if (overrides.isEmpty) return slots;
  ClassSlot? donor(String id) {
    for (final s in slots) {
      if (s.classId == id) return s;
    }
    return null;
  }

  return [
    for (final s in slots)
      () {
        final o = overrides
            .where((o) => o.weekday == s.weekday && o.startMin == s.startMin)
            .firstOrNull;
        if (o == null || o.classId == s.classId) return s;
        final d = donor(o.classId);
        return ClassSlot(
          classId: o.classId,
          courseCode: d?.courseCode ?? s.courseCode,
          title: d?.title ?? s.title,
          kind: s.kind,
          venue: s.venue,
          faculty: d?.faculty ?? s.faculty,
          weekday: s.weekday,
          startMin: s.startMin,
          endMin: s.endMin,
          slotLabel: s.slotLabel,
        );
      }(),
  ];
}

/// R-D2: joins back-to-back blocks of one class on one day (gap up to
/// [IngestionConfig.mergeGapMin]). `buildClassSlots` already does this for
/// timetable data; repeating it here keeps the rule self-contained and makes
/// overridden slots merge too.
List<ClassSlot> mergeBlocks(List<ClassSlot> slots) {
  final sorted = [...slots]
    ..sort((a, b) {
      final d = a.weekday.compareTo(b.weekday);
      return d != 0 ? d : a.startMin.compareTo(b.startMin);
    });
  final out = <ClassSlot>[];
  for (final s in sorted) {
    final i = out.lastIndexWhere(
      (p) =>
          p.weekday == s.weekday &&
          p.classId == s.classId &&
          p.kind == s.kind &&
          s.startMin >= p.startMin &&
          s.startMin - p.endMin <= IngestionConfig.mergeGapMin,
    );
    if (i < 0) {
      out.add(s);
      continue;
    }
    final p = out[i];
    out[i] = ClassSlot(
      classId: p.classId,
      courseCode: p.courseCode,
      title: p.title,
      kind: p.kind,
      venue: p.venue,
      faculty: p.faculty,
      weekday: p.weekday,
      startMin: p.startMin,
      endMin: s.endMin > p.endMin ? s.endMin : p.endMin,
      slotLabel: p.slotLabel,
    );
  }
  return out;
}

/// R-D6 helper.
bool isClockSuspect(DateTime takenAtUtc, {DateTime? now}) =>
    takenAtUtc.toUtc().year < IngestionConfig.clockMinYear ||
    takenAtUtc.toUtc().isAfter((now ?? DateTime.now()).toUtc());

/// Every class that could own a photo taken at [takenAtUtc], best first.
///
/// * R-B9: sources without time trust get an empty list; screenshots only
///   count inside a core window, scaled by R-D7.
/// * R-D1 scores: core 1.0, early grace 0.6, late grace 0.7.
/// * R-D2 back-to-back blocks are merged; one candidate per class (best
///   zone wins when a class has several blocks that day).
/// * R-D3 when 2+ classes are candidates they all get `overlap = true`, and
///   the one whose window edge is closer (ties: the class that just ended)
///   gets +0.1, capped at 1.0.
/// * R-D4 no block at that time: empty list.
/// * R-D6 clock before 2020 / in the future: one zero-score candidate per
///   class with `clockSuspect = true`.
/// * R-D2.6 [cancelled] session instances on that IST date are skipped.
/// * R-M3 [slotOverrides] replace the class of a weekday+start block.
///
/// Holidays and personal leave (R-D2.3 / R-D2.7) are excludes: see
/// `evaluateExcludes`. Blocks without a classId are ignored.
List<TimeCandidate> timeCandidates(
  DateTime takenAtUtc,
  List<ClassSlot> slots, {
  IngestSource source = IngestSource.camera,
  List<CancelledSession> cancelled = const [],
  List<SlotOverrideSpec> slotOverrides = const [],
  DateTime? now,
}) {
  final trust = timeTrustOf(source);
  if (trust == TimeTrust.none) return const [];

  final blocks = mergeBlocks(applySlotOverrides(slots, slotOverrides))
      .where((s) => s.classId != null)
      .toList();

  if (isClockSuspect(takenAtUtc, now: now)) {
    final seen = <String>{};
    return [
      for (final s in blocks)
        if (seen.add(s.classId!))
          TimeCandidate(
            slot: s,
            zone: TimeZoneKind.core,
            score: 0,
            clockSuspect: true,
          ),
    ];
  }

  final t = tz.TZDateTime.from(takenAtUtc, ist);
  // Fractional minutes so seconds count at the boundaries.
  final minutes = minutesOfDay(t) + t.second / 60.0;

  bool isCancelled(ClassSlot s) => cancelled.any(
    (c) =>
        c.classId == s.classId &&
        c.date.year == t.year &&
        c.date.month == t.month &&
        c.date.day == t.day,
  );

  // Best (zone, distance-to-edge, slot) per class.
  final best = <String, (TimeZoneKind, double, ClassSlot)>{};
  for (final s in blocks) {
    if (s.weekday != t.weekday || isCancelled(s)) continue;
    TimeZoneKind? zone;
    var dist = 0.0;
    if (minutes >= s.startMin && minutes <= s.endMin) {
      zone = TimeZoneKind.core;
    } else if (minutes >= s.startMin - IngestionConfig.earlyGraceMin &&
        minutes < s.startMin) {
      zone = TimeZoneKind.early;
      dist = s.startMin - minutes;
    } else if (minutes > s.endMin &&
        minutes <= s.endMin + IngestionConfig.lateGraceMin) {
      zone = TimeZoneKind.late;
      dist = minutes - s.endMin;
    }
    if (zone == null) continue;
    if (trust == TimeTrust.weak && zone != TimeZoneKind.core) continue;
    final cur = best[s.classId!];
    if (cur == null || zone.index < cur.$1.index || dist < cur.$2) {
      best[s.classId!] = (zone, dist, s);
    }
  }
  if (best.isEmpty) return const [];

  double base(TimeZoneKind z) => switch (z) {
    TimeZoneKind.core => IngestionConfig.coreScore,
    TimeZoneKind.early => IngestionConfig.earlyScore,
    TimeZoneKind.late => IngestionConfig.lateScore,
  };
  final factor = trust == TimeTrust.weak
      ? IngestionConfig.screenshotTimeFactor
      : 1.0;

  // R-D3 ordering: closest edge first; on a tie prefer the class that just
  // ended (late), then the later start.
  final ordered = best.values.toList()
    ..sort((a, b) {
      final d = a.$2.compareTo(b.$2);
      if (d != 0) return d;
      final late =
          (b.$1 == TimeZoneKind.late ? 1 : 0) -
          (a.$1 == TimeZoneKind.late ? 1 : 0);
      if (late != 0) return late;
      return b.$3.startMin.compareTo(a.$3.startMin);
    });
  final overlap = ordered.length > 1;

  // A3: a photo in the gap between a class that just ended (late) and the
  // next one about to start (early) is split by position in the gap instead
  // of the fixed tie-break: the nearer class gets the larger share.
  final gapScore = <int, double>{};
  final li = ordered.indexWhere((o) => o.$1 == TimeZoneKind.late);
  final ei = ordered.indexWhere((o) => o.$1 == TimeZoneKind.early);
  if (li >= 0 && ei >= 0) {
    final e = ordered[li].$3.endMin, s = ordered[ei].$3.startMin;
    if (s > e) {
      final width = (s - e).toDouble();
      gapScore[li] = IngestionConfig.lateScore * (s - minutes) / width;
      gapScore[ei] = IngestionConfig.earlyScore * (minutes - e) / width;
    }
  }
  return [
    for (var i = 0; i < ordered.length; i++)
      TimeCandidate(
        slot: ordered[i].$3,
        zone: ordered[i].$1,
        score:
            ((gapScore[i] ??
                        base(ordered[i].$1) +
                            (overlap && i == 0 && gapScore.isEmpty
                                ? IngestionConfig.overlapTieBreak
                                : 0)) *
                    factor)
                .clamp(0.0, 1.0),
        overlap: overlap,
      ),
  ];
}

/// S2 "Output": a WhatsApp image carries only the day. Each class held on
/// that weekday (not cancelled that day) gets `tau / n_day`; the rest 0.
/// The flat part of the prior is the same for every class and cancels in the
/// softmax, so it is left out. Callers skip academic holidays.
Map<String, double> whatsappDayPrior(
  DateTime takenAtUtc,
  List<ClassSlot> slots, {
  List<CancelledSession> cancelled = const [],
  List<SlotOverrideSpec> slotOverrides = const [],
  DateTime? now,
}) {
  if (isClockSuspect(takenAtUtc, now: now)) return const {};
  final t = tz.TZDateTime.from(takenAtUtc, ist);
  final held = <String>{
    for (final s in mergeBlocks(applySlotOverrides(slots, slotOverrides)))
      if (s.classId != null &&
          s.weekday == t.weekday &&
          !cancelled.any(
            (c) =>
                c.classId == s.classId &&
                c.date.year == t.year &&
                c.date.month == t.month &&
                c.date.day == t.day,
          ))
        s.classId!,
  };
  if (held.isEmpty) return const {};
  return {
    for (final id in held) id: PipelineConfig.whatsappDayTau / held.length,
  };
}
