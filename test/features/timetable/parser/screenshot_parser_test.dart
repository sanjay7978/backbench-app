import 'dart:io';

import 'package:backbench/features/timetable/domain/vit_slots.dart';
import 'package:backbench/features/timetable/parser/models.dart';
import 'package:backbench/features/timetable/parser/screenshot_parser.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:backbench/features/timetable/parser/vtop_screen_reader.dart';
import 'package:flutter_test/flutter_test.dart';

import 'vtop_screen_fake.dart';

void main() {
  final sample = parseVtopTimetable(
    File('test/fixtures/timetables/vtop_sample_anon.txt').readAsStringSync(),
  );
  final list = listPage(sample.courses);
  final grid = gridPage(sample.sessions);
  final sessions = [...sample.sessions]..sort(compareSessions);

  ParsedCourse course(ParseResult r, String code) =>
      r.courses.singleWhere((c) => c.code == code);

  test('list and grid give exactly what the pasted page gives', () {
    final r = parseVtopScreenshots([list, grid]);
    expect(r.warnings, isEmpty);
    expect(r.courses, sample.courses);
    expect(r.sessions, sessions);
    expect(r.semesterStart, sample.semesterStart);
  });

  test('the course list alone builds the whole week', () {
    final r = parseVtopScreenshots([list]);
    expect(r.warnings, isEmpty);
    expect(r.courses, sample.courses);
    expect(r.sessions, sessions);
  });

  test('the grid alone gives the week, without names', () {
    final r = parseVtopScreenshots([grid]);
    expect(r.courses, hasLength(11));
    expect(r.courses.every((c) => c.title == unknownTitle), isTrue);
    expect(
      [
        for (final s in r.sessions)
          (s.weekday, s.startMin, s.courseCode, s.kind, s.venue),
      ],
      [
        for (final s in sessions)
          (s.weekday, s.startMin, s.courseCode, s.kind, s.venue),
      ],
    );
  });

  test('overlapping pages with rows cut off by scrolling', () {
    final height = sample.courses.length * 88.0;
    // The first page ends and the second begins inside a row.
    final r = parseVtopScreenshots([
      cut(list, -1, height * 0.55),
      cut(list, height * 0.45, height + 50),
    ]);
    expect(r.courses, sample.courses);
    expect(r.sessions, sessions);
    expect(r.warnings, isEmpty);
  });

  test('courses that no page shows are reported', () {
    final r = parseVtopScreenshots([cut(list, 88 * 3 + 1, 1e9)]);
    expect(r.courses, hasLength(8));
    expect(r.warnings.single, startsWith('3 courses are not in the'));
  });

  test('a list that goes on below the picture is reported', () {
    final r = parseVtopScreenshots([cut(list, -1, 88 * 5)]);
    expect(r.courses, hasLength(5));
    expect(r.warnings.single, startsWith('The end of the course list'));
  });

  test('NIL courses have no classes and nothing missing', () {
    const online = ParsedCourse(
      code: 'BSSC102N',
      title: 'Indian Constitution',
      type: 'Online Course',
      classId: 'VL2026270500447',
      faculty: 'TEACHER X',
      school: 'SSL',
    );
    final r = parseVtopScreenshots([
      listPage([...sample.courses, online]),
      grid,
    ]);
    expect(r.warnings, isEmpty);
    expect(r.courses.last, online);
    expect(r.sessions, hasLength(29));
  });

  group('misread text', () {
    final f = sample.courses.firstWhere((c) => c.slots.contains('TF1'));
    final slots = f.slots.join('+');

    test('a wrong slot loses against the other reading', () {
      final wrong = misread(list, slots, slots.replaceAll('TF1', 'TE1'));
      for (final pages in [
        [list, wrong],
        [wrong, list],
        [wrong, grid],
      ]) {
        final r = parseVtopScreenshots(pages);
        expect(course(r, f.code).slots.toSet(), f.slots.toSet());
        expect(r.sessions, hasLength(29));
      }
    });

    test('a wrong slot seen only once is flagged', () {
      final r = parseVtopScreenshots([
        misread(list, slots, slots.replaceAll('TF1', 'TE1')),
      ]);
      expect(r.warnings, contains(startsWith('${f.code}: check the slots')));
    });

    test('the place in the grid corrects a misread lab slot', () {
      final lab = sample.sessions.firstWhere((s) => s.kind == 'LO');
      final text = '${lab.slot}-${lab.courseCode}-';
      final digit = lab.slot.endsWith('1') ? '7' : '1';
      final wrong =
          '${lab.slot.substring(0, lab.slot.length - 1)}$digit-'
          '${lab.courseCode}-';
      final r = parseVtopScreenshots([misread(grid, text, wrong)]);
      expect(r.sessions, hasLength(29));
      expect(
        r.sessions.any(
          (s) => s.weekday == lab.weekday && s.startMin == lab.startMin,
        ),
        isTrue,
      );
    });

    test('a month with a zero for the letter O', () {
      expect(
        parseVtopScreenshots([listPage(sample.courses, date: '02-0ct-2026')])
            .semesterStart,
        DateTime(2026, 10, 2),
      );
    });
  });

  group('nothing goes missing silently', () {
    final theory = sample.sessions.firstWhere((s) => s.slot == 'TF1');
    final f = sample.courses.firstWhere((c) => c.code == theory.courseCode);

    test('a grid cell without its hyphens is still read', () {
      final cell = '${f.code}-${theory.kind}-';
      final page = misread(
        misread(grid, 'TF1-', 'TF1'),
        cell,
        cell.replaceAll('-', ''),
      );
      final r = parseVtopScreenshots([page]);
      expect(r.sessions, hasLength(29));
      expect(r.warnings, isEmpty);
    });

    test('slots that are only partly readable are flagged', () {
      final slots = f.slots.join('+');
      final page = misread(list, slots, slots.replaceAll('TF1', 'X#%'));
      final r = parseVtopScreenshots([page]);
      expect(r.warnings, contains('${f.code}: slots not readable'));
    });

    test('more cells in the grid than classes in the week are flagged', () {
      // Without any slot name around them there is no way to place these.
      final r = parseVtopScreenshots([
        listPage([f]),
        [
          for (var i = 0; i < 6; i++) ...[
            ...say('${f.code}-TH-', 300 + i * 90, cx: 300),
            ...say('SJT603-ALL', 322 + i * 90, cx: 300),
          ],
        ],
      ]);
      expect(r.warnings, contains(contains('could not be read')));
    });
  });

  test('look-alike characters are fixed by position', () {
    expect(fixCourseCode('BCSE3O2l'), 'BCSE302L');
    expect(fixCourseCode('BCSE399)'), 'BCSE399J');
    expect(fixCourseCode('8CSE3S5L'), 'BCSE355L');
    expect(fixCourseCode('Database'), isNull);
    expect(fixSlot('Fl'), 'F1');
    expect(fixSlot('|41'), 'L41');
    expect(fixSlot('TAAl'), 'TAA1');
    expect(fixSlot('Ct'), 'C1');
    expect(fixSlot('Q9'), isNull);
    expect(fixRoom('sJT4O3'), 'SJT403');
    expect(fixRoom('SJT311A'), 'SJT311A');
    expect(fixRoom('SCOPE'), isNull);
  });

  test('other pictures and empty ones give nothing, without throwing', () {
    for (final pages in [
      <List<OcrWord>>[],
      [<OcrWord>[]],
      [say('Good morning everyone, class is cancelled today', 100, left: 20)],
      [say('BCSE301L quiz on 18-Nov-2026 in SJT403', 100, left: 20)],
    ]) {
      final r = parseVtopScreenshots(pages);
      expect(r.sessions, isEmpty);
    }
  });
}
