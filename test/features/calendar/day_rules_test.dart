import 'package:backbench/features/calendar/domain/calendar_day.dart';
import 'package:backbench/features/calendar/domain/day_kind_rules.dart';
import 'package:backbench/features/calendar/domain/derive_periods.dart';
import 'package:flutter_test/flutter_test.dart';

CalendarDayEntry e(
  int d,
  DayKind k, {
  String? label,
  String? exam,
  int m = 1,
}) => CalendarDayEntry(
  date: DateTime(2027, m, d),
  kind: k,
  label: label,
  examName: exam,
);

void main() {
  group('fallbackDayKind', () {
    final periods = [
      ManualPeriod(
        kind: 'holiday',
        name: 'Pongal',
        start: DateTime(2027, 1, 14),
        end: DateTime(2027, 1, 15),
      ),
      ManualPeriod(
        kind: 'exam',
        name: 'CAT1',
        start: DateTime(2027, 1, 18),
        end: DateTime(2027, 1, 19),
      ),
      ManualPeriod(
        kind: 'pause',
        name: 'Break',
        start: DateTime(2027, 1, 20),
        end: DateTime(2027, 1, 20),
      ),
      ManualPeriod(
        kind: 'pause',
        name: 'Away',
        start: DateTime(2027, 1, 21),
        end: DateTime(2027, 1, 21),
        personal: true,
      ),
    ];
    DayKind k(int d) => fallbackDayKind(DateTime(2027, 1, d, 15), periods);

    test('maps periods and weekends', () {
      expect(k(14), DayKind.holiday);
      expect(k(18), DayKind.exam);
      expect(k(20), DayKind.noInstruction);
      expect(k(21), DayKind.instructional); // personal leave ignored
      expect(k(16), DayKind.weekend); // Saturday
      expect(k(17), DayKind.weekend);
      expect(k(13), DayKind.instructional);
    });
    test('exam beats holiday', () {
      expect(
        fallbackDayKind(DateTime(2027, 1, 14), [
          ...periods,
          ManualPeriod(
            kind: 'exam',
            name: 'FAT',
            start: DateTime(2027, 1, 14),
            end: DateTime(2027, 1, 14),
          ),
        ]),
        DayKind.exam,
      );
    });
  });

  group('DayResolver', () {
    test('imported rows win, manual holidays still apply on top', () {
      final r = DayResolver(
        imported: [
          e(14, DayKind.holiday, label: 'Pongal'),
          e(13, DayKind.instructional),
          e(12, DayKind.instructional),
        ],
        periods: [
          ManualPeriod(
            kind: 'holiday',
            name: 'Strike',
            start: DateTime(2027, 1, 12),
            end: DateTime(2027, 1, 12),
          ),
        ],
      );
      expect(r.hasImported, isTrue);
      expect(r.infoOn(DateTime(2027, 1, 14)).label, 'Pongal');
      expect(r.kindOn(DateTime(2027, 1, 13)), DayKind.instructional);
      expect(r.infoOn(DateTime(2027, 1, 12)).label, 'Strike');
      expect(r.kindOn(DateTime(2027, 1, 16)), DayKind.weekend);
    });
  });

  test('describeDay messages', () {
    expect(
      describeDay(const DayInfo(DayKind.holiday, label: 'Pongal')),
      'Holiday · Pongal — no classes today',
    );
    expect(
      describeDay(const DayInfo(DayKind.exam, examName: 'CAT1')),
      'CAT-1 exam day',
    );
    expect(describeDay(const DayInfo(DayKind.weekend)), 'Weekend');
  });

  group('derivePeriods', () {
    test('merges holiday + no-instruction across a weekend', () {
      // Fri 15, Sat 16 + Sun 17 (absent), Mon 18 -> one range.
      final p = derivePeriods([
        e(14, DayKind.instructional),
        e(15, DayKind.holiday, label: 'Pongal'),
        e(18, DayKind.noInstruction, label: 'Break'),
        e(19, DayKind.instructional),
        e(21, DayKind.holiday, label: 'Other'),
      ]);
      final h = p.where((x) => !x.isExam).toList();
      expect(h.length, 2);
      expect(h[0].name, 'Pongal');
      expect(h[0].start, DateTime(2027, 1, 15));
      expect(h[0].end, DateTime(2027, 1, 18));
      expect(h[1].name, 'Other');
    });

    test('an instructional weekday between breaks the range', () {
      final p = derivePeriods([
        e(14, DayKind.holiday, label: 'A'),
        e(15, DayKind.instructional),
        e(18, DayKind.holiday, label: 'B'),
      ]);
      expect(p.length, 2);
    });

    test('exam ranges per name', () {
      final p = derivePeriods([
        e(18, DayKind.exam, exam: 'CAT1'),
        e(20, DayKind.exam, exam: 'CAT1'),
        e(25, DayKind.exam, exam: 'FAT'),
      ]);
      expect(p.every((x) => x.isExam), isTrue);
      expect(p[0].name, 'CAT1');
      expect(p[0].end, DateTime(2027, 1, 20));
      expect(p[1].name, 'FAT');
    });
  });
}
