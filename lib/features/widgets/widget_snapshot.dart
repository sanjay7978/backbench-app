// Pure Dart (no Flutter): what the home-screen widgets need to know, as JSON.
//
// The widgets are drawn by Android (android/.../widgets/) while the app is
// closed, so they cannot ask the database. The app hands them this snapshot
// whenever something changes; they pick the current class from it themselves.

import '../calendar/domain/calendar_day.dart';
import '../calendar/domain/day_kind_rules.dart';
import '../timetable/domain/schedule.dart';

/// How many days the widgets keep working without the app being opened.
const kWidgetDays = 60;

/// Later deadlines are not shown in the widgets.
const kWidgetDeadlines = 30;

class WidgetDeadline {
  const WidgetDeadline({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.due,
    required this.allDay,
  });
  final int id;
  final String title;

  /// Kind and subject, e.g. "Quiz · Software Engineering". May be empty.
  final String subtitle;

  /// ARGB, the subject's colour.
  final int color;
  final DateTime due;
  final bool allDay;
}

String _date(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// The snapshot for [today] and the days after it. Dates and times are IST
/// wall-clock values, written without a time zone.
Map<String, Object?> buildWidgetSnapshot({
  required DateTime today,
  required bool hasTimetable,
  required Schedule schedule,
  required DayInfo Function(DateTime day) infoOn,
  required Set<String> cancelledToday,
  required int Function(ClassSlot slot) colorOf,
  required String Function(ClassSlot slot) courseKeyOf,
  required List<WidgetDeadline> deadlines,
}) => {
  'version': 1,
  'hasTimetable': hasTimetable,
  'days': [
    if (hasTimetable)
      for (var i = 0; i < kWidgetDays; i++)
        _day(
          DateTime(today.year, today.month, today.day + i),
          schedule,
          infoOn,
          i == 0 ? cancelledToday : const {},
          colorOf,
          courseKeyOf,
        ),
  ],
  'deadlines': [
    for (final d in deadlines.take(kWidgetDeadlines))
      {
        'id': d.id,
        'title': d.title,
        'subtitle': d.subtitle,
        'color': d.color,
        'date': _date(d.due),
        // Minutes after midnight; left out for an all-day deadline.
        if (!d.allDay) 'minute': d.due.hour * 60 + d.due.minute,
      },
  ],
};

Map<String, Object?> _day(
  DateTime day,
  Schedule schedule,
  DayInfo Function(DateTime) infoOn,
  Set<String> cancelled,
  int Function(ClassSlot) colorOf,
  String Function(ClassSlot) courseKeyOf,
) {
  final info = infoOn(day);
  return {
    'date': _date(day),
    // Why there are no classes, e.g. "Pongal" or "CAT-1 exam day".
    'off': ?_reason(info),
    'classes': [
      if (isInstructionalKind(info.kind))
        for (final s in schedule.todaySlots(day))
          if (!cancelled.contains(s.classId))
            {
              'start': s.startMin,
              'end': s.endMin,
              'title': s.title,
              'room': ?s.venue,
              'color': colorOf(s),
              'course': courseKeyOf(s),
            },
    ],
  };
}

String? _reason(DayInfo info) => switch (info.kind) {
  DayKind.instructional || DayKind.weekend => null,
  DayKind.exam => '${examDisplayName(info.examName ?? info.label)} exam day',
  DayKind.holiday => info.label ?? 'Holiday',
  DayKind.noInstruction => info.label ?? 'No instruction',
};
