/// Platform seam for scheduling local notifications, so iOS can get its own
/// implementation later and tests can use a fake.
abstract class ReminderScheduler {
  Future<void> init();

  /// Asks the user for the notification permission; true when granted.
  Future<bool> requestPermission();

  /// Schedules a (possibly slightly late: inexact) notification at [at].
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    required String payload,
  });

  Future<void> cancel(int id);

  /// Payloads of tapped notifications, including the one that launched the
  /// app (emitted once after [init]).
  Stream<String> get taps;
}
