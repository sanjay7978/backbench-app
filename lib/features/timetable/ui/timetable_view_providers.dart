import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/ist.dart';
import '../data/timetable_providers.dart';
import '../domain/schedule.dart';

/// The clock the UI reads. Tests override it to fix the time.
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// "Now" in IST. Re-emitted when the clock's minute changes and when the app
/// comes back to the screen (timers stand still while it is in the background),
/// so classes and the date change on time.
final nowProvider = StreamProvider<DateTime>((ref) {
  final clock = ref.watch(clockProvider);
  final controller = StreamController<DateTime>();
  Timer? timer;
  void tick() {
    final now = nowIst(clock: clock);
    controller.add(now);
    timer?.cancel();
    final intoMinute = Duration(
      seconds: now.second,
      milliseconds: now.millisecond,
    );
    timer = Timer(const Duration(minutes: 1) - intoMinute, tick);
  }

  tick();
  final lifecycle = AppLifecycleListener(onResume: tick);
  // Also keeps tests clean.
  ref.onDispose(() {
    lifecycle.dispose();
    timer?.cancel();
    controller.close();
  });
  return controller.stream;
});

/// The active timetable as display-ready class blocks.
final scheduleProvider = Provider<AsyncValue<Schedule>>((ref) {
  return ref
      .watch(activeTimetableProvider)
      .whenData((t) => Schedule(t?.classSlots() ?? const []));
});
