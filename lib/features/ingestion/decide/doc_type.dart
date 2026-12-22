// Section J: doc type, top-down, first match wins; plus tags. Pure Dart.

import '../../../core/db/enums.dart';
import '../content/text_normalizer.dart';
import '../ingestion_config.dart';
import '../rules/source_rules.dart';

/// Tag of a chat screenshot that names a course: maybe an announcement (S8).
const announcementCandidate = 'announcement_candidate';

/// Tags this module owns (the pipeline replaces them on every run).
const docTags = {
  'has_date',
  'has_marks',
  'handwritten',
  'ambiguous_lp',
  announcementCandidate,
};

class DocResult {
  const DocResult(this.docType, this.rule, this.tags);
  final DocType docType;
  final String rule;
  final List<String> tags;
}

const _months =
    'JAN(?:UARY)?|FEB(?:RUARY)?|MAR(?:CH)?|APR(?:IL)?|MAY|JUN(?:E)?|JUL(?:Y)?|'
    'AUG(?:UST)?|SEP(?:T(?:EMBER)?)?|OCT(?:OBER)?|NOV(?:EMBER)?|DEC(?:EMBER)?';
final _numDate = RegExp(
  r'(?<![\d.:/-])(\d{1,2})[/\-.](\d{1,2})(?:[/\-.](\d{2,4}))?(?![\d:])',
);
final _dayMonth = RegExp(
  '(?<![A-Z0-9])\\d{1,2}(?:ST|ND|RD|TH)?\\s?(?:OF\\s)?(?:$_months)(?![A-Z])',
);
final _monthDay = RegExp('(?<![A-Z])(?:$_months)\\.?\\s?\\d{1,2}(?![\\d:])');

/// R-J3: does the (upper-case, punctuation kept) text contain a date?
/// Numeric dates are checked for a plausible day/month so that "3.14" or
/// "08.50" do not count. Full date extraction is section L (M4).
bool hasDatePattern(String upperWithPunct) {
  for (final m in _numDate.allMatches(upperWithPunct)) {
    final a = int.parse(m.group(1)!), b = int.parse(m.group(2)!);
    final ok =
        (a >= 1 && a <= 31 && b >= 1 && b <= 12) ||
        (b >= 1 && b <= 31 && a >= 1 && a <= 12);
    // "1.5" style decimals have no year and a single-digit second part.
    if (ok && (m.group(3) != null || m.group(0)!.contains(RegExp('[/-]')))) {
      return true;
    }
  }
  return _dayMonth.hasMatch(upperWithPunct) ||
      _monthDay.hasMatch(upperWithPunct);
}

final _marks = RegExp(r'\b\d{1,2}\s?(?:MARKS?|%)');

RegExp _w(String p) => RegExp('(?<![A-Z0-9])(?:$p)(?![A-Z0-9])');

final _syllabus = [
  _w(r'COURSE\s+OBJECTIVES?'),
  _w(r'COURSE\s+OUTCOMES?'),
  _w(r'MODULE\s*[1-7]'),
  _w(r'TEXT\s*BOOKS?'),
  _w(r'REFERENCE\s+BOOKS?'),
  _w(r'L\s+T\s+P\s+J\s+C'),
  _w(r'MODE\s+OF\s+EVALUATION'),
  _w('PREREQUISITES?'),
];
final _rubric = [
  _w('RUBRICS?'),
  _w('MARKS'),
  _w('WEIGHTAGE'),
  _w('COMPONENTS?'),
  _w('CAT'),
  _w('DA'),
  _w('QUIZ(?:ZES)?'),
  _w('ASSESSMENT'),
  _w('TOTAL'),
];
final _scheduleKw = _w(
  r'QUIZ(?:ZES)?|CAT|FAT|DA|SUBMISSION|DEADLINE|DUE|PRESENTATION|REVIEW|VIVA|EXAM|TEST|LAB\s+EXAM',
);
final _important = _w(
  r'IMPORTANT|IMP|EXPECTED|FOCUS\s+ON|WILL\s+COME|SURE\s+QUESTION|REPEATED',
);
final _questionLine = RegExp(
  r'^(?:Q\s?\d|\d+[.)])|EXPLAIN|DEFINE|DERIVE|PROVE|DIFFERENTIATE|WHAT IS|WRITE A|\?\s*$',
);
final _announce = _w(
  r'CLASS\s+CANCELL?ED|NO\s+CLASS|EXTRA\s+CLASS|VENUE\s+CHANGED|RESCHEDULED|POSTPONED',
);
final _bullet = RegExp(r'^[•·*\-–o]\s|^\d+[.)]\s');

