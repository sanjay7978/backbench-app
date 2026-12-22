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
}
