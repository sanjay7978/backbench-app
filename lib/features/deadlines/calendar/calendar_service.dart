import 'package:flutter/services.dart';

import '../../../core/db/app_database.dart';

/// What we pass to the calendar app.
class CalendarEventDraft {
  const CalendarEventDraft({
    required this.title,
    required this.description,
    required this.begin,
    required this.end,
    required this.allDay,
  });

  final String title;
  final String description;
  final DateTime begin;
  final DateTime end;
  final bool allDay;

  /// All-day events use UTC midnight of the date to UTC midnight of the next
  /// day: that is the Android calendar convention. Timed events last 1 hour.
  factory CalendarEventDraft.fromDeadline(Deadline d, String? courseTitle) {
    final note = (d.note ?? '').trim();
    final description = [
      if (note.isNotEmpty) note,
      'Added from Backbench',
    ].join('\n\n');
    final title = courseTitle == null ? d.title : '${d.title} · $courseTitle';
    if (d.allDay) {
      final begin = DateTime.utc(d.dueAt.year, d.dueAt.month, d.dueAt.day);
      return CalendarEventDraft(
        title: title,
        description: description,
        begin: begin,
        end: DateTime.utc(begin.year, begin.month, begin.day + 1),
        allDay: true,
      );
    }
    return CalendarEventDraft(
      title: title,
      description: description,
      begin: d.dueAt,
      end: d.dueAt.add(const Duration(hours: 1)),
      allDay: false,
    );
  }
}

/// Opens the user's calendar app with a pre-filled event.
abstract class CalendarService {
  /// True if the calendar app was opened.
  Future<bool> addEvent(CalendarEventDraft d);
}

/// Android: an ACTION_INSERT intent (see MainActivity.kt). The user confirms
/// in their calendar app, so no calendar permission is needed.
class IntentCalendarService implements CalendarService {
  static const _channel = MethodChannel('com.sanjay.backbench/calendar');

  @override
  Future<bool> addEvent(CalendarEventDraft d) async {
    final ok = await _channel.invokeMethod<bool>('insertEvent', {
      'title': d.title,
      'description': d.description,
      'beginMs': d.begin.millisecondsSinceEpoch,
      'endMs': d.end.millisecondsSinceEpoch,
      'allDay': d.allDay,
    });
    return ok ?? false;
  }
}
