import 'dart:io';

import 'package:backbench/app/app.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/features/home/ui/home_screen.dart';
import 'package:backbench/features/timetable/ui/paste_screen.dart';
import 'package:backbench/features/timetable/ui/review_controller.dart';
import 'package:backbench/features/timetable/ui/review_screen.dart';
import 'package:backbench/features/timetable/ui/timetable_view_providers.dart';
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  testWidgets('paste -> review -> save -> home', (tester) async {
    final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    final db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          // Monday 2026-12-14 07:30 IST (02:00 UTC).
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 14, 2)),
        ],
        child: const App(),
      ),
    );
    // Real DB I/O needs real time in a widget test (see app_smoke_test).
    Future<void> settle() async {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    await settle();
    expect(find.byType(PasteScreen), findsOneWidget);

    // Empty / junk paste stays on the screen with an error.
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.ensureVisible(find.text('Read timetable'));
    await tester.pump();
    await tester.tap(find.text('Read timetable'));
    await tester.pump();
    expect(find.byType(PasteScreen), findsOneWidget);
    expect(find.textContaining('No timetable found'), findsOneWidget);

    await tester.enterText(find.byType(TextField), raw);
    await tester.ensureVisible(find.text('Read timetable'));
    await tester.pump();
    await tester.tap(find.text('Read timetable'));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewScreen), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ReviewScreen)),
    );
    expect(container.read(reviewControllerProvider).draft.courses.length, 11);
    expect(container.read(reviewControllerProvider).draft.sessions.length, 29);
    expect(
      find.textContaining('BCSE301L'),
      findsOneWidget,
    ); // a course card is shown

    await tester.tap(find.text('Save timetable'));
    await tester.pump();
    await settle();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Next class'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }, timeout: const Timeout(Duration(seconds: 60)));
}
