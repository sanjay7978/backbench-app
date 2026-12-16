// R-E1..R-E3: what to do with an image given its blur score and brightness.
// Pure Dart. Duplicates (R-E4/R-E5) live in duplicate_rules.dart.

import '../ingestion_config.dart';

enum QualityOutcome {
  /// Status `ignored`.
  ignore,

  /// Keep, tag `blurry` (lower priority in PDF export).
  keepBlurry,
  ok,
}

class QualityVerdict {
  const QualityVerdict(this.outcome, [this.rule]);
  final QualityOutcome outcome;

  /// Rule that fired: 'R-E1', 'R-E2' or 'R-E3'; null when ok.
  final String? rule;

  bool get isIgnored => outcome == QualityOutcome.ignore;
  bool get isBlurry => outcome == QualityOutcome.keepBlurry;

  @override
  String toString() => 'QualityVerdict($outcome, $rule)';
}

/// [blur] is the Laplacian variance, [brightness] the mean luminance 0..255,
/// both measured on the 512 px analysis image.
///
/// R-E1 and R-E3 apply to camera photos only (amended 2026-12-16 after the
/// device eval): they target pocket shots and shaky frames. Screenshots and
/// forwarded images are sharp by nature, and dark-mode chats or white
/// document pages would otherwise be dropped before their text is read.
QualityVerdict qualityVerdict(
  double blur,
  double brightness, {
  bool isCamera = true,
}) {
  if (!isCamera) return const QualityVerdict(QualityOutcome.ok, null);
  // R-E1: hard blur -> ignored.
  // TODO(M3): keep (tag blurry) when OCR later finds >= 30 chars.
  if (blur < IngestionConfig.blurHard) {
    return const QualityVerdict(QualityOutcome.ignore, 'R-E1');
  }
  // R-E3: pocket shots and blank frames.
  if (brightness < IngestionConfig.brightnessMin ||
      brightness > IngestionConfig.brightnessMax) {
    return const QualityVerdict(QualityOutcome.ignore, 'R-E3');
  }
  // R-E2: soft blur -> keep, flag.
  if (blur < IngestionConfig.blurSoft) {
    return const QualityVerdict(QualityOutcome.keepBlurry, 'R-E2');
  }
  return const QualityVerdict(QualityOutcome.ok);
}
