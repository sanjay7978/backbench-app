import 'dart:io';

import 'package:backbench/features/timetable/domain/vit_slots.dart';
import 'package:backbench/features/timetable/parser/models.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
      .readAsStringSync();

  test(
    'the sample courses rebuild exactly its 29 classes from their slots',
    () {
      final sample = parseVtopTimetable(raw);
      final rebuilt = [
        for (final c in sample.courses) ...sessionsForSlots(c, c.slots),
      ];
      String key(ParsedSession s) =>
          '${s.weekday} ${s.startMin}-${s.endMin} ${s.slot} ${s.courseCode} '
          '${s.kind} ${s.venue} ${s.classId}';
      expect(rebuilt, hasLength(29));
      expect(rebuilt.map(key).toSet(), sample.sessions.map(key).toSet());
    },
  );

  test('every slot name and time of the VTOP grid is in the table', () {
    // Reads the empty cells too, which the parser skips.
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    int? min(String s) {
      final m = RegExp(r'^(\d\d):(\d\d)$').firstMatch(s);
      return m == null ? null : int.parse(m[1]!) * 60 + int.parse(m[2]!);
    }

    final rows = [
      for (final l in raw.split('\n'))
        if (l.contains('\t')) [for (final c in l.split('\t')) c.trim()],
    ];
    final starts = <String, List<String>>{}, ends = <String, List<String>>{};
    final grid = <String, Set<String>>{};
    var day = 0;
    for (final (i, r) in rows.indexed) {
      if (r[1] == 'Start') {
        starts[r[0]] = r.sublist(2);
        ends[r[0]] = rows[i + 1].sublist(1);
        continue;
      }
      if (days.contains(r[0])) day = days.indexOf(r[0]) + 1;
      if (r[0] != 'LAB' && !days.contains(r[0])) continue;
      final kind = r[0] == 'LAB' ? 'LAB' : 'THEORY';
      final cells = r.sublist(kind == 'LAB' ? 1 : 2);
      for (final (col, cell) in cells.indexed) {
        final name = cell.split('-').first;
        if (!RegExp(r'^[A-Z]+\d+$').hasMatch(name)) continue;
        final s = min(starts[kind]![col]), e = min(ends[kind]![col]);
        if (s != null && e != null) (grid[name] ??= {}).add('$day $s $e');
      }
    }
    expect(grid, isNotEmpty);
    expect({
      for (final e in vitSlots.entries)
        e.key: {
          for (final t in e.value) '${t.weekday} ${t.startMin} ${t.endMin}',
        },
    }, grid);
  });

  test('parseSlots reads the usual ways to write slots', () {
    for (final s in ['F1+TF1', 'f1, tf1', ' F1 TF1 ', 'F1+TF1+F1']) {
      expect(parseSlots(s), ['F1', 'TF1'], reason: s);
    }
    expect(parseSlots('NIL'), isEmpty);
    expect(parseSlots(''), isEmpty);
    expect(unknownSlots(['F1', 'L99', 'Q7']), ['L99', 'Q7']);
  });
}
