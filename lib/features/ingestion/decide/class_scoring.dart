// Section H: score every class of the user. Pure Dart.

import 'dart:math' as math;

import '../content/text_normalizer.dart';
import '../ingestion_config.dart';
import '../rules/source_rules.dart';
import '../rules/time_rules.dart';
import '../pipeline_config.dart';
import 'academic_keywords.dart';
import 'course_match.dart';

/// One class of the active semester (what scoring needs to know).
class ClassInfo {
  const ClassInfo({
    required this.classId,
    required this.courseCode,
    required this.title,
    this.faculty,
    this.slots = const [],
    this.venue,
    this.facultyShared = false,
  });

  final String classId;
  final String courseCode;
  final String title;
  final String? faculty;
  final List<String> slots;
  final String? venue;

  /// The faculty teaches 2+ of the user's courses: the name only narrows.
  final bool facultyShared;

  /// `BCSE301` of `BCSE301L`: theory and lab share it (R-H9).
  String get baseCode => courseCode.length > 1
      ? courseCode.substring(0, courseCode.length - 1)
      : courseCode;

  bool get isLab => courseCode.endsWith('P');
}

/// Another item taken near this one that is already filed (R-H8, R-H10).
class NeighborRef {
  const NeighborRef({
    required this.id,
    required this.classId,
    required this.takenAt,
    required this.source,
    this.byUser = false,
  });

  final String id;
  final String classId;
  final DateTime takenAt;
  final IngestSource source;

  /// The user filed it (status `user`): R-H10.
  final bool byUser;
}

/// Signal names, in the order of the R-H11 formula.
const signalNames = [
  's_classid',
  's_code',
  's_slot',
  's_faculty',
  's_facultyid',
  's_title',
  's_time',
  's_bm25',
  's_phrase',
  's_venue',
  's_zone',
  's_neighbor',
  's_recent_user',
];

const _weights = {
  's_classid': IngestionConfig.wClassId,
  's_code': IngestionConfig.wCode,
  's_slot': IngestionConfig.wSlot,
  's_faculty': IngestionConfig.wFaculty,
  // Only steers P(course), like venue and zone below.
  's_facultyid': 0.0,
  's_title': IngestionConfig.wTitle,
  's_time': IngestionConfig.wTime,
  's_bm25': IngestionConfig.wBm25,
  's_phrase': IngestionConfig.wPhrase,
  // Venue and zone only steer P(course) (a_venue, a_code_zone); they are not
  // "the text matches a class" evidence for P(study).
  's_venue': 0.0,
  's_zone': 0.0,
  's_neighbor': IngestionConfig.wNeighbor,
  's_recent_user': IngestionConfig.wRecentUser,
};

class ClassScore {
  ClassScore(this.cls, this.signals) {
    _recompute();
  }

  final ClassInfo cls;

  /// Signal values in [0, 1].
  final Map<String, double> signals;
  late double total;

  /// Distinct syllabus phrases of this class found whole in the text.
  int phraseHits = 0;

  /// The course's own BM25 reference score (1.0 of s_bm25).
  double bm25Ref = 0;

  /// R-H9 resolved against a sibling: this class lost the shared text signals.
  bool lostToSibling = false;

  String get classId => cls.classId;

  double signal(String name) => signals[name] ?? 0;

  /// Weighted contribution of one signal (R-H11).
  double part(String name) => signal(name) * _weights[name]!;

  /// Weighted score from signals that read the image content (not time,
  /// neighbours or the user's previous move).
  double get contentPart =>
      total - part('s_time') - part('s_neighbor') - part('s_recent_user');

  /// The strongest weighted signal.
  String get strongest {
    var best = 's_time';
    var bestV = -1.0;
    for (final n in signalNames) {
      if (part(n) > bestV) {
        bestV = part(n);
        best = n;
      }
    }
    return best;
  }

  void _recompute() {
    total = signalNames.fold(0.0, (a, n) => a + part(n));
  }

