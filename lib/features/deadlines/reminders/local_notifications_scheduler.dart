import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/time/ist.dart';
import 'reminder_scheduler.dart';

/// Android implementation on top of flutter_local_notifications.
class LocalNotificationsScheduler implements ReminderScheduler {
  LocalNotificationsScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  // Broadcast so several listeners are fine; taps before a listener attaches
  // are lost, which is why the launch payload is re-emitted in [taps].
  final _taps = StreamController<String>.broadcast();
  String? _launchPayload;

  static const _channel = AndroidNotificationDetails(
    'deadlines',
    'Deadline reminders',
    channelDescription: 'Reminders for quizzes, DAs and other deadlines',
    importance: Importance.high,
    priority: Priority.high,
  );

  @override
  Future<void> init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (r) {
        final p = r.payload;
        if (p != null && p.isNotEmpty) _taps.add(p);
      },
    );
    // If a tap started the app, the callback above is not called; read it.
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _launchPayload = launch!.notificationResponse?.payload;
    }
  }

  @override
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    required String payload,
  }) => _plugin.zonedSchedule(
    id: id,
    title: title,
    body: body,
    payload: payload,
    scheduledDate: tz.TZDateTime.from(at, ist),
    notificationDetails: const NotificationDetails(android: _channel),
    // Inexact: no SCHEDULE_EXACT_ALARM permission (Play policy). The system
    // may deliver a few minutes late, which is fine for study reminders.
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Stream<String> get taps async* {
    final p = _launchPayload;
    if (p != null && p.isNotEmpty) {
      _launchPayload = null;
      yield p;
    }
    yield* _taps.stream;
  }
}
