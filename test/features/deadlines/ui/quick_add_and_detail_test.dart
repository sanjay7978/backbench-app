import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/deadlines/data/deadlines_repository.dart';
import 'package:backbench/features/deadlines/ui/deadline_detail_screen.dart';
import 'package:backbench/features/deadlines/ui/quick_add_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'ui_harness.dart';

class _Opener extends ConsumerWidget {
  const _Opener({this.courseCode});
  final String? courseCode;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Center(
      child: ElevatedButton(
        onPressed: () =>
            showQuickAddSheet(context, ref, courseCode: courseCode),
        child: const Text('open'),
      ),
    ),
  );
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  Future<List<Deadline>> rows(WidgetTester t, Harness h) async =>
      (await t.runAsync(() => h.db.select(h.db.deadlines).get()))!;

  testWidgets(
    'quick-add previews the parse and saves with reminder + calendar',
    (tester) async {
      final h = await newHarness(tester);
      await h.pump(tester, const _Opener(courseCode: 'BCSE318'));
      await tester.tap(find.text('open'));
      await settle(tester);

      // Save is disabled until a date exists.
      FilledButton save() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Save'),
      );
      expect(save().onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'quiz monday module 3');
      await tester.pump();
      expect(find.widgetWithText(ActionChip, 'Quiz'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'Mon 21 Dec'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'All day'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'Data Privacy'), findsOneWidget);
      expect(save().onPressed, isNotNull);

      // Turn "Add to calendar" on, then save.
      await tester.tap(find.text('Add to calendar'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await settle(tester, rounds: 3);

      final saved = await rows(tester, h);
      expect(saved, hasLength(1));
      expect(saved.single.kind, DeadlineKind.quiz);
      expect(saved.single.dueAt, DateTime(2026, 12, 21));
      expect(saved.single.allDay, isTrue);
      expect(saved.single.title, contains('module 3'));
      expect(saved.single.classId, await classIdOf(tester, h, 'BCSE318L'));
      expect(saved.single.reminders, isNotEmpty);
      expect(h.scheduler.scheduled, isNotEmpty);
      expect(h.calendar.events, hasLength(1));
      expect(saved.single.calendarEventId, 'intent');
      await h.dispose(tester);
    },
  );

  testWidgets('"Remind me" off saves no reminders; no subject is allowed', (
    tester,
  ) async {
    final h = await newHarness(tester);
    await h.pump(tester, const _Opener());
    await tester.tap(find.text('open'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'quiz monday');
    await tester.pump();
    expect(find.widgetWithText(ActionChip, 'No subject'), findsOneWidget);
    await tester.tap(find.text('Remind me'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settle(tester, rounds: 3);
    final saved = (await rows(tester, h)).single;
    expect(saved.classId, isNull);
    expect(saved.reminders, isEmpty);
    expect(h.scheduler.scheduled, isEmpty);
    await h.dispose(tester);
  });

  testWidgets('detail screen renders and marks done', (tester) async {
    final h = await newHarness(tester);
    final classId = await classIdOf(tester, h, 'BCSE318L');
    final id = (await tester.runAsync(
      () => DeadlinesRepository(h.db).add(
        DeadlineDraft(
          classId: classId,
          kind: DeadlineKind.quiz,
          title: 'Quiz 2',
          note: 'module 3',
          dueAt: DateTime(2026, 12, 18),
          reminders: const [240, -480],
        ),
      ),
    ))!;
    await h.pump(tester, DeadlineDetailScreen(id: id));
    expect(find.text('Quiz 2'), findsOneWidget);
    expect(find.textContaining('Fri 18 Dec'), findsWidgets);
    expect(find.textContaining('In 2 days'), findsOneWidget);
    expect(find.textContaining('Data Privacy'), findsOneWidget);
    expect(find.text('module 3'), findsOneWidget);
    expect(find.text('Not added yet'), findsOneWidget);

    await tester.ensureVisible(find.text('Mark done'));
    await tester.pump();
    await tester.tap(find.text('Mark done'));
    await settle(tester);
    expect((await rows(tester, h)).single.isDone, isTrue);
    expect(find.text('Mark undone'), findsOneWidget);
    await h.dispose(tester);
  });
}
