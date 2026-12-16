import 'package:backbench/features/ingestion/content/text_normalizer.dart';
import 'package:backbench/features/ingestion/decide/class_scoring.dart';
import 'package:backbench/features/ingestion/ingestion_config.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:backbench/features/ingestion/rules/time_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../rules/rule_fixtures.dart';
import 'decide_fixtures.dart';

void main() {
  late DecideFix f;
  setUpAll(() {
    tzdata.initializeTimeZones();
    f = DecideFix.load();
  });

  ScoreResult score(
    String text, {
    IngestSource source = IngestSource.screenshot,
    DateTime? at,
    List<TimeCandidate> time = const [],
    List<NeighborRef> neighbors = const [],
    Map<String, double> kw = const {},
  }) => scoreClasses(
    classes: f.classes,
    text: normalizeText(text),
    source: source,
    takenAt: at,
    time: time,
    neighbors: neighbors,
    keywordScores: kw,
  );

  ClassScore of(ScoreResult r, String code) =>
      r.scores.firstWhere((s) => s.cls.courseCode == code);

  test('R-H1 class id in the text', () {
    final r = score('class VL2026270501296 notes');
    expect(of(r, 'BCSE305L').signal('s_classid'), 1);
    expect(r.scores.first.cls.courseCode, 'BCSE305L');
  });

  test(
    'R-H2 exact code 1, base code with another suffix 0.5 (both L and P)',
    () {
      final r = score('BCSE301L question bank');
      expect(of(r, 'BCSE301L').signal('s_code'), 1);
      expect(of(r, 'BCSE301P').signal('s_code'), 0.5);
      expect(of(r, 'BCSE305L').signal('s_code'), 0);
      final base = score('BCSE309 notes'); // no suffix at all
      expect(of(base, 'BCSE309L').signal('s_code'), 0.5);
      // both get 0.5, then R-H9 (step 4) keeps it on the theory class
      expect(of(base, 'BCSE309P').lostToSibling, isTrue);
      expect(base.ambiguousBases, {'BCSE309'});
    },
  );

  test('R-H3 slot token 0.6', () {
    expect(of(score('slot F1 venue SJT603'), 'BCSE301L').signal('s_slot'), 0.6);
    expect(of(score('nothing here'), 'BCSE301L').signal('s_slot'), 0);
  });

  test(
    'R-H4 faculty: fuzzy (edit distance 1), tokens >= 4 chars, titles ignored',
    () {
      expect(
        of(score('Prof. Aravin taught this'), 'BCSE301L').signal('s_faculty'),
        1,
      );
      expect(
        of(score('ARAVEN sir'), 'BCSE301L').signal('s_faculty'),
        1,
      ); // 1 edit
      expect(
        of(score('ARAVXX sir'), 'BCSE301L').signal('s_faculty'),
        0,
      ); // 2 edits
      expect(of(score('Dr S M'), 'BCSE301L').signal('s_faculty'), 0);
    },
  );

  test('R-H5 specific tokens by share (min 0.6); full phrase = 1', () {
    // penetration + vulnerability are specific, testing/analysis generic.
    final r = score('penetration testing phases');
    expect(of(r, 'BCSE319L').signal('s_title'), closeTo(0.6, 1e-9));
    expect(
      of(score('penetration vulnerability'), 'BCSE319L').signal('s_title'),
      1,
    );
    expect(of(score('Embedded Systems'), 'BCSE305L').signal('s_title'), 1);
    expect(
      of(score('the systems of the lab'), 'BCSE305L').signal('s_title'),
      0,
    );
  });

  test('R-H5 amended: a generic word alone scores 0', () {
    expect(of(score('data'), 'BCSE318L').signal('s_title'), 0);
    expect(
      of(score('some data and security'), 'BCSE317L').signal('s_title'),
      0,
    );
    expect(
      of(score('software engineering notes'), 'BCSE301L').signal('s_title'),
      1,
    );
  });

  test(
    'R-H5 amended: adjacent generic words count 0.5, a specific one 0.6+',
    () {
      // Web Application Security: all generic -> only an adjacent pair counts.
      expect(
        of(score('application security notes'), 'BCSE320L').signal('s_title'),
        0.5,
      );
      expect(
        of(score('application and security'), 'BCSE320L').signal('s_title'),
        0,
      );
      expect(
        of(score('data privacy'), 'BCSE318L').signal('s_title'),
        greaterThanOrEqualTo(0.5),
      );
      expect(
        of(score('cryptography'), 'BCSE309L').signal('s_title'),
        greaterThanOrEqualTo(0.6),
      );
    },
  );

  test(
    'R-H6 time score comes from the candidate; clock-suspect adds nothing',
    () {
      final t = timeCandidates(istTime(14, 8, 20), f.slots, now: testNow);
      final r = score(
        'x',
        source: IngestSource.camera,
        time: t,
        at: istTime(14, 8, 20),
      );
      expect(of(r, 'BCSE305L').signal('s_time'), 1.0);
      expect(of(r, 'BCSE301L').signal('s_time'), 0);
    },
  );

  test('R-H7 keyword score is passed through (clamped)', () {
    final r = score('x', kw: {f.id('BCSE305L'): 0.4, f.id('BCSE301L'): 7});
    expect(of(r, 'BCSE305L').signal('s_kw'), 0.4);
    expect(of(r, 'BCSE301L').signal('s_kw'), 1);
  });

  test(
    'R-H8 neighbour within 20 min = 1, within 60 = 0.5; R-H10 user move = 1',
    () {
      final at = istTime(17, 10, 0);
      NeighborRef n(
        int min, {
        bool user = false,
        IngestSource s = IngestSource.camera,
      }) => NeighborRef(
        id: 'n$min',
        classId: f.id('BCSE320L'),
        takenAt: at.add(Duration(minutes: min)),
        source: s,
        byUser: user,
      );
      ClassScore run(List<NeighborRef> ns) => of(
        score('x', source: IngestSource.camera, at: at, neighbors: ns),
        'BCSE320L',
      );
      expect(run([n(15)]).signal('s_neighbor'), 1);
      expect(run([n(-45)]).signal('s_neighbor'), 0.5);
      expect(run([n(90)]).signal('s_neighbor'), 0);
      expect(run([n(15)]).signal('s_recent_user'), 0);
      expect(run([n(50, user: true)]).signal('s_recent_user'), 1);
      // a screenshot neighbour is not a lecture-group neighbour
      expect(run([n(5, s: IngestSource.screenshot)]).signal('s_neighbor'), 0);
    },
  );

  test('R-H11 weighted sum', () {
    final r = score('BCSE305L Embedded Systems', kw: {f.id('BCSE305L'): 0.5});
    final s = of(r, 'BCSE305L');
    expect(
      s.total,
      IngestionConfig.wCode * 1 +
          IngestionConfig.wTitle * 1 +
          IngestionConfig.wKw * 0.5,
    );
    expect(s.strongest, 's_code');
    expect(r.scores.first, s);
  });

  group('R-H9 theory vs lab', () {
    test('1. time matches one of them', () {
      final t = timeCandidates(
        istTime(17, 16, 0),
        f.slots,
        now: testNow,
      ); // Thu L51: 301P
      final r = score(
        'Software Engineering',
        source: IngestSource.camera,
        time: t,
        at: istTime(17, 16, 0),
      );
      expect(r.scores.first.cls.courseCode, 'BCSE301P');
      expect(of(r, 'BCSE301L').lostToSibling, isTrue);
    });

    test('2. lab words -> P', () {
      final r = score('Software Engineering experiment 3 procedure');
      expect(r.scores.first.cls.courseCode, 'BCSE301P');
      expect(r.ambiguousBases, isEmpty);
    });

    test('3. CAT / module / unit / syllabus -> L', () {
      final r = score('Software Engineering CAT-1 syllabus');
      expect(r.scores.first.cls.courseCode, 'BCSE301L');
      expect(r.ambiguousBases, isEmpty);
    });

    test('4. otherwise L and ambiguous_lp', () {
      final r = score('Software Engineering');
      expect(r.scores.first.cls.courseCode, 'BCSE301L');
      expect(r.ambiguousBases, {'BCSE301'});
    });

    test('an exact course code settles it (no resolution needed)', () {
      final r = score('BCSE301P Software Engineering');
      expect(r.scores.first.cls.courseCode, 'BCSE301P');
      expect(of(r, 'BCSE301L').lostToSibling, isFalse);
    });
  });

  test('levenshtein', () {
    expect(levenshtein('ARAVIN', 'ARAVIN'), 0);
    expect(levenshtein('ARAVIN', 'ARAVEN'), 1);
    expect(levenshtein('ARAVIN', 'ARAVINS'), 1);
    expect(levenshtein('ARAVIN', 'ARXXIN'), greaterThan(1));
    expect(levenshtein('AB', 'ABCDEF'), greaterThan(1));
  });
}
