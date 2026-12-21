// S8 fusion: two logistic models (P(study), P(course)) and the buckets.
// Pure Dart. Weights live in pipeline_config.dart.

import 'dart:math' as math;

import '../../../core/db/enums.dart';
import '../pipeline_config.dart';
import 'class_scoring.dart';
import 'decision.dart' show SortDecision, sigmoid, sourceOf;
import 'evidence.dart';

const otherStudy = 'other_study';

/// Where a photo ends up. [dbName] is the value stored in
/// `photo_evidence.bucket`.
enum PhotoBucket {
  auto('auto'),
  reviewCourse('review_course'),
  reviewKeep('review_keep'),
  ignore('ignore'),
  general('general'),
  excluded('excluded'),
  duplicate('duplicate');

  const PhotoBucket(this.dbName);
  final String dbName;
}

double _cap(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

/// logit P(study) (docs/pipeline.md "Is it study material?").
double studyLogit(PhotoFeatures f) {
  final g = StudyGuards.of(f);
  // Heads in front of a board are not a personal photo; with no board the
  // personal labels and the face share count in full.
  final personal = g.personalTermOn ? f.scenePersonal : 0.0;
  final selfie = g.personalTermOn ? f.faceRatio : f.selfie;
  // Raw text length alone does not lift a photo (guard-rail a).
  final ocr = g.ocrTermOn
      ? math.log(1 + f.ocrChars) / math.log(1 + PipelineConfig.ocrCharsRef)
      : 0.0;
  final kwFactor = f.camera ? 1.0 : PipelineConfig.keywordNonCameraFactor;
  // Chat / social cues only count against a photo with no academic evidence.
  final noEvidence = !f.hasEvidence && f.userCodeHits == 0 && !f.classIdHit;
  return PipelineConfig.b0 +
      PipelineConfig.wSceneAcademic * f.sceneAcademic -
      PipelineConfig.wScenePersonal * personal +
      PipelineConfig.wOcr * ocr +
      PipelineConfig.wTextMatch *
          _cap(f.textMatch / PipelineConfig.textMatchRef) +
      PipelineConfig.wKeywords *
          kwFactor *
          _cap(f.academicKwHits / PipelineConfig.keywordHitsRef) +
      PipelineConfig.wSpecific * _cap(f.specificTitleHits.toDouble()) +
      PipelineConfig.wCode *
          _cap((f.userCodeHits + (f.classIdHit ? 1 : 0)).toDouble()) +
      PipelineConfig.wSlot * (g.slotTermOn ? f.tau * f.inSlot : 0.0) +
      PipelineConfig.wPresence * (f.clusterConfirmed ? 1 : 0) -
      PipelineConfig.wAbsent * (f.dayLikelyAbsent ? 1 : 0) -
      PipelineConfig.wSelfie * _cap(selfie / PipelineConfig.selfieSaturation) -
      PipelineConfig.wChat * (f.chatCue && noEvidence ? 1 : 0) -
      PipelineConfig.wMeme * (f.memeCue ? 1 : 0) -
      PipelineConfig.wSocial * (f.socialCue && noEvidence ? 1 : 0) -
      PipelineConfig.wRegistration * (f.registrationCue ? 1 : 0) -
      PipelineConfig.wForeign *
          (f.foreignCodeHits > 0 && f.userCodeHits == 0 ? 1 : 0) -
      PipelineConfig.wBlur * (f.blurLow ? 1 : 0) -
      PipelineConfig.wDark * (f.dark ? 1 : 0);
}

double pStudyOf(PhotoFeatures f) => sigmoid(studyLogit(f));

class CourseProb {
  const CourseProb(this.classId, this.score, this.p, [this.text]);

  /// A class id, or [otherStudy].
  final String classId;
  final double score, p;

  /// The text signals behind the score: bm25_abs, bm25_ref, phrase (hit count),
  /// venue_hit, id_hit_zone. Null for [otherStudy].
  final Map<String, num>? text;

  Map<String, Object?> toJson() => {
    'classId': classId,
    'score': double.parse(score.toStringAsFixed(3)),
    'p': double.parse(p.toStringAsFixed(4)),
    'text': ?text,
  };
}

/// P(course) over the user's classes plus [otherStudy], best first.
/// [sessionBonus] (class id -> extra score) comes from session propagation.
List<CourseProb> pCourse(
  PhotoFeatures f,
  List<ClassScore> scores, {
  Map<String, double> sessionBonus = const {},
}) {
  final n = scores.length;
  final flat = 1.0 / (n + 1);
  final slot = {
    for (final c in f.slotCandidates)
      c['classId'] as String: (c['score'] as num).toDouble(),
  };
  final slotSum = slot.values.fold(0.0, (a, b) => a + b);
  double prior(String id) {
    final dist = slotSum > 0 ? (slot[id] ?? 0) / slotSum : flat;
    final v = f.tau * dist + (1 - f.tau) * flat;
    return math.max(v, PipelineConfig.priorFloor);
  }

  final textOf = {
    for (final s in scores)
      s.classId: <String, num>{
        'bm25_abs': double.parse(s.signal('s_bm25').toStringAsFixed(3)),
        'bm25_ref': double.parse(s.bm25Ref.toStringAsFixed(3)),
        'phrase': s.phraseHits,
        'venue_hit': s.signal('s_venue').round(),
        'id_hit_zone': s.signal('s_zone').round(),
      },
  };
  final raw = <(String, double)>[
    for (final s in scores)
      (
        s.classId,
        math.log(prior(s.classId)) +
            PipelineConfig.aClassId * s.signal('s_classid') +
            PipelineConfig.aCode * s.signal('s_code') +
            PipelineConfig.aFaculty * s.signal('s_faculty') +
            PipelineConfig.aTitle * s.signal('s_title') +
            PipelineConfig.aSlot * s.signal('s_slot') +
            PipelineConfig.aBm25 * s.signal('s_bm25') +
            PipelineConfig.aPhrase * s.signal('s_phrase') +
            PipelineConfig.aVenue * s.signal('s_venue') +
            PipelineConfig.aCodeZone * s.signal('s_zone') +
            PipelineConfig.aNeighbor * s.signal('s_neighbor') +
            PipelineConfig.aRecentUser * s.signal('s_recent_user') +
            (sessionBonus[s.classId] ?? 0),
      ),
    (otherStudy, math.log(flat) + PipelineConfig.aOther),
  ];
  final maxScore = raw.map((e) => e.$2).reduce(math.max);
  final exps = [for (final e in raw) math.exp(e.$2 - maxScore)];
  final sum = exps.fold(0.0, (a, b) => a + b);
  final out = [
    for (var i = 0; i < raw.length; i++)
      CourseProb(raw[i].$1, raw[i].$2, exps[i] / sum, textOf[raw[i].$1]),
  ]..sort((a, b) => b.p.compareTo(a.p));
  return out;
}

/// The bucket and everything the media row needs from it.
class FusionDecision {
  const FusionDecision({
    required this.bucket,
    required this.decision,
    required this.pStudy,
    required this.probs,
    this.topClassId,
    this.topP,
    this.secondClassId,
  });

  final PhotoBucket bucket;
  final SortDecision decision;
  final double pStudy;
  final List<CourseProb> probs;
  final String? topClassId;
  final double? topP;
  final String? secondClassId;
}

/// Buckets (docs/pipeline.md "Buckets"). [mentioned] = classes of the user
/// whose code or class id is in the text (R-I2). [scores] are the class
/// scores behind [probs]; [upper] the normalised text (theory/lab choice).
FusionDecision decideBucket({
  required double pStudy,
  required List<CourseProb> probs,
  required List<ClassScore> scores,
  required List<String> mentioned,
  required String upper,
}) {
  final byId = {for (final s in scores) s.classId: s};
  final real = [
    for (final p in probs)
      if (p.classId != otherStudy) p,
  ];
  final topAny = probs.isEmpty ? null : probs.first;
  final best = real.isEmpty ? null : real.first;
  final next = real.length > 1 ? real[1] : null;

  FusionDecision make(
    PhotoBucket bucket,
    SortDecision d, {
    double? topP,
    String? top,
  }) => FusionDecision(
    bucket: bucket,
    decision: d,
    pStudy: pStudy,
    probs: probs,
    topClassId: top ?? best?.classId,
    topP: topP ?? topAny?.p,
    secondClassId: next?.classId,
  );

  final reason = 'P(study) ${pStudy.toStringAsFixed(2)}';

  if (pStudy < PipelineConfig.studyLow) {
    return make(
      PhotoBucket.ignore,
      SortDecision(
        status: MediaStatus.ignored,
        rule: PhotoBucket.ignore.dbName,
        reason: reason,
      ),
    );
  }
  // R-I2: the codes of 3+ of the user's classes (exam schedule, timetable).
  if (mentioned.length >= 3) {
    return make(
      PhotoBucket.general,
      SortDecision(
        status: MediaStatus.general,
        rule: PhotoBucket.general.dbName,
        source: AssignSource.code,
        links: mentioned,
        reason: 'mentions ${mentioned.length} classes',
      ),
    );
  }

  // The class to suggest, only when the model leans somewhere (a flat
  // distribution would just pick an arbitrary class).
  final suggested = best != null && best.p >= PipelineConfig.suggestMinP
      ? best.classId
      : null;
  final second =
      suggested != null && next != null && next.p >= PipelineConfig.secondMinP
      ? next.classId
      : null;
  final source = best == null
      ? AssignSource.rule
      : sourceOf(byId[best.classId]!);

  if (pStudy < PipelineConfig.studyHigh) {
    return make(
      PhotoBucket.reviewKeep,
      SortDecision(
        status: MediaStatus.inbox,
        rule: PhotoBucket.reviewKeep.dbName,
        suggested: suggested,
        second: second,
        confidence: best?.p,
        source: source,
        reason: reason,
      ),
    );
  }

  // Theory and lab of one course tied at the top: file under one (R-H9) and
  // link both, so the photo shows under the course either way.
  var topP = topAny?.p ?? 0;
  if (best != null &&
      next != null &&
      topAny!.classId == best.classId &&
      best.p - next.p < PipelineConfig.pairMargin) {
    final a = byId[best.classId]!, b = byId[next.classId]!;
    if (a.cls.baseCode == b.cls.baseCode && a.cls.isLab != b.cls.isLab) {
      final pair = best.p + next.p;
      if (pair >= PipelineConfig.pairAuto) {
        final pick = pickLabOrTheory([a, b], upper);
        return make(
          PhotoBucket.auto,
          SortDecision(
            status: MediaStatus.auto,
            rule: PhotoBucket.auto.dbName,
            classId: pick.winner.classId,
            confidence: pair,
            source: sourceOf(a),
            links: [a.classId, b.classId],
            ambiguousLp: pick.ambiguous,
            reason: 'theory/lab pair ${a.cls.courseCode}/${b.cls.courseCode}',
          ),
          topP: pair,
          top: pick.winner.classId,
        );
      }
      topP = pair;
    }
  }

  if (topAny != null &&
      topAny.classId != otherStudy &&
      topP >= PipelineConfig.courseAuto) {
    return make(
      PhotoBucket.auto,
      SortDecision(
        status: MediaStatus.auto,
        rule: PhotoBucket.auto.dbName,
        classId: topAny.classId,
        confidence: topAny.p,
        source: sourceOf(byId[topAny.classId]!),
        reason: '$reason, P(course) ${topAny.p.toStringAsFixed(2)}',
      ),
    );
  }
  return make(
    PhotoBucket.reviewCourse,
    SortDecision(
      status: MediaStatus.inbox,
      rule: PhotoBucket.reviewCourse.dbName,
      suggested: suggested,
      second: second,
      confidence: best?.p,
      source: source,
      reason:
          '$reason, no course above '
          '${PipelineConfig.courseAuto.toStringAsFixed(2)}',
    ),
  );
}
