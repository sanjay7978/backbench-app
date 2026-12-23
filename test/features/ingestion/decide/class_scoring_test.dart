import 'package:backbench/features/ingestion/content/text_normalizer.dart';
import 'package:backbench/features/ingestion/decide/class_scoring.dart';
import 'package:backbench/features/ingestion/decide/course_match.dart';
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
    Map<String, CourseMatch> matches = const {},
  }) => scoreClasses(
    classes: f.classes,
    text: normalizeText(text),
    source: source,
    takenAt: at,
    time: time,
    neighbors: neighbors,
    matches: matches,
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

  test('R-H7 (v14) bm25, phrase, venue and zone come from the matcher', () {
    final r = score(
      'x',
      matches: {
        f.id('BCSE305L'): const CourseMatch(bm25: 0.4, phraseHits: 1),
        f.id('BCSE301L'): const CourseMatch(
          bm25: 7, // clamped
          phraseHits: 5,
          venueHit: 1,
          zoneHit: 1,
        ),
      },
    );
    expect(of(r, 'BCSE305L').signal('s_bm25'), 0.4);
    expect(of(r, 'BCSE305L').signal('s_phrase'), 0.5); // 1 of 2 phrases
    expect(of(r, 'BCSE305L').phraseHits, 1);
    expect(of(r, 'BCSE301L').signal('s_bm25'), 1);
    expect(of(r, 'BCSE301L').signal('s_phrase'), 1);
    expect(of(r, 'BCSE301L').signal('s_venue'), 1);
    expect(of(r, 'BCSE301L').signal('s_zone'), 1);
    // Venue and zone steer P(course) only: they do not add to the text score.
    expect(
      of(r, 'BCSE301L').contentPart,
      closeTo(
        of(r, 'BCSE301L').part('s_bm25') + of(r, 'BCSE301L').part('s_phrase'),
        1e-9,
      ),
    );
  });

  test('R-H4 a faculty shared by 2+ courses counts 0.5', () {
    final base = f.classes.firstWhere((c) => (c.faculty ?? '').isNotEmpty);
    final shared = ClassInfo(
      classId: base.classId,
      courseCode: base.courseCode,
      title: base.title,
      faculty: base.faculty,
      slots: base.slots,
      facultyShared: true,
    );
    ScoreResult run(ClassInfo c, String name) => scoreClasses(
      classes: [c],
      text: normalizeText(name),
      source: IngestSource.screenshot,
      takenAt: null,
      time: const [],
      neighbors: const [],
      matches: const {},
    );
    final name = base.faculty!.split(' ').firstWhere((w) => w.length >= 4);
    expect(run(base, name).scores.single.signal('s_faculty'), 1);
    expect(run(shared, name).scores.single.signal('s_faculty'), 0.5);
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
    final r = score(
      'BCSE305L Embedded Systems',
      matches: {f.id('BCSE305L'): const CourseMatch(bm25: 0.5)},
    );
    final s = of(r, 'BCSE305L');
    expect(
      s.total,
      IngestionConfig.wCode * 1 +
          IngestionConfig.wTitle * 1 +
          IngestionConfig.wBm25 * 0.5,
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

  group('the lecturer named exactly', () {
    test('VIT email or full name of a lecturer with one class', () {
      for (final text in [
        'Email: rajkumar.k@vit ac.in', // OCR lost the dot
        'MAIL: RAJKUMAR.K@VIT.AC.IN',
        'Contact Dr. Rajkumar K for doubts',
      ]) {
        expect(
          of(score(text), 'BCSE317L').signal('s_facultyid'),
          1,
          reason: text,
        );
      }
      // Two given names are one word in the email.
      expect(
        of(score('mohankumar.k@vit.ac.in'), 'BCSE318L').signal('s_facultyid'),
        1,
      );
    });

    test('part of a name, a typo or another address is not enough', () {
      for (final text in [
        'Prof. Rajkumar said so',
        'rajkumer.k@vit.ac.in',
        'rajkumar.s@vit.ac.in',
        'rajkumar.k@gmail.com',
        'rajkumar.k@vitality.com',
      ]) {
        expect(
          of(score(text), 'BCSE317L').signal('s_facultyid'),
          0,
          reason: text,
        );
      }
    });

    test('a one-word name and an empty one never identify anyone', () {
      expect(namesLecturer('RAJKUMAR', 'RAJKUMAR'), isFalse);
      expect(namesLecturer('anything', null), isFalse);
      expect(namesLecturer('A B', 'A B'), isFalse);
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
