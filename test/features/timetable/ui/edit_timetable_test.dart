import 'dart:io';

import 'package:backbench/app/app.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/features/ingestion/ingestion_providers.dart';
import 'package:backbench/features/settings/ui/settings_screen.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/ui/review_screen.dart';
import 'package:backbench/features/timetable/ui/paste_screen.dart';
import 'package:backbench/features/timetable/ui/timetable_screen.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../deadlines/ui/ui_harness.dart';
import '../../ingestion/fake_gallery_source.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  /// The whole app with the sample timetable, on [route].
  Future<Harness> openApp(WidgetTester tester, String route) async {
    final h = await newHarness(tester);
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...h.overrides,
          gallerySourceProvider.overrideWithValue(FakeGallerySource(const [])),
        ],
        child: const App(),
      ),
    );
    await settle(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push(route);
    await settle(tester);
    return h;
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester, rounds: 5); // saving, then closing the page
  }

  Future<ActiveTimetable> saved(WidgetTester tester, Harness h) async =>
      (await tester.runAsync(() => TimetableRepository(h.db).loadActive()))!;

  FilledButton saveButton(WidgetTester tester) => tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, 'Save changes'),
  );

  testWidgets('add a course by its slots, from the full week screen', (
    tester,
  ) async {
    final h = await openApp(tester, '/timetable');
    await tap(tester, find.byTooltip('Edit timetable'));
    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull); // nothing changed yet

    await tester.scrollUntilVisible(
      find.text('Add course'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Add course'));
    final add = find.widgetWithText(FilledButton, 'Add course');
    await tester.enterText(find.byKey(const Key('course-code')), 'bcse301l');
    await tester.enterText(find.byKey(const Key('course-slots')), 'F1+Q9');
    await tap(tester, add);
    expect(find.text('BCSE301L is already in your timetable'), findsOneWidget);
    expect(find.text('Q9 is not a VIT slot'), findsOneWidget);
    expect(find.text('Enter a title'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('course-code')), 'bmat202l');
    await tester.enterText(find.byKey(const Key('course-title')), 'Statistics');
    await tester.enterText(find.byKey(const Key('course-slots')), 'g2');
    await tester.enterText(find.byKey(const Key('course-venue')), 'sjt101');
    await tester.pump();
    // The classes show while typing.
    expect(find.text('Tue 15:00'), findsOneWidget);
    expect(find.text('Thu 16:00'), findsOneWidget);
    await tap(tester, add);

    // G2 on Thursday is during the Software Engineering lab.
    expect(find.textContaining('overlap'), findsOneWidget);
    await tap(tester, find.text('Save changes'));
    expect(find.byType(TimetableScreen), findsOneWidget);
    expect(find.text('Timetable saved'), findsOneWidget);

    final t = await saved(tester, h);
    expect(t.courses, hasLength(12));
    expect(t.sessions, hasLength(31));
    final s = t.classSections.firstWhere((c) => c.courseCode == 'BMAT202L');
    expect(s.venue, 'SJT101');
    expect(s.slots, ['G2']);
    await h.dispose(tester);
  });

  testWidgets('removing a course says what loses its subject', (tester) async {
    final h = await openApp(tester, '/settings');
    final id = await classIdOf(tester, h, 'BCSE301L');
    await tester.runAsync(
      () => h.db
          .into(h.db.mediaItems)
          .insert(
            MediaItemsCompanion.insert(
              assetId: 'a1',
              source: MediaSource.camera,
              classId: Value(id),
            ),
          ),
    );
    await tap(tester, find.text('Edit timetable'));
    await tap(tester, find.textContaining('BCSE301L'));
    await tap(tester, find.text('Delete'));
    expect(
      find.textContaining('1 photo will no longer have a subject'),
      findsOneWidget,
    );
    await tap(tester, find.text('Remove'));

    // Leaving asks first; "Keep editing" stays.
    await tap(tester, find.byTooltip('Back'));
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tap(tester, find.text('Keep editing'));
    expect(find.byType(ReviewScreen), findsOneWidget);
    await tap(tester, find.byTooltip('Back'));
    await tap(tester, find.text('Discard'));
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect((await saved(tester, h)).courses, hasLength(11));
    await h.dispose(tester);
  });

  testWidgets('a second edit from Settings starts from the first one', (
    tester,
  ) async {
    final h = await openApp(tester, '/settings');
    for (final (i, code) in ['BCSE301P', 'BCSE309P'].indexed) {
      await tap(tester, find.text('Edit timetable'));
      await tap(tester, find.textContaining(code));
      await tap(tester, find.text('Delete'));
      await tap(tester, find.text('Remove'));
      await tap(tester, find.text('Save changes'));
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect((await saved(tester, h)).courses, hasLength(10 - i));
    }
    await h.dispose(tester);
  });

  testWidgets('without changes the back button just goes back', (tester) async {
    final h = await openApp(tester, '/timetable');
    await tap(tester, find.byTooltip('Edit timetable'));
    await tap(tester, find.byTooltip('Back'));
    expect(find.byType(TimetableScreen), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('a grid-only paste asks which semester it is', (tester) async {
    final h = await openApp(tester, '/import');
    expect(find.byType(PasteScreen), findsOneWidget);
    final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    final grid = raw.split('\n').where((l) => l.contains('\t')).join('\n');
    await tester.enterText(find.byType(TextField), grid);
    await tap(tester, find.text('Read timetable'));
    // Titles come from the saved timetable.
    expect(find.text('Title missing'), findsNothing);
    await tap(tester, find.text('Save timetable'));
    expect(find.text('Which semester is this?'), findsOneWidget);
    final before = await saved(tester, h);
    await tap(tester, find.text('Update'));
    final after = await saved(tester, h);
    expect(after.semester.name, before.semester.name);
    expect(
      after.classSections.map((c) => c.classId).toSet(),
      before.classSections.map((c) => c.classId).toSet(),
    );
    expect(after.sessions, hasLength(29));
    await h.dispose(tester);
  });

  testWidgets('small phone, 200% text: the editor and the add sheet fit', (
    tester,
  ) async {
    final h = await openApp(tester, '/timetable');
    tester.view.physicalSize = const Size(320, 700);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);
    await tap(tester, find.byTooltip('Edit timetable'));
    expect(find.byType(ReviewScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Add course'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Add course'));
    expect(find.byKey(const Key('course-code')), findsOneWidget);
    await h.dispose(tester);
  });
}
