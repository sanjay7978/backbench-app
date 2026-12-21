// The decision record the media rows are written from (section I; since
// schema 7 it is produced by decide/fusion.dart). Pure Dart.

import 'dart:math' as math;

import '../../../core/db/enums.dart';
import 'class_scoring.dart';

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

  /// The deciding rule: the bucket name (auto, review_course...) or
  /// 'N-reimport'.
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

/// R-I: the strongest signal, as the stored [AssignSource].
AssignSource sourceOf(ClassScore s) => switch (s.strongest) {
  's_classid' || 's_code' => AssignSource.code,
  's_time' => AssignSource.time,
  _ => AssignSource.text,
};
