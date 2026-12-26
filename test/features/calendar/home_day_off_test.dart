import 'package:backbench/features/calendar/data/academic_calendar_repository.dart';
import 'package:backbench/features/calendar/domain/calendar_day.dart';
import 'package:backbench/features/home/ui/home_screen.dart';
import 'package:backbench/features/ingestion/ingestion_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../deadlines/ui/ui_harness.dart';
import '../ingestion/fake_gallery_source.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  // The harness clock is Wed 16 Dec 2026, 10:00 IST.
  Future<Harness> homeWith(WidgetTester t, List<CalendarDayEntry> days) async {
    final h = await newHarness(t);
    await t.runAsync(
      () =>
          AcademicCalendarRepository(h.db)
              .replaceSemester(1, ParsedAcademicCalendar(days: days)),
    );
    await h.pump(
      t,
      const HomeScreen(),
      size: const Size(400, 2000),
      extra: [
        gallerySourceProvider.overrideWithValue(FakeGallerySource(const [])),
      ],
    );
    return h;
  }

  CalendarDayEntry day(int d, DayKind k, {String? label, String? exam}) =>
      CalendarDayEntry(
        date: DateTime(2026, 12, d),
        kind: k,
        label: label,
        examName: exam,
      );

  testWidgets('holiday today: card instead of classes, next skips tomorrow', (
    tester,
  ) async {
    final h = await homeWith(tester, [
      day(16, DayKind.holiday, label: 'Pongal'),
      day(17, DayKind.holiday, label: 'Pongal'),
    ]);
    expect(find.text('No classes today'), findsOneWidget);
    expect(find.text('Pongal'), findsOneWidget);
    expect(find.text('No classes today. Enjoy the free day!'), findsNothing);
    // Next class is on Fri 18 Dec: "Fri 08:00" style, not "Tomorrow".
    expect(find.textContaining('Tomorrow'), findsNothing);
    expect(find.textContaining('Fri 08:00'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('exam day shows CAT-1 exam day', (tester) async {
    final h = await homeWith(tester, [day(16, DayKind.exam, exam: 'CAT1')]);
    expect(find.text('CAT-1 exam day'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('normal day lists classes', (tester) async {
    final h = await homeWith(tester, [day(16, DayKind.instructional)]);
    expect(find.textContaining('no classes'), findsNothing);
    expect(find.text('Weekend'), findsNothing);
    expect(find.text('Today'), findsOneWidget);
    await h.dispose(tester);
  });
}
