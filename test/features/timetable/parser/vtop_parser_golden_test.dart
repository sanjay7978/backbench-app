import 'dart:convert';
import 'dart:io';

import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:flutter_test/flutter_test.dart';

int _min(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

void main() {
  final dir = Directory('test/fixtures/timetables');
  final txts = dir.listSync().whereType<File>().where(
    (f) =>
        f.path.endsWith('.txt') &&
        File(f.path.replaceAll(RegExp(r'\.txt$'), '.expected.json'))
            .existsSync(),
  );

  for (final txt in txts) {
    final name = txt.uri.pathSegments.last;
    test('golden: $name', () {
      final expected = jsonDecode(
        File(txt.path.replaceAll(RegExp(r'\.txt$'), '.expected.json'))
            .readAsStringSync(),
      ) as Map<String, dynamic>;
      final r = parseVtopTimetable(txt.readAsStringSync());

      final ec = expected['courses'] as List;
      final es = expected['sessions'] as List;
      expect(r.courses.length, ec.length);
      expect(r.sessions.length, es.length);
      for (var i = 0; i < ec.length; i++) {
        final e = ec[i] as Map<String, dynamic>, c = r.courses[i];
        expect(c.code, e['code']);
        expect(c.title, e['title']);
        expect(c.type, e['type']);
        expect(c.classId, e['class_id']);
        expect(c.slots, List<String>.from(e['slots'] as List));
        expect(c.venue, e['venue']);
        expect(c.faculty, e['faculty']);
        expect(c.school, e['school']);
      }
      const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
      for (var i = 0; i < es.length; i++) {
        final e = es[i] as Map<String, dynamic>, s = r.sessions[i];
        expect(s.weekday, days.indexOf(e['day'] as String) + 1, reason: '#$i');
        expect(s.startMin, _min(e['start'] as String));
        expect(s.endMin, _min(e['end'] as String));
        expect(s.slot, e['slot']);
        expect(s.courseCode, e['code']);
        expect(s.kind, e['kind']);
        expect(s.venue, e['venue']);
      }
      expect(r.warnings, isEmpty);
    });
  }

  test('sample: 11 courses, 29 sessions, semester name', () {
    final r = parseVtopTimetable(
      File('test/fixtures/timetables/vtop_sample_anon.txt').readAsStringSync(),
    );
    expect(r.courses.length, 11);
    expect(r.sessions.length, 29);
    expect(r.semesterName, 'Winter Semester 2026-27');
    expect(r.semesterStart, DateTime(2026, 11, 2));
    expect(r.warnings, isEmpty);
    expect(r.sessions.every((s) => s.classId != null), isTrue);
  });
}
