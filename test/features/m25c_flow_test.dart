// M2.5c UI + end-to-end tests: R-I7, R-D2.3 (P17), R-D2.6 (P21), R-M4.
import 'dart:io';

import 'package:backbench/app/app.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/home/ui/session_tile.dart';
import 'package:backbench/features/ingestion/gallery/photo_manager_source.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:backbench/features/ingestion/model/gallery_asset.dart';
import 'package:backbench/features/ingestion/scanner.dart';
import 'package:backbench/features/settings/data/schedule_changes_repository.dart';
import 'package:backbench/features/settings/ui/holidays_screen.dart';
import 'package:backbench/features/settings/ui/ignored_photos_screen.dart';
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
import 'package:timezone/timezone.dart' as tz;

import 'ingestion/fake_gallery_source.dart';
import 'subjects/ui/gallery_flow_test.dart' show settle;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  // Mon 2026-12-14 08:20 IST = 02:50 UTC (inside BCSE305L's 08:00 block).
  final inClass = DateTime.utc(2026, 12, 14, 2, 50);
  // "Now" for the UI: Mon 07:30 IST.
  final uiNow = DateTime.utc(2026, 12, 14, 2);

  late AppDatabase db;
  late String bcse305l;
  late FakeGallerySource gallery;

  Future<void> seed(WidgetTester tester) async {
    final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    db = AppDatabase(NativeDatabase.memory());
    final draft = TimetableDraft.fromParseResult(parseVtopTimetable(raw));
    await tester.runAsync(() async {
      await TimetableRepository(db).saveSemester(draft, rawPaste: raw);
      final sections = await db.select(db.classSections).get();
      bcse305l = sections.firstWhere((c) => c.courseCode == 'BCSE305L').classId;
    });
    gallery = FakeGallerySource(const []);
  }

  Future<void> addMedia(
    WidgetTester tester,
    String id,
    DateTime t,
    MediaStatus s, {
    String? suggested,
    List<String> tags = const [],
  }) => tester.runAsync(
    () => IngestionRepository(db).upsertMedia(
      MediaItemsCompanion.insert(
        assetId: id,
        source: MediaSource.camera,
        takenAt: Value(t),
        status: Value(s),
        suggestedClassId: Value(suggested),
        tags: Value(tags),
      ),
    ),
  );

  Widget scope(Widget child) => ProviderScope(
    overrides: [
      dbProvider.overrideWithValue(db),
      gallerySourceProvider.overrideWithValue(gallery),
      clockProvider.overrideWithValue(() => uiNow),
    ],
    child: child,
  );

  Future<void> teardown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  GalleryAsset camera(String id, DateTime t) => GalleryAsset(
    id: id,
    createdAt: t,
    width: 3000,
    height: 4000,
    relativePath: 'DCIM/Camera/',
    title: '$id.jpg',
    modifiedAt: DateTime.utc(2026, 12, 1),
  );

  Scanner scannerFor() => Scanner(
    gallery: gallery,
    db: db,
    repo: IngestionRepository(db),
    timetable: TimetableRepository(db),
    clock: () => DateTime.utc(2026, 12, 16, 6),
  );

  testWidgets('R-I7: Ignored photos rescue moves an item to the Inbox', (
    tester,
  ) async {
    await seed(tester);
    await addMedia(
      tester,
      'blur',
      inClass,
      MediaStatus.ignored,
      tags: ['R-E1'],
    );
    await addMedia(
      tester,
      'dup',
      inClass.add(const Duration(minutes: 1)),
      MediaStatus.duplicate,
    );
    await tester.pumpWidget(
      scope(const MaterialApp(home: IgnoredPhotosScreen())),
    );
    await settle(tester);

    expect(find.text('Blurry (R-E1)'), findsOneWidget);
    expect(find.text('Duplicate of a better copy'), findsOneWidget);

    await tester.longPress(find.text('Blurry (R-E1)'));
    await tester.pump();
    await tester.tap(find.text('Rescue to Inbox'));
    await settle(tester);

    final r = await tester.runAsync(
      () => IngestionRepository(db).mediaByIds(['blur']),
    );
    expect(r!['blur']!.status, MediaStatus.inbox);
    expect(r['blur']!.userCorrected, isTrue); // the scanner leaves it alone
    expect(find.text('Blurry (R-E1)'), findsNothing);
    await teardown(tester);
  });

  testWidgets('R-D2.6 / P21: Cancelled today stops time suggestions', (
    tester,
  ) async {
    await seed(tester);
    await tester.pumpWidget(scope(const App()));
    await settle(tester);

    final tile = find.widgetWithText(SessionTile, 'Embedded Systems');
    expect(tile, findsOneWidget);
    await tester.ensureVisible(tile);
    await tester.pump();
    await tester.tap(
      find.descendant(of: tile, matching: find.byType(PopupMenuButton<String>)),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Cancelled today').last);
    await settle(tester);

    expect(find.text('Cancelled'), findsOneWidget);
    final ex = await tester.runAsync(
      () => db.select(db.sessionExceptions).get(),
    );
    expect(ex!.single.classId, bcse305l);
    expect(
      (ex.single.date.year, ex.single.date.month, ex.single.date.day),
      (2026, 12, 14),
    );

    // Undo is offered on the tile; check it before leaving the screen.
    await tester.tap(find.text('Undo cancellation'));
    await settle(tester);
    expect(find.text('Cancelled'), findsNothing);
    expect(
      await tester.runAsync(() => db.select(db.sessionExceptions).get()),
      isEmpty,
    );
    await tester.tap(
      find.descendant(of: tile, matching: find.byType(PopupMenuButton<String>)),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Cancelled today').last);
    await settle(tester);
    expect(find.text('Cancelled'), findsOneWidget);

    // Leave the UI (a live widget tree stalls the scan isolates in tests).
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));

    // End to end: the scan no longer suggests BCSE305L for a photo at 08:15.
    final at = tz.TZDateTime(
      tz.getLocation('Asia/Kolkata'),
      2026,
      12,
      14,
      8,
      15,
    );
    gallery.assets.add(camera('p21', at.toUtc()));
    await tester.runAsync(() => scannerFor().fullScan().last);
    var row = (await tester.runAsync(
      () => IngestionRepository(db).mediaByIds(['p21']),
    ))!['p21']!;
    expect(row.suggestedClassId, isNot(bcse305l));

    // Without the cancellation the same photo is suggested BCSE305L again.
    await tester.runAsync(() async {
      await ScheduleChangesRepository(db)
          .undoCancel(DateTime(2026, 12, 14), bcse305l);
      await scannerFor().incrementalScan().last;
    });
    row = (await tester.runAsync(
      () => IngestionRepository(db).mediaByIds(['p21']),
    ))!['p21']!;
    expect(row.suggestedClassId, bcse305l);
    await tester.runAsync(db.close);
  });

  testWidgets(
    'P17: a calendar holiday switches the time prior off after rescan',
    (tester) async {
      await seed(tester);
      gallery.assets.add(camera('p17', inClass));
      await tester.runAsync(() async {
        await scannerFor().fullScan().last;
      });
      var row = (await tester.runAsync(
        () => IngestionRepository(db).mediaByIds(['p17']),
      ))!['p17']!;
      expect(row.suggestedClassId, bcse305l);

      final semesterId = (await tester.runAsync(
        () => db.select(db.semesters).getSingle(),
      ))!.id;
      await tester.runAsync(
        () => ScheduleChangesRepository(db).addHoliday(
          semesterId,
          DateTime(2026, 12, 14),
          DateTime(2026, 12, 14),
          name: 'Test holiday',
        ),
      );
      await tester.runAsync(() async {
        await scannerFor().incrementalScan().last;
      });
      row = (await tester.runAsync(
        () => IngestionRepository(db).mediaByIds(['p17']),
      ))!['p17']!;
      // v12: the photo is kept (not excluded), but the timetable no longer
      // suggests a class on a holiday.
      expect(row.status, isNot(MediaStatus.excluded));
      expect(row.tags, isNot(contains('R-D2.3')));
      expect(row.suggestedClassId, isNull);
      expect(row.classId, isNull);

      // The Settings screen lists it and can delete it.
      await tester.pumpWidget(scope(const MaterialApp(home: HolidaysScreen())));
      await settle(tester);
      expect(find.text('Test holiday'), findsOneWidget);
      expect(find.text('14 Dec 2026'), findsOneWidget);
      await tester.tap(find.byTooltip('Delete Test holiday'));
      await settle(tester);
      expect(find.text('Test holiday'), findsNothing);
      expect(await tester.runAsync(() => db.select(db.periods).get()), isEmpty);
      await teardown(tester);
    },
  );

  testWidgets('R-M4: moving one photo offers to move the rest of the lecture', (
    tester,
  ) async {
    await seed(tester);
    await addMedia(
      tester,
      'a',
      inClass,
      MediaStatus.inbox,
      suggested: bcse305l,
    );
    await addMedia(
      tester,
      'b',
      // More than the 12 min that would put it on the same Inbox card.
      inClass.add(const Duration(minutes: 15)),
      MediaStatus.inbox,
    );
    await addMedia(
      tester,
      'far',
      inClass.add(const Duration(minutes: 40)),
      MediaStatus.inbox,
    );
    await tester.pumpWidget(scope(const App()));
    await settle(tester);
    await tester.tap(find.text('Inbox').last);
    await settle(tester);

    final answer = find.widgetWithText(FilledButton, 'BCSE305L · Theory');
    await tester.ensureVisible(answer);
    await tester.pump();
    await tester.tap(answer);
    await settle(tester);
    await settle(tester);
    expect(
      find.text('Move the other 1 photo from this lecture too?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Move them'));
    await settle(tester);
    await settle(tester);

    final rows = (await tester.runAsync(
      () => IngestionRepository(db).mediaByIds(['a', 'b', 'far']),
    ))!;
    expect(rows['a']!.status, MediaStatus.user);
    expect(
      (rows['b']!.status, rows['b']!.classId),
      (MediaStatus.user, bcse305l),
    );
    expect(rows['far']!.status, MediaStatus.inbox);
    await teardown(tester);
  });
}
