import 'dart:io';

import 'package:backbench/app/app.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/gallery/photo_manager_source.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:backbench/features/inbox/ui/inbox_screen.dart';
import 'package:backbench/features/media/ui/asset_thumbnail.dart';
import 'package:backbench/features/subjects/ui/subject_screen.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:backbench/features/timetable/ui/timetable_view_providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../ingestion/fake_gallery_source.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  // Mon 2026-12-14 08:20 IST = 02:50 UTC (inside BCSE305L's 08:00 block).
  final inClass = DateTime.utc(2026, 12, 14, 2, 50);

  late AppDatabase db;
  late String bcse305l;

  Future<void> pumpApp(WidgetTester tester) async {
    final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    db = AppDatabase(NativeDatabase.memory());
    final draft = TimetableDraft.fromParseResult(parseVtopTimetable(raw));
    await tester.runAsync(() async {
      await TimetableRepository(db).saveSemester(draft, rawPaste: raw);
      final sections = await db.select(db.classSections).get();
      bcse305l = sections.firstWhere((c) => c.courseCode == 'BCSE305L').classId;
      final repo = IngestionRepository(db);
      Future<void> add(String id, DateTime t, MediaStatus s) =>
          repo.upsertMedia(
            MediaItemsCompanion.insert(
              assetId: id,
              source: MediaSource.camera,
              takenAt: Value(t),
              status: Value(s),
              classId: Value(s == MediaStatus.auto ? bcse305l : null),
            ),
          );
      await add('filed', inClass, MediaStatus.auto);
      await add('in1', inClass.add(const Duration(days: 1)), MediaStatus.inbox);
      await add('in2', inClass.add(const Duration(days: 2)), MediaStatus.inbox);
    });
    // Phone height: every subject row must be on screen.
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          gallerySourceProvider.overrideWithValue(FakeGallerySource(const [])),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 14, 2)),
        ],
        child: const App(),
      ),
    );
    await settle(tester);
  }

  Future<void> teardown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  testWidgets('subjects list groups theory+lab; subject page shows photos', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Subjects'));
    await settle(tester);

    // Theory + lab of BCSE301 are one row.
    expect(find.text('Software Engineering'), findsOneWidget);
    expect(find.text('BCSE301 · F1+TF1 · L51+L52'), findsOneWidget);
    Finder count(String label) =>
        find.byWidgetPredicate((w) => w is Text && w.semanticsLabel == label);
    expect(count('1 photo'), findsOneWidget); // Embedded Systems
    expect(count('0 photos'), findsWidgets);

    await tester.tap(find.text('Embedded Systems'));
    await settle(tester);
    expect(find.byType(SubjectScreen), findsOneWidget);
    expect(find.text('Mon, 14 Dec'), findsOneWidget);
    expect(find.text('Theory · A1+TA1 · SJT617'), findsOneWidget);
    expect(find.text('08:00 Theory'), findsOneWidget);
    expect(find.text('Important'), findsOneWidget);
    await teardown(tester);
  });

  testWidgets('inbox: select two, assign, they move to the subject', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Inbox').last);
    await settle(tester);
    expect(find.byType(InboxScreen), findsOneWidget);

    await tester.longPress(find.byType(AssetThumbnail).first);
    await tester.pump();
    expect(find.text('1 selected'), findsOneWidget);
    // Second item: tap toggles while in selection mode.
    await tester.tap(find.byType(AssetThumbnail).last);
    await tester.pump();
    expect(find.text('2 selected'), findsOneWidget);

    await tester.tap(find.text('Assign to subject'));
    await settle(tester);
    // The sheet is a long list; scroll the row into view first.
    await tester.ensureVisible(find.text('BCSE305L · Theory'));
    await tester.pump();
    await tester.tap(find.text('BCSE305L · Theory'));
    await settle(tester);

    expect(find.textContaining('Nothing to sort'), findsOneWidget);
    final rows = await tester.runAsync(
      () => IngestionRepository(db).watchMediaForClasses([bcse305l]).first,
    );
    expect(rows!.length, 3);

    // Undo puts them back.
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.textContaining('Nothing to sort'), findsNothing);
    await teardown(tester);
  });
}

Future<void> settle(WidgetTester tester) async {
  // Real DB I/O needs real time inside a widget test (see app_smoke_test).
  await tester.runAsync(
    () => Future.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
