import 'dart:io';

import 'package:backbench/core/db/enums.dart';
import 'package:backbench/core/time/ist.dart';
import 'package:backbench/features/deadlines/domain/nl_deadline_parser.dart';
import 'package:backbench/features/timetable/domain/schedule.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const embedded = 'VL2026270501296'; // BCSE305L
const privacy = 'VL2026270501749'; // BCSE318L

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void main() {
  late List<ClassSlot> slots;
  late tz.TZDateTime now; // Wed 2026-12-16 10:00 IST

  setUpAll(() {
    tzdata.initializeTimeZones();
    final r = parseVtopTimetable(
      File('test/fixtures/timetables/vtop_sample_anon.txt').readAsStringSync(),
    );
    slots = buildClassSlots(sessions: r.sessions, courses: r.courses);
    now = tz.TZDateTime(ist, 2026, 12, 16, 10);
  });

  ParsedDeadline p(String t, {String? ctx, ExamDates? exams}) => parseQuickAdd(
    t,
    now: now,
    classSlots: slots,
    classIdContext: ctx,
    examDates: exams,
  );

  test('fixed now is a Wednesday', () => expect(now.weekday, 3));

  // text, kind, date, minutes
  final table = <(String, DeadlineKind, DateTime?, int?)>[
    ('quiz monday module 3', DeadlineKind.quiz, d(2026, 12, 21), null),
    ('Review 2 on 18 Nov', DeadlineKind.review, d(2027, 11, 18), null),
    ('DA due 18/11 11:59 pm', DeadlineKind.da, d(2027, 11, 18), 23 * 60 + 59),
    ('quiz tmrw 9am', DeadlineKind.quiz, d(2026, 12, 17), 540),
    ('viva next friday', DeadlineKind.lab, d(2026, 12, 25), null),
    ('test in 3 days', DeadlineKind.exam, d(2026, 12, 19), null),
    ('submission 1/12', DeadlineKind.other, d(2027, 12, 1), null),
    (
      'project review this saturday after lunch',
      DeadlineKind.review,
      d(2026, 12, 19),
      840,
    ),
    ('quiz in F1 tomorrow', DeadlineKind.quiz, d(2026, 12, 17), 540),
    ('quiz in F1', DeadlineKind.quiz, d(2026, 12, 21), 540),
    ('lab during L37 tuesday', DeadlineKind.lab, d(2026, 12, 22), 840),
    // today / tomorrow family
    ('quiz today', DeadlineKind.quiz, d(2026, 12, 16), null),
    ('DA tonight', DeadlineKind.da, d(2026, 12, 16), null),
    ('quiz tomorrow', DeadlineKind.quiz, d(2026, 12, 17), null),
    ('quiz tmr', DeadlineKind.quiz, d(2026, 12, 17), null),
    ('quiz day after tomorrow', DeadlineKind.quiz, d(2026, 12, 18), null),
    ('QUIZ TOMORROW', DeadlineKind.quiz, d(2026, 12, 17), null),
    ('Quiz, Tomorrow!', DeadlineKind.quiz, d(2026, 12, 17), null),
    // weekdays: bare / this / next
    ('quiz mon', DeadlineKind.quiz, d(2026, 12, 21), null),
    (
      'quiz wednesday',
      DeadlineKind.quiz,
      d(2026, 12, 23),
      null,
    ), // today excluded
    ('quiz fri', DeadlineKind.quiz, d(2026, 12, 18), null),
    ('quiz thursday', DeadlineKind.quiz, d(2026, 12, 17), null),
    ('quiz sunday', DeadlineKind.quiz, d(2026, 12, 20), null),
    ('quiz this wednesday', DeadlineKind.quiz, d(2026, 12, 16), null),
    (
      'quiz this monday',
      DeadlineKind.quiz,
      d(2026, 12, 21),
      null,
    ), // past -> next
    ('quiz this friday', DeadlineKind.quiz, d(2026, 12, 18), null),
    ('quiz next monday', DeadlineKind.quiz, d(2026, 12, 28), null),
    ('quiz next wednesday', DeadlineKind.quiz, d(2026, 12, 23), null),
    ('quiz next thursday', DeadlineKind.quiz, d(2026, 12, 24), null),
    // in N days / weeks
    ('quiz in 2 weeks', DeadlineKind.quiz, d(2026, 12, 30), null),
    ('quiz in a week', DeadlineKind.quiz, d(2026, 12, 23), null),
    ('quiz in 1 day', DeadlineKind.quiz, d(2026, 12, 17), null),
    ('quiz in 20 days', DeadlineKind.quiz, d(2027, 1, 5), null),
    // explicit dates, R-L2 year rule
    ('18th November quiz', DeadlineKind.quiz, d(2027, 11, 18), null),
    ('quiz Nov 18', DeadlineKind.quiz, d(2027, 11, 18), null),
    ('quiz 18 nov 2026', DeadlineKind.quiz, d(2026, 11, 18), null),
    ('quiz 18-11-2026', DeadlineKind.quiz, d(2026, 11, 18), null),
    ('quiz 18.11.26', DeadlineKind.quiz, d(2026, 11, 18), null),
    ('quiz 18-11', DeadlineKind.quiz, d(2027, 11, 18), null),
    ('presentation 25/12', DeadlineKind.presentation, d(2026, 12, 25), null),
    ('quiz 16/12', DeadlineKind.quiz, d(2026, 12, 16), null), // on/after ref
    ('quiz 15/12', DeadlineKind.quiz, d(2027, 12, 15), null),
    ('quiz 29/2', DeadlineKind.quiz, d(2028, 2, 29), null), // next leap year
    ('quiz 5 jan', DeadlineKind.quiz, d(2027, 1, 5), null),
    ('quiz 1st of Jan', DeadlineKind.quiz, d(2027, 1, 1), null),
    ('quiz December 20', DeadlineKind.quiz, d(2026, 12, 20), null),
    // times
    ('quiz tomorrow 14:00', DeadlineKind.quiz, d(2026, 12, 17), 840),
    ('quiz tomorrow 9:30pm', DeadlineKind.quiz, d(2026, 12, 17), 21 * 60 + 30),
    ('quiz tomorrow noon', DeadlineKind.quiz, d(2026, 12, 17), 720),
    ('quiz tomorrow midnight', DeadlineKind.quiz, d(2026, 12, 17), 1439),
    ('quiz tomorrow morning', DeadlineKind.quiz, d(2026, 12, 17), 540),
    ('quiz tomorrow evening', DeadlineKind.quiz, d(2026, 12, 17), 1080),
    ('quiz tomorrow after lunch', DeadlineKind.quiz, d(2026, 12, 17), 840),
    ('quiz tomorrow 12 am', DeadlineKind.quiz, d(2026, 12, 17), 0),
    ('quiz tomorrow 12 pm', DeadlineKind.quiz, d(2026, 12, 17), 720),
    ('quiz tomorrow at 9 am', DeadlineKind.quiz, d(2026, 12, 17), 540),
    // kinds
    ('ppt friday', DeadlineKind.presentation, d(2026, 12, 18), null),
    ('digital assignment 3 tomorrow', DeadlineKind.da, d(2026, 12, 17), null),
    ('assignment tomorrow', DeadlineKind.da, d(2026, 12, 17), null),
    ('zeroth review monday', DeadlineKind.review, d(2026, 12, 21), null),
    ('lab exam friday', DeadlineKind.lab, d(2026, 12, 18), null),
    ('record submission monday', DeadlineKind.lab, d(2026, 12, 21), null),
    ('CAT-1 on 10 Feb', DeadlineKind.exam, d(2027, 2, 10), null),
    ('FAT 15 Apr', DeadlineKind.exam, d(2027, 4, 15), null),
    ('exam 20 dec', DeadlineKind.exam, d(2026, 12, 20), null),
    // weekday dropped next to a stronger date
    ('quiz tomorrow friday', DeadlineKind.quiz, d(2026, 12, 17), null),
    ('quiz 18 nov monday', DeadlineKind.quiz, d(2027, 11, 18), null),
  ];
  for (final (text, kind, date, mins) in table) {
    test('"$text"', () {
      final r = p(text);
      expect(r.kind, kind, reason: 'kind');
      expect(r.date, date, reason: 'date');
      expect(r.time, mins, reason: 'time');
      expect(r.unresolved, isEmpty, reason: 'unresolved');
    });
  }
  test('table has at least 60 cases', () => expect(table.length >= 60, isTrue));

  group('titles and spans', () {
    test('quiz monday module 3', () {
      final r = p('quiz monday module 3');
      expect(r.title, 'Quiz · module 3');
      expect(r.note, 'module 3');
      expect(r.spans.map((s) => (s.type, s.start, s.end)), [
        (SpanType.kind, 0, 4),
        (SpanType.date, 5, 11),
      ]);
      expect(r.confidence, greaterThan(0.7));
    });
    test('titles keep numbers and casing, drop fillers', () {
      expect(p('Review 2 on 18 Nov').title, 'Review 2');
      expect(p('DA due 18/11 11:59 pm').title, 'DA');
      expect(p('digital assignment 3 tomorrow').title, 'Digital assignment 3');
      expect(p('project review this saturday').title, 'Project review');
      expect(p('quiz tomorrow at 9 am').title, 'Quiz');
      expect(p('quiz tomorrow Unit 5 Graphs').title, 'Quiz · Unit 5 Graphs');
      expect(p('record submission monday').title, 'Record · submission');
      expect(p('submission 1/12').title, 'submission');
    });
    test('time span is reported', () {
      final r = p('quiz tomorrow 9am');
      expect(r.spans.map((s) => s.type), [
        SpanType.kind,
        SpanType.date,
        SpanType.time,
      ]);
    });
  });

  group('VIT phrases', () {
    test('presentation next class (with class context)', () {
      final r = p('presentation next class', ctx: privacy);
      expect(r.kind, DeadlineKind.presentation);
      expect(r.date, d(2026, 12, 17)); // Thu 08:00
      expect(r.time, 480);
      expect(r.unresolved, isEmpty);
    });
    test('next class without any class is unresolved', () {
      final r = p('quiz next class');
      expect(r.date, isNull);
      expect(r.unresolved, ['next class']);
    });
    test('next class uses the class named in the text', () {
      final r = p('embedded quiz next class', ctx: privacy);
      expect(r.inferredClassId, embedded);
      expect(r.date, d(2026, 12, 18)); // Fri 10:00 (Wed 09:00 already over)
      expect(r.time, 600);
    });
    final exams = ExamDates(
      cat1Start: d(2027, 2, 10),
      cat2Start: d(2027, 3, 1),
      fatStart: d(2027, 4, 20),
    );
    test('lab record before CAT-1 with exam dates', () {
      final r = p('lab record before CAT-1', exams: exams);
      expect(r.kind, DeadlineKind.lab);
      expect(r.date, d(2027, 2, 9));
      expect(r.title, 'Lab record');
    });
    test('lab record before CAT-1 without exam dates', () {
      final r = p('lab record before CAT-1');
      expect(r.kind, DeadlineKind.lab);
      expect(r.date, isNull);
      expect(r.unresolved, ['before CAT-1']);
    });
    test('before CAT-2 / FAT', () {
      expect(p('quiz before cat 2', exams: exams).date, d(2027, 2, 28));
      expect(p('assignment before FAT', exams: exams).date, d(2027, 4, 19));
      expect(p('assignment before FAT', exams: exams).kind, DeadlineKind.da);
    });
    test('missing individual exam date stays unresolved', () {
      final r = p(
        'quiz before FAT',
        exams: ExamDates(cat1Start: d(2027, 2, 10)),
      );
      expect(r.date, isNull);
      expect(r.unresolved, ['before FAT']);
    });
  });

  group('subject inference', () {
    test('course code', () {
      final r = p('BCSE318L quiz monday');
      expect(r.inferredClassId, privacy);
      expect(r.title, 'Quiz');
      expect(r.spans.any((s) => s.type == SpanType.subject), isTrue);
    });
    test('unique title word', () {
      expect(p('quiz privacy tomorrow').inferredClassId, privacy);
      expect(p('quiz embedded friday').inferredClassId, embedded);
    });
    test('ambiguous word is not inferred and stays in the title', () {
      final r = p('quiz security tomorrow');
      expect(r.inferredClassId, isNull);
      expect(r.title, 'Quiz · security');
    });
    test('conflicting subjects are not inferred', () {
      expect(p('privacy embedded quiz').inferredClassId, isNull);
    });
    test('no slots -> nothing inferred', () {
      final r = parseQuickAdd('BCSE318L quiz monday', now: now);
      expect(r.inferredClassId, isNull);
      expect(r.date, d(2026, 12, 21));
    });
  });

  group('robustness', () {
    test('garbage input does not throw', () {
      for (final g in [
        'asdf qwer',
        '',
        '   ',
        '!!!???',
        '31/4 quiz',
        '99/99',
      ]) {
        final r = p(g);
        expect(r.date, isNull, reason: g);
        if (g != '31/4 quiz') expect(r.kind, DeadlineKind.other, reason: g);
        expect(r.confidence, lessThanOrEqualTo(0.3), reason: g);
      }
      expect(p('asdf qwer').unresolved, ['asdf qwer']);
      expect(p('').title, 'Deadline');
    });
    test('invalid calendar dates are ignored', () {
      final r = p('quiz 31/4');
      expect(r.date, isNull);
      expect(r.kind, DeadlineKind.quiz);
    });
    test('second date is reported, first wins', () {
      final r = p('quiz 18 nov 19 nov');
      expect(r.date, d(2027, 11, 18));
      expect(r.unresolved, ['19 nov']);
    });
    test('works with a plain (non-tz) DateTime now', () {
      final r = parseQuickAdd('quiz tomorrow', now: DateTime(2026, 12, 16, 10));
      expect(r.date, d(2026, 12, 17));
    });
    test('confidence ordering', () {
      expect(
        p('quiz tomorrow 9am').confidence,
        greaterThan(p('quiz').confidence),
      );
      expect(p('quiz').confidence, greaterThan(p('xyz').confidence));
    });
  });
}
