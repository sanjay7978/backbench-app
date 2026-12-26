import 'dart:async';
import 'dart:io';

import 'package:backbench/app/app.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/features/ingestion/ingestion_providers.dart';
import 'package:backbench/features/timetable/data/screenshot_reader.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/parser/models.dart';
import 'package:backbench/features/timetable/parser/screenshot_parser.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:backbench/features/timetable/ui/paste_screen.dart';
import 'package:backbench/features/timetable/ui/review_screen.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../deadlines/ui/ui_harness.dart';
import '../../ingestion/fake_gallery_source.dart';
import '../parser/vtop_screen_fake.dart';

class _FakeReader implements ScreenshotReader {
  _FakeReader(this.pages, {this.lost = const []});

  /// Path -> its words; null makes reading fail.
  final Map<String, List<OcrWord>?> pages;
  final List<String> lost;
  final discarded = <String>[];
  Completer<void>? hold;

  @override
  Future<List<String>> pick() async => [...pages.keys];
  @override
  Future<List<String>> recoverLost() async => lost;
  @override
  Future<void> discard(String path) async => discarded.add(path);
  @override
  Future<List<List<OcrWord>>> read(String path) async {
    await hold?.future;
    return [pages[path] ?? (throw const FileSystemException('unreadable'))];
  }
}

void main() {
  setUpAll(tzdata.initializeTimeZones);
  final sample = parseVtopTimetable(
    File('test/fixtures/timetables/vtop_sample_anon.txt').readAsStringSync(),
  );

  Future<Harness> open(WidgetTester tester, _FakeReader reader) async {
    final h = await newHarness(tester);
    tester.view.physicalSize = const Size(400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...h.overrides,
          gallerySourceProvider.overrideWithValue(FakeGallerySource(const [])),
          screenshotReaderProvider.overrideWithValue(reader),
        ],
        child: const App(),
      ),
    );
    await settle(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/import');
    await settle(tester);
    return h;
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester, rounds: 5);
  }

  testWidgets('pick, read, review and save', (tester) async {
    const online = ParsedCourse(
      code: 'BSSC102N',
      title: 'Indian Constitution',
      type: 'Online Course',
      classId: 'VL2026270500447',
      faculty: 'TEACHER X',
      school: 'SSL',
    );
    final reader = _FakeReader({
      'a': listPage([online, ...sample.courses]),
      'b': gridPage(sample.sessions),
    })..hold = Completer();
    final h = await open(tester, reader);
    await tap(tester, find.text('Use screenshots'));
    expect(find.text('Reading 1 of 2'), findsOneWidget);
    reader.hold!.complete();
    await settle(tester, rounds: 5);

    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(find.textContaining('No weekly classes'), findsOneWidget);
    expect(find.text('Slots missing'), findsNothing);
    expect(find.text('Venue missing'), findsNothing);
    expect(find.textContaining('to fix'), findsNothing);
    expect(reader.discarded, ['a', 'b']);

    await tap(tester, find.text('Save timetable'));
    await tap(tester, find.text('Update'));
    final saved = (await tester.runAsync(
      () => TimetableRepository(h.db).loadActive(),
    ))!;
    expect(saved.courses, hasLength(12));
    expect(saved.sessions, hasLength(29));
    await h.dispose(tester);
  });

  testWidgets('other pictures and failures are explained', (tester) async {
    final reader = _FakeReader({'a': say('hello there', 50, left: 0)});
    final h = await open(tester, reader);
    await tap(tester, find.text('Use screenshots'));
    expect(find.textContaining('No VTOP timetable found'), findsOneWidget);
    reader.pages['a'] = null;
    await tap(tester, find.text('Use screenshots'));
    expect(find.textContaining('could not be read'), findsOneWidget);
    expect(find.byType(PasteScreen), findsOneWidget);
    expect(reader.discarded, ['a', 'a']);
    await h.dispose(tester);
  });

  testWidgets('an older semester is pointed out', (tester) async {
    final h = await open(
      tester,
      _FakeReader({'a': listPage(sample.courses, date: '29-Jun-2026')}),
    );
    await tester.runAsync(
      () => h.db
          .update(h.db.semesters)
          .write(SemestersCompanion(startDate: Value(DateTime(2026, 11, 2)))),
    );
    await settle(tester);
    await tap(tester, find.text('Use screenshots'));
    expect(
      find.textContaining(
        'older semester. It started on 29 June 2026, your current one on '
        '2 November 2026',
      ),
      findsOneWidget,
    );
    await h.dispose(tester);
  });

  testWidgets('picking nothing changes nothing', (tester) async {
    final h = await open(tester, _FakeReader({}));
    await tap(tester, find.text('Use screenshots'));
    expect(find.text('Use screenshots'), findsOneWidget);
    expect(find.textContaining('No VTOP timetable'), findsNothing);
    await h.dispose(tester);
  });

  testWidgets('goes on after Android closed the app while picking', (
    tester,
  ) async {
    final h = await open(
      tester,
      _FakeReader({'a': listPage(sample.courses)}, lost: ['a']),
    );
    await settle(tester, rounds: 5);
    expect(find.byType(ReviewScreen), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('small phone, 200% text: import page and help fit', (
    tester,
  ) async {
    final h = await open(tester, _FakeReader({}));
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);
    await tap(tester, find.text('Which screenshots work?'));
    expect(find.text('Course list'), findsOneWidget);
    await h.dispose(tester);
  });
}
