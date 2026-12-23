// S8 fusion: two logistic models (P(study), P(course)) and the buckets.
// Pure Dart. Weights live in pipeline_config.dart.

import 'dart:math' as math;

import '../../../core/db/enums.dart';
import '../ingestion_config.dart';
import '../pipeline_config.dart';
import 'class_scoring.dart';
import 'doc_type.dart' show announcementCandidate;
import 'decision.dart' show SortDecision, sigmoid, sourceOf;
import 'evidence.dart';
import 'photo_type.dart';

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

/// P6b: a screenshot or forward that the scene model is sure is a chat,
/// social post, meme, payment screen, portal page ("other") or somebody's
/// computer screen (v22) is never filed on its own; at most it goes to review.
bool sceneOtherNoAuto(PhotoFeatures f) =>
    f.clip != null &&
    f.source != 'camera' &&
    f.clip!.other + f.clip!.screen >= PipelineConfig.sceneOtherNoAuto;

/// Early exit (P6b): the scene model is sure the photo is personal and there
/// is no text to say otherwise.
bool sceneEarlyExit(PhotoFeatures f) =>
    f.clip != null &&
    f.clip!.personal >= PipelineConfig.sceneEarlyExitPersonal &&
    f.ocrChars < IngestionConfig.studyMinChars;

/// Why a photo is ignored before its score counts, or null.
String? ignoreReasonOf(PhotoFeatures f) => switch (f) {
  _ when f.blankImage => 'blank image',
  _ when f.lockScreen => 'lock screen',
  _ when sceneEarlyExit(f) => 'personal scene, little text',
  _ => null,
};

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
            PipelineConfig.aCode * s.signal('s_facultyid') +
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
    this.flags = const [],
  });

  final PhotoBucket bucket;
  final SortDecision decision;
  final double pStudy;
  final List<CourseProb> probs;
  final String? topClassId;
  final double? topP;
  final String? secondClassId;

  /// Tags the decision adds (`announcement_candidate`).
  final List<String> flags;
}

/// Buckets (docs/pipeline.md "Buckets"). [mentioned] = classes of the user
/// whose code or class id is in the text (R-I2). [scores] are the class
/// scores behind [probs]; [upper] the normalised text (theory/lab choice).
///
/// [photoType] (S7) guards the result: a portal page or document never reaches
/// a class (General); a chat is never filed on its own (review, flagged
/// `announcement_candidate` when [courseHit]). Ignore stays ignore.
FusionDecision decideBucket({
  required double pStudy,
  required List<CourseProb> probs,
  required List<ClassScore> scores,
  required List<String> mentioned,
  required String upper,
  PhotoType photoType = PhotoType.material,
  bool courseHit = false,
  String? ignoreReason,
  bool noAuto = false,
}) {
  final r = _decideCore(
    ignoreReason: ignoreReason,
    pStudy: pStudy,
    probs: probs,
    scores: scores,
    mentioned: mentioned,
    upper: upper,
    photoType: photoType,
  );
  final chat = photoType == PhotoType.chat;
  if (!chat && !(noAuto && r.bucket == PhotoBucket.auto)) return r;
  if (r.bucket != PhotoBucket.auto &&
      r.bucket != PhotoBucket.reviewCourse &&
      r.bucket != PhotoBucket.reviewKeep) {
    return r;
  }
  final d = r.decision;
  return FusionDecision(
    bucket: PhotoBucket.reviewKeep,
    decision: SortDecision(
      status: MediaStatus.inbox,
      rule: PhotoBucket.reviewKeep.dbName,
      suggested: d.suggested ?? d.classId,
      second: d.second,
      confidence: d.confidence,
      source: d.source,
      reason: chat
          ? 'chat screenshot: ${d.reason}'
          : 'chat/social/portal scene: ${d.reason}',
    ),
    pStudy: r.pStudy,
    probs: r.probs,
    topClassId: r.topClassId,
    topP: r.topP,
    secondClassId: r.secondClassId,
    flags: [if (chat && courseHit) announcementCandidate],
  );
}

FusionDecision _decideCore({
  required double pStudy,
  required List<CourseProb> probs,
  required List<ClassScore> scores,
  required List<String> mentioned,
  required String upper,
  required PhotoType photoType,
  String? ignoreReason,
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

  if (ignoreReason != null || pStudy < PipelineConfig.studyLow) {
    return make(
      PhotoBucket.ignore,
      SortDecision(
        status: MediaStatus.ignored,
        rule: PhotoBucket.ignore.dbName,
        reason: ignoreReason == null ? reason : '$ignoreReason; $reason',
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

  // S7: a portal page or a document belongs to no class.
  if (photoType == PhotoType.portal || photoType == PhotoType.document) {
    final rule = photoType == PhotoType.portal
        ? 'type_portal'
        : 'type_document';
    return make(
      PhotoBucket.general,
      SortDecision(
        status: MediaStatus.general,
        rule: rule,
        source: AssignSource.rule,
        links: mentioned,
        reason: '${photoType.name} page, $reason',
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
