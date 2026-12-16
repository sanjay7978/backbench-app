// Pure Dart (no Flutter): wording for deadlines (countdowns, dates, kinds).

import '../../../core/db/enums.dart';

DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Short human countdown for the list rows and the detail page:
/// "Today", "Tomorrow", "In 3 days", "Yesterday", "2 days ago", and for a
/// timed item due later today "in 3 h" (or "in 20 min").
///
/// Only the calendar day matters except for the "later today" case. [due] and
/// [now] are both IST wall-clock values.
String countdownLabel(DateTime due, bool allDay, DateTime now) {
  // Compare calendar days via UTC midnights so DST can never skew the count.
  final days = _day(due).difference(_day(now)).inDays;
  if (days == 0) {
    if (!allDay && due.isAfter(now)) {
      final mins = due.difference(now).inMinutes;
      if (mins < 60) return 'in ${mins < 1 ? 1 : mins} min';
      return 'in ${(mins / 60).round()} h';
    }
    return 'Today';
  }
  if (days == 1) return 'Tomorrow';
  if (days > 1) return 'In $days days';
  if (days == -1) return 'Yesterday';
  return '${-days} days ago';
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Mon 18 Nov".
String formatDay(DateTime d) =>
    '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

/// "14:00" from minutes after midnight.
String formatClock(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

/// "Mon 18 Nov" for all-day items, "Mon 18 Nov, 14:00" for timed ones.
String formatDue(DateTime due, bool allDay) => allDay
    ? formatDay(due)
    : '${formatDay(due)}, ${formatClock(due.hour * 60 + due.minute)}';

String deadlineKindLabel(DeadlineKind k) => switch (k) {
  DeadlineKind.quiz => 'Quiz',
  DeadlineKind.da => 'DA',
  DeadlineKind.presentation => 'Presentation',
  DeadlineKind.lab => 'Lab',
  DeadlineKind.exam => 'Exam',
  DeadlineKind.review => 'Review',
  DeadlineKind.other => 'Other',
};

/// Which class of a course a deadline belongs to: the lab class for a lab
/// deadline, else the theory class, else whichever exists. [kindByClassId]
/// maps each class id of the course to "Theory" / "Lab" / "".
String? pickClassId(
  Iterable<String> classIds,
  DeadlineKind kind,
  Map<String, String> kindByClassId,
) {
  final ids = classIds.toList();
  if (ids.isEmpty) return null;
  String? withKind(String k) =>
      ids.where((i) => kindByClassId[i] == k).firstOrNull;
  if (kind == DeadlineKind.lab) {
    final lab = withKind('Lab');
    if (lab != null) return lab;
  }
  return withKind('Theory') ?? ids.first;
}