  void zeroTextSignals() {
    for (final n in const [
      's_code',
      's_title',
      's_faculty',
      's_facultyid',
      's_bm25',
      's_phrase',
      's_zone',
    ]) {
      signals[n] = 0;
    }
    lostToSibling = true;
    _recompute();
  }

  Map<String, Object?> toJson() => {
    'classId': classId,
    'course': cls.courseCode,
    'total': double.parse(total.toStringAsFixed(3)),
    if (phraseHits > 0) 'phrase_hits': phraseHits,
    'signals': {
      for (final e in signals.entries)
        if (e.value != 0) e.key: double.parse(e.value.toStringAsFixed(3)),
    },
    if (lostToSibling) 'h9': 'lost',
  };
}

/// Levenshtein distance, giving up (returning max + 1) beyond [max].
int levenshtein(String a, String b, {int max = 1}) {
  if ((a.length - b.length).abs() > max) return max + 1;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0);
    cur[0] = i;
    var rowMin = cur[0];
    for (var j = 1; j <= b.length; j++) {
      final c = a[i - 1] == b[j - 1] ? 0 : 1;
      cur[j] = [
        prev[j] + 1,
        cur[j - 1] + 1,
        prev[j - 1] + c,
      ].reduce((x, y) => x < y ? x : y);
      if (cur[j] < rowMin) rowMin = cur[j];
    }
    if (rowMin > max) return max + 1;
    prev = cur;
  }
  return prev[b.length];
}

/// R-H4 faculty tokens: letters only, > 2 chars, no titles (dr, prof...).
List<String> facultyTokens(String? faculty) => [
  for (final t in (faculty ?? '').toUpperCase().split(RegExp('[^A-Z]+')))
    if (t.length > 2 && !IngestionConfig.facultyTitles.contains(t)) t,
];

final _vitEmail = RegExp(r'([A-Z]+(?:\.[A-Z]+)*)\d*\s*@\s*VIT(?![A-Z])');

/// Does [text] hold the VIT email ("jane.d@vit.ac.in") or the full name
/// ("JANE D") of [faculty]? Exact, unlike R-H4, which accepts one part of the
/// name with a typo. A one-word name is too common to identify anyone.
bool namesLecturer(String text, String? faculty) {
  final parts = [
    for (final t in (faculty ?? '').toUpperCase().split(RegExp('[^A-Z]+')))
      if (t.isNotEmpty && !IngestionConfig.facultyTitles.contains(t)) t,
  ];
  if (parts.length < 2 ||
      !parts.any((t) => t.length >= IngestionConfig.facultyMinTokenLen)) {
    return false;
  }
  final upper = text.toUpperCase();
  final joined = parts.join();
  if (_vitEmail
      .allMatches(upper)
      .any((m) => m.group(1)!.replaceAll('.', '') == joined)) {
    return true;
  }
  // Not when it is the start of some other email address.
  final name = parts.join(r'[^A-Z0-9]+');
  return RegExp('(?<![A-Z0-9])$name(?![A-Z0-9]|\\s*@)').hasMatch(upper);
}

final _baseCodeOnly = RegExp(r'(?<![A-Z0-9])([A-Z]{4}\d{3})(?![A-Z0-9])');

const _labWords = [
  'LAB',
  'EXPERIMENT',
  'EXERCISE',
  'RECORD',
  'OBSERVATION',
  'VIVA',
  'PROGRAM OUTPUT',
  'AIM:',
  'PROCEDURE',
];
const _theoryWords = ['CAT', 'MODULE', 'UNIT', 'SYLLABUS'];

bool _hasWord(String upper, String w) =>
    RegExp('(?<![A-Z0-9])${RegExp.escape(w)}(?![A-Z0-9])').hasMatch(upper) ||
    (w.endsWith(':') && upper.contains(w));

/// R-H5: do >= 2 distinct generic title tokens of one course appear next to
/// each other in the text (e.g. "network security")?
bool _genericPhrase(Iterable<String> generic, NormalizedText text) {
  final g = generic.toSet();
  final w = text.wordsNoPunct;
  final n = IngestionConfig.genericPhraseMinTokens;
  for (var i = 0; i + n <= w.length; i++) {
    final run = w.sublist(i, i + n);
    if (run.every(g.contains) && run.toSet().length == n) return true;
  }
  return false;
}

