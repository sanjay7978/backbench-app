import 'package:backbench/features/ingestion/decide/study_material.dart';
import 'package:backbench/features/ingestion/rules/quality_rules.dart';
import 'package:flutter_test/flutter_test.dart';

// Amendments after the 2026-12-16 device eval (docs/SORTING_RULES.md).
void main() {
  group('R-E1/R-E3 camera only', () {
    test('dark screenshot is not ignored', () {
      final v = qualityVerdict(500, 10, isCamera: false);
      expect(v.isIgnored, isFalse);
    });
    test('white document page is not ignored', () {
      expect(qualityVerdict(500, 250, isCamera: false).isIgnored, isFalse);
    });
    test('dark camera frame is still ignored (R-E3)', () {
      final v = qualityVerdict(500, 10);
      expect(v.isIgnored, isTrue);
      expect(v.rule, 'R-E3');
    });
    test('blurry screenshot is not ignored (R-E1 camera only)', () {
      expect(qualityVerdict(5, 120, isCamera: false).isIgnored, isFalse);
    });
  });

  group('R-J5 evidence: numbered questions only', () {
    test('chat lines ending in ? do not count', () {
      expect(
        hasNumberedQuestions('ARE YOU COMING?\nWHERE ARE YOU?\nOK?'),
        isFalse,
      );
    });
    test('numbered exam questions count', () {
      expect(
        hasNumberedQuestions(
          'Q1 EXPLAIN AES KEY EXPANSION\nQ2. DEFINE A HASH FUNCTION',
        ),
        isTrue,
      );
      expect(hasNumberedQuestions('1) WHAT IS RSA?\n2) DERIVE CRT'), isTrue);
    });
    test('a numbered list without question cues does not count', () {
      expect(hasNumberedQuestions('1. MILK\n2. EGGS\n3. BREAD'), isFalse);
    });
  });

  group('R-F10 registration / FFCS screenshots', () {
    test('FFCS registration page is recognised', () {
      expect(
        isRegistrationScreenshot(
          'FFCS COURSE REGISTRATION BCSE301L SOFTWARE ENGINEERING SLOT F1+TF1 '
          'VENUE SJT603 FACULTY ARAVIN S M CREDITS 3 BCSE305L BCSE309L',
        ),
        isTrue,
      );
    });
    test(
      'registered courses list with "Penetration Testing" title still counts',
      () {
        expect(
          isRegistrationScreenshot(
            'REGISTERED COURSES BCSE319L PENETRATION TESTING SLOT B1 FACULTY '
            'SRINIVAS M VENUE SJT501',
          ),
          isTrue,
        );
      },
    );
    test('CAT-1 exam timetable is NOT a registration screenshot', () {
      expect(
        isRegistrationScreenshot(
          'CAT-1 EXAM SCHEDULE BCSE301L 18/11 SLOT A1 VENUE SJT603 FACULTY',
        ),
        isFalse,
      );
    });
    test('quiz notice with a venue is not one', () {
      expect(isRegistrationScreenshot('BCSE318L QUIZ 2 VENUE SJT501'), isFalse);
    });
  });
}
