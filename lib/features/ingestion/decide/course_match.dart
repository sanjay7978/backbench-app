// Which of the user's courses does a text talk about? BM25 over a per-class
// document (title + syllabus + learned words), whole syllabus phrases, the
// class venue, and the course code in the header/footer zone. Pure Dart.
// (docs/pipeline.md S5 "Zones", S7 "Per-course text scores"; plan P3.)

import 'dart:math' as math;

import '../../subjects/syllabus/syllabus_parser.dart' show SyllabusModule;
import '../content/text_normalizer.dart';
import '../ingestion_config.dart';
import '../pipeline_config.dart';
import 'keyword_profile.dart' show tokenizeKeywords;

/// The stored profile of a class as the sorter reads it (`course_profiles`):
/// syllabus modules and learned words.
class CourseProfileData {
  const CourseProfileData({this.modules = const [], this.learned = const {}});
  final List<SyllabusModule> modules;
  final Map<String, double> learned;
}

/// What the matcher needs to know about one class.
class CourseDoc {
  const CourseDoc({
    required this.classId,
    required this.courseCode,
    required this.title,
    this.venue,
    this.moduleTitles = const [],
    this.topics = const [],
    this.learned = const {},
  });

  final String classId, courseCode, title;
  final String? venue;
  final List<String> moduleTitles;

  /// Topic phrases of all modules (a lab's experiments are topics too).
  final List<String> topics;

  /// Learned word -> weight (from `class_keywords`).
  final Map<String, double> learned;
}

/// The text evidence of one class for one text.
class CourseMatch {
  const CourseMatch({
    this.bm25 = 0,
    this.bm25Ref = 0,
    this.phraseHits = 0,
    this.venueHit = 0,
    this.zoneHit = 0,
  });
  static const none = CourseMatch();

  /// 0..1, absolute: raw BM25 / [bm25Ref], see [CourseMatcher.match].
  final double bm25;

  /// The course's own reference score (raw BM25 of its own topic phrases).
  final double bm25Ref;

  /// Distinct multi-word syllabus phrases found whole in the text.
  final int phraseHits;

  /// 1 when the class venue is written in the text.
  final double venueHit;

  /// 1 when the course code or class id is in the header or footer zone.
  final double zoneHit;
}

// Words of the academic keyword list ("quiz", "module"...): in every class's
// notes, so they say nothing about which course.
final _genericWords = {
  for (final k in IngestionConfig.academicKeywords)
    if (!k.contains(' ')) k.toUpperCase(),
  ...IngestionConfig.titleStopwords,
};

/// Words of an upper-case text that can tell courses apart: letters only,
/// >= 3 long, no stopwords, no course codes, no generic academic words.
/// Returns word -> count.
Map<String, int> matchTokens(String upper) => {
  for (final e in tokenizeKeywords(upper).entries)
    if (!_genericWords.contains(e.key)) e.key: e.value,
};

/// A phrase as upper-case words joined by single spaces (letters/digits).
String _phraseKey(String s) =>
    s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), ' ').trim();

class CourseMatcher {
  CourseMatcher._(this._classes, this._idf, this._avgLen) {
    for (final c in _classes) {
      c.ref = _reference(c);
    }
  }

  final List<_ClassDoc> _classes;
  final Map<String, double> _idf;
  final double _avgLen;

  factory CourseMatcher.build(Iterable<CourseDoc> docs) {
    final classes = <_ClassDoc>[];
    for (final d in docs) {
      final tf = <String, double>{};
      void add(String text, [double w = 1]) {
        matchTokens(text.toUpperCase()).forEach((t, c) {
          tf[t] = (tf[t] ?? 0) + c * w;
        });
      }

      add(d.title);
      for (final m in d.moduleTitles) {
        add(m);
      }
      for (final t in d.topics) {
        add(t);
      }
      // Learned words are weighted, with a cap so one busy class cannot
      // swamp the others.
      for (final e in d.learned.entries) {
        final w = e.key.toUpperCase();
        if (w.length < IngestionConfig.keywordMinLen ||
            _genericWords.contains(w)) {
          continue;
        }
        tf[w] = (tf[w] ?? 0) + math.min(e.value, PipelineConfig.learnedTfCap);
      }
      final phrases = <String>{
        for (final p in [...d.moduleTitles, ...d.topics])
          if (_phraseKey(p).contains(' ')) _phraseKey(p),
      };
      classes.add(
        _ClassDoc(
          d.classId,
          d.courseCode,
          tf,
          tf.values.fold(0.0, (a, b) => a + b),
          phrases.toList(),
          _venuePattern(d.venue),
          matchTokens(d.title.toUpperCase()).keys.toList(),
        ),
      );
    }
    // IDF over the user's classes only (each class is one document).
    final n = classes.length;
    final df = <String, int>{};
    for (final c in classes) {
      for (final t in c.tf.keys) {
        df[t] = (df[t] ?? 0) + 1;
      }
    }
    final idf = {
      for (final e in df.entries)
        e.key: math.log(1 + (n - e.value + 0.5) / (e.value + 0.5)),
    };
    final avg = n == 0 ? 0.0 : classes.fold(0.0, (a, c) => a + c.length) / n;
    return CourseMatcher._(classes, idf, avg);
  }

