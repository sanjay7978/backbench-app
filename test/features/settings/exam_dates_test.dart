import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/deadlines/deadlines_providers.dart';
import 'package:backbench/features/deadlines/reminders/background_hint.dart';
import 'package:backbench/features/deadlines/ui/reminders_screen.dart';
import 'package:backbench/features/settings/data/schedule_changes_repository.dart';
import 'package:backbench/features/settings/data/settings_providers.dart';
import 'package:backbench/features/settings/ui/exam_dates_screen.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../deadlines/reminders/fake_reminder_scheduler.dart';

class _FakeDeviceInfo implements DeviceInfo {
  _FakeDeviceInfo(this.brand);
  final String brand;
  int opened = 0;
  @override
  Future<String> manufacturer() async => brand;
  @override
  Future<String> describe() async => '$brand Model, Android 16';
  @override
  Future<void> openAppSettings() async => opened++;
}

void main() {
  late AppDatabase db;
  late ScheduleChangesRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = ScheduleChangesRepository(db);
    await db
        .into(db.semesters)
        .insert(
          SemestersCompanion.insert(
            name: 'S',
            importedAt: DateTime(2026, 11, 1),
            isActive: const Value(true),
          ),
        );
  });
  tearDown(() => db.close());

  test('setExamPeriod upserts by name; delete removes it', () async {
    await repo.setExamPeriod(
      1,
      'CAT1',
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 5),
    );
    await repo.setExamPeriod(
      1,
      'CAT1',
      DateTime(2026, 12, 2),
      DateTime(2026, 12, 6),
    );
    await repo.setExamPeriod(
      1,
      'FAT',
      DateTime(2027, 1, 10),
      DateTime(2027, 1, 20),
    );
    final rows = await repo.watchExamPeriods(1).first;
    expect(rows.length, 2);
    expect(rows.first.name, 'CAT1');
    expect(rows.first.startDate, DateTime(2026, 12, 2));
    expect(rows.first.kind, PeriodKind.exam);

    final dates = examDatesFromPeriods(rows);
    expect(dates.cat1Start, DateTime(2026, 12, 2));
    expect(dates.cat2Start, isNull);
    expect(dates.fatStart, DateTime(2027, 1, 10));

    await repo.deleteExamPeriod(1, 'CAT1');
    expect((await repo.watchExamPeriods(1).first).single.name, 'FAT');
  });

  test('rejects other names; holidays list ignores exam periods', () async {
    expect(
      () => repo.setExamPeriod(
        1,
        'CAT3',
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 2),
      ),
      throwsArgumentError,
    );
    await repo.setExamPeriod(
      1,
      'CAT2',
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 2),
    );
    expect(await repo.watchHolidaysAndLeave(1).first, isEmpty);
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    String brand = 'Google',
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
          deviceInfoProvider.overrideWithValue(_FakeDeviceInfo(brand)),
        ],
        child: MaterialApp(home: screen),
      ),
    );
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
  }

  testWidgets('ExamDatesScreen shows three rows', (tester) async {
    await pumpScreen(tester, const ExamDatesScreen());
    expect(find.text('CAT-1'), findsOneWidget);
    expect(find.text('CAT-2'), findsOneWidget);
    expect(find.text('FAT'), findsOneWidget);
    expect(find.text('Not set'), findsNWidgets(3));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('RemindersScreen renders settings and the lateness note', (
    tester,
  ) async {
    await pumpScreen(tester, const RemindersScreen());
    expect(find.text('Remind me about deadlines'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.textContaining('a few minutes late'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('RemindersScreen hides the battery card on a Pixel', (
    tester,
  ) async {
    await pumpScreen(tester, const RemindersScreen());
    expect(find.text('Your phone may block reminders'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('RemindersScreen shows the vivo battery card until confirmed', (
    tester,
  ) async {
    await pumpScreen(tester, const RemindersScreen(), brand: 'vivo');
    // The card's provider starts only after the settings have loaded.
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    expect(find.text('Your phone may block reminders'), findsOneWidget);
    expect(find.textContaining('Background power control'), findsOneWidget);
    await tester.ensureVisible(find.text("I've done this"));
    await tester.pump();
    await tester.tap(find.text("I've done this"));
    // Two rounds: the key/value write, then the provider re-reading it.
    for (var i = 0; i < 2; i++) {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }
    expect(find.text('Your phone may block reminders'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  test('brandBlocksReminders', () {
    expect(brandBlocksReminders('vivo'), isTrue);
    expect(brandBlocksReminders(' Xiaomi '), isTrue);
    expect(brandBlocksReminders('OPPO'), isTrue);
    expect(brandBlocksReminders('Google'), isFalse);
    expect(brandBlocksReminders('samsung'), isFalse);
  });
}
