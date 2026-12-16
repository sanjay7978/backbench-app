import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/deadlines/domain/deadline_grouping.dart';
import 'package:flutter_test/flutter_test.dart';

Deadline d(int id, DateTime due, {bool done = false}) => Deadline(
  id: id,
  kind: DeadlineKind.quiz,
  title: 'D$id',
  dueAt: due,
  isDone: done,
  source: DeadlineSource.manual,
  reminders: const [],
  notificationIds: const [],
  createdAt: DateTime(2026, 12, 1),
  allDay: true,
);

void main() {
  test('groups: this week = today..+6, later, past, done', () {
    final today = DateTime(2026, 12, 16, 10);
    final g = groupDeadlines([
      d(1, DateTime(2026, 12, 22)), // +6: this week
      d(2, DateTime(2026, 12, 23)), // +7: later
      d(3, DateTime(2026, 12, 15)), // yesterday: past
      d(4, DateTime(2026, 12, 16)), // today: this week
      d(5, DateTime(2026, 12, 10), done: true),
      d(6, DateTime(2026, 12, 20), done: true),
    ], today);
    expect(g.thisWeek.map((e) => e.id), [4, 1]);
    expect(g.later.map((e) => e.id), [2]);
    expect(g.past.map((e) => e.id), [3]);
    expect(g.done.map((e) => e.id), [6, 5]); // newest first
    expect(groupDeadlines([], today).isEmpty, isTrue);
  });
}
