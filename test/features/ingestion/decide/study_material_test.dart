import 'package:backbench/features/ingestion/content/text_normalizer.dart';
import 'package:backbench/features/ingestion/content/visual_hint.dart';
import 'package:backbench/features/ingestion/content/content_analyzer.dart';
import 'package:backbench/features/ingestion/decide/academic_keywords.dart';
import 'package:backbench/features/ingestion/decide/study_material.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final kws = AcademicKeywords.forTitles([
    'Embedded Systems',
    'Cryptography and Network Security',
  ]);

  StudyCheck check(
    String text, {
    IngestSource source = IngestSource.screenshot,
    double face = 0,
    bool window = false,
    VisualHint hint = const VisualHint(),
    double? tallest,
  }) => checkStudyMaterial(
    text: normalizeText(text),
    source: source,
    faceRatio: face,
    inClassWindow: window,
    keywords: kws,
    hint: hint,
    tallestBlockRatio: tallest,
  );

  final long =
      'Fourier transform of a signal and its use in embedded timers ' * 3;

  group('academic keywords', () {
    test('spec set and course-title words (>= 4 letters, no stopwords)', () {
      expect(kws.hasAny('MODULE 3'), isTrue);
      expect(kws.hasAny("SIR SAID IMPORTANT"), isTrue);
      expect(kws.hasAny('TEXT   BOOK'), isTrue);
      expect(kws.hasAny("MA'AM"), isTrue);
      expect(kws.hasAny('CRYPTOGRAPHY'), isTrue); // title word
      expect(kws.hasAny('NETWORK'), isTrue);
      expect(kws.titleWords, isNot(contains('AND')));
      expect(kws.hasAny('LUNCH WITH FRIENDS'), isFalse);
      expect(kws.hasAny('CATALOG'), isFalse); // word boundary
    });
  });

  test(
    'R-F1 a face over 8% is a person, unless the OCR text is >= 150 chars',
    () {
      final r = check('', source: IngestSource.camera, face: 0.3, window: true);
      expect(r.isStudy, isFalse);
      expect(r.visualType, 'person');
      expect(r.reasonRuleIds, ['R-F1']);
      final keep = check(
        'x' * 160,
        source: IngestSource.camera,
        face: 0.3,
        window: true,
      );
      expect(keep.isStudy, isTrue);
      expect(
        check(
          '',
          source: IngestSource.camera,
          face: 0.05,
          window: true,
        ).isStudy,
        isTrue,
      );
    },
  );

  test('R-F2 40 chars or 4 lines is study material', () {
    expect(check(long).reasonRuleIds, ['R-F2']);
    final lines = check('a\nb\nc\nd', source: IngestSource.camera);
    expect(lines.isStudy, isTrue);
    expect(lines.reasonRuleIds, ['R-F2']);
  });

  test('R-F3 a camera photo in a class window with no text stays a board', () {
    final r = check('', source: IngestSource.camera, window: true);
    expect(r.isStudy, isTrue);
    expect(r.visualType, 'board');
    expect(r.reasonRuleIds, ['R-F3']);
  });

  test('R-F4 camera outside any window, short text, no keyword: ignored', () {
    final r = check('hello there', source: IngestSource.camera);
    expect(r.isStudy, false);
    expect(r.reasonRuleIds, ['R-F4']);
    // ... a keyword or a board label keeps it.
    expect(check('module 3', source: IngestSource.camera).isStudy, isTrue);
    expect(
      check(
        '',
        source: IngestSource.camera,
        hint: const VisualHint(visualType: 'board', conf: 0.8),
      ).isStudy,
      isTrue,
    );
  });

  test('R-F5 a screenshot with fewer than 20 chars is ignored', () {
    final r = check('BCSE301L');
    expect(r.isStudy, false);
    expect(r.reasonRuleIds, ['R-F5']);
  });

  test('R-F6 chat screenshots need an academic keyword or a course code', () {
    const chat =
        'Type a message\n10:42 am Forwarded\nsee you at the canteen guys';
    expect(check(chat).isStudy, isFalse);
    expect(check(chat).isChat, isTrue);
    final kept = check('$chat\nquiz tomorrow module 2');
    expect(kept.isStudy, isTrue);
    expect(kept.isChat, isTrue);
    expect(kept.reasonRuleIds, ['R-F6']);
    expect(check('$chat BCSE305L').isStudy, isTrue);
  });

  test('R-F7 meme cues (even with an academic word) and big short text', () {
    expect(check('POV: CAT tomorrow').reasonRuleIds, ['R-F7']);
    expect(
      check('when the quiz is tomorrow and you did not study').isStudy,
      isFalse,
    );
    expect(check('ME: studies for CAT 5 minutes before').reasonRuleIds, [
      'R-F7',
    ]);
    // large font, short, no keyword/code
    expect(check('Monday mood again today', tallest: 0.2).reasonRuleIds, [
      'R-F7',
    ]);
    expect(check('Quiz on module 3 monday', tallest: 0.2).isStudy, isTrue);
    // a long lecture page mentioning "me:" is not a meme
    expect(check('$long me: ok').isStudy, isTrue);
  });

  test('R-F8 social app screenshots without an academic keyword', () {
    expect(
      check('Follow  12K likes  Subscribe now to my channel').reasonRuleIds,
      ['R-F8'],
    );
    expect(
      check('Subscribe to the course channel for module notes').isStudy,
      isTrue,
    );
  });

  test('visual type follows the label, the source and the window', () {
    expect(check(long).visualType, 'screenshot_text');
    expect(
      check(long, source: IngestSource.camera, window: true).visualType,
      'board',
    );
    expect(
      check(
        long,
        source: IngestSource.camera,
        hint: visualHint([const ImageLabelResult('Presentation', 0.9)]),
      ).visualType,
      'slide',
    );
  });
}
