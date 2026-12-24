// P3 section 3: the Course topics screen (paste, live preview, save).
import 'dart:io';

import 'package:backbench/app/app.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/features/ingestion/gallery/photo_manager_source.dart';
import 'package:backbench/features/ingestion/scan_controller.dart';
import 'package:backbench/features/subjects/syllabus/syllabus_parser.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:backbench/features/timetable/ui/timetable_view_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../ingestion/fake_gallery_source.dart';
import 'gallery_flow_test.dart' show settle;

class _FakeScan extends ScanController {
  static int rescans = 0;
  @override
  Future<void> rescanSoon() async => rescans++;
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  late AppDatabase db;
  final theory = File('test/fixtures/syllabus_synthetic/sample_theory.txt')
      .readAsStringSync();
  final lab = File('test/fixtures/syllabus_synthetic/sample_lab.txt')
      .readAsStringSync();

  Future<void> pumpApp(WidgetTester tester) async {
    final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    db = AppDatabase(NativeDatabase.memory());
    final draft = TimetableDraft.fromParseResult(parseVtopTimetable(raw));
    await tester.runAsync(
      () => TimetableRepository(db).saveSemester(draft, rawPaste: raw),
    );
    _FakeScan.rescans = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          gallerySourceProvider.overrideWithValue(FakeGallerySource(const [])),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 14, 2)),
          scanControllerProvider.overrideWith(_FakeScan.new),
        ],
        child: const App(),
      ),
    );
    await settle(tester);
  }

  Future<void> openTopics(WidgetTester tester, String subject) async {
    await tester.tap(find.text('Subjects'));
    await settle(tester);
    await tester.tap(find.text(subject));
    await settle(tester);
    await tester.tap(find.byTooltip('Course topics'));
    await settle(tester);
  }

  Future<void> teardown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  /// Save is below the list of modules, so the screen has to be tall.
  Future<void> tapSave(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pump();
    await tester.tap(find.text('Save topics'));
  }

  testWidgets('empty: "No topics yet" with a hint, Save disabled', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTopics(tester, 'Embedded Systems');
    expect(find.text('No topics yet'), findsOneWidget);
    expect(find.textContaining('Paste the syllabus'), findsWidgets);
    final save = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(save.onPressed, isNull);
    await teardown(tester);
  });

  testWidgets('paste shows modules with topic chips; Save stores and rescans', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTopics(tester, 'Embedded Systems');
    await tester.enterText(find.byType(TextField), theory);
    await tester.pump();
    expect(find.text('4 modules found'), findsOneWidget);
    expect(find.text('Module 1 · Overview Of Widgets'), findsOneWidget);
    expect(
      find.textContaining('Widget life cycle'),
      findsWidgets,
    ); // the field and the preview

    await tapSave(tester);
    await settle(tester);
    expect(_FakeScan.rescans, 1);
    final row = await tester.runAsync(
      () => (db.select(
        db.courseProfiles,
      )..where((p) => p.courseCode.equals('BCSE305L'))).getSingle(),
    );
    expect(row!.syllabusRaw, theory.trim());
    final mods = decodeModules(row.modules);
    expect(mods, hasLength(4));
    expect(mods.first.topics, contains('Widget basics'));
    await teardown(tester);
  });

  testWidgets('theory and lab have separate syllabi (switch on top)', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTopics(tester, 'Cryptography and Network Security');
    expect(find.text('Theory'), findsOneWidget);
    expect(find.text('Lab'), findsOneWidget);

    await tester.tap(find.text('Lab'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), lab);
    await tester.pump();
    expect(find.text('6 experiments found'), findsOneWidget);
    await tapSave(tester);
    await settle(tester);

    final rows = await tester.runAsync(
      () => db.select(db.courseProfiles).get(),
    );
    final byCode = {for (final r in rows!) r.courseCode: r};
    expect(
      decodeModules(byCode['BCSE309P']!.modules).single.title,
      'Experiments',
    );
    expect(byCode['BCSE309L']!.syllabusRaw, isNull); // the theory is untouched

    // Switching back shows the theory's (empty) field.
    await tester.tap(find.text('Theory'));
    await settle(tester);
    expect(find.text('No topics yet'), findsOneWidget);
    await teardown(tester);
  });

  testWidgets('unrecognised text cannot be saved', (tester) async {
    await pumpApp(tester);
    await openTopics(tester, 'Embedded Systems');
    await tester.enterText(find.byType(TextField), 'just some words');
    await tester.pump();
    expect(find.text('Nothing recognised'), findsOneWidget);
    final save = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(save.onPressed, isNull);
    await teardown(tester);
  });
}
