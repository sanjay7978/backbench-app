import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/ist.dart';
import '../data/timetable_providers.dart';
import '../domain/schedule.dart';
import '../parser/models.dart';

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
  return ref.watch(activeTimetableProvider).whenData((t) {
    if (t == null) return Schedule(const []);
    // Faculty lives on the class section; the course row has the title.
    final sectionByCode = {for (final c in t.classSections) c.courseCode: c};
    final courses = [
      for (final c in t.courses)
        ParsedCourse(
          code: c.code,
          title: c.title,
          type: c.type,
          classId: sectionByCode[c.code]?.classId,
          faculty: sectionByCode[c.code]?.faculty,
          venue: sectionByCode[c.code]?.venue,
        ),
    ];
    final sessions = [
      for (final s in t.sessions)
        ParsedSession(
          weekday: s.weekday,
          startMin: s.startMin,
          endMin: s.endMin,
          slot: s.slot,
          courseCode: s.courseCode,
          kind: s.kind,
          venue: s.venue ?? '',
          classId: s.classId,
        ),
    ];
    return Schedule(buildClassSlots(sessions: sessions, courses: courses));
  });
});