/// R-H9 steps 1-4 for a theory/lab [group] of one base code: time, lab
/// words, theory words, else theory flagged ambiguous.
({ClassScore winner, bool ambiguous}) pickLabOrTheory(
  List<ClassScore> group,
  String upper,
) {
  // 1. time matches exactly one of them
  final timed = group.where((g) => g.signal('s_time') > 0).toList();
  if (timed.length == 1) return (winner: timed.single, ambiguous: false);
  // 2./3. words
  ClassScore? winner;
  if (_labWords.any((w) => _hasWord(upper, w))) {
    winner = group.where((g) => g.cls.isLab).firstOrNull;
  } else if (_theoryWords.any((w) => _hasWord(upper, w))) {
    winner = group.where((g) => !g.cls.isLab).firstOrNull;
  }
  if (winner != null) return (winner: winner, ambiguous: false);
  // 4. else theory, flagged ambiguous
  return (
    winner: group.where((g) => !g.cls.isLab).firstOrNull ?? group.first,
    ambiguous: true,
  );
}

/// R-H1..R-H11 for every class. [time] are the item's time candidates
/// (R-H6; already reduced for screenshots, empty for untrusted sources).
/// Returns the scores sorted best first. [ambiguousLp] is set when R-H9
/// step 4 guessed between L and P siblings (UI shows both anyway).
class ScoreResult {
  ScoreResult(this.scores, this.ambiguousBases);
  final List<ClassScore> scores;

  /// Base codes (BCSE301) whose L/P choice was R-H9 step 4 (a guess).
  final Set<String> ambiguousBases;
}

