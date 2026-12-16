import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/ist.dart';
import '../data/timetable_providers.dart';
import '../domain/schedule.dart';

/// The clock the UI reads. Tests override it to fix the time.
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// "Now" in IST, re-emitted every minute so Home stays current.
final nowProvider = StreamProvider<DateTime>((ref) {
  final clock = ref.watch(clockProvider);
  final controller = StreamController<DateTime>()..add(nowIst(clock: clock));
  final timer = Timer.periodic(
    const Duration(minutes: 1),
    (_) => controller.add(nowIst(clock: clock)),
  );
  // Cancel the timer when the provider is disposed (also keeps tests clean).
  ref.onDispose(() {
    timer.cancel();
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
