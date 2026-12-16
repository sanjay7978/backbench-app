import 'package:backbench/features/deadlines/domain/reminder_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const s = ReminderSettings();
  DateTime at(DateTime due, int offset) =>
      due.subtract(Duration(minutes: offset));

  test('all-day: 20:00 the day before and 08:00 that day', () {
    final due = DateTime(2026, 12, 18);
    final o = defaultReminderOffsets(due, true, s);
    expect(o, [240, -480]);
    expect(at(due, o[0]), DateTime(2026, 12, 17, 20));
    expect(at(due, o[1]), DateTime(2026, 12, 18, 8));
  });

  test('timed 09:00: evening before + 08:00', () {
    final due = DateTime(2026, 12, 18, 9);
    final o = defaultReminderOffsets(due, false, s);
    expect(at(due, o[0]), DateTime(2026, 12, 17, 20));
    expect(at(due, o[1]), DateTime(2026, 12, 18, 8));
  });

  test('timed 08:15: same-day reminder falls back to 60 min before', () {
    final due = DateTime(2026, 12, 18, 8, 15);
    final o = defaultReminderOffsets(due, false, s);
    expect(at(due, o[1]), DateTime(2026, 12, 18, 7, 15));
  });

  test('custom settings', () {
    const c = ReminderSettings(eveningMin: 21 * 60 + 30, morningMin: 7 * 60);
    final due = DateTime(2026, 12, 18);
    final o = defaultReminderOffsets(due, true, c);
    expect(at(due, o[0]), DateTime(2026, 12, 17, 21, 30));
    expect(at(due, o[1]), DateTime(2026, 12, 18, 7));
  });

  test('past times are dropped; slots keep their index', () {
    final due = DateTime(2026, 12, 18);
    final now = DateTime(2026, 12, 17, 21); // after the 20:00 reminder
    expect(reminderTimes(due, [240, -480], now), [DateTime(2026, 12, 18, 8)]);
    final slots = reminderSlots(due, [240, -480], now);
    expect(slots.single.index, 1);
  });

  test('notification id = deadlineId * 10 + index', () {
    expect(notificationId(7, 1), 71);
  });
}
