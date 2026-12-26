// Shared setup for the deadline widget tests: an in-memory DB with the sample
// timetable, fake reminder scheduler / calendar / device info, a fixed clock.
import 'dart:io';

import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/features/deadlines/calendar/calendar_service.dart';
import 'package:backbench/features/deadlines/deadlines_providers.dart';
import 'package:backbench/features/deadlines/reminders/background_hint.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:backbench/features/timetable/ui/timetable_view_providers.dart';
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../reminders/fake_reminder_scheduler.dart';

/// Wed 16 Dec 2026, 10:00 IST.
final kTestNow = DateTime.utc(2026, 12, 16, 4, 30);

class FakeCalendar implements CalendarService {
  final events = <CalendarEventDraft>[];
  @override
  Future<bool> addEvent(CalendarEventDraft d) async {
    events.add(d);
    return true;
  }
}

class FakeDeviceInfo implements DeviceInfo {
  FakeDeviceInfo([this.brand = 'Google']);
  final String brand;
  int opened = 0;
  @override
  Future<String> manufacturer() async => brand;
  @override
  Future<String> describe() async => '$brand Model, Android 16';
  @override
  Future<void> openAppSettings() async => opened++;
  int wipes = 0;
  bool wipeWorks = true;
  @override
  Future<bool> deleteAllData() async {
    wipes++;
    return wipeWorks;
  }
}

class Harness {
  Harness(this.db);
  final AppDatabase db;
  final scheduler = FakeReminderScheduler();
  final calendar = FakeCalendar();
  final device = FakeDeviceInfo();

  List<Override> get overrides => [
    dbProvider.overrideWithValue(db),
    reminderSchedulerProvider.overrideWithValue(scheduler),
    calendarServiceProvider.overrideWithValue(calendar),
    deviceInfoProvider.overrideWithValue(device),
    clockProvider.overrideWithValue(() => kTestNow),
  ];

  /// Opens [child] on a page; [builder] is the screen under test.
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    List<Override> extra = const [],
    Size size = const Size(400, 1000),
  }) async {
    // A phone-sized, tall surface so bottom sheets fit.
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...overrides, ...extra],
        child: MaterialApp(home: child),
      ),
    );
    await settle(tester);
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }
}

Future<void> settle(WidgetTester tester, {int rounds = 3}) async {
  for (var i = 0; i < rounds; i++) {
    // Real DB I/O needs real time inside a widget test.
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 150)),
    );
    // Long enough for route / bottom-sheet animations to finish.
    await tester.pump(const Duration(milliseconds: 400));
  }
  // Stream events that arrived during the last wait need one more frame.
  await tester.pump();
}

/// A harness whose DB holds the sample timetable (11 courses).
Future<Harness> newHarness(WidgetTester tester) async {
  final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
      .readAsStringSync();
  final db = AppDatabase(NativeDatabase.memory());
  await tester.runAsync(() async {
    final draft = TimetableDraft.fromParseResult(parseVtopTimetable(raw));
    await TimetableRepository(db).saveSemester(draft, rawPaste: raw);
  });
  return Harness(db);
}

Future<String> classIdOf(WidgetTester tester, Harness h, String code) async {
  final rows = await tester.runAsync(
    () => h.db.select(h.db.classSections).get(),
  );
  return rows!.firstWhere((c) => c.courseCode == code).classId;
}
