// Interfaces and result types of the board stage (S4). A trained detector
// (YOLO-nano class) can later implement [BoardDetector] and replace the
// OpenCV fallback without touching the callers.

import 'board_geometry.dart';
import 'board_quality.dart';

/// Where the board is in one photo.
class BoardRegion {
  const BoardRegion({
    required this.quad,
    required this.areaRatio,
    required this.type,
    required this.confidence,
    required this.imageWidth,
    required this.imageHeight,
  });

  /// Four corners, clockwise from the top-left, in pixels of the EXIF-upright
  /// image file that was passed to the detector.
  final List<BoardPoint> quad;

  /// Share of the frame the quad covers (0..1).
  final double areaRatio;

  /// A [BoardType] value.
  final String type;
  final double confidence;

  /// Size of that upright image (px).
  final int imageWidth, imageHeight;
}

abstract class BoardDetector {
  /// Finds the board in the image at [path]; null = none found. May throw on
  /// an unreadable file: callers log it and use the full frame.
  Future<BoardRegion?> detect(String path);
}

/// A rectified, cleaned-up crop written to disk, with its quality numbers.
class BoardCrop {
  const BoardCrop({
    required this.path,
    required this.width,
    required this.height,
    required this.quality,
  });
  final String path;
  final int width, height;
  final BoardQuality quality;
}

abstract class BoardCropper {
  /// Warps [region] of the image at [srcPath] flat, cleans it up for OCR and
  /// writes it to [outPath] (JPEG). Quality is measured before the clean-up.
  Future<BoardCrop?> crop(String srcPath, BoardRegion region, String outPath);
}

abstract class ImageRotator {
  /// Writes a copy of [srcPath] rotated clockwise by [degrees] (90 / 180 /
  /// 270) to [dstPath]; false when it could not.
  Future<bool> rotate(String srcPath, String dstPath, int degrees);
}
