// P3 section 4: BM25, syllabus phrases, venue and header/footer zones.

import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/content/text_normalizer.dart';
import 'package:backbench/features/ingestion/decide/class_scoring.dart';
import 'package:backbench/features/ingestion/decide/course_match.dart';
import 'package:backbench/features/ingestion/decide/sorting_pipeline.dart';
import 'package:backbench/features/ingestion/pipeline_config.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:backbench/features/subjects/syllabus/syllabus_parser.dart';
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

  final embedded = CourseProfileData(
    modules: const [
      SyllabusModule(
        n: 1,
        title: 'Interrupt Handling',
        topics: ['Interrupt service routines', 'Watchdog timer', 'DMA'],
      ),
    ],
  );

  // Three small courses: the matcher is a pure function of these.
  CourseMatcher small() => CourseMatcher.build([
    const CourseDoc(
      classId: 'a',
      courseCode: 'AAAA101L',
      title: 'Embedded Systems',
      venue: 'SJT617',
      topics: ['Interrupt service routines', 'Watchdog timer'],
    ),
    const CourseDoc(
      classId: 'b',
      courseCode: 'BBBB101L',
      title: 'Cryptography',
      venue: 'SJT 505',
      topics: ['Block ciphers', 'Hash functions'],
    ),
    const CourseDoc(
      classId: 'c',
      courseCode: 'CCCC101L',
      title: 'Databases',
      topics: ['Normal forms', 'Query optimisation'],
    ),
  ]);

  group('BM25', () {
    test('a course word glued into a code name counts', () {
      double of(String text, String id) =>
          small().match(normalizeText(text))[id]!.bm25;
      expect(of('static int setwatchdog(int n)', 'a'), greaterThan(0));
      expect(of('static int setWatchdog(int n)', 'a'), of('watchdog', 'a'));
      expect(of('boolean isinterrupt()', 'a'), greaterThan(0));
      // Not at the start, not a short word, not one letter in front.
      expect(of('watchdogs', 'a'), 0);
      expect(of('megablock', 'b'), 0); // BLOCK has 5 letters
      expect(of('xwatchdog', 'a'), 0);
    });

    test('the class whose words appear scores highest, others lower', () {
      final m = small().match(
        normalizeText('interrupt service routines and the watchdog timer'),
      );
      expect(m['a']!.bm25, greaterThan(0.5));
      expect(m['b']!.bm25, 0);
      expect(m['c']!.bm25, 0);
    });

    test('one stray word cannot reach 1 (floor), a rich match can', () {
      final weak = small().match(normalizeText('timer'));
      expect(weak['a']!.bm25, lessThan(0.5));
      final rich = small().match(
        normalizeText(
          'interrupt service routines watchdog timer embedded systems '
          'interrupt routines timer service',
        ),
      );
      expect(rich['a']!.bm25, greaterThan(weak['a']!.bm25));
      expect(rich['a']!.bm25, lessThanOrEqualTo(1));
    });

    test('generic academic words and stopwords carry nothing', () {
      final m = small().match(normalizeText('quiz module syllabus the and'));
      expect(m.values.every((x) => x.bm25 == 0), isTrue);
    });

    test('an idf of the user classes only: a word in every class is weak', () {
      final m = CourseMatcher.build([
        for (final id in ['x', 'y', 'z'])
          CourseDoc(
            classId: id,
            courseCode: '${id.toUpperCase()}XXX101L',
            title: 'Security $id',
            topics: ['Firewall rules'],
          ),
      ]).match(normalizeText('firewall'));
      // Same word in all three documents: nobody leads. (The absolute score
      // is relative to each course's own phrases, which share the weak idf,
      // so only the tie is asserted; the raw weakness shows in bm25Ref.)
      expect(m['x']!.bm25, closeTo(m['y']!.bm25, 1e-9));
      expect(m['x']!.bm25Ref, lessThan(0.3));
    });

    test('learned words count, capped at learnedTfCap, with their weight', () {
      CourseMatcher with_(double w) => CourseMatcher.build([
        CourseDoc(
          classId: 'a',
          courseCode: 'AAAA101L',
          title: 'Alpha',
          learned: {'FLANGE': w},
        ),
        const CourseDoc(classId: 'b', courseCode: 'BBBB101L', title: 'Beta'),
      ]);
      final lo = with_(0.5).match(normalizeText('flange'))['a']!.bm25;
      final hi = with_(3).match(normalizeText('flange'))['a']!.bm25;
      final huge = with_(300).match(normalizeText('flange'))['a']!.bm25;
      expect(hi, greaterThan(lo));
      expect(
        huge,
        closeTo(
          with_(PipelineConfig.learnedTfCap)
              .match(normalizeText('flange'))['a']!
              .bm25,
          1e-9,
        ),
      );
    });
  });

  group('phrases', () {
    test(
      'a whole multi-word topic counts once; partial or 1-word does not',
      () {
        final m = small().match(
          normalizeText('Interrupt Service Routines, watchdog and DMA'),
        );
        expect(m['a']!.phraseHits, 1); // "watchdog timer" is not whole
        final two = small().match(
          normalizeText('interrupt service routines / watchdog timer'),
        );
        expect(two['a']!.phraseHits, 2);
        expect(two['b']!.phraseHits, 0);
      },
    );
  });

  group('venue', () {
    test('SJT617 matches also as "SJT 617"; not inside a longer number', () {
      expect(small().match(normalizeText('room SJT617'))['a']!.venueHit, 1);
      expect(small().match(normalizeText('room sjt 617'))['a']!.venueHit, 1);
      expect(small().match(normalizeText('SJT6170'))['a']!.venueHit, 0);
      // venue written with a space in the timetable also matches without it
      expect(small().match(normalizeText('SJT505'))['b']!.venueHit, 1);
      expect(small().match(normalizeText('x'))['c']!.venueHit, 0);
    });
  });

  group('zones', () {
    test('footer / header blocks are picked by position', () {
      final z = zoneTexts([
        (text: 'TOP', top: 10, bottom: 100), // bottom 100 <= 15% of 1000
        (text: 'MIDDLE', top: 400, bottom: 500),
        (text: 'LOW', top: 900, bottom: 980), // top 900 >= 88%
        (text: 'JUST ABOVE', top: 850, bottom: 870),
      ], 1000);
      expect(z.header, 'TOP');
      expect(z.footer, 'LOW');
      expect(zoneTexts(const [], 0), (header: '', footer: ''));
    });

    test('a code in the zone text is a zone hit, in the body it is not', () {
      final m = small();
      final zones = normalizeText('AAAA101L');
      expect(m.match(normalizeText('hello'), zones: zones)['a']!.zoneHit, 1);
      expect(
        m
            .match(normalizeText('AAAA101L'), zones: normalizeText(''))['a']!
            .zoneHit,
        0,
      );
      expect(m.match(normalizeText('hello'))['a']!.zoneHit, 0);
    });
  });

  group('in the pipeline', () {
    SortOutcome one(SortItem it, {SortContext? c}) =>
        sortDay([it], c ?? f.ctx())[it.id]!;

    Map<String, Object?> textOf(SortOutcome o, String classId) {
      final probs = o.debug['course_probs'] as List;
      return ((probs.firstWhere((p) => (p as Map)['classId'] == classId)
                  as Map)['text']
              as Map)
          .cast<String, Object?>();
    }

    test('course code in the footer: id_hit_zone recorded and ranks first', () {
      final it = SortItem(
        id: 'a',
        takenAt: istTime(20, 22, 10),
        source: IngestSource.screenshot,
        ocrText: 'BCSE320L notes on session handling',
        ocrConf: 0.9,
        width: 1080,
        height: 2400,
        footerText: 'BCSE320L',
      );
      final o = one(it);
      final id = f.id('BCSE320L');
      expect(textOf(o, id)['id_hit_zone'], 1);
      expect((o.debug['features'] as Map)['footer_chars'], 8);
      expect(o.fusion.probs.first.classId, id);
      // Without the zone text the same photo has a lower P(course).
      final plain = one(
        SortItem(
          id: 'a',
          takenAt: istTime(20, 22, 10),
          source: IngestSource.screenshot,
          ocrText: 'BCSE320L notes on session handling',
          ocrConf: 0.9,
          width: 1080,
          height: 2400,
        ),
      );
      expect(textOf(plain, id)['id_hit_zone'], 0);
      expect(
        o.fusion.probs.firstWhere((p) => p.classId == id).p,
        greaterThan(plain.fusion.probs.firstWhere((p) => p.classId == id).p),
      );
    });

    test('venue in the text is recorded (SJT407 = BCSE320L)', () {
      final o = one(
        shot('a', istTime(20, 22, 10), 'Class shifted to SJT407 tomorrow'),
      );
      expect(textOf(o, f.id('BCSE320L'))['venue_hit'], 1);
    });

    // Guard-rail (a): faculty and venue hits are hard evidence of a course
    // (a shared teacher only narrows), BM25 alone is not.
    group('hard course evidence for the text-length term', () {
      const filler =
          ' and then everyone walked to the canteen together to talk about '
          'the weekend plans and the long road trip next month with friends';
      SortContext withFaculty({required bool shared}) => SortContext(
        classes: [
          for (final c in f.classes)
            ClassInfo(
              classId: c.classId,
              courseCode: c.courseCode,
              title: c.title,
              faculty: c.faculty,
              slots: c.slots,
              venue: c.venue,
              facultyShared: shared && c.courseCode == 'BCSE301L',
            ),
        ],
        slots: f.slots,
        profiles: const {},
        now: testNow,
      );
      Map feats(String text, SortContext c) =>
          sortDay([
                shot('a', istTime(20, 22, 10), text),
              ], c)['a']!.debug['features']
              as Map;

      test('a venue alone counts', () {
        final m = feats('Meet at SJT407$filler', f.ctx());
        expect(m['venue_hit'], isTrue);
        expect(m['ocr_term_on'], isTrue);
        final none = feats('Meet at the canteen$filler', f.ctx());
        expect(none['venue_hit'], isFalse);
        expect(none['ocr_term_on'], isFalse);
      });

      test('a faculty name alone counts; a shared teacher does not', () {
        final text = 'Aravin said hello$filler';
        final own = feats(text, withFaculty(shared: false));
        expect(own['faculty_hit'], isTrue);
        expect(own['ocr_term_on'], isTrue);
        final shared = feats(text, withFaculty(shared: true));
        expect(shared['faculty_hit'], isFalse);
        expect(shared['ocr_term_on'], isFalse);
      });
    });

    test(
      'syllabus phrase of a class lifts it and counts as a course match',
      () {
        final c = f.ctx(extra: {f.id('BCSE305L'): embedded});
        final it = shot(
          'a',
          istTime(20, 22, 10),
          'Interrupt service routines are executed when the interrupt fires',
        );
        final o = one(it, c: c);
        final t = textOf(o, f.id('BCSE305L'));
        expect(t['phrase'], 1);
        expect((t['bm25_abs'] as num), greaterThan(0));
        // A phrase hit lets the text length count (guard-rail a).
        expect((o.debug['features'] as Map)['ocr_term_on'], isTrue);
        expect((o.debug['features'] as Map)['phrase_hits'], 1);
        // The same text with no syllabus saved has no phrase evidence.
        final none = one(it);
        expect((none.debug['features'] as Map)['phrase_hits'], 0);
      },
    );

    test('long plain text alone still does not lift a photo (guard-rail a)', () {
      final o = one(
        shot(
          'a',
          istTime(20, 22, 10),
          'we went to the market yesterday and bought many things for the '
              'house and then we came back home very late in the evening today',
        ),
      );
      expect((o.debug['features'] as Map)['ocr_term_on'], isFalse);
      expect(o.status, MediaStatus.ignored);
    });
  });
}
