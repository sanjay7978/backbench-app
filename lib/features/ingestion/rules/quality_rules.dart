// R-E1..R-E3: what the pixels say about a photo's quality. Pure Dart.
// Duplicates (R-E4/R-E5) live in duplicate_rules.dart.
//
// Since pipeline v12 quality never drops a photo: blurry and dark camera
// photos are tagged, still read (OCR), and only lower P(study) in the fusion
// step (decide/fusion.dart).

import '../ingestion_config.dart';

class QualityVerdict {
  const QualityVerdict({this.blurry = false, this.dark = false});

  /// Tag `blurry`: Laplacian variance below [IngestionConfig.blurSoft]
  /// (R-E2; below [IngestionConfig.blurHard] is R-E1).
  final bool blurry;

  /// Tag `dark`: mean luminance outside the allowed range (R-E3).
  final bool dark;

  bool get isOk => !blurry && !dark;

  @override
  String toString() => 'QualityVerdict(blurry: $blurry, dark: $dark)';
}

/// [blur] is the Laplacian variance, [brightness] the mean luminance 0..255,
/// both measured on the 512 px analysis image.
///
/// Camera photos only (amended 2026-12-16 after the device eval): screenshots
/// and forwarded images are sharp by nature, and dark-mode chats or white
/// document pages would otherwise be flagged.
QualityVerdict qualityVerdict(
  double blur,
  double brightness, {
  bool isCamera = true,
}) {
  if (!isCamera) return const QualityVerdict();
  return QualityVerdict(
    blurry: blur < IngestionConfig.blurSoft,
    dark:
        brightness < IngestionConfig.brightnessMin ||
        brightness > IngestionConfig.brightnessMax,
  );
}
