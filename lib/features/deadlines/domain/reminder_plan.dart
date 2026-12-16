/// Pure reminder maths (no Flutter): which moments to remind at.
///
/// Offsets are minutes BEFORE `dueAt`. An all-day deadline has dueAt at
/// midnight, so "08:00 that day" is -480 (after dueAt) and "20:00 the evening
/// before" is +240.
class ReminderSettings {
  const ReminderSettings({
    this.enabled = true,
    this.eveningMin = 20 * 60,
    this.morningMin = 8 * 60,
  });

  final bool enabled;

  /// Minutes after midnight for the evening-before reminder.
  final int eveningMin;

  /// Minutes after midnight for the same-day reminder.
  final int morningMin;

  ReminderSettings copyWith({
    bool? enabled,
    int? eveningMin,
    int? morningMin,
  }) => ReminderSettings(
    enabled: enabled ?? this.enabled,
    eveningMin: eveningMin ?? this.eveningMin,
    morningMin: morningMin ?? this.morningMin,
  );

  @override
  bool operator ==(Object other) =>
      other is ReminderSettings &&
      other.enabled == enabled &&
      other.eveningMin == eveningMin &&
      other.morningMin == morningMin;

  @override
  int get hashCode => Object.hash(enabled, eveningMin, morningMin);
}

/// Max reminders per deadline: notification id = deadlineId * 10 + index.
const maxRemindersPerDeadline = 10;

int notificationId(int deadlineId, int index) => deadlineId * 10 + index;

/// Default reminder offsets (minutes before [dueAt]) for [s].
List<int> defaultReminderOffsets(
  DateTime dueAt,
  bool allDay,
  ReminderSettings s,
) {
  final midnight = DateTime(dueAt.year, dueAt.month, dueAt.day);
  // Minutes from the evening-before reminder to the due moment.
  final dueMin = dueAt.difference(midnight).inMinutes; // 0 for all-day
  final evening = dueMin + (24 * 60 - s.eveningMin);
  if (allDay) {
    return [evening, -s.morningMin];
  }
  // Same-day reminder at morningMin if it is >= 30 min before the deadline,
  // else 60 min before.
  final morning = dueMin - s.morningMin >= 30 ? dueMin - s.morningMin : 60;
  return [evening, morning];
}

/// Reminder moments as (index into [offsets], time), future ones only. The
/// index is kept so notification ids stay stable when an early one is past.
List<({int index, DateTime at})> reminderSlots(
  DateTime dueAt,
  List<int> offsets,
  DateTime now,
) => [
  for (var i = 0; i < offsets.length && i < maxRemindersPerDeadline; i++)
    if (dueAt.subtract(Duration(minutes: offsets[i])).isAfter(now))
      (index: i, at: dueAt.subtract(Duration(minutes: offsets[i]))),
];

/// The reminder moments for [offsets] that are still in the future.
List<DateTime> reminderTimes(DateTime dueAt, List<int> offsets, DateTime now) =>
    [for (final s in reminderSlots(dueAt, offsets, now)) s.at];
