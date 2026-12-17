// Pure Dart (no Flutter): which exam portion a photo or deadline belongs to
// (SORTING_RULES section K). Computed on the fly from the exam dates, never
// stored, so editing the dates needs no rescan.

import 'package:timezone/timezone.dart' as tz;

import '../../../core/db/enums.dart';
import '../../../core/time/ist.dart';

/// Which exam a photo is revision material for.
enum Portion { cat1, cat2, postCat2 }

/// What the portion selector on the subject page can show.
enum ExamView { all, cat1, cat2, fat }

/// An inclusive range of calendar days (time of day is ignored).
class ExamSpan {
  ExamSpan(DateTime start, DateTime end)
    : start = DateTime(start.year, start.month, start.day),
      end = DateTime(end.year, end.month, end.day);
  final DateTime start;
  final DateTime end;
}

/// CAT-1 / CAT-2 / FAT date ranges. Any of them may be missing.
class ExamSchedule {
  const ExamSchedule({this.cat1, this.cat2, this.fat});
  static const empty = ExamSchedule();

  final ExamSpan? cat1;
  final ExamSpan? cat2;
  final ExamSpan? fat;

  /// R-K6: portions only exist once CAT-1 is set. Without it nothing can be
  /// told apart (a CAT-2-only schedule is treated as "not set yet" too).
  bool get hasPortions => cat1 != null;

  /// Which exam starts next on or after [today], with its start date.
  /// Ties cannot happen (names are unique); null when none is ahead.
  ({String name, DateTime start})? nextExam(DateTime today) {
    final d = DateTime(today.year, today.month, today.day);
    ({String name, DateTime start})? best;
    for (final e in [('CAT-1', cat1), ('CAT-2', cat2), ('FAT', fat)]) {
      final span = e.$2;
      if (span == null || span.start.isBefore(d)) continue;
      if (best == null || span.start.isBefore(best.start)) {
        best = (name: e.$1, start: span.start);
      }
    }
    return best;
  }
}

DateTime _istDay(DateTime instant) {
  final t = tz.TZDateTime.from(instant, ist);
  return DateTime(t.year, t.month, t.day);
}

/// Portion of a calendar day [d] (date-only).
///
/// Boundary decision: an exam's last day is part of that exam, so
///   day <= CAT-1 end            -> CAT-1  (includes the CAT-1 days themselves)
///   CAT-1 end < day <= CAT-2 end -> CAT-2  (includes the CAT-2 days)
///   day > CAT-2 end             -> post-CAT-2 (FAT-only material)
/// R-K2/R-K3 are written with "end <= taken_at" for a half-open end; our end
/// dates are inclusive days (as in the exam dates screen), so the day after
/// the end is the first day of the next portion.
/// With CAT-1 set but no CAT-2, everything after CAT-1 is CAT-2.
Portion? _portionOfDay(DateTime d, ExamSchedule s) {
  final cat1 = s.cat1;
  if (cat1 == null) return null; // R-K6
  if (!d.isAfter(cat1.end)) return Portion.cat1; // R-K1
  final cat2 = s.cat2;
  if (cat2 == null || !d.isAfter(cat2.end)) return Portion.cat2; // R-K2
  return Portion.postCat2; // R-K3
}

/// R-K1..K3, R-K6 for a photo taken at [takenAt] (an instant, read in IST).
/// Null when there is no schedule or no time.
Portion? portionOf(DateTime? takenAt, ExamSchedule s) =>
    takenAt == null ? null : _portionOfDay(_istDay(takenAt), s);

/// Whether a photo/screenshot shows in [view].
///  - All: everything (also items without a time, and without exam dates).
///  - FAT: everything too (R-K4).
///  - CAT-1 / CAT-2: only that portion, plus syllabus and rubric which are
///    pinned to every view (R-K5). Items without a time (or without exam
///    dates) have no portion and so show only in All and FAT.
bool inView(
  ({DateTime? takenAt, DocType? docType}) item,
  ExamView view,
  ExamSchedule s,
) {
  if (view == ExamView.all || view == ExamView.fat) return true; // R-K4
  if (item.docType == DocType.syllabus || item.docType == DocType.rubric) {
    return true; // R-K5
  }
  final p = portionOf(item.takenAt, s);
  return switch (view) {
    ExamView.cat1 => p == Portion.cat1,
    ExamView.cat2 => p == Portion.cat2,
    _ => true,
  };
}

/// Dates tab filter. [dueAt] is the stored wall-clock due time (already IST).
/// Same boundaries as photos: CAT-1 view = due up to the end of CAT-1,
/// CAT-2 view = due after CAT-1 up to the end of CAT-2, All/FAT = everything.
/// Without exam dates every deadline shows.
bool deadlineInView(DateTime dueAt, ExamView view, ExamSchedule s) {
  if (view == ExamView.all || view == ExamView.fat || !s.hasPortions) {
    return true;
  }
  final p = _portionOfDay(DateTime(dueAt.year, dueAt.month, dueAt.day), s);
  return view == ExamView.cat1 ? p == Portion.cat1 : p == Portion.cat2;
}

/// The view the subject page opens with (plan M5b): the next exam's portion
/// when it starts within 21 days, else All. A FAT within 21 days gives FAT.
ExamView defaultView(ExamSchedule s, DateTime today) {
  final next = s.nextExam(today);
  if (next == null || !s.hasPortions) return ExamView.all;
  final d = DateTime(today.year, today.month, today.day);
  if (next.start.difference(d).inDays > 21) return ExamView.all;
  return switch (next.name) {
    'CAT-1' => ExamView.cat1,
    'CAT-2' => ExamView.cat2,
    _ => ExamView.fat,
  };
}
