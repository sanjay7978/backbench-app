// What we read out of one image: OCR text + blocks, image labels, faces.
// Pure Dart interface (R-G1, R-D3 v1.5). The ML Kit implementation lives in
// mlkit_content_analyzer.dart (the only file that imports the plugins), so
// iOS (Apple Vision) or MobileCLIP can replace it later.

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
  });

  final String ocrText;
  final List<OcrBlock> blocks;

  /// Average per-line/element confidence; null when the engine reports none.
  final double? ocrConf;
  final List<ImageLabelResult> labels;

  /// Largest face area / image area (0 = no face).
  final double faceRatio;
  final int? imageWidth;
  final int? imageHeight;
}

abstract class ContentAnalyzer {
  /// Reads the image at [filePath]. Throws when the file cannot be decoded.
  Future<ContentResult> analyze(String filePath);

  /// Releases native recognisers.
  Future<void> dispose();
}
