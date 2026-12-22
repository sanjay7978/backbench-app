// What the board stage found for one photo, in the form stored under
// `assign_debug.board` (no schema change) and read back by the sorter.

import 'board_quality.dart';
import 'board_region.dart';

class BoardReading {
  const BoardReading({
    this.type,
    this.areaRatio,
    this.confidence,
    this.sharpness,
    this.meanLuma,
    this.clippedFraction,
    this.glareRatio,
    this.ocrRotation = 0,
    this.ocrOnCrop = false,
  });

  /// No board found (OCR ran on the full frame).
  const BoardReading.none({int ocrRotation = 0})
    : this(ocrRotation: ocrRotation);

  factory BoardReading.found(
    BoardRegion r,
    BoardQuality? q, {
    required int ocrRotation,
    required bool ocrOnCrop,
  }) => BoardReading(
    type: r.type,
    areaRatio: r.areaRatio,
    confidence: r.confidence,
    sharpness: q?.sharpness,
    meanLuma: q?.meanLuma,
    clippedFraction: q?.clippedFraction,
    glareRatio: q?.glareRatio,
    ocrRotation: ocrRotation,
    ocrOnCrop: ocrOnCrop,
  );

  final String? type;
  final double? areaRatio, confidence;

  /// Quality of the crop (null when no board or no crop could be made).
  final double? sharpness, meanLuma, clippedFraction, glareRatio;

  /// Rotation (0, 90, 270) of the OCR run whose text was kept.
  final int ocrRotation;

  /// The kept text came from the crop (false = full frame).
  final bool ocrOnCrop;

  bool get found => type != null;

  Map<String, Object?> toJson() => {
    'board_type': type,
    'board_area_ratio': areaRatio,
    'board_confidence': confidence,
    'sharpness': sharpness,
    'mean_luma': meanLuma,
    'clipped': clippedFraction,
    'glare_ratio': glareRatio,
    'ocr_rotation': ocrRotation,
    'ocr_on_crop': ocrOnCrop,
  };

  factory BoardReading.fromJson(Map<String, Object?> j) {
    double? d(String k) => (j[k] as num?)?.toDouble();
    return BoardReading(
      type: j['board_type'] as String?,
      areaRatio: d('board_area_ratio'),
      confidence: d('board_confidence'),
      sharpness: d('sharpness'),
      meanLuma: d('mean_luma'),
      clippedFraction: d('clipped'),
      glareRatio: d('glare_ratio'),
      ocrRotation: (j['ocr_rotation'] as num?)?.toInt() ?? 0,
      ocrOnCrop: j['ocr_on_crop'] as bool? ?? false,
    );
  }
}
