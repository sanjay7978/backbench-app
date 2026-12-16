// R-H7 / R-M2: per-class keyword profiles. Pure Dart.
//
// A profile is the bag of words of the OCR text of the items the user (or a
// confident auto-filing) put in a class. It is stored in `class_keywords`
// (term, weight, n_items) and compared with a new item by TF-IDF cosine.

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

/// All classes' profiles with IDF, so a new text can be scored against
/// each (R-H7). Each class counts as one document for IDF.
class KeywordModel {
  KeywordModel._(this._vectors, this._counts, this._idf);

  final Map<String, Map<String, double>> _vectors; // classId -> tf*idf
  final Map<String, int> _counts; // classId -> n items
  final Map<String, double> _idf;

  /// [titles]: classId -> course title; its words seed each profile with
  /// weight 1 (R-H7 "title tokens"). The n/5 cap uses real items only.
  factory KeywordModel.build(
    Map<String, KeywordProfile> profiles,
    Map<String, String> titles,
  ) {
    final seeded = <String, Map<String, double>>{};
    final ids = {...profiles.keys, ...titles.keys};
    for (final id in ids) {
      final m = <String, double>{...?profiles[id]?.terms};
      for (final w in tokenizeKeywords((titles[id] ?? '').toUpperCase()).keys) {
        m[w] = (m[w] ?? 0) + 1;
      }
      seeded[id] = m;
    }
    final df = <String, int>{};
    for (final m in seeded.values) {
      for (final w in m.keys) {
        df[w] = (df[w] ?? 0) + 1;
      }
    }
    final nDocs = seeded.length;
    final idf = {
      for (final e in df.entries)
        e.key: math.log((1 + nDocs) / (1 + e.value)) + 1,
    };
    return KeywordModel._(
      {
        for (final e in seeded.entries)
          e.key: {
            for (final t in e.value.entries) t.key: t.value * idf[t.key]!,
          },
      },
      {for (final id in ids) id: profiles[id]?.n ?? 0},
      idf,
    );
  }

  /// R-H7: cosine(TF-IDF(text), profile) * min(1, n / 5) for every class.
  Map<String, double> scores(String upperText) {
    final tf = tokenizeKeywords(upperText);
    if (tf.isEmpty) return {for (final id in _vectors.keys) id: 0};
    final q = <String, double>{
      for (final e in tf.entries)
        e.key: (1 + math.log(e.value)) * (_idf[e.key] ?? 1),
    };
    final qNorm = math.sqrt(q.values.fold(0.0, (a, b) => a + b * b));
    final out = <String, double>{};
    _vectors.forEach((id, v) {
      var dot = 0.0, vn = 0.0;
      for (final w in v.values) {
        vn += w * w;
      }
      q.forEach((t, w) {
        final p = v[t];
        if (p != null) dot += w * p;
      });
      final cos = (qNorm == 0 || vn == 0) ? 0.0 : dot / (qNorm * math.sqrt(vn));
      final cap = math.min(
        1.0,
        (_counts[id] ?? 0) / IngestionConfig.profileFullItems,
      );
      out[id] = cos * cap;
    });
    return out;
  }
}
