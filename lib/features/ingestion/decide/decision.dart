// Section I: the decision. Pure Dart.

import 'dart:math' as math;

import '../../../core/db/enums.dart';
import '../content/text_normalizer.dart';
import '../ingestion_config.dart';
import '../rules/source_rules.dart';
import '../rules/time_rules.dart';
import 'class_scoring.dart';
import 'presence_gate.dart';
import 'study_material.dart';

class SortDecision {
  const SortDecision({
    required this.status,
    required this.rule,
    this.classId,
    this.suggested,
    this.second,
    this.confidence,
    this.source = AssignSource.rule,
    this.links = const [],
    this.reason = '',
    this.ambiguousLp = false,
  });

  final MediaStatus status;

  /// The deciding rule, e.g. 'R-I3'.
  final String rule;
  final String? classId;
  final String? suggested;
  final String? second;
  final double? confidence;
  final AssignSource source;

  /// R-I2: classes a General item is linked to.
  final List<String> links;
  final String reason;

  /// R-I10 chose between theory and lab by default (tag `ambiguous_lp`).
  final bool ambiguousLp;
}

double sigmoid(double x) => 1 / (1 + math.exp(-x));

/// R-I: assign_confidence = sigmoid(best - 3).
double confidenceOf(double best) =>
    sigmoid(best - IngestionConfig.confidenceCenter);

/// R-I: the strongest signal, as the stored [AssignSource].
AssignSource sourceOf(ClassScore s) => switch (s.strongest) {
  's_classid' || 's_code' => AssignSource.code,
  's_time' => AssignSource.time,
  _ => AssignSource.text,
};