ScoreResult scoreClasses({
  required List<ClassInfo> classes,
  required NormalizedText text,
  required IngestSource source,
  required DateTime? takenAt,
  required List<TimeCandidate> time,
  required List<NeighborRef> neighbors,
  required Map<String, CourseMatch> matches,
  Set<String>? specificTokens,
  Map<String, double> dayPrior = const {},
}) {
  final specific =
      specificTokens ?? specificTitleTokens([for (final c in classes) c.title]);
  final words = text.wordsNoPunct.toSet();
  final joined = text.joinedWords;
  final baseOnly = {
    for (final m in _baseCodeOnly.allMatches(text.upper)) m.group(1)!,
  };
  // Base codes seen with a wrong/missing suffix (BCSE301 vs BCSE301P).
  final seenBases = {
    for (final c in text.courseCodes) c.substring(0, c.length - 1),
    ...baseOnly,
  };
  final timeById = {
    for (final c in time)
      if (!c.clockSuspect) c.classId: c.score,
  };
  final strongTrust = timeTrustOf(source) == TimeTrust.strong;

  double neighborScore(String classId, {required bool userOnly}) {
    var best = 0.0;
    if (takenAt == null) return 0;
    for (final n in neighbors) {
      if (n.classId != classId) continue;
      if ((timeTrustOf(n.source) == TimeTrust.strong) != strongTrust) continue;
      if (userOnly && !n.byUser) continue;
      final mins = n.takenAt.difference(takenAt).inSeconds.abs() / 60.0;
      final v = userOnly
          ? (mins <= IngestionConfig.neighborFarMin ? 1.0 : 0.0)
          : mins <= IngestionConfig.neighborNearMin
          ? 1.0
          : mins <= IngestionConfig.neighborFarMin
          ? IngestionConfig.neighborFarScore
          : 0.0;
      if (v > best) best = v;
    }
    return best;
  }

  final scores = <ClassScore>[];
  for (final c in classes) {
    final s = <String, double>{};
    // R-H1
    s['s_classid'] = text.classIds.contains(c.classId) ? 1 : 0;
    // R-H2
    if (text.courseCodes.contains(c.courseCode)) {
      s['s_code'] = 1;
    } else if (seenBases.contains(c.baseCode)) {
      s['s_code'] = IngestionConfig.baseCodeScore;
    }
    // R-H3
    if (c.slots.any(text.slots.contains)) {
      s['s_slot'] = IngestionConfig.slotScore;
    }
    // R-H4
    final fTokens = facultyTokens(c.faculty)
        .where((t) => t.length >= IngestionConfig.facultyMinTokenLen);
    if (fTokens.any(
      (t) => words.any(
        (w) =>
            w.length >= IngestionConfig.facultyMinTokenLen &&
            levenshtein(t, w, max: IngestionConfig.facultyMaxEdits) <=
                IngestionConfig.facultyMaxEdits,
      ),
    )) {
      // A teacher of 2+ of the user's courses narrows, it does not decide.
      s['s_faculty'] = c.facultyShared ? IngestionConfig.sharedFacultyScore : 1;
    }
    // The lecturer's own email or full name, and they teach only this class:
    // as good as a course code.
    if (!c.facultyShared && namesLecturer(text.withPunct, c.faculty)) {
      s['s_facultyid'] = 1;
    }
    // R-H5 (amended 2026-12-16): full title phrase 1; specific tokens by
    // share (min 0.6); generic tokens only as an adjacent phrase 0.5.
    final tt = titleTokens(c.title);
    final phrase = titlePhrase(c.title);
    if (phrase.isNotEmpty && ' $joined '.contains(' $phrase ')) {
      s['s_title'] = 1;
    } else if (tt.isNotEmpty) {
      final spec = tt.where(specific.contains).toList();
      final found = spec.where(words.contains).length;
      if (found > 0) {
        s['s_title'] = math.max(
          IngestionConfig.specificTitleMinScore,
          found / spec.length,
        );
      } else if (_genericPhrase(tt.where((t) => !specific.contains(t)), text)) {
        s['s_title'] = IngestionConfig.genericPhraseScore;
      }
    }
    // R-H6
    s['s_time'] = timeById[c.classId] ?? dayPrior[c.classId] ?? 0;
    // R-H7 (v14): BM25 of the syllabus/title/learned words, whole syllabus
    // phrases, the venue, and the code in the header/footer zone.
    final m = matches[c.classId] ?? CourseMatch.none;
    s['s_bm25'] = m.bm25.clamp(0.0, 1.0);
    s['s_phrase'] = math.min(1.0, m.phraseHits / PipelineConfig.phraseRef);
    s['s_venue'] = m.venueHit;
    s['s_zone'] = m.zoneHit;
    // R-H8, R-H10
    s['s_neighbor'] = neighborScore(c.classId, userOnly: false);
    s['s_recent_user'] = neighborScore(c.classId, userOnly: true);
    scores.add(
      ClassScore(c, s)
        ..phraseHits = m.phraseHits
        ..bm25Ref = m.bm25Ref,
    );
  }

  // R-H9: theory vs lab of the same base code.
  final ambiguous = <String>{};
  final byBase = <String, List<ClassScore>>{};
  for (final s in scores) {
    byBase.putIfAbsent(s.cls.baseCode, () => []).add(s);
  }
  for (final group in byBase.values) {
    if (group.length < 2) continue;
    // Only when the text evidence cannot tell them apart (an exact course
    // code of one of them already did).
    if (group.any((g) => g.signal('s_code') == 1)) continue;
    final evidence = group.any(
      (g) =>
          g.signal('s_code') > 0 ||
          g.signal('s_title') > 0 ||
          g.signal('s_faculty') > 0 ||
          g.signal('s_bm25') > 0 ||
          g.signal('s_phrase') > 0,
    );
    if (!evidence) continue;
    final pick = pickLabOrTheory(group, text.upper);
    final winner = pick.winner;
    if (pick.ambiguous) ambiguous.add(group.first.cls.baseCode);
    for (final g in group) {
      if (!identical(g, winner)) g.zeroTextSignals();
    }
  }

  scores.sort((a, b) => b.total.compareTo(a.total));
  return ScoreResult(scores, ambiguous);
}
