import 'package:backbench/features/timetable/domain/schedule.dart';
import 'package:backbench/features/timetable/domain/week.dart';
import 'package:flutter_test/flutter_test.dart';

ClassSlot slot(int weekday, int start, int end, [String code = 'BCSE301L']) =>
    ClassSlot(
      courseCode: code,
      title: code,
      kind: 'TH',
      weekday: weekday,
      startMin: start,
      endMin: end,
      slotLabel: 'A1',
    );

void main() {
  final monToFri = Schedule([slot(1, 480, 530)]);
  final withSaturday = Schedule([slot(1, 480, 530), slot(6, 480, 530)]);

  group('weekDays', () {
    test('Monday to Friday of the current week', () {
      final week = weekDays(DateTime(2026, 12, 16, 10), monToFri);
      expect(week.first, DateTime(2026, 12, 14));
      expect(week.last, DateTime(2026, 12, 18));
      expect(week, hasLength(5));
    });

    test('a free weekend shows the coming week, across a year end', () {
      for (final d in [2, 3]) {
        // 2 and 3 January 2027 are Saturday and Sunday.
        final week = weekDays(DateTime(2027, 1, d), monToFri);
        expect(week.first, DateTime(2027, 1, 4));
      }
      final week = weekDays(DateTime(2026, 12, 31), monToFri);
      expect(week.last, DateTime(2027, 1, 1));
    });

    test('Saturday classes add Saturday, and it stays in its own week', () {
      final week = weekDays(DateTime(2026, 12, 19), withSaturday);
      expect(week, hasLength(6));
      expect(week.last, DateTime(2026, 12, 19));
      // Sunday has no classes: the coming week.
      expect(
        weekDays(DateTime(2026, 12, 20), withSaturday).first,
        DateTime(2026, 12, 21),
      );
    });

    test('opens on today, or on Monday when today is not shown', () {
      final wed = DateTime(2026, 12, 16, 23, 59);
      expect(openingDay(wed, weekDays(wed, monToFri)), DateTime(2026, 12, 16));
      final sat = DateTime(2026, 12, 19, 9);
      expect(openingDay(sat, weekDays(sat, monToFri)), DateTime(2026, 12, 21));
    });
  });

  test('slotProgress goes from 0 to 1 and stays there', () {
    final s = slot(1, 480, 530);
    expect(slotProgress(s, 470), 0);
    expect(slotProgress(s, 505), 0.5);
    expect(slotProgress(s, 600), 1);
    expect(slotProgress(slot(1, 480, 480), 480), 1);
  });

  group('placeSlots', () {
    List<(int, int, int)> place(List<ClassSlot> s) => [
      for (final p in placeSlots(s)) (p.slot.startMin, p.lane, p.lanes),
    ];

    test('classes one after another take the full width', () {
      expect(place([slot(1, 530, 580), slot(1, 480, 530)]), [
        (480, 0, 1),
        (530, 0, 1),
      ]);
    });

    test('clashing classes share the width, later ones do not', () {
      expect(
        place([
          slot(1, 480, 580),
          slot(1, 500, 530),
          slot(1, 540, 590), // reuses the second lane
          slot(1, 600, 650),
        ]),
        [(480, 0, 2), (500, 1, 2), (540, 1, 2), (600, 0, 1)],
      );
    });

    test('an empty day has nothing', () => expect(placeSlots([]), isEmpty));
  });

  test('shortenWords cuts only the words that do not fit', () {
    bool fits(String s) => s.length <= 9;
    expect(shortenWords('Software Engineering', fits), 'Software Engineer.');
    expect(shortenWords('Data Privacy', fits), 'Data Privacy');
    // Nothing fits: still something readable.
    expect(shortenWords('Networks and', (_) => false), 'Net. and');
  });
}