  /// Code glues words together (`findCelebrity`, `mergeSort`), and OCR loses
  /// the capitals. A word no course knows also counts as the longest course
  /// word it ends with: FINDCELEBRITY -> CELEBRITY.
  List<String> _withGluedWords(Iterable<String> words) {
    final out = {...words};
    for (final w in words) {
      if (_idf.containsKey(w)) continue;
      for (
        var i = PipelineConfig.gluedPrefixMinLen;
        w.length - i >= PipelineConfig.gluedWordMinLen;
        i++
      ) {
        final end = w.substring(i);
        if (_idf.containsKey(end)) {
          out.add(end);
          break;
        }
      }
    }
    return out.toList();
  }

  /// Raw Okapi BM25 of [query] words against one class document.
  double _raw(_ClassDoc c, Iterable<String> query) {
    if (c.length <= 0 || _avgLen <= 0) return 0;
    final norm =
        PipelineConfig.bm25K1 *
        (1 - PipelineConfig.bm25B + PipelineConfig.bm25B * c.length / _avgLen);
    var score = 0.0;
    for (final t in query) {
      final tf = c.tf[t];
      if (tf == null) continue;
      score += (_idf[t] ?? 0) * tf * (PipelineConfig.bm25K1 + 1) / (tf + norm);
    }
    return score;
  }

  /// The course's own yardstick (no tuned constant): the median raw BM25 that
  /// each of its whole multi-word syllabus topic phrases gets as a query
  /// against its own document. A course without topic phrases uses its title
  /// words as the one reference query. 1.0 in [match] therefore means "as
  /// strong as matching one of this course's own syllabus phrases"; a text
  /// that merely shares common words with a long syllabus stays far below it.
  double _reference(_ClassDoc c) {
    final queries = <List<String>>[
      for (final p in c.phrases) matchTokens(p).keys.toList(),
    ]..removeWhere((q) => q.isEmpty);
    if (queries.isEmpty && c.titleTokens.isNotEmpty) {
      queries.add(c.titleTokens);
    }
    if (queries.isEmpty) return 0;
    final scores = [for (final q in queries) _raw(c, q)]..sort();
    final mid = scores.length ~/ 2;
    return scores.length.isOdd
        ? scores[mid]
        : (scores[mid - 1] + scores[mid]) / 2;
  }

  /// Text evidence of every class. [zones] is the normalised text of the
  /// header and footer blocks (null/empty = none).
  ///
  /// bm25 is absolute: min(1, raw BM25 of the text's distinct words against
  /// the class document / that class's own reference score). It is not
  /// divided by the best class, so a long text cannot make its best class
  /// look like a full match; classes are still ranked by it.
  Map<String, CourseMatch> match(NormalizedText text, {NormalizedText? zones}) {
    if (_classes.isEmpty) return const {};
    final query = _withGluedWords(matchTokens(text.upper).keys);
    final joined = ' ${text.joinedWords} ';
    final out = <String, CourseMatch>{};
    for (final c in _classes) {
      final raw = _raw(c, query);
      final phraseHits = c.phrases.where((p) => joined.contains(' $p ')).length;
      final venue = c.venue != null && c.venue!.hasMatch(text.upper)
          ? 1.0
          : 0.0;
      final zone =
          zones != null &&
              (zones.courseCodes.contains(c.courseCode) ||
                  zones.classIds.contains(c.classId))
          ? 1.0
          : 0.0;
      out[c.classId] = CourseMatch(
        bm25: c.ref > 0 ? math.min(1.0, raw / c.ref) : 0.0,
        bm25Ref: c.ref,
        phraseHits: phraseHits,
        venueHit: venue,
        zoneHit: zone,
      );
    }
    return out;
  }
}

class _ClassDoc {
  _ClassDoc(
    this.classId,
    this.courseCode,
    this.tf,
    this.length,
    this.phrases,
    this.venue,
    this.titleTokens,
  );
  final String classId, courseCode;
  final Map<String, double> tf;
  final double length;
  final List<String> phrases;
  final RegExp? venue;
  final List<String> titleTokens;

  /// Own reference score, set once when the matcher is built.
  double ref = 0;
}

/// `SJT505` also matches "SJT 505" (OCR often splits it); other venue
/// strings match literally. Never starts or ends inside a word.
RegExp? _venuePattern(String? venue) {
  final v = (venue ?? '').toUpperCase().trim();
  if (v.isEmpty) return null;
  final m = RegExp(r'^([A-Z]+)\s*[-/]?\s*(\d+[A-Z]?)$').firstMatch(v);
  final body = m == null
      ? RegExp.escape(v).replaceAll(r'\ ', r'\s*')
      : '${m.group(1)}\\s?${m.group(2)}';
  return RegExp('(?<![A-Z0-9])$body(?![A-Z0-9])');
}

/// Text of the header and footer zones of an image (S5 "Zones").
/// [blocks] are (text, top, bottom) in image pixels, [height] the image
/// height. A block is footer when its top is at or below
/// [PipelineConfig.footerFrom] of the height, header when its bottom is at or
/// above [PipelineConfig.headerTo].
({String header, String footer}) zoneTexts(
  Iterable<({String text, double top, double bottom})> blocks,
  double height,
) {
  if (height <= 0) return (header: '', footer: '');
  final h = <String>[], f = <String>[];
  for (final b in blocks) {
    if (b.top >= PipelineConfig.footerFrom * height) {
      f.add(b.text);
    } else if (b.bottom <= PipelineConfig.headerTo * height) {
      h.add(b.text);
    }
  }
  return (header: h.join('\n'), footer: f.join('\n'));
}