/// Applies R-I1..R-I9.
///
/// [scores] sorted best first; [live] the camera time candidates with a
/// positive score (R-D3: more than one = overlap); [gate] the presence gate
/// result for this photo (R-D2); [personal] R-D2.2 hit; [userCodes] the
/// course codes of the user's classes (R-I9).
SortDecision decide({
  required StudyCheck study,
  required IngestSource source,
  required List<ClassScore> scores,
  required List<TimeCandidate> live,
  required NormalizedText text,
  required Set<String> userCodes,
  required GateResult gate,
  required bool personal,
}) {
  final camera = timeTrustOf(source) == TimeTrust.strong;

  // R-D2.2 personal photo: ignored, the time signal is discarded.
  if (personal) {
    return const SortDecision(
      status: MediaStatus.ignored,
      rule: 'R-D2.2',
      reason: 'personal-photo labels dominate',
    );
  }
  // R-I7
  if (!study.isStudy) {
    return SortDecision(
      status: MediaStatus.ignored,
      rule: 'R-I7',
      reason: 'not study material (${study.reasonRuleIds.join(',')})',
    );
  }

  // R-I2: codes of >= 3 different user classes (exam schedule, timetable).
  final mentioned = [
    for (final s in scores)
      if (text.courseCodes.contains(s.cls.courseCode) ||
          text.classIds.contains(s.classId))
        s.classId,
  ];
  if (mentioned.length >= IngestionConfig.generalMinClasses) {
    return SortDecision(
      status: MediaStatus.general,
      rule: 'R-I2',
      source: AssignSource.code,
      links: mentioned,
      reason: 'mentions ${mentioned.length} classes',
    );
  }

  final best = scores.isEmpty ? null : scores.first;
  final second = scores.length > 1 ? scores[1] : null;
  final bestTotal = best?.total ?? 0;
  final secondTotal = second?.total ?? 0;

  // R-I1
  final withId = scores.where((s) => s.signal('s_classid') == 1).toList();
  if (withId.length == 1) {
    final s = withId.single;
    return SortDecision(
      status: MediaStatus.auto,
      rule: 'R-I1',
      classId: s.classId,
      confidence: confidenceOf(s.total),
      source: AssignSource.code,
      reason: 'class id in text',
    );
  }

  // R-I8: time says A but the text has the exact code of B.
  if (camera && live.isNotEmpty) {
    final liveIds = live.map((c) => c.classId).toSet();
    final other = scores
        .where((s) => s.signal('s_code') == 1 && !liveIds.contains(s.classId))
        .firstOrNull;
    if (other != null) {
      return SortDecision(
        status: MediaStatus.inbox,
        rule: 'R-I8',
        suggested: live.first.classId,
        second: other.classId,
        confidence: confidenceOf(bestTotal),
        source: AssignSource.code,
        reason:
            'time says ${live.first.slot.courseCode}, text says '
            '${other.cls.courseCode}',
      );
    }
  }

  // R-I3: a clear winner. On a camera photo the content must carry some of
  // the score (time + neighbours alone is a time-only decision: R-I4).
  if (best != null &&
      bestTotal >= IngestionConfig.autoScore &&
      bestTotal - secondTotal >= IngestionConfig.autoMargin &&
      (!camera || best.contentPart >= IngestionConfig.contentSignalMin)) {
    return SortDecision(
      status: MediaStatus.auto,
      rule: 'R-I3',
      classId: best.classId,
      confidence: confidenceOf(bestTotal),
      source: sourceOf(best),
      reason:
          'best ${bestTotal.toStringAsFixed(2)} vs '
          '${secondTotal.toStringAsFixed(2)}',
    );
  }

  // R-I10 (new 2026-12-16): theory and lab of one course are the top two and
  // only each other stand in the way of R-I3. R-H9 picks one; the item is
  // linked to both so it shows under the course either way.
  if (best != null &&
      second != null &&
      bestTotal >= IngestionConfig.pairMinScore &&
      bestTotal - secondTotal < IngestionConfig.autoMargin &&
      best.cls.baseCode == second.cls.baseCode &&
      best.cls.isLab != second.cls.isLab &&
      (scores.length < 3 ||
          bestTotal - scores[2].total >= IngestionConfig.autoMargin) &&
      (!camera || best.contentPart >= IngestionConfig.contentSignalMin)) {
    final pick = pickLabOrTheory([best, second], text.upper);
    return SortDecision(
      status: MediaStatus.auto,
      rule: 'R-I10',
      classId: pick.winner.classId,
      confidence: confidenceOf(bestTotal),
      source: sourceOf(best),
      links: [best.classId, second.classId],
      ambiguousLp: pick.ambiguous,
      reason: 'theory/lab pair ${best.cls.courseCode}/${second.cls.courseCode}',
    );
  }

  // R-I4: camera photo in a core window, no overlap, nothing in the text
  // pointing elsewhere, and the presence gate passes.
  if (camera && live.length == 1 && live.first.zone == TimeZoneKind.core) {
    final c = live.first;
    final pointsElsewhere = scores.any(
      (s) =>
          s.classId != c.classId &&
          (s.signal('s_code') > 0 ||
              s.signal('s_title') > 0 ||
              s.signal('s_faculty') > 0),
    );
    if (!pointsElsewhere && gate.allowed) {
      final own = scores.where((s) => s.classId == c.classId).firstOrNull;
      return SortDecision(
        status: MediaStatus.auto,
        rule: 'R-I4',
        classId: c.classId,
        confidence: confidenceOf(own?.total ?? bestTotal),
        source: AssignSource.time,
        reason: 'time-only, presence gate ${gate.rule}',
      );
    }
  }

  // R-F4 amended (2026-12-16): a camera photo in a window that fails the
  // presence gate and has text but no academic evidence is ignored.
  if (camera &&
      live.isNotEmpty &&
      text.upper.isNotEmpty &&
      !gate.allowed &&
      !study.hasEvidence) {
    return SortDecision(
      status: MediaStatus.ignored,
      rule: 'R-F4',
      reason: 'presence gate failed (${gate.rule}), no academic evidence',
    );
  }

  // R-I9: course codes of other students' classes are no signal.
  final unknownCodes = [
    for (final c in text.courseCodes)
      if (!userCodes.contains(c)) c,
  ];

  // R-I5
  if (best != null && bestTotal >= IngestionConfig.suggestScore) {
    return SortDecision(
      status: MediaStatus.inbox,
      rule: 'R-I5',
      suggested: best.classId,
      second: second != null && secondTotal >= IngestionConfig.secondSuggestMin
          ? second.classId
          : null,
      confidence: confidenceOf(bestTotal),
      source: sourceOf(best),
      reason: 'best ${bestTotal.toStringAsFixed(2)} below the auto rules',
    );
  }

  // R-I9: nothing else matched; screenshots and chat images are ignored.
  if (unknownCodes.isNotEmpty && !camera) {
    return SortDecision(
      status: MediaStatus.ignored,
      rule: 'R-I9',
      reason: 'course code ${unknownCodes.first} is not in the timetable',
    );
  }
  // R-I6 (R-I9 for a camera photo in a window also lands here)
  return SortDecision(
    status: MediaStatus.inbox,
    rule: unknownCodes.isNotEmpty ? 'R-I9' : 'R-I6',
    confidence: confidenceOf(bestTotal),
    reason: 'study material, no class stands out',
  );
}
