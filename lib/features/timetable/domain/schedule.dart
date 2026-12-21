// Pure Dart (no Flutter): what is on today / what is next.

import '../parser/models.dart';
import '../parser/session_merge.dart';
import 'labels.dart';
import '../../../core/time/ist.dart' show formatMinutes, minutesOfDay;

/// One display-ready class block (adjacent lab periods already merged).
class ClassSlot {
  const ClassSlot({
    this.classId,
    required this.courseCode,
    required this.title,
    required this.kind,
    this.venue,
    this.faculty,
    required this.weekday,
    required this.startMin,
    required this.endMin,
    required this.slotLabel,
  });

  final String? classId;
  final String courseCode;
  final String title;
  final String kind;
  final String? venue;
  final String? faculty;

  /// 1 = Monday .. 7 = Sunday.
  final int weekday;
  final int startMin;
  final int endMin;

  /// e.g. "F1+TF1" or "L37+L38".
  final String slotLabel;

  String get timeRange => '${formatMinutes(startMin)}–${formatMinutes(endMin)}';
}

String? _clean(String? v) {
  final t = v?.trim();
  return (t == null || t.isEmpty || t.toUpperCase() == 'NIL') ? null : t;
}

/// Merges adjacent periods and joins course title / faculty onto each block.
List<ClassSlot> buildClassSlots({
  required List<ParsedSession> sessions,
  required List<ParsedCourse> courses,
}) {
  ParsedCourse? courseFor(ParsedSession s) {
    for (final c in courses) {
      if (s.classId != null && c.classId == s.classId) return c;
    }
    for (final c in courses) {
      if (c.code == s.courseCode) return c;
    }
    return null;
  }

  return [
    for (final s in mergeAdjacent(sessions))
      ClassSlot(
        classId: s.classId,
        courseCode: s.courseCode,
        title: courseFor(s)?.title ?? s.courseCode,
        kind: s.kind,
        venue: _clean(s.venue),
        faculty: _clean(courseFor(s)?.faculty),
        weekday: s.weekday,
        startMin: s.startMin,
        endMin: s.endMin,
        slotLabel: s.slot,
      ),
  ];
}

/// Default "has classes" rule: Monday to Friday (Saturdays and Sundays are
/// holidays; no day-order timetable is applied).
bool isWeekday(DateTime day) => day.weekday < DateTime.saturday;

enum SlotStatus { done, now, upcoming }

/// The next class and which day it is on.
class NextSlot {
  const NextSlot(this.slot, this.daysAhead);
  final ClassSlot slot;

  /// 0 = later today, 1 = tomorrow, ...
  final int daysAhead;
}

class Schedule {
  Schedule(List<ClassSlot> slots)
    : slots = ([...slots]
        ..sort((a, b) {
          final d = a.weekday.compareTo(b.weekday);
          return d != 0 ? d : a.startMin.compareTo(b.startMin);
        }));

  final List<ClassSlot> slots;

  /// Today's blocks in time order. [now] must already be in IST.
  List<ClassSlot> todaySlots(DateTime now) =>
      slots.where((s) => s.weekday == now.weekday).toList();

  SlotStatus status(ClassSlot slot, DateTime now) {
    final m = minutesOfDay(now);
    if (m >= slot.endMin) return SlotStatus.done;
    if (m >= slot.startMin) return SlotStatus.now;
    return SlotStatus.upcoming;
  }

  /// First class that has not started yet. Null if there are none.
  ///
  /// [cancelledToday] are class ids marked "Cancelled today" (R-D2.6); those
  /// blocks are skipped for today only.
  ///
  /// [isInstructional] says whether a calendar day (date part only) has
  /// classes; holidays, exam days and weekends are skipped. The default is
  /// Mon-Fri. Pure on purpose: the caller passes a function built from the
  /// academic calendar instead of this class reading the database.
  NextSlot? nextSlot(
    DateTime now, {
    Set<String> cancelledToday = const {},
    bool Function(DateTime day)? isInstructional,
  }) {
    final m = minutesOfDay(now);
    final ok = isInstructional ?? isWeekday;
    // 60 days covers a long break (e.g. the summer vacation).
    for (var ahead = 0; ahead <= 60; ahead++) {
      final day = DateTime(now.year, now.month, now.day + ahead);
      if (!ok(day)) continue;
      for (final s in slots) {
        if (s.weekday != day.weekday) continue;
        if (ahead == 0 && s.startMin <= m) continue;
        if (ahead == 0 && cancelledToday.contains(s.classId)) continue;
        return NextSlot(s, ahead);
      }
    }
    return null;
  }
}

/// "in 25 min", "in 1 h 5 min", "Tomorrow 08:00", "Mon 08:00".
String describeNext(NextSlot next, DateTime now) {
  final start = formatMinutes(next.slot.startMin);
  if (next.daysAhead == 0) {
    final diff = next.slot.startMin - minutesOfDay(now);
    if (diff < 60) return 'in $diff min';
    final h = diff ~/ 60, mm = diff % 60;
    return mm == 0 ? 'in $h h' : 'in $h h $mm min';
  }
  if (next.daysAhead == 1) return 'Tomorrow $start';
  final day = weekdayShort(next.slot.weekday);
  // A week or more away (e.g. after a vacation), "Mon" alone would read as
  // this coming Monday: add the date.
  if (next.daysAhead >= 7) {
    final d = DateTime(now.year, now.month, now.day + next.daysAhead);
    return '$day ${d.day} ${_monthShort[d.month - 1]} · $start';
  }
  return '$day $start';
}

const _monthShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
