import 'dart:convert';
import 'dart:io';

import 'package:backbench/features/calendar/domain/calendar_day.dart';
import 'package:backbench/features/calendar/domain/published_calendar.dart';
import 'package:backbench/features/calendar/parser/circular_parser.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime d(int y, int m, int day) => DateTime(y, m, day);

void main() {
  // Real OCR (macOS Vision) of VIT's Winter Semester 2026-27 circular.
  late CircularParseResult r;
  setUpAll(() {
    final pages = [
      for (final p in jsonDecode(
        File('test/fixtures/academic_calendar/winter_2026_27_vellore_ocr.json')
            .readAsStringSync(),
      ) as List)
        PdfPageText.fromJson(p as Map<String, dynamic>),
    ];
    r = parseCircular(pages);
  });

  test('golden: header facts', () {
    final c = r.calendar!;
    expect(c.semester, 'Winter Semester 2026-27');
    expect(c.campus, 'vellore');
    expect(c.source, 'VIT circular VIT/VLR/Acad/2026/011 (07-09-2026)');
    expect(c.start, d(2026, 12, 2));
    expect(c.end, d(2027, 4, 16));
  });

  test('golden: every table row is read with its details', () {
    expect(r.rows, hasLength(22)); // every dated row of the table
    // The issue date at the top right is not mistaken for a row.
    expect(r.warnings.any((w) => w.contains('07-09-2026')), isFalse);
    final tamil = r.rows.firstWhere((x) => x.from == d(2027, 4, 14));
    expect(tamil.details, contains('Ambedkar Birthday'));
    expect(tamil.details, contains('(Holiday)')); // wrapped 2nd line joined
    final fat = r.rows.firstWhere((x) => x.from == d(2027, 4, 19));
    expect(fat.details, endsWith('courses / components'));
    final wish = r.rows.first;
    expect(wish.dates, [d(2026, 10, 5), d(2026, 10, 6)]);
    expect(wish.isRange, isFalse);
  });

  test('golden: exams', () {
    final exams = r.calendar!.events.where((e) => e.kind == EventKind.exam);
    String range(String n) {
      final e = exams.firstWhere((e) => e.exam == n);
      return '${e.from.month}/${e.from.day}-${e.to.month}/${e.to.day}';
    }

    expect(range('CAT1'), '1/24-1/31');
    expect(range('CAT2'), '3/7-3/14');
    // FAT starts 19 Apr; end guessed as the day before the summer term.
    expect(range('FAT'), '4/19-5/9');
    expect(r.warnings.any((w) => w.contains('FAT end date')), isTrue);
  });

  test('golden: holidays and no-instruction days', () {
    final byLabel = {
      for (final e in r.calendar!.events)
        if (e.kind == EventKind.holiday || e.kind == EventKind.noInstruction)
          e.label: e,
    };
    expect(byLabel['Winter Vacation']!.kind, EventKind.holiday);
    expect(byLabel['Winter Vacation']!.to, d(2027, 1, 3));
    expect(byLabel['Pongal Holidays']!.kind, EventKind.holiday);
    expect(byLabel['Republic Day']!.kind, EventKind.holiday);
    expect(byLabel['Holi']!.kind, EventKind.holiday);
    expect(byLabel['Good Friday']!.kind, EventKind.noInstruction);
    expect(byLabel["Telugu New Year's Day"]!.kind, EventKind.noInstruction);
    expect(
      byLabel["Tamil New Year's Day/ Dr. B. R. Ambedkar Birthday"]!.kind,
      EventKind.holiday,
    );
    // Not marked either way in the circular: flagged for the admin.
    expect(byLabel['Ramzan']!.kind, EventKind.noInstruction);
    expect(byLabel['Riviera 2027']!.kind, EventKind.noInstruction);
    expect(r.warnings.any((w) => w.contains('Ramzan')), isTrue);
    // Registration rows before the semester are dropped.
    expect(
      r.calendar!.events.any((e) => e.label.contains('wish list')),
      isFalse,
    );
  });

  test('expand: day kinds across the semester', () {
    final days = {for (final e in r.calendar!.expand().days) e.date: e};
    DayKind k(int y, int m, int dd) => days[d(y, m, dd)]!.kind;
    expect(k(2026, 12, 2), DayKind.instructional); // first day (Wed)
    expect(k(2026, 12, 5), DayKind.weekend); // Saturday
    expect(k(2026, 12, 21), DayKind.holiday); // winter vacation
    expect(k(2027, 1, 4), DayKind.instructional);
    expect(k(2027, 1, 25), DayKind.exam); // CAT-1 Monday
    expect(days[d(2027, 1, 25)]!.examName, 'CAT1');
    expect(k(2027, 1, 24), DayKind.weekend); // Sunday stays weekend
    expect(k(2027, 1, 26), DayKind.holiday); // Republic Day beats CAT-1
    expect(k(2027, 1, 30), DayKind.exam); // CAT on Saturday
    expect(k(2027, 3, 26), DayKind.noInstruction); // Good Friday
    expect(k(2027, 4, 16), DayKind.instructional); // last day
    expect(k(2027, 4, 19), DayKind.exam); // FAT
    expect(days[d(2027, 4, 19)]!.examName, 'FAT');
    expect(days.keys.reduce((a, b) => a.isAfter(b) ? a : b), d(2027, 5, 9));
  });

  test('JSON round trip', () {
    final c = r.calendar!.copyWith(version: 3);
    final back = PublishedCalendar.fromJson(
      jsonDecode(jsonEncode(c.toJson())) as Map<String, dynamic>,
    );
    expect(jsonEncode(back.toJson()), jsonEncode(c.toJson()));
    expect(back.version, 3);
  });

  test('not a calendar: no rows, a clear warning', () {
    final res = parseCircular([
      const PdfPageText(
        page: 1,
        width: 595,
        height: 842,
        runs: [TextRun(x: 50, y: 50, w: 100, h: 12, text: 'Hello')],
      ),
    ]);
    expect(res.calendar, isNull);
    expect(res.warnings.last, contains('No dated rows'));
  });
}
