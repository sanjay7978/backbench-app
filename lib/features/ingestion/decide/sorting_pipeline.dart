// Runs the evidence -> fusion -> bucket steps for the photos of one IST day.
// Pure Dart: the scanner (phase 4) loads the rows and writes the outcomes.
//
// A whole day goes through at once because the day-level presence evidence
// (absent day, lecture cluster), the neighbour signals and the session
// propagation look at the other photos of that day.

import '../../../core/db/enums.dart';
import '../ingestion_config.dart';
import '../pipeline_config.dart';
import 'class_scoring.dart';
import 'decision.dart';
import 'doc_type.dart';
import 'evidence.dart';
import 'fusion.dart';
import 'photo_type.dart';
import 'presence_gate.dart';
import 'sort_types.dart';

export 'sort_types.dart';

/// What the pipeline decided for one photo.
class SortOutcome {
  SortOutcome({
    required this.id,
    required this.decision,
    required this.visualType,
    required this.docType,
    required this.tags,
    required this.debug,
    required this.fusion,
    required this.features,
    this.sessionKey,
  });

  final String id;
  final SortDecision decision;
  final String visualType;
  final DocType? docType;

  /// Tags owned by the rules (has_date, ambiguous_lp...); the caller merges
  /// them with the row's other tags (see [docTags]).
  final List<String> tags;

  /// Goes into `assign_debug` / the event's `signals_json` (section Q).
  final Map<String, Object?> debug;

  /// P(study), P(course) and the bucket: becomes the `photo_evidence` row.
  final FusionDecision fusion;
  final PhotoFeatures features;
  final String? sessionKey;

  MediaStatus get status => decision.status;
}

class _Scored {
  _Scored(this.prep, this.scores, this.ambiguousBases, this.features) {
    pStudy = pStudyOf(features);
    probs = pCourse(features, scores);
  }

  final PhotoPrep prep;
  final List<ClassScore> scores;
  final Set<String> ambiguousBases;
  final PhotoFeatures features;
  late final double pStudy;
  late List<CourseProb> probs;
}

