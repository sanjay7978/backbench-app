// R-H7 / R-M2: per-class keyword profiles. Pure Dart.
//
// A profile is the bag of words of the OCR text of the items the user (or a
// confident auto-filing) put in a class. It is stored in `class_keywords`
// (term, weight, n_items); since v14 its top terms are copied into the class's
// course profile and matched by BM25 (course_match.dart).

import 'dart:math' as math;

import '../ingestion_config.dart';

const _stop = {
  'THE', 'AND', 'FOR', 'WITH', 'THAT', 'THIS', 'FROM', 'ARE', 'WAS', 'NOT',
  'BUT', 'YOU', 'ALL', 'CAN', 'HAS', 'HAVE', 'WILL', 'WHAT', 'WHEN', 'WHERE',
  'WHICH', 'THEIR', 'THERE', 'THEN', 'THAN', 'ALSO', 'INTO', 'ONE', 'TWO',
  'ANY', 'EACH', 'MAY', 'ITS', 'OUR', 'YOUR', 'HOW', 'WHY', 'WHO', 'USED',
  'USING', 'USE', 'BEEN', 'BEING', 'WERE', 'THEY', 'THEM', 'SUCH',
  'ABOUT', 'OVER', 'UPON', 'MORE', 'MOST', 'SOME', 'OTHER', 'ONLY', //
};

final _word = RegExp(r'[A-Z]+');
final _code = RegExp(r'[A-Z]{4}\d{3}[A-Z]?');

/// Counts of the meaningful words (letters only, >= 3 long, no stopwords,
/// no course codes) of an upper-case normalised text.
Map<String, int> tokenizeKeywords(String upper) {
  final clean = upper.replaceAll(_code, ' ');
  final out = <String, int>{};
  for (final m in _word.allMatches(clean)) {
    final w = m.group(0)!;
    if (w.length < IngestionConfig.keywordMinLen || _stop.contains(w)) continue;
    out[w] = (out[w] ?? 0) + 1;
  }
  return out;
}

class KeywordProfile {
  const KeywordProfile(this.terms, this.n);
  static const empty = KeywordProfile({}, 0);

  /// term -> weight (sum over items of 1 + ln(tf)).
  final Map<String, double> terms;

  /// Items behind the profile (R-H7 caps the influence until 5).
  final int n;
}

/// Builds a profile from the normalised texts of a class's items. Keeps the
/// [IngestionConfig.profileMaxTerms] heaviest terms.
KeywordProfile buildProfile(Iterable<String> normalisedTexts) {
  final terms = <String, double>{};
  var n = 0;
  for (final t in normalisedTexts) {
    final tf = tokenizeKeywords(t);
    if (tf.isEmpty) continue;
    n++;
    tf.forEach((w, c) => terms[w] = (terms[w] ?? 0) + 1 + math.log(c));
  }
  if (terms.length > IngestionConfig.profileMaxTerms) {
    final top = terms.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return KeywordProfile({
      for (final e in top.take(IngestionConfig.profileMaxTerms)) e.key: e.value,
    }, n);
  }
  return KeywordProfile(terms, n);
}
