import 'package:backbench/features/calendar/data/academic_calendar_repository.dart';
import 'package:backbench/features/calendar/domain/calendar_day.dart';
import 'package:backbench/features/home/ui/home_screen.dart';
import 'package:backbench/features/home/ui/session_tile.dart';
import 'package:backbench/features/home/ui/week_section.dart';
import 'package:backbench/features/ingestion/ingestion_providers.dart';
import 'package:backbench/features/timetable/domain/schedule.dart';
import 'package:backbench/features/timetable/ui/timetable_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../deadlines/ui/ui_harness.dart';
import '../ingestion/fake_gallery_source.dart';

ClassSlot _slot(int weekday, String title, {int start = 600}) => ClassSlot(
  classId: 'VL$weekday$start',
  courseCode: 'BCSE301L',
  title: title,
  kind: 'TH',
  venue: 'SJT603',
  faculty: 'A Teacher',
  weekday: weekday,
  startMin: start,
  endMin: start + 50,
  slotLabel: 'A1',
);

final _schedule = Schedule([
  _slot(1, 'Monday class'),
  _slot(2, 'Tuesday class'),
  _slot(3, 'Wednesday class'),
  _slot(5, 'Friday class'),
]);

/// Wednesday 16 December 2026.
DateTime _wed([int hour = 10, int minute = 10]) =>
    DateTime(2026, 12, 16, hour, minute);

void main() {
  setUpAll(tzdata.initializeTimeZones);

  Widget section(DateTime now, {double textScale = 1}) => Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(
        body: SingleChildScrollView(
          child: WeekSection(schedule: _schedule, now: now, nextToday: null),
        ),
      ),
    ),
  );

  testWidgets('opens on today with the running class and its progress', (
    tester,
  ) async {
    final h = await newHarness(tester);
    await h.pump(tester, section(_wed()));
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Wednesday class'), findsOneWidget);
    expect(find.text('Tuesday class'), findsNothing);
    expect(find.text('SJT603 · A1 · 40 min left'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.2);
    await h.dispose(tester);
  });

  testWidgets('tapping a day shows it; only today has tags and the menu', (
    tester,
  ) async {
    final h = await newHarness(tester);
    await h.pump(tester, section(_wed()));
    final menu = find.byType(PopupMenuButton<String>);
    expect(menu, findsOneWidget);
    await tester.tap(find.byKey(const Key('week-5')));
    await tester.pumpAndSettle();
    expect(find.text('Friday, 18 December'), findsOneWidget);
    expect(find.text('Friday class'), findsOneWidget);
    expect(find.text('Wednesday class'), findsNothing);
    // Maps is there on every day, "Cancelled today" is not.
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(find.text('Open in Maps'), findsOneWidget);
    expect(find.text('Cancelled today'), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Now'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.tap(find.text('Back to today'));
    await tester.pumpAndSettle();
    expect(find.text('Wednesday class'), findsOneWidget);
    expect(find.text('Back to today'), findsNothing);
    await h.dispose(tester);
  });

  testWidgets('swiping changes the day and stops at the ends', (tester) async {
    final h = await newHarness(tester);
    await h.pump(tester, section(_wed()));
    Future<void> swipe(double dx) async {
      await tester.drag(find.byType(SessionTile).first, Offset(dx, 0));
      await tester.pumpAndSettle();
    }

    await swipe(200);
    expect(find.text('Tuesday class'), findsOneWidget);
    await swipe(200);
    expect(find.text('Monday class'), findsOneWidget);
    await swipe(200); // nothing before Monday
    expect(find.text('Monday class'), findsOneWidget);
    await swipe(-30); // too short to count
    expect(find.text('Monday class'), findsOneWidget);
    await swipe(-200);
    expect(find.text('Tuesday class'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('a new date goes back to today; a new minute does not', (
    tester,
  ) async {
    final h = await newHarness(tester);
    final now = ValueNotifier(_wed(23, 58));
    addTearDown(now.dispose);
    await h.pump(
      tester,
      ValueListenableBuilder(
        valueListenable: now,
        builder: (_, value, _) => section(value),
      ),
    );
    await tester.tap(find.byKey(const Key('week-1')));
    await tester.pumpAndSettle();
    now.value = _wed(23, 59);
    await tester.pumpAndSettle();
    expect(find.text('Monday class'), findsOneWidget);
    now.value = DateTime(2026, 12, 17);
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('No classes today. Enjoy the free day!'), findsOneWidget);
    // Saturday: the coming week, opened on Monday.
    now.value = DateTime(2026, 12, 19);
    await tester.pumpAndSettle();
    expect(find.text('Monday, 21 December'), findsOneWidget);
    expect(find.text('Back to today'), findsNothing);
    await h.dispose(tester);
  });

  testWidgets('a holiday later this week shows its name, not its classes', (
    tester,
  ) async {
    final h = await newHarness(tester);
    await tester.runAsync(
      () => AcademicCalendarRepository(h.db).replaceSemester(
        1,
        ParsedAcademicCalendar(
          days: [
            CalendarDayEntry(
              date: DateTime(2026, 12, 18),
              kind: DayKind.holiday,
              label: 'Pongal',
            ),
          ],
        ),
      ),
    );
    await h.pump(tester, section(_wed()));
    await tester.tap(find.byKey(const Key('week-5')));
    await tester.pumpAndSettle();
    expect(find.text('Pongal'), findsOneWidget);
    expect(find.text('Friday class'), findsNothing);
    await h.dispose(tester);
  });

  testWidgets('screen readers get full day names and the class count', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final h = await newHarness(tester);
    await h.pump(tester, section(_wed()));
    expect(
      find.bySemanticsLabel('Wednesday, 16 December, today, 1 class'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Thursday, 17 December, no classes'),
      findsOneWidget,
    );
    handle.dispose();
    await h.dispose(tester);
  });

  // Overflow errors fail these on their own.
  for (final scale in [1.0, 2.0]) {
    testWidgets('small phone, text x$scale: Home and the full week fit', (
      tester,
    ) async {
      final h = await newHarness(tester);
      final gallery = gallerySourceProvider.overrideWithValue(
        FakeGallerySource(const []),
      );
      Widget scaled(Widget child) => Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child,
        ),
      );
      const size = Size(320, 2400);
      await h.pump(
        tester,
        scaled(const HomeScreen()),
        size: size,
        extra: [gallery],
      );
      expect(find.byType(WeekSection), findsOneWidget);
      await h.pump(
        tester,
        scaled(const TimetableScreen()),
        size: size,
        extra: [gallery],
      );
      expect(find.byKey(const Key('now-line')), findsOneWidget);
      await h.dispose(tester);
    });
  }

  testWidgets('full week: tapping a class shows its details', (tester) async {
    final h = await newHarness(tester);
    await h.pump(tester, const TimetableScreen(), size: const Size(400, 1200));
    final block = find.bySemanticsLabel(RegExp('Theory, Wednesday'));
    expect(block, findsWidgets);
    expect(find.text('F1'), findsWidgets);
    expect(find.text('L37+L38'), findsOneWidget);
    await tester.tap(block.first);
    await tester.pumpAndSettle();
    expect(find.text('Open subject'), findsOneWidget);
    expect(find.textContaining('Wednesday, '), findsOneWidget);
    await h.dispose(tester);
  });
}