/// Decides every unlocked photo of [items] (one IST day). [items] must
/// include the day's locked photos too. Photos that were never read and are
/// not camera photos in a class window are skipped (nothing to decide on).
Map<String, SortOutcome> sortDay(
  List<SortItem> items,
  SortContext ctx, {
  bool sessions = true,
}) {
  final preps = [for (final it in items) PhotoPrep(it, ctx)];

  // Day-level presence evidence over all camera photos of the day.
  final day = evaluateDay([
    for (final p in preps)
      if (p.camera)
        GateItem(
          id: p.item.id,
          windowKey: p.windowKey,
          passes: p.passes,
          personal: p.personal,
        ),
  ]);

  // A photo is decidable when it has content, or is a camera photo in a
  // class window (it can still be filed by time).
  bool decidable(PhotoPrep p) =>
      !p.item.locked && (p.item.ocrText != null || p.windowKey != null);

  // The user's own photos are the only neighbours (R-H8/R-H10); session
  // propagation below replaces the old "second pass" over auto-filed ones.
  final neighbors = <NeighborRef>[
    for (final p in preps)
      if (p.item.locked &&
          p.item.lockedClassId != null &&
          p.item.takenAt != null)
        NeighborRef(
          id: p.item.id,
          classId: p.item.lockedClassId!,
          takenAt: p.item.takenAt!,
          source: p.item.source,
          byUser: p.item.lockedByUser,
        ),
  ];

  // Step 1: score every photo alone.
  final scored = <String, _Scored>{};
  for (final p in preps.where(decidable)) {
    final it = p.item;
    final sr = scoreClasses(
      classes: ctx.classes,
      text: p.norm,
      source: it.source,
      takenAt: it.takenAt,
      time: p.live.isEmpty ? const [] : p.cands,
      neighbors: neighbors,
      matches: ctx.matcher.match(p.norm, zones: p.zones),
      dayPrior: p.dayPrior,
      specificTokens: ctx.keywords.titleWords,
    );
    final f = buildFeatures(p, ctx, day, sr.scores);
    scored[it.id] = _Scored(p, sr.scores, sr.ambiguousBases, f);
  }

  // Step 2: session propagation. A photo that is surely course c
  // (P >= 0.9) lifts c for the photos shot minutes apart in the same room.
  // Only P(course) moves: a selfie next to a slide stays a selfie.
  // [sessions] = false is the eval ablation (NO_SESSION=1).
  final sessionOf = !sessions
      ? const <String, String>{}
      : assignSessions([
          for (final s in scored.values)
            if (s.prep.item.takenAt != null)
              (
                id: s.prep.item.id,
                takenAt: s.prep.item.takenAt!,
                tau: s.features.tau,
              ),
        ]);
  final donors = <String, Map<String, String>>{}; // session -> photo -> class
  for (final s in scored.values) {
    final key = sessionOf[s.prep.item.id];
    final top = s.probs.first;
    if (key != null &&
        top.classId != otherStudy &&
        top.p >= PipelineConfig.sessionDonorP &&
        s.pStudy >= PipelineConfig.studyLow &&
        s.features.photoType == PhotoType.material) {
      donors.putIfAbsent(key, () => {})[s.prep.item.id] = top.classId;
    }
  }
  for (final s in scored.values) {
    final key = sessionOf[s.prep.item.id];
    final group = key == null ? null : donors[key];
    if (group == null) continue;
    final bonus = <String, double>{
      for (final e in group.entries)
        if (e.key != s.prep.item.id) e.value: PipelineConfig.aSession,
    };
    if (bonus.isNotEmpty) {
      s.probs = pCourse(s.features, s.scores, sessionBonus: bonus);
    }
  }

  // Step 3: buckets, doc types, debug data.
  final out = <String, SortOutcome>{};
  for (final s in scored.values) {
    final p = s.prep, it = p.item;
    final mentioned = [
      for (final sc in s.scores)
        if (p.norm.courseCodes.contains(sc.cls.courseCode) ||
            p.norm.classIds.contains(sc.classId))
          sc.classId,
    ];
    final fusion = decideBucket(
      pStudy: s.pStudy,
      probs: s.probs,
      scores: s.scores,
      mentioned: mentioned,
      upper: p.norm.upper,
      photoType: s.features.photoType,
      ignoreReason: ignoreReasonOf(s.features),
      noAuto: sceneOtherNoAuto(s.features),
      courseHit:
          s.features.userCodeHits > 0 ||
          s.features.classIdHit ||
          s.features.specificTitleHits > 0,
    );
    var d = fusion.decision;
    if (d.status == MediaStatus.ignored && it.keepInInbox) {
      d = SortDecision(
        status: MediaStatus.inbox,
        rule: 'N-reimport',
        reason: 'its class changed in a timetable re-import',
      );
    }
    final isGeneral = d.status == MediaStatus.general;
    final doc = classifyDoc(
      text: p.norm,
      source: it.source,
      isChat: p.study.isChat,
      hasKeyword: p.study.hasKeyword,
      inClassWindow: p.windowKey != null,
      ocrConf: it.ocrConf,
      width: it.width,
      height: it.height,
      generalSchedule: isGeneral,
    );
    final top = s.scores.take(3).toList();
    final chosen =
        d.classId ?? d.suggested ?? (top.isEmpty ? null : top.first.classId);
    final chosenBase = ctx.classes
        .where((c) => c.classId == chosen)
        .firstOrNull
        ?.baseCode;
    final ambiguous =
        d.status != MediaStatus.ignored &&
        d.status != MediaStatus.general &&
        chosenBase != null &&
        (d.ambiguousLp || s.ambiguousBases.contains(chosenBase));
    final key = sessionOf[it.id];
    out[it.id] = SortOutcome(
      id: it.id,
      decision: d,
      visualType: p.study.visualType,
      docType: d.status == MediaStatus.ignored ? null : doc.docType,
      tags: [...doc.tags, ...fusion.flags, if (ambiguous) 'ambiguous_lp'],
      fusion: fusion,
      features: s.features,
      sessionKey: key,
      debug: {
        'sorted': IngestionConfig.pipelineVersion,
        'decision': {
          'rule': d.rule,
          'status': d.status.name,
          'reason': d.reason,
          'confidence': d.confidence,
        },
        'bucket': fusion.bucket.dbName,
        'p_study': double.parse(s.pStudy.toStringAsFixed(4)),
        'course_probs': [for (final c in s.probs.take(3)) c.toJson()],
        'features': s.features.toJson(),
        'study': p.study.toJson(),
        'day': {
          'likelyAbsent': day.likelyAbsent,
          'cluster': s.features.clusterConfirmed,
        },
        'doc': doc.rule,
        'scores': [for (final sc in top) sc.toJson()],
        'session': ?key,
        if (d.links.isNotEmpty) 'links': d.links,
      },
    );
  }
  return out;
}
