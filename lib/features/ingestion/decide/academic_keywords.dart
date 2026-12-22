// The academic keyword set (SORTING_RULES.md section F) plus the words of
// the user's own course titles. Pure Dart.

import '../content/text_normalizer.dart';
import '../ingestion_config.dart';

class AcademicKeywords {
  AcademicKeywords._(
    this._re,
    this._fixedRe,
    this.titleWords,
    this.titlePhrases,
    this.userCodes,
    this.classIds,
  );

  final RegExp _re;
  final RegExp _fixedRe;

  /// R-H5 (amended 2026-12-16): the *specific* course-title words,
  /// upper-case (generic and shared words are left out).
  final Set<String> titleWords;

  /// Full course titles as space-joined upper-case words that count as
  /// evidence (two or more words, or one specific word).
  final List<String> titlePhrases;

  /// Course codes / class ids of the user's timetable (R-F9 evidence).
  final Set<String> userCodes;
  final Set<String> classIds;

  /// Spec keywords plus the specific title words and title phrases of
  /// [titles].
  factory AcademicKeywords.forTitles(
    Iterable<String> titles, {
    Set<String> codes = const {},
    Set<String> classIds = const {},
  }) {
    final list = titles.toList();
    final words = specificTitleTokens(list);
    final phrases = <String>{};
    for (final t in list) {
      final ph = titlePhrase(t);
      final n = ph.isEmpty ? 0 : ph.split(' ').length;
      if (n >= 2 || (n == 1 && words.contains(ph))) phrases.add(ph);
    }
    final fixed = [
      for (final k in IngestionConfig.academicKeywords)
        _pattern(k.toUpperCase()),
    ];
    final alts = [
      ...fixed,
      for (final w in words) w,
      for (final p in phrases) _pattern(p),
    ];
    // Word boundary = not preceded/followed by a letter or digit.
    RegExp build(List<String> a) =>
        RegExp('(?<![A-Z0-9])(?:${a.join('|')})(?![A-Z0-9])');
    return AcademicKeywords._(
      build(alts),
      build(fixed),
      words,
      phrases.toList(),
      codes,
      classIds,
    );
  }

  static String _pattern(String k) =>
      RegExp.escape(k).replaceAll(' ', r'\s+').replaceAll("'", "'?");

  /// Distinct keywords found in [upper] (normalised, upper-case text).
  Set<String> matches(String upper) => {
    for (final m in _re.allMatches(upper)) m.group(0)!,
  };

  bool hasAny(String upper) => _re.hasMatch(upper);

  /// Distinct keywords of the fixed spec set only (no title words).
  Set<String> fixedMatches(String upper) => {
    for (final m in _fixedRe.allMatches(upper))
      m.group(0)!.replaceAll(RegExp(r'\s+'), ' '),
  };

  /// Distinct specific title words found in [words].
  Set<String> specificFound(Iterable<String> words) =>
      words.toSet().intersection(titleWords);

  /// Feature `specific_title_hits`: specific title words plus full title
  /// phrases found in [text].
  int specificHits(NormalizedText text) {
    final joined = ' ${text.joinedWords} ';
    return specificFound(text.wordsNoPunct).length +
        titlePhrases.where((p) => joined.contains(' $p ')).length;
  }

  /// R-F9 (new 2026-12-16): does the text carry academic evidence? A course
  /// code in the timetable, >= 2 distinct academic keywords, 1 specific
  /// title word, or a full course-title phrase. (The doc-type
  /// clause R-J1..R-J5 is added by the caller, see study_material.dart.)
  bool hasEvidence(NormalizedText text, {bool lenient = false}) {
    if (text.courseCodes.any(userCodes.contains) ||
        text.classIds.any(classIds.contains)) {
      return true;
    }
    // A single specific title word is strong on its own (amended 2026-12-16).
    if (specificFound(text.wordsNoPunct).isNotEmpty) return true;
    // Generic academic keywords ("important", "sir", "test", "review"...) are
    // everyday chat words: after the second device eval (2026-12-16) they
    // count only for a camera photo inside a session window, where the time
    // already says "class" (one keyword is enough there). Everywhere else the
    // item must name one of the user's subjects (code, specific word, title).
    if (lenient && fixedMatches(text.upper).isNotEmpty) return true;
    final joined = ' ${text.joinedWords} ';
    return titlePhrases.any((p) => joined.contains(' $p '));
  }
}

/// A course title as upper-case words joined by single spaces.
String titlePhrase(String title) =>
    title.toUpperCase().replaceAll(RegExp('[^A-Z0-9]+'), ' ').trim();

/// R-H5 (amended 2026-12-16): title tokens that tell courses apart. A token
/// is generic when it is in [IngestionConfig.genericTitleWords] or appears
/// in two or more of the user's (distinct) course titles; the rest are
/// specific. Theory and lab of one course count once (same token list).
Set<String> specificTitleTokens(Iterable<String> titles) {
  final counts = <String, int>{};
  final seen = <String>{};
  for (final t in titles) {
    final toks = titleTokens(t);
    if (!seen.add(toks.join(' '))) continue;
    for (final w in toks) {
      counts[w] = (counts[w] ?? 0) + 1;
    }
  }
  return {
    for (final e in counts.entries)
      if (e.value < 2 &&
          !IngestionConfig.genericTitleWords.contains(e.key.toLowerCase()))
        e.key,
  };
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
