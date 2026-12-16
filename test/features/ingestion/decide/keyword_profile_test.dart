import 'package:backbench/features/ingestion/decide/keyword_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tokenizeKeywords: letters only, >= 3 chars, no stopwords or codes', () {
    final t = tokenizeKeywords('THE BCSE305L TIMERS AND TIMERS 12 AT COUNTERS');
    expect(t, {'TIMERS': 2, 'COUNTERS': 1});
  });

  test('buildProfile: one weight per term over items, n counts items', () {
    final p = buildProfile(['FOURIER SERIES', 'FOURIER TRANSFORM', '']);
    expect(p.n, 2);
    expect(p.terms['FOURIER'], 2);
    expect(p.terms['SERIES'], 1);
  });

  group('R-H7 model', () {
    final emb = buildProfile([
      for (var i = 0; i < 5; i++) 'EMBEDDED TIMERS INTERRUPT FOURIER',
    ]);
    final crypto = buildProfile([
      for (var i = 0; i < 5; i++) 'CIPHER KEY ENCRYPTION HASH',
    ]);
    final titles = {'emb': 'Embedded Systems', 'cry': 'Cryptography'};

    test('cosine against the right class', () {
      final m = KeywordModel.build({'emb': emb, 'cry': crypto}, titles);
      final s = m.scores('TIMERS AND INTERRUPT ROUTINES');
      expect(s['emb']!, greaterThan(0.3));
      expect(s['cry'], 0);
    });

    test('influence is capped until the profile has 5 items', () {
      final two = buildProfile([
        'EMBEDDED TIMERS INTERRUPT',
        'EMBEDDED TIMERS',
      ]);
      final m5 = KeywordModel.build({'emb': emb}, titles);
      final m2 = KeywordModel.build({'emb': two}, titles);
      final m0 = KeywordModel.build({}, titles);
      const text = 'EMBEDDED TIMERS INTERRUPT';
      expect(m0.scores(text)['emb'], 0); // title seed alone never counts
      expect(m2.scores(text)['emb']!, greaterThan(0));
      expect(m2.scores(text)['emb']!, lessThan(m5.scores(text)['emb']!));
    });

    test('empty text scores 0', () {
      final m = KeywordModel.build({'emb': emb}, titles);
      expect(m.scores('')['emb'], 0);
    });
  });
}
