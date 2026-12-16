import 'dart:io';

import 'package:backbench/core/time/ist.dart';
import 'package:backbench/features/ingestion/assign/time_assigner.dart';
import 'package:backbench/features/timetable/domain/schedule.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  late List<ClassSlot> slots;
  late Map<String, String> idByCode;

  setUpAll(() {
    tzdata.initializeTimeZones();
    final r = parseVtopTimetable(
      File('test/fixtures/timetables/vtop_sample.txt').readAsStringSync(),
    );
    slots = buildClassSlots(sessions: r.sessions, courses: r.courses);
    idByCode = {for (final c in r.courses) c.code: c.classId!};
  });

  // 2026-12-14 is a Monday. Returns the UTC instant for an IST wall time.
  DateTime istTime(int day, int h, int m, [int s = 0]) =>
      tz.TZDateTime(ist, 2026, 12, day, h, m, s).toUtc();

  TimeAssignment at(int day, int h, int m, [int s = 0]) =>
      assignByTime(istTime(day, h, m, s), slots);

  test('Monday 08:20 -> BCSE305L auto 0.9', () {
    final a = at(14, 8, 20);
    expect(a.status, TimeStatus.auto);
    expect(a.classId, idByCode['BCSE305L']);
    expect(a.suggestedClassId, isNull);
    expect(a.confidence, 0.9);
    expect(a.matchedSession!.courseCode, 'BCSE305L');
  });

  test('boundaries: exactly start and end are inside', () {
    expect(at(14, 8, 0).status, TimeStatus.auto);
    expect(at(14, 8, 50).status, TimeStatus.auto);
    expect(at(14, 8, 50, 30).status, TimeStatus.inbox);
  });

  test(
    '08:55 between two classes: inbox, tie goes to the class that ended',
    () {
      final a = at(14, 8, 55);
      expect(a.status, TimeStatus.inbox);
      expect(a.classId, isNull);
      expect(a.confidence, 0.6);
      expect(a.suggestedClassId, idByCode['BCSE305L']);
    },
  );

  test('08:57 is nearer the next class (starts 09:00)', () {
    final a = at(14, 8, 57);
    expect(a.status, TimeStatus.inbox);
    expect(a.suggestedClassId, idByCode['BCSE301L']);
  });

  test('08:52 is nearer the class that just ended', () {
    expect(at(14, 8, 52).suggestedClassId, idByCode['BCSE305L']);
  });

  test('07:52 -> inbox suggesting the first class', () {
    final a = at(14, 7, 52);
    expect(a.status, TimeStatus.inbox);
    expect(a.suggestedClassId, idByCode['BCSE305L']);
    expect(a.confidence, 0.6);
  });

  test('07:40 (more than 10 min before) -> none', () {
    final a = at(14, 7, 40);
    expect(a.status, TimeStatus.none);
    expect(a.classId, isNull);
    expect(a.suggestedClassId, isNull);
    expect(a.matchedSession, isNull);
  });

  test('after-buffer: 15 min after end is in, 16 is out', () {
    // 12:00-12:50 BCSE309L; nothing else near 13:05.
    expect(at(14, 13, 5).status, TimeStatus.inbox);
    expect(at(14, 13, 5).suggestedClassId, idByCode['BCSE309L']);
    expect(at(14, 13, 6).status, TimeStatus.none);
  });

  test('Sunday -> none', () {
    expect(at(20, 8, 20).status, TimeStatus.none);
  });

  test('merged lab block: photo mid-block (14:52) is inside', () {
    final lab = slots.firstWhere(
      (s) => s.slotLabel.contains('+') && s.kind == 'LO',
    );
    final mid = (lab.startMin + lab.endMin) ~/ 2;
    // Find a minute inside the merged block but in the gap between periods.
    final day = 14 + (lab.weekday - 1);
    final a = at(day, mid ~/ 60, mid % 60);
    expect(a.status, TimeStatus.auto);
    expect(a.classId, lab.classId);
    // The 1-minute seam between L37 14:50 and L38 14:51 is inside the block.
    final seam = slots.firstWhere((s) => s.slotLabel == 'L37+L38');
    final m = seam.startMin + 52;
    expect(at(14 + seam.weekday - 1, m ~/ 60, m % 60).classId, seam.classId);
  });

  test('timezone: UTC input near midnight uses the IST weekday', () {
    // Sun 2026-12-13 20:00 UTC == Mon 2026-12-14 01:30 IST (no class) but
    // 02:50 UTC == 08:20 IST Monday.
    expect(
      assignByTime(DateTime.utc(2026, 12, 14, 2, 50), slots).classId,
      idByCode['BCSE305L'],
    );
    // Monday 18:30 UTC == Tuesday 00:00 IST -> Tuesday, not Monday.
    final late = assignByTime(DateTime.utc(2026, 12, 14, 18, 30), slots);
    expect(late.status, TimeStatus.none);
    // 08:20 IST on Monday expressed as Sunday UTC would be wrong: 2:50 UTC
    // on Sunday is Sunday IST 08:20 -> none.
    expect(
      assignByTime(DateTime.utc(2026, 12, 13, 2, 50), slots).status,
      TimeStatus.none,
    );
  });

  test('blocks without a classId are ignored', () {
    final noId = [
      for (final s in slots)
        ClassSlot(
          courseCode: s.courseCode,
          title: s.title,
          kind: s.kind,
          weekday: s.weekday,
          startMin: s.startMin,
          endMin: s.endMin,
          slotLabel: s.slotLabel,
        ),
    ];
    expect(assignByTime(istTime(14, 8, 20), noId).status, TimeStatus.none);
  });
}
