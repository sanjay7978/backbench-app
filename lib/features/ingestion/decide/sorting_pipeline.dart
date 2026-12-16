// Runs F -> D2 -> H -> I -> J for the photos of one IST day. Pure Dart: the
// scanner (phase 4) loads the rows and writes the outcomes.
//
// A whole day goes through at once because the day-level presence rules
// (R-D2.5 absent day, R-D2.8 lecture cluster) and the neighbour signals
// (R-H8, R-H10) look at the other photos of that day.

import '../../../core/db/enums.dart';
import '../content/content_analyzer.dart';
import '../content/text_normalizer.dart';
import '../content/visual_hint.dart';
import '../ingestion_config.dart';
import '../rules/source_rules.dart';
import '../rules/time_rules.dart';
import '../../timetable/domain/schedule.dart';
import 'academic_keywords.dart';
import 'class_scoring.dart';
import 'decision.dart';
import 'doc_type.dart';
import 'keyword_profile.dart';
import 'presence_gate.dart';
import 'study_material.dart';

/// One photo as the pipeline sees it.
class SortItem {
  const SortItem({
    required this.id,
    required this.takenAt,
    required this.source,
    this.ocrText,
    this.ocrConf,
    this.faceRatio = 0,
    this.labels = const [],
    this.width,
    this.height,
    this.tallestBlockRatio,
    this.tags = const [],
    this.keepInInbox = false,
    this.lockedClassId,
    this.locked = false,
    this.lockedByUser = false,
  });

  final String id;
  final DateTime? takenAt;
  final IngestSource source;

  /// Raw OCR text; null = the photo has not been read.
  final String? ocrText;
  final double? ocrConf;
  final double faceRatio;
  final List<ImageLabelResult> labels;
  final int? width, height;
  final double? tallestBlockRatio;

  /// Tags the row already has (blurry, clock_suspect...).
  final List<String> tags;

  /// Section N: a photo whose class vanished in a timetable re-import goes
  /// to the Inbox rather than being ignored.
  final bool keepInInbox;

  /// R-00: a user-owned photo. It is only context (day stats, neighbours).
  final bool locked;
  final String? lockedClassId;
  final bool lockedByUser;
}

/// Everything the pipeline needs besides the photos.
class SortContext {
  SortContext({
    required this.classes,
    required this.slots,
    this.cancelled = const [],
    this.overrides = const [],
    this.profiles = const {},
    DateTime? now,
  }) : keywords = AcademicKeywords.forTitles(
         [for (final c in classes) c.title],
         codes: {for (final c in classes) c.courseCode},
         classIds: {for (final c in classes) c.classId},
       ),
       model = KeywordModel.build(profiles, {
         for (final c in classes) c.classId: c.title,
       }),
       now = now ?? DateTime.now();

  final List<ClassInfo> classes;
  final List<ClassSlot> slots;
  final List<CancelledSession> cancelled;
  final List<SlotOverrideSpec> overrides;
  final Map<String, KeywordProfile> profiles;
  final DateTime now;
  final AcademicKeywords keywords;
  final KeywordModel model;

  Set<String> get userCodes => {for (final c in classes) c.courseCode};
}

