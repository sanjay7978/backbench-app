import 'package:backbench/core/db/enums.dart';
import 'package:backbench/app/theme.dart';
import 'package:backbench/features/calendar/data/academic_calendar_repository.dart';
import 'package:backbench/features/calendar/domain/calendar_day.dart';
import 'package:backbench/features/calendar/ui/calendar_screen.dart';
import 'package:backbench/features/deadlines/data/deadlines_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:backbench/features/settings/data/schedule_changes_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../deadlines/ui/ui_harness.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  // Harness clock: Wed 16 Dec 2026 10:00 IST.
  CalendarDayEntry day(int d, DayKind k, {String? label, String? exam}) =>
      CalendarDayEntry(
        date: DateTime(2026, 12, d),
        kind: k,
        label: label,
        examName: exam,
      );

  BoxDecoration decoOf(WidgetTester t, String key) {
    final ink = find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byType(Ink),
    );
    return t.widget<Ink>(ink).decoration! as BoxDecoration;
  }

  Future<Harness> open(
    WidgetTester t, {
    List<CalendarDayEntry> days = const [],
  }) async {
    final h = await newHarness(t);
    if (days.isNotEmpty) {
      await t.runAsync(
        () =>
            AcademicCalendarRepository(h.db)
                .replaceSemester(1, ParsedAcademicCalendar(days: days)),
      );
    }
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const CalendarScreen()),
        GoRoute(
          path: '/deadline/:id',
          builder: (_, s) => Text('deadline ${s.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    t.view.physicalSize = const Size(400, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: h.overrides,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await settle(t);
    return h;
  }

  AppColors colorsOf(WidgetTester t) =>
      AppColors.of(t.element(find.byType(CalendarScreen)));

  testWidgets('colours by kind, legend, today ring', (tester) async {
    final h = await open(
      tester,
      days: [
        day(14, DayKind.holiday, label: 'X'),
        day(15, DayKind.noInstruction),
        day(17, DayKind.exam, exam: 'CAT1'),
      ],
    );
    final c = colorsOf(tester);
    expect(find.text('December 2026'), findsOneWidget);
    expect(decoOf(tester, 'day-2026-12-14').color, Accents.lilac);
    expect(decoOf(tester, 'day-2026-12-15').color, Accents.sky);
    expect(decoOf(tester, 'day-2026-12-17').color, Accents.coral);
    expect(decoOf(tester, 'day-2026-12-19').color, c.soft);
    expect(decoOf(tester, 'day-2026-12-18').color, c.card);
    for (final k in ['Class day', 'Holiday', 'No classes', 'Exam', 'Weekend']) {
      expect(find.text(k), findsOneWidget);
    }
    expect(find.byKey(const Key('legend-holiday')), findsOneWidget);
    // Today (16th) is ringed, the 18th is not.
    expect((decoOf(tester, 'day-2026-12-16').border! as Border).top.width, 3);
    expect(decoOf(tester, 'day-2026-12-18').border, isNull);
    expect(find.text('Upload'), findsNothing);
    await h.dispose(tester);
  });

  testWidgets('no upload card; without a calendar the grid uses fallback', (
    tester,
  ) async {
    final h = await open(tester);
    expect(find.text('Upload'), findsNothing);
    final c = colorsOf(tester);
    expect(decoOf(tester, 'day-2026-12-20').color, c.soft);
    expect(decoOf(tester, 'day-2026-12-15').color, c.card);
    await h.dispose(tester);
  });

  testWidgets('day sheet lists classes and deadlines; tap opens deadline', (
    tester,
  ) async {
    final h = await open(tester);
    final classId = await classIdOf(tester, h, 'BCSE318L');
    final id = (await tester.runAsync(() async {
      return DeadlinesRepository(h.db).add(
        DeadlineDraft(
          classId: classId,
          kind: DeadlineKind.quiz,
          title: 'Quiz Z',
          dueAt: DateTime(2026, 12, 17),
        ),
      );
    }))!;
    await settle(tester);
    expect(find.byKey(const Key('dot-2026-12-17')), findsOneWidget);
    expect(find.byKey(const Key('dot-2026-12-18')), findsNothing);

    await tester.tap(find.byKey(const Key('day-2026-12-17')));
    await settle(tester);
    expect(find.text('Classes'), findsOneWidget);
    // The page behind the sheet lists the deadline too.
    final quiz = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text('Quiz Z'),
    );
    expect(quiz, findsOneWidget);
    expect(find.text('Thursday, 17 December 2026'), findsOneWidget);

    await tester.ensureVisible(quiz); // sheet scrolls
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(quiz);
    await settle(tester);
    expect(find.text('deadline $id'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('holiday sheet shows label and no classes', (tester) async {
    final h = await open(
      tester,
      days: [day(14, DayKind.holiday, label: 'Pongal')],
    );
    await tester.tap(find.byKey(const Key('day-2026-12-14')));
    await settle(tester);
    expect(find.text('Holiday · Pongal'), findsOneWidget);
    expect(find.text('Classes'), findsNothing);
    expect(find.text('Nothing due.'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('Today goes back to this month; exams show days left', (
    tester,
  ) async {
    final h = await open(tester);
    expect(find.text('Exams'), findsNothing); // no exam dates yet
    await tester.runAsync(() async {
      final sem = await h.db.select(h.db.semesters).getSingle();
      await ScheduleChangesRepository(h.db).setExamPeriod(
        sem.id,
        'CAT1',
        DateTime(2026, 12, 28),
        DateTime(2026, 12, 30),
      );
    });
    await settle(tester);
    expect(find.text('CAT-1'), findsOneWidget);
    expect(find.text('28 Dec'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Text && w.semanticsLabel == '12 days to',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Next month'));
    await settle(tester);
    expect(find.text('January 2027'), findsOneWidget);
    await tester.tap(find.text('Today'));
    await settle(tester);
    expect(find.text('December 2026'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('next arrow moves to the next month', (tester) async {
    final h = await open(tester);
    await tester.tap(find.byTooltip('Next month'));
    await settle(tester);
    expect(find.text('January 2027'), findsOneWidget);
    await h.dispose(tester);
  });
}
