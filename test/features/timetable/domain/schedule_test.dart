import 'dart:io';

import 'package:backbench/core/time/ist.dart';
import 'package:backbench/features/timetable/domain/schedule.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  late Schedule schedule;

  setUpAll(() {
    tzdata.initializeTimeZones();
    final r = parseVtopTimetable(
      File('test/fixtures/timetables/vtop_sample_anon.txt').readAsStringSync(),
    );
    schedule = Schedule(
      buildClassSlots(sessions: r.sessions, courses: r.courses),
    );
  });

  // 2026-12-14 is a Monday. Days: 14 Mon .. 18 Fri, 19 Sat, 20 Sun.
  tz.TZDateTime at(int day, int h, int m) =>
      tz.TZDateTime(ist, 2026, 12, day, h, m);

  test('before the first class: next is 08:00 BCSE305L, same day', () {
    final n = schedule.nextSlot(at(14, 7, 30))!;
    expect(n.slot.courseCode, 'BCSE305L');
    expect(n.slot.startMin, 8 * 60);
    expect(n.daysAhead, 0);
    expect(n.slot.title, isNot('BCSE305L')); // title joined from courses
    expect(n.slot.faculty, isNotNull);
    expect(describeNext(n, at(14, 7, 30)), 'in 30 min');
  });

  test('R-D2.6 a class cancelled today is skipped as next class', () {
    final first = schedule.nextSlot(at(14, 7, 30))!.slot;
    final n = schedule.nextSlot(
      at(14, 7, 30),
      cancelledToday: {first.classId!},
    )!;
    expect(n.slot.classId, isNot(first.classId));
    expect(n.daysAhead, 0);
    // Still listed in today's slots (Home shows it struck through).
    expect(schedule.todaySlots(at(14, 7, 30)), contains(first));
  });

  test('during a class', () {
    final now = at(14, 9, 20); // BCSE301L 09:00-09:50
    final today = schedule.todaySlots(now);
    expect(today.length, 5);
    expect(schedule.status(today[0], now), SlotStatus.done);
    expect(schedule.status(today[1], now), SlotStatus.now);
    expect(schedule.status(today[2], now), SlotStatus.upcoming);
    expect(schedule.nextSlot(now)!.slot.courseCode, 'BCSE318L');
  });

  test('between classes', () {
    final n = schedule.nextSlot(at(14, 11, 0))!;
    expect(n.slot.courseCode, 'BCSE309L'); // 12:00
    expect(describeNext(n, at(14, 11, 0)), 'in 1 h');
  });

  test('after the last class: next is tomorrow first class', () {
    final now = at(14, 16, 0);
    final n = schedule.nextSlot(now)!;
    expect(n.daysAhead, 1);
    expect(n.slot.weekday, 2);
    expect(n.slot.courseCode, 'BCSE319L');
    expect(describeNext(n, now), 'Tomorrow 08:00');
  });

  test('weekend has no classes; next is Monday', () {
    for (final day in [19, 20]) {
      final now = at(day, 10, 0);
      expect(schedule.todaySlots(now), isEmpty);
      final n = schedule.nextSlot(now)!;
      expect(n.slot.weekday, 1);
      expect(n.slot.courseCode, 'BCSE305L');
    }
    // Saturday: Monday is 2 days away, so the day name is shown.
    final sat = at(19, 10, 0);
    expect(describeNext(schedule.nextSlot(sat)!, sat), 'Mon 08:00');
    // Sunday: Monday is tomorrow.
    final sun = at(20, 10, 0);
    expect(describeNext(schedule.nextSlot(sun)!, sun), 'Tomorrow 08:00');
  });

  test('adjacent lab periods merge into one slot', () {
    final tue = schedule.todaySlots(at(15, 7, 0));
    final lab = tue.where((s) => s.courseCode == 'BCSE309P').toList();
    expect(lab.length, 1);
    expect(lab.single.startMin, 14 * 60);
    expect(lab.single.endMin, 15 * 60 + 40);
    expect(lab.single.slotLabel, 'L37+L38');
    expect(lab.single.timeRange, '14:00–15:40');
  });

  test('empty schedule has no next class', () {
    expect(Schedule(const []).nextSlot(at(14, 8, 0)), isNull);
  });

  test('next class skips non-instructional days (holiday on Tuesday)', () {
    final now = at(14, 16, 0); // Monday after the last class
    final n = schedule.nextSlot(
      now,
      isInstructional: (d) => d.weekday < 6 && d.day != 15,
    )!;
    expect(n.daysAhead, 2);
    expect(n.slot.weekday, 3);
  });

  test('a holiday today hides today\'s remaining classes', () {
    final n = schedule.nextSlot(
      at(14, 7, 30),
      isInstructional: (d) => d.day != 14 && d.weekday < 6,
    )!;
    expect(n.daysAhead, 1);
  });

  test('Saturday timetable rows are never applied by default', () {
    final sat = ClassSlot(
      courseCode: 'X',
      title: 'X',
      kind: 'TH',
      weekday: 6,
      startMin: 480,
      endMin: 530,
      slotLabel: 'A1',
    );
    final s = Schedule([sat]);
    expect(s.nextSlot(at(14, 7, 0)), isNull);
  });

  test('after a long break the label carries the date', () {
    // Winter vacation: no classes until Monday 4 Jan 2027.
    final now = DateTime(2026, 12, 21, 15, 0); // Monday
    final n = schedule.nextSlot(
      now,
      isInstructional: (d) =>
          d.weekday < 6 && !d.isBefore(DateTime(2027, 1, 4)),
    )!;
    expect(n.daysAhead, 14);
    expect(n.slot.weekday, 1);
    expect(describeNext(n, now), 'Mon 4 Jan · 08:00');
  });
}
