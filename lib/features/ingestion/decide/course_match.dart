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
    this.phraseHits = 0,
    this.venueHit = 0,
    this.zoneHit = 0,
  });
  static const none = CourseMatch();

  /// 0..1, see [CourseMatcher.match] for the normalisation.
  final double bm25;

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
  CourseMatcher._(this._classes, this._idf, this._avgLen);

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

  /// Text evidence of every class. [zones] is the normalised text of the
  /// header and footer blocks (null/empty = none).
  ///
  /// bm25 normalisation: raw Okapi BM25 over the distinct words of the text,
  /// divided by max(best raw score among the classes, [PipelineConfig.bm25Floor]).
  /// "Best class" alone would make any single stray word score 1.0; the floor
  /// is about three class-specific words, so weak matches stay low and the
  /// classes are still compared with each other (the best class of a strong
  /// match is 1.0, the others are fractions of it).
  Map<String, CourseMatch> match(NormalizedText text, {NormalizedText? zones}) {
    if (_classes.isEmpty) return const {};
    final query = matchTokens(text.upper).keys.toList();
    final raw = <String, double>{};
    var best = 0.0;
    for (final c in _classes) {
      var score = 0.0;
      if (c.length > 0 && _avgLen > 0) {
        final norm =
            PipelineConfig.bm25K1 *
            (1 -
                PipelineConfig.bm25B +
                PipelineConfig.bm25B * c.length / _avgLen);
        for (final t in query) {
          final tf = c.tf[t];
          if (tf == null) continue;
          score +=
              (_idf[t] ?? 0) * tf * (PipelineConfig.bm25K1 + 1) / (tf + norm);
        }
      }
      raw[c.classId] = score;
      if (score > best) best = score;
    }
    final denom = math.max(best, PipelineConfig.bm25Floor);
    final joined = ' ${text.joinedWords} ';
    final out = <String, CourseMatch>{};
    for (final c in _classes) {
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
        bm25: raw[c.classId]! / denom,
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
  );
  final String classId, courseCode;
  final Map<String, double> tf;
  final double length;
  final List<String> phrases;
  final RegExp? venue;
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
