import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/deadlines/calendar/calendar_service.dart';
import 'package:flutter_test/flutter_test.dart';

Deadline deadline({
  required DateTime due,
  required bool allDay,
  String? note,
}) => Deadline(
  id: 1,
  kind: DeadlineKind.quiz,
  title: 'Quiz 2',
  note: note,
  dueAt: due,
  isDone: false,
  source: DeadlineSource.manual,
  reminders: const [],
  notificationIds: const [],
  createdAt: DateTime(2026, 12, 1),
  allDay: allDay,
);

void main() {
  test('all-day uses UTC midnight to next UTC midnight', () {
    final e = CalendarEventDraft.fromDeadline(
      deadline(due: DateTime(2026, 12, 18), allDay: true),
      'Data Privacy',
    );
    expect(e.allDay, isTrue);
    expect(e.begin, DateTime.utc(2026, 12, 18));
    expect(e.end, DateTime.utc(2026, 12, 19));
    expect(e.title, 'Quiz 2 · Data Privacy');
    expect(e.description, 'Added from Backbench');
  });

  test('timed events last one hour; description keeps the note', () {
    final due = DateTime(2026, 12, 18, 9);
    final e = CalendarEventDraft.fromDeadline(
      deadline(due: due, allDay: false, note: 'module 3'),
      null,
    );
    expect(e.begin, due);
    expect(e.end, due.add(const Duration(hours: 1)));
    expect(e.title, 'Quiz 2');
    expect(e.description, 'module 3\n\nAdded from Backbench');
  });
}
