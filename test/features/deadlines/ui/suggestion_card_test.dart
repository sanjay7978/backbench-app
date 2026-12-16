import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/deadlines/data/deadlines_repository.dart';
import 'package:backbench/features/deadlines/data/suggestion_service.dart';
import 'package:backbench/features/deadlines/ui/suggestion_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'ui_harness.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  MediaSuggestion sugg(String? classId) => MediaSuggestion(
    kind: DeadlineKind.quiz,
    date: DateTime(2026, 12, 20),
    minutes: null,
    title: 'Quiz 2 on 20 Dec',
    assetId: 'a1',
    classId: classId,
  );

  Future<(Harness, int)> setup(WidgetTester t, {bool dupe = false}) async {
    final h = await newHarness(t);
    final classId = await classIdOf(t, h, 'BCSE318L');
    await t.runAsync(() async {
      await h.db.customStatement(
        "INSERT INTO media_items (asset_id, source, status) VALUES ('a1','screenshot','auto')",
      );
      if (dupe) {
        await DeadlinesRepository(h.db).add(
          DeadlineDraft(
            classId: classId,
            kind: DeadlineKind.quiz,
            title: 'Quiz 2',
            dueAt: DateTime(2026, 12, 20),
          ),
        );
      }
    });
    return (h, 0);
  }

  testWidgets('Add creates a screenshot deadline with reminders', (
    tester,
  ) async {
    final (h, _) = await setup(tester);
    final classId = await classIdOf(tester, h, 'BCSE318L');
    var changed = 0;
    await h.pump(
      tester,
      Scaffold(
        body: SuggestionCard(
          suggestion: sugg(classId),
          onChanged: () => changed++,
        ),
      ),
    );
    expect(
      find.text("Add 'Quiz 2 on 20 Dec' to Data Privacy?"),
      findsOneWidget,
    );
    await tester.tap(find.text('Add'));
    await settle(tester);
    final rows = (await tester.runAsync(
      () => h.db.select(h.db.deadlines).get(),
    ))!;
    expect(rows, hasLength(1));
    expect(rows.single.source, DeadlineSource.screenshot);
    expect(rows.single.sourceMediaId, 'a1');
    expect(rows.single.reminders, isNotEmpty);
    expect(find.text('Added'), findsOneWidget);
    expect(changed, 1);
    await h.dispose(tester);
  });

  testWidgets('Add on a duplicate links instead of adding', (tester) async {
    final (h, _) = await setup(tester, dupe: true);
    final classId = await classIdOf(tester, h, 'BCSE318L');
    await h.pump(
      tester,
      Scaffold(
        body: SuggestionCard(suggestion: sugg(classId), onChanged: () {}),
      ),
    );
    await tester.tap(find.text('Add'));
    await settle(tester);
    final rows = (await tester.runAsync(
      () => h.db.select(h.db.deadlines).get(),
    ))!;
    expect(rows, hasLength(1));
    expect(find.text('Linked to the existing quiz'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('Dismiss remembers the suggestion and creates nothing', (
    tester,
  ) async {
    final (h, _) = await setup(tester);
    var changed = 0;
    await h.pump(
      tester,
      Scaffold(
        body: SuggestionCard(
          suggestion: sugg(null),
          onChanged: () => changed++,
        ),
      ),
    );
    expect(find.text("Add 'Quiz 2 on 20 Dec'?"), findsOneWidget); // no subject
    await tester.tap(find.text('Dismiss'));
    await settle(tester);
    expect(
      (await tester.runAsync(() => h.db.select(h.db.deadlines).get()))!,
      isEmpty,
    );
    final dismissed = await tester.runAsync(
      () =>
          DeadlinesRepository(h.db)
              .isDismissed('a1', DateTime(2026, 12, 20), DeadlineKind.quiz),
    );
    expect(dismissed, isTrue);
    expect(changed, 1);
    await h.dispose(tester);
  });
}
