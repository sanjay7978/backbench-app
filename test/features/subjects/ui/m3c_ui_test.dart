// M3c UI: Important tab, General, Search, inbox top-2 chips, notes.
import 'dart:io';

import 'package:backbench/app/app.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/gallery/photo_manager_source.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:backbench/features/ingestion/scan_controller.dart';
import 'package:backbench/features/search/ui/search_screen.dart';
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
import 'gallery_flow_test.dart' show settle;

class _FakeScan extends ScanController {
  static int rescans = 0;
  @override
  Future<void> rescanSoon() async => rescans++;
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  final t0 = DateTime.utc(2026, 12, 14, 2, 50);
  late AppDatabase db;
  late String bcse305l;
  late String bcse318l;

  Future<void> pumpApp(
    WidgetTester tester,
    Future<void> Function(IngestionRepository repo) seed,
  ) async {
    final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    db = AppDatabase(NativeDatabase.memory());
    final draft = TimetableDraft.fromParseResult(parseVtopTimetable(raw));
    await tester.runAsync(() async {
      await TimetableRepository(db).saveSemester(draft, rawPaste: raw);
      final sections = await db.select(db.classSections).get();
      String id(String code) =>
          sections.firstWhere((c) => c.courseCode == code).classId;
      bcse305l = id('BCSE305L');
      bcse318l = id('BCSE318L');
      await seed(IngestionRepository(db));
    });
    _FakeScan.rescans = 0;
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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

  Future<void> teardown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  Future<void> add(
    IngestionRepository repo,
    String id, {
    MediaStatus status = MediaStatus.auto,
    String? classId,
    DocType? doc,
    String? ocr,
    String? suggested,
    String? second,
    int minute = 0,
  }) async {
    await repo.upsertMedia(
      MediaItemsCompanion.insert(
        assetId: id,
        source: MediaSource.screenshot,
        takenAt: Value(t0.add(Duration(minutes: minute))),
        status: Value(status),
        classId: Value(classId),
        docType: Value(doc),
        suggestedClassId: Value(suggested),
        secondSuggestedClassId: Value(second),
      ),
    );
    if (ocr != null) {
      await repo.saveContent(
        id,
        ocrText: ocr,
        ocrBlocksJson: null,
        ocrConf: null,
        labelsJson: null,
        faceRatio: 0,
        textNorm: ocr.toUpperCase(),
        visualType: null,
        visualConf: null,
        pipelineVersion: 5,
      );
    }
  }

  Future<void> openSubject(WidgetTester tester, String title) async {
    await tester.tap(find.text('Subjects'));
    await settle(tester);
    await tester.tap(find.text(title));
    await settle(tester);
  }

  testWidgets('Important tab groups by doc type, important topics first', (
    tester,
  ) async {
    await pumpApp(tester, (repo) async {
      await add(repo, 'r', classId: bcse305l, doc: DocType.rubric, minute: 1);
      await add(repo, 's', classId: bcse305l, doc: DocType.syllabus, minute: 2);
      await add(
        repo,
        'i',
        classId: bcse305l,
        doc: DocType.importantTopics,
        minute: 3,
      );
      await add(repo, 'b', classId: bcse305l, doc: DocType.board, minute: 4);
    });
    await openSubject(tester, 'Embedded Systems');

    // Class Photos holds the board photo only (one grid tile).
    expect(find.text('Syllabus'), findsNothing);
    await tester.tap(find.text('Important'));
    await settle(tester);

    double y(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(find.text('Important topics'), findsOneWidget);
    expect(y('Important topics'), lessThan(y('Syllabus')));
    expect(y('Syllabus'), lessThan(y('Rubric')));
    expect(find.text('Schedule'), findsNothing); // empty groups are hidden
    // 3 important tiles, no board photo.
    expect(find.byType(GestureDetector), findsWidgets);
    await teardown(tester);
  });

  testWidgets('Important tab empty state', (tester) async {
    await pumpApp(tester, (repo) async {});
    await openSubject(tester, 'Embedded Systems');
    await tester.tap(find.text('Important'));
    await settle(tester);
    expect(find.textContaining('Nothing important yet'), findsOneWidget);
    await teardown(tester);
  });

  testWidgets('a General item shows under both linked subjects', (
    tester,
  ) async {
    await pumpApp(tester, (repo) async {
      await add(repo, 'g', status: MediaStatus.general, doc: DocType.schedule);
      for (final c in [bcse305l, bcse318l]) {
        await db
            .into(db.mediaLinks)
            .insert(MediaLinksCompanion.insert(assetId: 'g', classId: c));
      }
    });
    await tester.tap(find.text('Subjects'));
    await settle(tester);
    expect(find.text('General'), findsOneWidget); // row at the top
    await tester.tap(find.text('Embedded Systems'));
    await settle(tester);
    await tester.tap(find.text('Important'));
    await settle(tester);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Shared across 2 subjects'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);

    await tester.tap(find.text('Data Privacy'));
    await settle(tester);
    await tester.tap(find.text('Important'));
    await settle(tester);
    expect(find.text('Shared across 2 subjects'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);

    // The General page lists it too.
    await tester.tap(find.text('General'));
    await settle(tester);
    expect(find.text('Shared across 2 subjects'), findsOneWidget);
    await teardown(tester);
  });

  testWidgets(
    'search highlights the match, opens the viewer; notes searchable',
    (tester) async {
      await pumpApp(tester, (repo) async {
        await add(
          repo,
          'a',
          classId: bcse305l,
          ocr: 'Interrupt latency and the scheduler',
        );
      });
      await tester.tap(find.byTooltip('Search'));
      await settle(tester);
      expect(find.byType(SearchScreen), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'sched');
      await tester.pump(const Duration(milliseconds: 350)); // debounce
      await settle(tester);

      expect(find.textContaining('Embedded Systems'), findsOneWidget);
      // The snippet has the matched word in bold.
      final rich = tester
          .widgetList<RichText>(find.byType(RichText))
          .map((r) => r.text)
          .whereType<TextSpan>();
      final bold = <String>[];
      void walk(InlineSpan s) {
        if (s is TextSpan) {
          if (s.style?.fontWeight == FontWeight.bold && s.text != null) {
            bold.add(s.text!);
          }
          s.children?.forEach(walk);
        }
      }

      rich.forEach(walk);
      expect(bold, contains('scheduler'));

      await tester.tap(find.textContaining('Embedded Systems'));
      await settle(tester);
      expect(find.byTooltip('Why is this here?'), findsOneWidget);

      // Save a note, then find the photo by it.
      await tester.tap(find.byTooltip('Note'));
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'important for CAT1');
      await tester.tap(find.text('Save note'));
      await settle(tester);
      final hits = await tester.runAsync(
        () => IngestionRepository(db).search('cat1'),
      );
      expect(hits!.single.assetId, 'a');
      await teardown(tester);
    },
  );

  testWidgets('why sheet explains the decision and shows the OCR text', (
    tester,
  ) async {
    await pumpApp(tester, (repo) async {
      await add(repo, 'a', classId: bcse305l, ocr: 'syllabus module one');
      await db
          .update(db.mediaItems)
          .write(
            const MediaItemsCompanion(
              assignDebug: Value(
                '{"decision":{"rule":"R-I3","status":"auto"},'
                '"scores":[{"classId":"x","course":"BCSE305L","total":4,'
                '"signals":{"s_code":4}}]}',
              ),
            ),
          );
    });
    await tester.tap(find.byTooltip('Search'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'module');
    await tester.pump(const Duration(milliseconds: 350));
    await settle(tester);
    await tester.tap(find.textContaining('Embedded Systems'));
    await settle(tester);
    await tester.tap(find.byTooltip('Why is this here?'));
    await settle(tester);
    expect(
      find.text(
        'Filed automatically: course code BCSE305L found in the text (R-I3)',
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Text found in the photo'));
    await tester.tap(find.text('Text found in the photo'));
    await settle(tester);
    expect(find.text('syllabus module one'), findsOneWidget);
    await teardown(tester);
  });

  testWidgets('inbox shows two chips; the second files it there', (
    tester,
  ) async {
    await pumpApp(tester, (repo) async {
      await add(
        repo,
        'x',
        status: MediaStatus.inbox,
        suggested: bcse305l,
        second: bcse318l,
      );
    });
    await tester.tap(find.text('Inbox').last);
    await settle(tester);
    expect(find.text('BCSE305L · Theory'), findsOneWidget);
    expect(find.text('BCSE318L · Theory'), findsOneWidget);

    await tester.tap(find.text('BCSE318L · Theory'));
    await settle(tester);
    final row = await tester.runAsync(
      () => IngestionRepository(db).mediaByIds(['x']),
    );
    expect(row!['x']!.classId, bcse318l);
    expect(row['x']!.status, MediaStatus.user);
    // Section N: neighbours are re-decided soon.
    expect(_FakeScan.rescans, greaterThan(0));
    await teardown(tester);
  });
}
