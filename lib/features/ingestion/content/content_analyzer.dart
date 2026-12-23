// What we read out of one image: OCR text + blocks, image labels, faces.
// Pure Dart interface (R-G1, R-D3 v1.5). The ML Kit implementation lives in
// mlkit_content_analyzer.dart (the only file that imports the plugins), so
// iOS (Apple Vision) or MobileCLIP can replace it later.

import '../ingestion_config.dart';
import '../pipeline_config.dart';
import '../rules/source_rules.dart';
import '../board/board_reading.dart';
import '../scene/scene_classifier.dart';

/// Axis-aligned box in image pixels.
class BoundingBox {
  const BoundingBox(this.left, this.top, this.right, this.bottom);
  final double left, top, right, bottom;

  double get area => (right - left).abs() * (bottom - top).abs();
}

/// One OCR text block with the recognizer's confidence when it gives one.
class OcrBlock {
  const OcrBlock({required this.text, this.confidence, required this.box});
  final String text;
  final double? confidence;
  final BoundingBox box;
}

class ImageLabelResult {
  const ImageLabelResult(this.label, this.conf);
  final String label;
  final double conf;
}

class ContentResult {
  const ContentResult({
    required this.ocrText,
    this.blocks = const [],
    this.ocrConf,
    this.labels = const [],
    this.faceRatio = 0,
    this.imageWidth,
    this.imageHeight,
    this.timings = const ReadTimings(),
    this.scene,
    this.board,
  });

  final String ocrText;
  final List<OcrBlock> blocks;

  /// Average per-line/element confidence; null when the engine reports none.
  final double? ocrConf;
  final List<ImageLabelResult> labels;

  /// Largest face area / image area (0 = no face). **null = face detection
  /// was skipped as not needed** (R-F1 gate); treat it as "no dominant face".
  final double? faceRatio;
  final int? imageWidth;
  final int? imageHeight;

  /// TinyCLIP scene probabilities; null = the model did not run.
  final SceneResult? scene;

  /// Board stage (P7); null = it did not run. When it found a board, the
  /// OCR text and blocks come from the rectified crop.
  final BoardReading? board;

  /// Where the time went (for the phase-3 timing log).
  final ReadTimings timings;
}

/// Milliseconds spent per step of reading one photo. `decodeMs` is image
/// decode/size lookup; the scanner adds the gallery downscale time itself.
class ReadTimings {
  const ReadTimings({
    this.decodeMs = 0,
    this.labelMs = 0,
    this.ocrMs = 0,
    this.faceMs = 0,
    this.sceneMs = 0,
    this.boardMs = 0,
  });
  final int decodeMs, labelMs, ocrMs, faceMs;

  /// Runs in parallel with the ML Kit steps, so it is not part of their sum.
  final int sceneMs;

  /// Board detect + warp + quality; runs in parallel like the scene model.
  final int boardMs;
}

/// R-F1 gate: is face detection worth running? Yes when a person-group label
/// (see [IngestionConfig.labelHints]) has confidence >= 0.3, or when the OCR
/// text is shorter than the R-F1 "keep" threshold (150 chars), because only
/// then can a face change the decision. A text-heavy photo with no person
/// label skips it.
bool shouldRunFaceDetection(List<ImageLabelResult> labels, String ocrText) {
  if (ocrText.length < IngestionConfig.faceKeepMinChars) return true;
  for (final l in labels) {
    final hint = IngestionConfig.labelHints[l.label.toLowerCase()];
    if (hint != null &&
        hint.$1 == 'person' &&
        l.conf >= IngestionConfig.faceGateMinLabelConf) {
      return true;
    }
  }
  return false;
}

/// Early-exit speed-up (P6b): faces are not needed when the scene model is
/// sure the photo is personal and there is too little text to change that,
/// because the photo is then ignored whatever the faces say (same rule as
/// `sceneEarlyExit` in fusion.dart; normalised text is never longer than the
/// raw OCR text, so this never skips faces for a photo that is kept).
bool sceneMakesFacesMoot(SceneResult? scene, String ocrText) =>
    scene != null &&
    scene.personal >= PipelineConfig.sceneEarlyExitPersonal &&
    ocrText.length < IngestionConfig.studyMinChars;

/// P7: the board stage is for photos of a board, slide or paper, taken with a
/// camera (the user's own, or a classmate's forwarded over WhatsApp). On a
/// screenshot or download the largest bright rectangle is an app panel, and
/// cropping it could only lose the header or footer.
bool boardStageFor(IngestSource source) =>
    source == IngestSource.camera || source == IngestSource.whatsapp;

abstract class ContentAnalyzer {
  /// Reads the image at [filePath]. Throws when the file cannot be decoded.
  /// [runBoard]: run the board stage (P7) on this photo, see [boardStageFor].
  Future<ContentResult> analyze(String filePath, {bool runBoard = true});

  /// Releases native recognisers.
  Future<void> dispose();
}