/// What the pipeline decided for one photo.
class SortOutcome {
  SortOutcome({
    required this.id,
    required this.decision,
    required this.visualType,
    required this.docType,
    required this.tags,
    required this.debug,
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

  MediaStatus get status => decision.status;
}

class _Prep {
  _Prep(this.item) : norm = normalizeText(item.ocrText ?? '');
  final SortItem item;
  final NormalizedText norm;
  late VisualHint hint;
  late List<TimeCandidate> cands;
  late List<TimeCandidate> live;
  late bool camera;
  late int chars;
  late bool passes;
  late bool personal;
  String? windowKey;
  late StudyCheck study;
}

/// Decides every unlocked photo of [items] (one IST day). [items] must
/// include the day's locked photos too. Photos that were never read and are
/// not camera photos in a class window are skipped (nothing to decide on).
Map<String, SortOutcome> sortDay(List<SortItem> items, SortContext ctx) {
  final preps = <_Prep>[];
  for (final it in items) {
    final p = _Prep(it);
    p.camera = timeTrustOf(it.source) == TimeTrust.strong;
    p.hint = visualHint(it.labels);
    p.cands = it.takenAt == null
        ? const []
        : timeCandidates(
            it.takenAt!,
            ctx.slots,
            source: it.source,
            cancelled: ctx.cancelled,
            slotOverrides: ctx.overrides,
            now: ctx.now,
          );
    p.live = [
      for (final c in p.cands)
        if (c.score > 0) c,
    ];
    p.chars = p.norm.upper.length;
    p.passes = passesVisualCheck(chars: p.chars, hint: p.hint);
    p.personal = personalDominates(chars: p.chars, hint: p.hint);
    if (p.camera && p.live.isNotEmpty) {
      p.windowKey = '${p.live.first.classId}@${p.live.first.slot.startMin}';
    }
    p.study = checkStudyMaterial(
      text: p.norm,
      source: it.source,
      faceRatio: it.faceRatio,
      inClassWindow: p.windowKey != null,
      keywords: ctx.keywords,
      hint: p.hint,
      tallestBlockRatio: it.tallestBlockRatio,
    );
    preps.add(p);
  }

  // R-D2.5 / R-D2.8: day-level presence over all camera photos of the day.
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
  // class window (R-F3: it can still be filed by time + gate).
  bool decidable(_Prep p) =>
      !p.item.locked && (p.item.ocrText != null || p.windowKey != null);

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

  final out = <String, SortOutcome>{};
  SortOutcome run(_Prep p, List<NeighborRef> near) {
    final it = p.item;
    final sr = scoreClasses(
      classes: ctx.classes,
      text: p.norm,
      source: it.source,
      takenAt: it.takenAt,
      time: p.live.isEmpty ? const [] : p.cands,
      neighbors: [
        for (final n in near)
          if (n.id != it.id) n,
      ],
      keywordScores: ctx.model.scores(p.norm.upper),
      specificTokens: ctx.keywords.titleWords,
    );
    final gate = gateFor(
      GateItem(
        id: it.id,
        windowKey: p.windowKey,
        passes: p.passes,
        personal: p.personal,
      ),
      day,
    );
    var d = decide(
      study: p.study,
      source: it.source,
      scores: sr.scores,
      live: p.live,
      text: p.norm,
      userCodes: ctx.userCodes,
      gate: gate,
      personal: p.personal,
    );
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
    final top = sr.scores.take(3).toList();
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
        (d.ambiguousLp || sr.ambiguousBases.contains(chosenBase));
    return SortOutcome(
      id: it.id,
      decision: d,
      visualType: p.study.visualType,
      docType: d.status == MediaStatus.ignored ? null : doc.docType,
      tags: [...doc.tags, if (ambiguous) 'ambiguous_lp'],
      debug: {
        'sorted': IngestionConfig.pipelineVersion,
        'decision': {
          'rule': d.rule,
          'status': d.status.name,
          'reason': d.reason,
          'confidence': d.confidence,
        },
        'study': p.study.toJson(),
        'gate': gate.toJson(),
        'day': {
          'likelyAbsent': day.likelyAbsent,
          'cluster':
              p.windowKey != null && day.confirmedWindows.contains(p.windowKey),
        },
        'doc': doc.rule,
        'scores': [for (final s in top) s.toJson()],
        if (d.links.isNotEmpty) 'links': d.links,
      },
    );
  }

  // Pass 1: neighbours are the user's own photos. Pass 2: photos that were
  // not auto-filed get another look with pass 1's auto-filed photos as
  // neighbours (R-H8).
  for (final p in preps.where(decidable)) {
    out[p.item.id] = run(p, neighbors);
  }
  final auto1 = <NeighborRef>[
    for (final p in preps.where(decidable))
      if (out[p.item.id]!.status == MediaStatus.auto &&
          out[p.item.id]!.decision.classId != null &&
          p.item.takenAt != null)
        NeighborRef(
          id: p.item.id,
          classId: out[p.item.id]!.decision.classId!,
          takenAt: p.item.takenAt!,
          source: p.item.source,
        ),
  ];
  if (auto1.isNotEmpty) {
    final all = [...neighbors, ...auto1];
    for (final p in preps.where(decidable)) {
      if (out[p.item.id]!.status == MediaStatus.auto) continue;
      out[p.item.id] = run(p, all);
    }
  }
  return out;
}
