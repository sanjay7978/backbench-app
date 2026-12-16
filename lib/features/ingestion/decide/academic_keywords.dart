// The academic keyword set (SORTING_RULES.md section F) plus the words of
// the user's own course titles. Pure Dart.

import '../ingestion_config.dart';

class AcademicKeywords {
  AcademicKeywords._(this._re, this.titleWords);

  final RegExp _re;

  /// Course-title words (>= 4 letters, minus stopwords), upper-case.
  final Set<String> titleWords;

  /// Spec keywords plus the title words of [titles].
  factory AcademicKeywords.forTitles(Iterable<String> titles) {
    final words = <String>{};
    for (final t in titles) {
      words.addAll(titleTokens(t));
    }
    final alts = <String>[
      for (final k in IngestionConfig.academicKeywords)
        _pattern(k.toUpperCase()),
      for (final w in words) w,
    ];
    return AcademicKeywords._(
      // Word boundary = not preceded/followed by a letter or digit.
      RegExp('(?<![A-Z0-9])(?:${alts.join('|')})(?![A-Z0-9])'),
      words,
    );
  }

  static String _pattern(String k) =>
      RegExp.escape(k).replaceAll(' ', r'\s+').replaceAll("'", "'?");

  /// Distinct keywords found in [upper] (normalised, upper-case text).
  Set<String> matches(String upper) => {
    for (final m in _re.allMatches(upper)) m.group(0)!,
  };

  bool hasAny(String upper) => _re.hasMatch(upper);
}

/// R-H5 / R-F: words of a course title that carry meaning: upper-case,
/// letters only, at least [IngestionConfig.titleWordMinLen] long, not a
/// stopword.
List<String> titleTokens(String title) {
  final out = <String>[];
  for (final w in title.toUpperCase().split(RegExp('[^A-Z]+'))) {
    if (w.length >= IngestionConfig.titleWordMinLen &&
        !IngestionConfig.titleStopwords.contains(w) &&
        !out.contains(w)) {
      out.add(w);
    }
  }
  return out;
}