int _hits(List<RegExp> res, String t) => res.where((r) => r.hasMatch(t)).length;

/// R-J1..R-J11. [inClassWindow]: camera photo inside a live time window.
/// [generalSchedule]: R-I2 decided General, so the doc is a `schedule`.
DocResult classifyDoc({
  required NormalizedText text,
  required IngestSource source,
  required bool isChat,
  required bool hasKeyword,
  required bool inClassWindow,
  double? ocrConf,
  int? width,
  int? height,
  bool generalSchedule = false,
}) {
  final upper = text.upper;
  final chars = upper.length;
  final camera = timeTrustOf(source) == TimeTrust.strong;
  final screenshot = source == IngestSource.screenshot;

  final hasDate = hasDatePattern(text.withPunct);
  final hasMarks = _marks.hasMatch(upper);
  final lowConf = ocrConf == null || ocrConf < IngestionConfig.lowOcrConf;
  final tags = <String>[
    if (hasDate) 'has_date',
    if (hasMarks) 'has_marks',
    if (camera && chars >= IngestionConfig.timeOnlyInboxMinChars && lowConf)
      'handwritten',
  ];

  DocResult done(DocType t, String rule) => DocResult(t, rule, tags);

  if (generalSchedule) return done(DocType.schedule, 'R-I2');
  if (_hits(_syllabus, upper) >= 2) return done(DocType.syllabus, 'R-J1');
  if (_hits(_rubric, upper) >= 2 && hasMarks) {
    return done(DocType.rubric, 'R-J2');
  }
  if (hasDate && _scheduleKw.hasMatch(upper)) {
    return done(DocType.schedule, 'R-J3');
  }
  if (_important.hasMatch(upper)) return done(DocType.importantTopics, 'R-J4');
  final lines = text.withPunct.isEmpty
      ? <String>[]
      : text.withPunct.split('\n');
  if (lines.where(_questionLine.hasMatch).length >= 2) {
    return done(DocType.question, 'R-J5');
  }
  if ((isChat && hasKeyword) || _announce.hasMatch(upper)) {
    return done(DocType.announcement, 'R-J6');
  }
  // R-J7: typed text with a short title line and bullet-like lines on a
  // landscape image.
  if ((camera || screenshot) &&
      ocrConf != null &&
      ocrConf >= IngestionConfig.slideMinOcrConf &&
      lines.length >= 3 &&
      lines.first.split(' ').length <= IngestionConfig.slideTitleMaxWords &&
      lines.skip(1).where(_bullet.hasMatch).length >= 2 &&
      (width == null || height == null || width > height)) {
    return done(DocType.slide, 'R-J7');
  }
  if (camera &&
      lowConf &&
      (inClassWindow || chars < IngestionConfig.studyMinChars)) {
    return done(DocType.board, 'R-J8');
  }
  if (camera &&
      lowConf &&
      (width == null || height == null || height >= width)) {
    return done(DocType.notes, 'R-J9');
  }
  if (!camera && chars >= IngestionConfig.studyMinChars) {
    return done(DocType.document, 'R-J10');
  }
  return done(DocType.other, 'R-J11');
}
