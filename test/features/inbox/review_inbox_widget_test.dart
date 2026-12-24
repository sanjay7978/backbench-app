import 'dart:io';

import 'package:backbench/app/app.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/gallery/photo_manager_source.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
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

import '../ingestion/fake_gallery_source.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  // Mon 2026-12-14 08:20 IST (inside BCSE305L's 08:00 block).
  final inClass = DateTime.utc(2026, 12, 14, 2, 50);

  late AppDatabase db;
  late String classA; // BCSE305L
  late String classB; // BCSE301L

  /// [extraDays]: one more photo for each of the days before.
  Future<void> pumpInbox(WidgetTester tester, {int extraDays = 0}) async {
    final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await TimetableRepository(db).saveSemester(
        TimetableDraft.fromParseResult(parseVtopTimetable(raw)),
        rawPaste: raw,
      );
      final sections = await db.select(db.classSections).get();
      String idOf(String code) =>
          sections.firstWhere((c) => c.courseCode == code).classId;
      classA = idOf('BCSE305L');
      classB = idOf('BCSE301L');
      final repo = IngestionRepository(db);
      Future<void> add(
        String id,
        int min,
        String bucket,
        String? session,
      ) async {
        await repo.upsertMedia(
          MediaItemsCompanion.insert(
            assetId: id,
            source: MediaSource.camera,
            takenAt: Value(inClass.add(Duration(minutes: min))),
            status: const Value(MediaStatus.inbox),
          ),
        );
        await db
            .into(db.photoEvidence)
            .insert(
              PhotoEvidenceCompanion.insert(
                assetId: id,
                bucket: Value(bucket),
                topClassId: Value(classA),
                secondClassId: Value(classB),
                sessionKey: Value(session),
              ),
            );
      }

      await add('c1', 0, 'review_course', 's1');
      await add('c2', 3, 'review_course', 's1');
      await add('k1', 60, 'review_keep', null);
      for (var d = 1; d <= extraDays; d++) {
        await add('old$d', -d * 24 * 60, 'review_keep', null);
      }
    });
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          gallerySourceProvider.overrideWithValue(FakeGallerySource(const [])),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 14, 12)),
        ],
        child: const App(),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Inbox').last);
    await settle(tester);
  }

  Future<MediaItem?> row(WidgetTester tester, String id) =>
      tester.runAsync<MediaItem?>(
        () => (db.select(
          db.mediaItems,
        )..where((m) => m.assetId.equals(id))).getSingleOrNull(),
      );

  testWidgets('cards: day header, course chips, keep question', (tester) async {
    await pumpInbox(tester);
    expect(find.text('Today'), findsOneWidget);
    // c1 and c2 are one session, so they share a card.
    expect(find.text('Which subject are these?'), findsOneWidget);
    expect(find.textContaining('2 photos taken together'), findsOneWidget);
    expect(find.text('Is this class material?'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget); // not shown before Keep

    // Keep reveals the course chips.
    await tester.tap(find.text('Keep'));
    await tester.pump();
    expect(find.text('Which subject is this?'), findsOneWidget);
    await teardown(tester);
  });

  testWidgets('not class material ignores the photo as user-owned', (
    tester,
  ) async {
    await pumpInbox(tester);
    await tester.tap(find.text('Not class material'));
    await settle(tester);
    final r = await row(tester, 'k1');
    expect(r!.status, MediaStatus.ignored);
    expect(r.userCorrected, isTrue);
    await teardown(tester);
  });

  testWidgets('one answer files the whole group; Undo brings it back', (
    tester,
  ) async {
    await pumpInbox(tester);
    // k1's card comes first (newest) and shows no chips yet.
    await tester.tap(find.textContaining('BCSE305L').first);
    await settle(tester);
    for (final id in ['c1', 'c2']) {
      final r = await row(tester, id);
      expect(r!.status, MediaStatus.user);
      expect(r.classId, classA);
    }
    expect((await row(tester, 'k1'))!.status, MediaStatus.inbox);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    for (final id in ['c1', 'c2']) {
      expect((await row(tester, id))!.status, MediaStatus.inbox);
    }
    await teardown(tester);
  });

  testWidgets('long-press selects the whole group', (tester) async {
    await pumpInbox(tester);
    // The count on the cover, not the one on the Inbox tab.
    await tester.longPress(
      find.descendant(of: find.byType(Card), matching: find.text('2')),
    );
    await tester.pump();
    expect(find.text('2 selected'), findsOneWidget);
    await teardown(tester);
  });

  testWidgets('Show separately: one photo is filed, then offer the rest', (
    tester,
  ) async {
    await pumpInbox(tester);
    await tester.tap(find.text('Show these 2 separately'));
    await tester.pump();
    expect(find.text('Which subject is this?'), findsNWidgets(2));
    // Newest first, so the first chip belongs to c2.
    await tester.tap(find.textContaining('BCSE305L').first);
    await settle(tester);
    final c2 = await row(tester, 'c2');
    expect(c2!.status, MediaStatus.user);
    expect(c2.classId, classA);
    expect(c2.userCorrected, isTrue);

    // c1 shares session s1, so the offer appears; k1 does not.
    expect(find.textContaining('Apply to 1 similar photo'), findsOneWidget);
    await tester.tap(find.textContaining('Apply to 1 similar photo'));
    await settle(tester);
    final c1 = await row(tester, 'c1');
    expect(c1!.status, MediaStatus.user);
    expect(c1.classId, classA);
    expect((await row(tester, 'k1'))!.status, MediaStatus.inbox);
    await teardown(tester);
  });

  testWidgets('15 cards at most; the rest are in Older photos and move up', (
    tester,
  ) async {
    // 2 cards today + 15 older days = 17 cards, so 2 wait.
    await pumpInbox(tester, extraDays: 15);
    expect(find.widgetWithText(Badge, '15'), findsWidgets);
    final link = find.text('2 older photos');
    await tester.scrollUntilVisible(
      link,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(link);
    await settle(tester);
    expect(find.text('Older photos'), findsOneWidget);
    expect(find.text('Is this class material?'), findsNWidgets(2));

    // Answering here works like in the Inbox.
    await tester.tap(find.text('Not class material').first);
    await settle(tester);
    expect((await row(tester, 'old14'))!.status, MediaStatus.ignored);
    expect(find.text('Is this class material?'), findsOneWidget);

    // Back in the Inbox, an answer lets the last one move up.
    await tester.pageBack();
    await settle(tester);
    expect(find.text('1 older photo'), findsOneWidget);
    await tester.tap(find.text('Not class material').last);
    await settle(tester);
    expect(find.textContaining('older photo'), findsNothing);
    expect((await row(tester, 'old15'))!.status, MediaStatus.inbox);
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

Future<void> teardown(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}
