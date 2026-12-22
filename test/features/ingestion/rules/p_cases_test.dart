// Metadata-only cases from docs/SORTING_RULES.md section P, on the fixture
// timetable (Winter 2026-27). Content-based cases arrive with M3.

import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/rules/duplicate_rules.dart';
import 'package:backbench/features/ingestion/rules/exclude_rules.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:backbench/features/ingestion/rules/time_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'rule_fixtures.dart';

void main() {
  late Fixture f;
  setUpAll(() {
    tzdata.initializeTimeZones();
    f = loadFixture();
  });

  List<TimeCandidate> cands(
    DateTime t, {
    IngestSource source = IngestSource.camera,
    List<CancelledSession> cancelled = const [],
  }) => timeCandidates(
    t,
    f.slots,
    source: source,
    cancelled: cancelled,
    now: testNow,
  );

  test(
    'P1 camera Mon 08:20 -> time candidate BCSE305L core 1.0 (R-I4 in decide/)',
    () {
      final c = cands(istTime(14, 8, 20));
      expect(c.single.classId, f.id('BCSE305L'));
      expect(c.single.score, 1.0);
      expect(c.single.overlap, isFalse);
      // The decision (auto via the R-I4 presence gate) is tested in
      // test/features/ingestion/decide/p_cases_decide_test.dart.
    },
  );

  test('P2 camera Mon 08:55 -> overlap, candidates BCSE305L and BCSE301L', () {
    final c = cands(istTime(14, 8, 55));
    expect(c.map((e) => e.classId), [f.id('BCSE305L'), f.id('BCSE301L')]);
    expect(c.every((e) => e.overlap), isTrue);
    // R-D3: never auto-file on time alone in an overlap (R-I3).
  });

  test(
    'P11 two identical board photos 5 s apart -> one primary, one duplicate',
    () {
      final t = istTime(14, 8, 20);
      final g = findDuplicates([
        DupItem(
          id: 'p1',
          source: IngestSource.camera,
          takenAt: t,
          phash: 'f0f0f0f0f0f0f0f0',
          blurScore: 210,
          text: 'Agile process models and the software life cycle',
        ),
        DupItem(
          id: 'p2',
          source: IngestSource.camera,
          takenAt: t.add(const Duration(seconds: 5)),
          phash: 'f0f0f0f0f0f0f0f0',
          blurScore: 180,
          text: 'Agile process models and the software life cycle',
        ),
      ]);
      expect(g.single.primaryId, 'p1');
      expect(g.single.duplicateIds, ['p2']);
    },
  );

  group('P15 pause period (FAT week)', () {
    final fat = [
      PeriodSpan(DateRange(DateTime(2026, 12, 14), DateTime(2026, 12, 20))),
    ];
    test('P15 camera photo is excluded (R-C5)', () {
      final a = asset(at: istTime(15, 9, 10));
      final src = detectSource(a).source;
      expect(src, IngestSource.camera);
      expect(evaluateExcludes(a, src, periods: fat).rule, 'R-C5');
    });
    test('P15 a screenshot in the same week is processed', () {
      final a = asset(path: 'Pictures/Screenshots/', at: istTime(15, 9, 10));
      final src = detectSource(a).source;
      expect(src, IngestSource.screenshot);
      expect(evaluateExcludes(a, src, periods: fat).excluded, isFalse);
    });
  });

  test('P17 (holiday part) camera Mon 08:20 on a calendar holiday -> kept (v12), no time prior', () {
    final a = asset(at: istTime(14, 8, 20));
    final holiday = [
      PeriodSpan(
        DateRange(DateTime(2026, 12, 14), DateTime(2026, 12, 14)),
        kind: PeriodKind.holiday,
      ),
    ];
    // Pipeline v12: an academic-calendar holiday no longer excludes the
    // photo; SortContext.holidays switches the timetable prior off instead.
    final d = evaluateExcludes(a, IngestSource.camera, periods: holiday);
    expect(d.excluded, isFalse);
  });

  test('P21 cancelled session instance is not a time candidate (R-D2.6)', () {
    final cancelled = [
      CancelledSession(f.id('BCSE305L'), DateTime(2026, 12, 14)),
    ];
    expect(cands(istTime(14, 8, 15), cancelled: cancelled), isEmpty);
  });
}
