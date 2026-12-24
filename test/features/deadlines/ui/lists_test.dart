import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/deadlines/ui/deadline_list.dart';
import 'package:backbench/features/deadlines/data/deadlines_repository.dart';
import 'package:backbench/features/home/ui/home_screen.dart';
import 'package:backbench/features/ingestion/ingestion_providers.dart';
import 'package:backbench/features/subjects/ui/subject_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../ingestion/fake_gallery_source.dart';
import 'ui_harness.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  Future<int> add(
    WidgetTester t,
    Harness h,
    String? classId,
    String title,
    DateTime due, {
    bool done = false,
    DeadlineKind kind = DeadlineKind.quiz,
  }) async {
    final repo = DeadlinesRepository(h.db);
    return (await t.runAsync(() async {
      final id = await repo.add(
        DeadlineDraft(classId: classId, kind: kind, title: title, dueAt: due),
      );
      if (done) await repo.setDone(id, true);
      return id;
    }))!;
  }

  testWidgets('Dates tab groups rows and swipe right marks done', (
    tester,
  ) async {
    final h = await newHarness(tester);
    final theory = await classIdOf(tester, h, 'BCSE318L');
    await add(tester, h, theory, 'Quiz A', DateTime(2026, 12, 18));
    await add(tester, h, theory, 'DA B', DateTime(2026, 12, 30));
    await add(tester, h, theory, 'Old C', DateTime(2026, 12, 10));
    await add(tester, h, theory, 'Fin D', DateTime(2026, 12, 12), done: true);
    // A deadline of another subject must not show up here.
    await add(
      tester,
      h,
      await classIdOf(tester, h, 'BCSE305L'),
      'Other',
      DateTime(2026, 12, 19),
    );
    await h.pump(tester, const SubjectScreen(courseKey: 'BCSE318'));
    await tester.tap(find.text('Dates'));
    await settle(tester);

    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
    expect(find.text('Past'), findsOneWidget);
    expect(find.text('Done (1)'), findsOneWidget);
    expect(find.text('Quiz A'), findsOneWidget);
    expect(find.text('Tomorrow'), findsNothing);
    expect(find.text('In 2 days'), findsOneWidget);
    expect(find.text('Other'), findsNothing);
    expect(find.text('Fin D'), findsNothing); // Done is collapsed

    await tester.drag(find.text('Quiz A'), const Offset(300, 0));
    await settle(tester);
    final rows = await tester.runAsync(() => h.db.select(h.db.deadlines).get());
    expect(rows!.firstWhere((r) => r.title == 'Quiz A').isDone, isTrue);
    expect(find.text('Marked done'), findsOneWidget);
    expect(find.text('Done (2)'), findsOneWidget);

    // Undo from the snackbar.
    await tester.tap(find.text('Undo'));
    await settle(tester);
    final again = await tester.runAsync(
      () => h.db.select(h.db.deadlines).get(),
    );
    expect(again!.firstWhere((r) => r.title == 'Quiz A').isDone, isFalse);
    await h.dispose(tester);
  });

  testWidgets('empty Dates tab shows the hint and a + button', (tester) async {
    final h = await newHarness(tester);
    await h.pump(tester, const SubjectScreen(courseKey: 'BCSE318'));
    expect(find.byType(FloatingActionButton), findsNothing); // photos tab
    await tester.tap(find.text('Dates'));
    await settle(tester);
    expect(find.text('No dates yet'), findsOneWidget);
    expect(find.text('Tap + to add a quiz, DA or review.'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('Home Coming up shows the next 5 in order', (tester) async {
    final h = await newHarness(tester);
    final a = await classIdOf(tester, h, 'BCSE318L');
    final b = await classIdOf(tester, h, 'BCSE305L');
    // Added out of order; 7 rows, one done, one past.
    for (final (i, day) in [27, 18, 22, 17, 30, 19].indexed) {
      await add(tester, h, i.isEven ? a : b, 'T$day', DateTime(2026, 12, day));
    }
    await add(tester, h, a, 'Done', DateTime(2026, 12, 17), done: true);
    await add(tester, h, a, 'Past', DateTime(2026, 12, 1));
    await h.pump(
      tester,
      const HomeScreen(),
      size: const Size(400, 3000),
      extra: [
        gallerySourceProvider.overrideWithValue(FakeGallerySource(const [])),
      ],
    );
    await settle(tester);

    expect(find.text('Coming up'), findsOneWidget);
    final titles = ['T17', 'T18', 'T19', 'T22', 'T27'];
    final ys = [for (final t in titles) tester.getTopLeft(find.text(t)).dy];
    expect(ys, [...ys]..sort());
    expect(find.text('T30'), findsNothing); // only 5
    // The finished deadline, not the "Done" tag of a class.
    expect(find.widgetWithText(DeadlineTile, 'Done'), findsNothing);
    expect(find.text('Past'), findsNothing);
    expect(find.text('See all'), findsOneWidget);
    expect(find.text('Data Privacy · Quiz'), findsNothing);
    await h.dispose(tester);
  });
}
