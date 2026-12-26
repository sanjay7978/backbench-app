import 'dart:io';

import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sample = File('test/fixtures/timetables/vtop_sample_anon.txt')
      .readAsStringSync()
      .replaceAll('\r\n', '\n');
  final base = parseVtopTimetable(sample);
  final lines = sample.split('\n');
  final gridStart = lines.indexWhere((l) => l.startsWith('THEORY\tStart'));

  test('CRLF and lone CR give the same result', () {
    expect(parseVtopTimetable(sample.replaceAll('\n', '\r\n')), base);
    expect(parseVtopTimetable(sample.replaceAll('\n', '\r')), base);
  });

  test('NBSP and extra spaces', () {
    final messy = sample
        .split('\n')
        .map((l) => l.contains('\t') ? l : '  ${l.replaceAll(' ', '  ')}  ')
        .join('\n');
    final r = parseVtopTimetable(messy);
    expect(r.courses.length, 11);
    expect(r.sessions.length, 29);
    expect(r.courses.first.title, 'Software Engineering');
  });

  test('no blank lines at all', () {
    final r = parseVtopTimetable(
      lines.where((l) => l.trim().isNotEmpty).join('\n'),
    );
    expect(r.courses, base.courses);
    expect(r.sessions, base.sessions);
  });

  test('semester start: none without date-only lines', () {
    final r = parseVtopTimetable(lines.skip(gridStart).join('\n'));
    expect(r.semesterStart, isNull);
  });

  test('semester start: earliest date-only line, ignores date-times', () {
    final r = parseVtopTimetable(
      '${lines.join('\n')}\n05-Jan-2026\n01-Dec-2025 10:00\n31-Feb-2025',
    );
    expect(r.semesterStart, DateTime(2026, 1, 5));
  });

  test('course list only', () {
    final r = parseVtopTimetable(lines.take(gridStart).join('\n'));
    expect(r.courses, base.courses);
    expect(r.sessions, isEmpty);
    expect(r.warnings, contains('Timetable grid not found'));
  });

  test('grid only synthesizes courses', () {
    final r = parseVtopTimetable(lines.skip(gridStart).join('\n'));
    final codes = base.sessions.map((s) => s.courseCode).toSet();
    expect(r.courses.map((c) => c.code).toSet(), codes);
    expect(r.courses.length, codes.length);
    expect(r.sessions.length, 29);
    expect(r.courses.first.title, 'Unknown');
    expect(r.courses.first.classId, isNull);
    expect(r.sessions.first.classId, isNull);
    expect(
      r.warnings,
      contains('Course list not found; course details need review'),
    );
  });

  test('missing venue line gives null venue + warning, rest intact', () {
    final i = lines.indexWhere((l) => l.trim() == 'SJT603');
    final r = parseVtopTimetable(([...lines]..removeAt(i)).join('\n'));
    final c = r.courses.first;
    expect(c.code, 'BCSE301L');
    expect(c.venue, isNull);
    expect(c.slots, ['F1', 'TF1']);
    expect(c.faculty, 'ARAVIN S M');
    expect(c.school, 'SCOPE');
    expect(
      r.warnings.any((w) => w.contains('BCSE301L') && w.contains('venue')),
      isTrue,
    );
    expect(r.courses.length, 11);
    expect(r.courses[1].classId, base.courses[1].classId);
  });

  test('empty and garbage input never throw', () {
    for (final s in [
      '',
      '   \n\t\n',
      'hello world\nfoo\tbar',
      '\u0000�',
      'THEORY\tStart',
    ]) {
      final r = parseVtopTimetable(s);
      expect(r.courses, isEmpty);
      expect(r.sessions, isEmpty);
      expect(r.warnings, isNotEmpty);
    }
  });

  test('NIL slot and room: no classes, nothing missing, fields in place', () {
    final r = parseVtopTimetable('''
11
General (Semester)
BCSE399J - Summer Industrial Internship
( Project )
0 0 0 0 1.0
Projects and Internship
Regular
VL2026270500123
NIL -
NIL
TEACHER ONE -
ACAD
01-Nov-2026 12:04
02-Nov-2026
''');
    final c = r.courses.single;
    expect(c.slots, isEmpty);
    expect(c.venue, isNull);
    expect(c.faculty, 'TEACHER ONE');
    expect(c.school, 'ACAD');
    expect(r.warnings, ['Timetable grid not found']);
  });
}
