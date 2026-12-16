import 'dart:async';

import 'package:backbench/features/deadlines/reminders/reminder_scheduler.dart';

class ScheduledReminder {
  ScheduledReminder(this.id, this.at, this.title, this.body, this.payload);
  final int id;
  final DateTime at;
  final String title;
  final String body;
  final String payload;
}

/// In-memory scheduler: no platform channels.
class FakeReminderScheduler implements ReminderScheduler {
  final scheduled = <int, ScheduledReminder>{};
  final cancelled = <int>[];
  bool permissionGranted = true;
  int permissionRequests = 0;
  final tapController = StreamController<String>.broadcast();

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    required String payload,
  }) async {
    scheduled[id] = ScheduledReminder(id, at, title, body, payload);
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.remove(id);
  }

  @override
  Stream<String> get taps => tapController.stream;
}
