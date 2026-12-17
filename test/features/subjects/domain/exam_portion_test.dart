import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/subjects/domain/exam_portion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

// CAT-1: 10-14 Feb, CAT-2: 10-14 Apr, FAT: 20 May-5 Jun (2027).
final full = ExamSchedule(
  cat1: ExamSpan(DateTime(2027, 2, 10), DateTime(2027, 2, 14)),
  cat2: ExamSpan(DateTime(2027, 4, 10), DateTime(2027, 4, 14)),
  fat: ExamSpan(DateTime(2027, 5, 20), DateTime(2027, 6, 5)),
);
final onlyCat1 = ExamSchedule(
  cat1: ExamSpan(DateTime(2027, 2, 10), DateTime(2027, 2, 14)),
);
final onlyCat2 = ExamSchedule(
  cat2: ExamSpan(DateTime(2027, 4, 10), DateTime(2027, 4, 14)),
);

/// An IST wall-clock time as the instant the DB stores.
DateTime ist(int m, int d, [int h = 12, int min = 0]) =>
    tz.TZDateTime(tz.getLocation('Asia/Kolkata'), 2027, m, d, h, min).toUtc();

void main() {
  // Cases are built while groups are declared, so init eagerly.
  tzdata.initializeTimeZones();

  group('portionOf (R-K1..R-K3, R-K6)', () {
    // [label, instant, schedule, expected]
    final cases = <(String, DateTime?, ExamSchedule, Portion?)>[
      ('R-K1 well before CAT-1', ist(1, 5), full, Portion.cat1),
      ('R-K1 day before CAT-1', ist(2, 9, 23, 59), full, Portion.cat1),
      ('R-K1 CAT-1 first day', ist(2, 10, 0, 0), full, Portion.cat1),
      (
        'R-K1 CAT-1 last day, late evening',
        ist(2, 14, 23, 59),
        full,
        Portion.cat1,
      ),
      ('R-K2 day after CAT-1', ist(2, 15, 0, 0), full, Portion.cat2),
      ('R-K2 mid portion', ist(3, 20), full, Portion.cat2),
      ('R-K2 day before CAT-2', ist(4, 9, 23, 59), full, Portion.cat2),
      ('R-K2 CAT-2 first day', ist(4, 10), full, Portion.cat2),
      ('R-K2 CAT-2 last day', ist(4, 14, 23, 59), full, Portion.cat2),
      ('R-K3 day after CAT-2', ist(4, 15, 0, 0), full, Portion.postCat2),
      ('R-K3 during FAT', ist(5, 25), full, Portion.postCat2),
      ('no takenAt', null, full, null),
      ('R-K6 no exam dates', ist(2, 1), ExamSchedule.empty, null),
      ('CAT-1 only: before', ist(2, 1), onlyCat1, Portion.cat1),
      (
        'CAT-1 only: after is CAT-2 (open ended)',
        ist(9, 1),
        onlyCat1,
        Portion.cat2,
      ),
      ('R-K6 CAT-2 only: no portions', ist(2, 1), onlyCat2, null),
    ];
    for (final c in cases) {
      test(c.$1, () => expect(portionOf(c.$2, c.$3), c.$4));
    }

    test('uses the IST day, not the UTC day', () {
      // 14 Feb 23:30 IST is still 14 Feb in UTC+5:30 (18:00 UTC): CAT-1.
      expect(portionOf(ist(2, 14, 23, 30), full), Portion.cat1);
      // 15 Feb 00:30 IST is 14 Feb 19:00 UTC; must count as 15 Feb: CAT-2.
      expect(portionOf(ist(2, 15, 0, 30), full), Portion.cat2);
    });
  });

  group('inView (R-K4, R-K5)', () {
    ({DateTime? takenAt, DocType? docType}) item(DateTime? t, [DocType? d]) =>
        (takenAt: t, docType: d);

    test('All and FAT show everything (R-K4)', () {
      for (final v in [ExamView.all, ExamView.fat]) {
        expect(inView(item(ist(2, 1)), v, full), isTrue);
        expect(inView(item(ist(3, 1)), v, full), isTrue);
        expect(inView(item(ist(5, 1)), v, full), isTrue);
        expect(inView(item(null), v, full), isTrue);
        expect(inView(item(ist(2, 1)), v, ExamSchedule.empty), isTrue);
      }
    });

    test('CAT-1 view: only the CAT-1 portion', () {
      expect(inView(item(ist(2, 1)), ExamView.cat1, full), isTrue);
      expect(inView(item(ist(2, 14)), ExamView.cat1, full), isTrue);
      expect(inView(item(ist(2, 15)), ExamView.cat1, full), isFalse);
      expect(inView(item(ist(5, 1)), ExamView.cat1, full), isFalse);
    });

    test('CAT-2 view: only the CAT-2 portion', () {
      expect(inView(item(ist(2, 14)), ExamView.cat2, full), isFalse);
      expect(inView(item(ist(2, 15)), ExamView.cat2, full), isTrue);
      expect(inView(item(ist(4, 14)), ExamView.cat2, full), isTrue);
      expect(inView(item(ist(4, 15)), ExamView.cat2, full), isFalse);
    });

    test('items without a time show only in All and FAT', () {
      expect(inView(item(null), ExamView.cat1, full), isFalse);
      expect(inView(item(null), ExamView.cat2, full), isFalse);
    });

    test('R-K6 without exam dates, CAT views hold nothing dated', () {
      expect(
        inView(item(ist(2, 1)), ExamView.cat1, ExamSchedule.empty),
        isFalse,
      );
    });

    test('R-K5 syllabus and rubric are pinned to every view', () {
      for (final d in [DocType.syllabus, DocType.rubric]) {
        for (final t in [ist(2, 1), ist(3, 1), ist(5, 1), null]) {
          for (final v in ExamView.values) {
            expect(inView(item(t, d), v, full), isTrue, reason: '$d $t $v');
          }
        }
        expect(
          inView(item(ist(5, 1), d), ExamView.cat1, ExamSchedule.empty),
          isTrue,
        );
      }
    });

    test('other doc types are not pinned', () {
      expect(
        inView(item(ist(5, 1), DocType.importantTopics), ExamView.cat1, full),
        isFalse,
      );
      expect(
        inView(item(ist(2, 1), DocType.board), ExamView.cat2, full),
        isFalse,
      );
    });
  });

  group('deadlineInView', () {
    test('CAT-1 view: due up to the end of CAT-1', () {
      expect(
        deadlineInView(DateTime(2027, 2, 14, 23), ExamView.cat1, full),
        isTrue,
      );
      expect(
        deadlineInView(DateTime(2027, 2, 15), ExamView.cat1, full),
        isFalse,
      );
    });
    test('CAT-2 view: after CAT-1 up to the end of CAT-2', () {
      expect(
        deadlineInView(DateTime(2027, 2, 14), ExamView.cat2, full),
        isFalse,
      );
      expect(
        deadlineInView(DateTime(2027, 2, 15), ExamView.cat2, full),
        isTrue,
      );
      expect(
        deadlineInView(DateTime(2027, 4, 14), ExamView.cat2, full),
        isTrue,
      );
      expect(
        deadlineInView(DateTime(2027, 4, 15), ExamView.cat2, full),
        isFalse,
      );
    });
    test('All, FAT and no exam dates show everything', () {
      expect(deadlineInView(DateTime(2027, 5, 1), ExamView.all, full), isTrue);
      expect(deadlineInView(DateTime(2027, 5, 1), ExamView.fat, full), isTrue);
      expect(
        deadlineInView(DateTime(2027, 5, 1), ExamView.cat1, ExamSchedule.empty),
        isTrue,
      );
    });
  });

  group('defaultView / nextExam', () {
    test('within 21 days of CAT-1 -> CAT-1', () {
      expect(defaultView(full, DateTime(2027, 1, 20)), ExamView.cat1);
      expect(defaultView(full, DateTime(2027, 1, 20)), ExamView.cat1);
    });
    test('exactly 21 days before is in, 22 is out', () {
      expect(defaultView(full, DateTime(2027, 1, 20)), ExamView.cat1); // 21 d
      expect(defaultView(full, DateTime(2027, 1, 19)), ExamView.all); // 22 d
    });
    test('after CAT-1 starts the next exam is CAT-2', () {
      expect(defaultView(full, DateTime(2027, 3, 25)), ExamView.cat2);
      expect(defaultView(full, DateTime(2027, 3, 1)), ExamView.all);
    });
    test('FAT soon -> FAT; nothing ahead -> All; no dates -> All', () {
      expect(defaultView(full, DateTime(2027, 5, 10)), ExamView.fat);
      expect(defaultView(full, DateTime(2027, 7, 1)), ExamView.all);
      expect(
        defaultView(ExamSchedule.empty, DateTime(2027, 2, 1)),
        ExamView.all,
      );
    });
    test('an exam starting today still counts', () {
      expect(full.nextExam(DateTime(2027, 2, 10))?.name, 'CAT-1');
    });
  });
}
