import 'dart:io';

import 'package:backbench/core/db/enums.dart';
import 'package:backbench/core/time/ist.dart';
import 'package:backbench/features/deadlines/domain/date_extractor.dart';
import 'package:backbench/features/deadlines/domain/nl_deadline_parser.dart';
import 'package:backbench/features/timetable/domain/schedule.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void main() {
  late List<ClassSlot> slots;
  late tz.TZDateTime nov10; // Tue
  setUpAll(() {
    tzdata.initializeTimeZones();
    final r = parseVtopTimetable(
      File('test/fixtures/timetables/vtop_sample_anon.txt').readAsStringSync(),
    );
    slots = buildClassSlots(sessions: r.sessions, courses: r.courses);
    nov10 = tz.TZDateTime(ist, 2026, 11, 10, 10);
  });

  List<DeadlineSuggestion> ex(String t, {DateTime? at, ExamDates? exams}) =>
      extractDeadlines(
        t,
        takenAt: at ?? nov10,
        classSlots: slots,
        examDates: exams,
      );

  test('P4: code, quiz, same-year date (R-L2)', () {
    final r = ex('BCSE318L Data Privacy – Quiz 2 on 18 Nov, Module 3–4');
    expect(r, hasLength(1));
    expect(r.single.kind, DeadlineKind.quiz);
    expect(r.single.date, d(2026, 11, 18));
    expect(r.single.courseCode, 'BCSE318L');
    expect(r.single.classId, 'VL2026270501749');
    expect(r.single.title.length, lessThanOrEqualTo(60));
    expect(r.single.lineIndex, 0);
  });

  test('P6-like CAT schedule: 4 dates -> 4 suggestions', () {
    final r = ex('''
Continuous Assessment Test Schedule
CAT-1: 20 Nov (Fri)
CAT-2: 15/01/2027
FAT: 12 Mar 2027
Lab exam: 20-03-2027
''');
    expect(r.map((s) => s.kind), [
      DeadlineKind.exam,
      DeadlineKind.exam,
      DeadlineKind.exam,
      DeadlineKind.lab,
    ]);
    expect(r.map((s) => s.date), [
      d(2026, 11, 20),
      d(2027, 1, 15),
      d(2027, 3, 12),
      d(2027, 3, 20),
    ]);
    expect(r.map((s) => s.lineIndex), [1, 2, 3, 4]);
  });

  test('quiz tomorrow taken a week ago is returned but flagged past', () {
    final taken = tz.TZDateTime(ist, 2026, 12, 9, 11);
    final now = tz.TZDateTime(ist, 2026, 12, 16, 10);
    final r = ex('Quiz tomorrow in class', at: taken);
    expect(r, hasLength(1));
    expect(r.single.date, d(2026, 12, 10));
    expect(r.single.isPast(now), isTrue);
    expect(r.single.isPast(taken), isFalse);
  });

  test('relative "next class" with the code on the line', () {
    final r = ex('BCSE318L quiz next class'); // Tue 10 Nov -> Thu 12 Nov 08:00
    expect(r.single.date, d(2026, 11, 12));
    expect(r.single.minutes, 480);
    expect(r.single.classId, 'VL2026270501749');
  });

  test('dates without an event word give nothing', () {
    expect(ex('18 Nov Data Privacy'), isEmpty);
    expect(ex('Meeting on 18/11\nBring laptop'), isEmpty);
    expect(ex(''), isEmpty);
  });

  test('event word on the next line counts (R-L4)', () {
    final r = ex('18 Nov\nQuiz 2 for Module 3');
    expect(r.single.kind, DeadlineKind.quiz);
    expect(r.single.date, d(2026, 11, 18));
    expect(r.single.title, '18 Nov');
  });

  test('event word two lines away does not count', () {
    expect(ex('18 Nov\nfoo\nQuiz 2'), isEmpty);
  });

  test('hyphenated module range is not a date', () {
    expect(ex('Quiz on Module 3-4'), isEmpty);
    expect(ex('Quiz 2 Module 3-4 on 18/11').single.date, d(2026, 11, 18));
  });

  test('dates before taken_at are skipped', () {
    expect(ex('Quiz 3 on 01/10/2026'), isEmpty);
  });

  test('dedupes identical (date, kind)', () {
    final r = ex('Quiz 2 on 18 Nov\nQuiz 2 on 18/11');
    expect(r, hasLength(1));
  });

  test('kinds from event words', () {
    expect(ex('DA 1 due 20 Nov').single.kind, DeadlineKind.da);
    expect(ex('Presentation on 20 Nov').single.kind, DeadlineKind.presentation);
    expect(ex('Review 2 on 20 Nov').single.kind, DeadlineKind.review);
    expect(ex('Viva on 20 Nov').single.kind, DeadlineKind.lab);
    expect(ex('Submission deadline 20 Nov').single.kind, DeadlineKind.other);
  });

  test('time on the line is kept; title trimmed to 60 chars', () {
    final long = 'Quiz on 18 Nov 9 am ${'x' * 80}';
    final r = ex(long).single;
    expect(r.minutes, 540);
    expect(r.title.length, lessThanOrEqualTo(60));
  });

  test('code from the nearest earlier line', () {
    final r = ex('BCSE305L Embedded Systems\nQuiz 1 on 18 Nov');
    expect(r.single.courseCode, 'BCSE305L');
  });

  test('exam dates make "before CAT-1" extractable', () {
    final r = ex(
      'Record submission before CAT-1',
      exams: ExamDates(cat1Start: d(2027, 2, 10)),
    );
    expect(r.single.date, d(2027, 2, 9));
    expect(r.single.kind, DeadlineKind.lab);
  });

  test('subject named by title only (seen on device)', () {
    final r = ex('Data privacy quiz 1 on 23rd dec');
    expect(r, hasLength(1));
    expect(r.single.kind, DeadlineKind.quiz);
    expect(r.single.date, d(2026, 12, 23));
    expect(r.single.courseCode, isNull);
    expect(r.single.classId, 'VL2026270501749');
  });

  test('no subject in the text gives no class', () {
    final r = ex('Quiz 1 on 23rd dec');
    expect(r, hasLength(1));
    expect(r.single.classId, isNull);
  });
}
