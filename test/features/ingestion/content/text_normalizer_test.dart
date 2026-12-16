import 'package:backbench/features/ingestion/content/text_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('R-G2.1 case and whitespace', () {
    test('uppercases, collapses whitespace, strips zero-width chars', () {
      final n = normalizeText('Hello​   world\r\n\r\n  next\tline﻿');
      expect(n.upper, 'HELLO WORLD NEXT LINE');
      expect(n.withPunct, 'HELLO WORLD\nNEXT LINE');
    });
  });

  group('R-G2.2 course-code repair', () {
    test('BCSE 3O1L -> BCSE301L', () {
      final n = normalizeText('Unit 1 of BCSE 3O1L today');
      expect(n.courseCodes, ['BCSE301L']);
      expect(n.upper, contains('BCSE301L'));
    });

    test('fixes digit-part and letter-part confusions', () {
      expect(normalizeText('BCSE3OIL').courseCodes, ['BCSE301L']);
      expect(normalizeText('BCSE3S8P').courseCodes, ['BCSE358P']);
      expect(normalizeText('BC5E 305 L').courseCodes, ['BCSE305L']);
      expect(normalizeText('8CSE305L').courseCodes, isEmpty); // 8 is no letter
      expect(normalizeText('B0SE 2Z1E').courseCodes, ['BOSE221E']);
    });

    test('already valid codes pass through, duplicates collapse', () {
      final n = normalizeText('BCSE305L and bcse305l, BCSE301P');
      expect(n.courseCodes, ['BCSE305L', 'BCSE301P']);
    });

    test('no false repair of ordinary words', () {
      for (final t in [
        'BOSS OOZE', // letters + look-alike "digits", but no real digit
        'The CLASS SOB is over',
        'ISSUE BOSS SIZE',
        'LAB 301 L', // only 3 letters
        'ABCSE301L', // would start mid-word
      ]) {
        final n = normalizeText(t);
        expect(n.courseCodes, isEmpty, reason: t);
        expect(n.upper, t.toUpperCase().replaceAll(RegExp(r'\s+'), ' '));
      }
    });
  });

  group('R-G2.3 class-id repair', () {
    test('VL 2O26270501042 -> VL2026270501042', () {
      final n = normalizeText('Class id: VL 2O26270501042 (theory)');
      expect(n.classIds, ['VL2026270501042']);
      expect(n.upper, contains('VL2026270501042'));
    });

    test('plain id kept; short digit runs are not ids', () {
      expect(normalizeText('vl2026270501042').classIds, ['VL2026270501042']);
      expect(normalizeText('VL 12345').classIds, isEmpty);
    });
  });

  group('R-G2.4 slot tokens', () {
    test('extracts A1, TF1, L37, V3, X11 once each, in order', () {
      final n = normalizeText('Slot: A1+TF1 / L37 - V3, X11 A1');
      expect(n.slots, ['A1', 'TF1', 'L37', 'V3', 'X11']);
    });

    test('words and course codes are not slots', () {
      final n = normalizeText('BCSE305L ABCD1 hello');
      expect(n.slots, isEmpty);
    });
  });

  group('R-G2.5 punctuation', () {
    test('words without punctuation, text with punctuation kept', () {
      final n = normalizeText("Quiz-2 on 18/11, ma'am said: important!");
      expect(n.wordsNoPunct, [
        'QUIZ',
        '2',
        'ON',
        '18',
        '11',
        'MA',
        'AM',
        'SAID',
        'IMPORTANT',
      ]);
      expect(n.withPunct, contains('18/11'));
      expect(n.joinedWords, startsWith('QUIZ 2 ON'));
    });
  });
}
