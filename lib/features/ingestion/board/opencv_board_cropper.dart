// OpenCV board cropper (S4): 4-point warp to a flat crop, quality measured
// on the raw warp, then CLAHE, glare fill and blackboard inversion for OCR.
// Runs in a short-lived isolate, like the detector.

import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;

import '../pipeline_config.dart';
import 'board_geometry.dart';
import 'board_quality.dart';
import 'board_region.dart';

class OpenCvBoardCropper implements BoardCropper {
  const OpenCvBoardCropper();

  @override
  Future<BoardCrop?> crop(String srcPath, BoardRegion region, String outPath) =>
      Isolate.run(() => cropBoardSync(srcPath, region, outPath));
}

class OpenCvImageRotator implements ImageRotator {
  const OpenCvImageRotator();

  @override
  Future<bool> rotate(String srcPath, String dstPath, int degrees) =>
      Isolate.run(() => rotateFileSync(srcPath, dstPath, degrees));
}

/// Synchronous crop (inside the isolate; also used by tests).
@visibleForTesting
BoardCrop? cropBoardSync(String srcPath, BoardRegion region, String outPath) {
  final mats = <cv.Mat>[];
  T keep<T extends cv.Mat>(T m) {
    mats.add(m);
    return m;
  }

  try {
    final img = keep(cv.imread(srcPath));
    if (img.isEmpty) return null;
    // The detector's quad is in the pixels of the file it read; if the file
    // was swapped for another size, scale the quad to it.
    final sx = img.cols / region.imageWidth, sy = img.rows / region.imageHeight;
    final quad = [for (final p in region.quad) BoardPoint(p.x * sx, p.y * sy)];
    final size = cropSize(quad);
    final w = size.width, h = size.height;

    final from = cv.VecPoint2f.fromList([
      for (final p in quad) cv.Point2f(p.x, p.y),
    ]);
    final to = cv.VecPoint2f.fromList([
      cv.Point2f(0, 0),
      cv.Point2f(w - 1.0, 0),
      cv.Point2f(w - 1.0, h - 1.0),
      cv.Point2f(0, h - 1.0),
    ]);
    final m = keep(cv.getPerspectiveTransform2f(from, to));
    final warped = keep(
      cv.warpPerspective(
        img,
        m,
        (w, h),
        flags: cv.INTER_LINEAR,
        borderMode: cv.BORDER_REPLICATE,
      ),
    );
    final gray = keep(cv.cvtColor(warped, cv.COLOR_BGR2GRAY));

    // Quality on the raw warp (before CLAHE, which would add noise), at the
    // same long side as the phase 2 numbers.
    final f = math.min(
      1.0,
      PipelineConfig.boardQualityLongSide / math.max(w, h),
    );
    final sw = math.max(1, (w * f).round()), sh = math.max(1, (h * f).round());
    final smallGray = keep(
      cv.resize(gray, (sw, sh), interpolation: cv.INTER_AREA),
    );
    final bytes = Uint8List.fromList(smallGray.data);
    final e = exposure(bytes);
    final glare = findGlare(bytes, sw, sh);
    final quality = BoardQuality(
      sharpness: laplacianVariance(bytes, sw, sh),
      meanLuma: e.mean,
      clippedFraction: e.clipped,
      glareRatio: glare.ratio,
    );

    // Clean-up for OCR.
    final clahe = cv.CLAHE(PipelineConfig.boardClaheClip, (
      PipelineConfig.boardClaheTiles,
      PipelineConfig.boardClaheTiles,
    ));
    var out = keep(clahe.apply(gray));
    if (glare.apply) {
      final small = keep(
        cv.Mat.fromList(sh, sw, cv.MatType.CV_8UC1, glare.mask),
      );
      final big = keep(
        cv.resize(small, (w, h), interpolation: cv.INTER_NEAREST),
      );
      final k = keep(cv.getStructuringElement(cv.MORPH_RECT, (5, 5)));
      final grown = keep(cv.dilate(big, k));
      out.setTo(cv.Scalar.all(glare.backgroundLevel.toDouble()), mask: grown);
    }
    // Blackboard: dark ground, light chalk. OCR wants dark text on light.
    if (region.type == BoardType.blackboard) {
      out = keep(cv.bitwiseNOT(out));
    }
    final ok = cv.imwrite(outPath, out);
    if (!ok) return null;
    return BoardCrop(path: outPath, width: w, height: h, quality: quality);
  } finally {
    for (final m in mats) {
      m.dispose();
    }
  }
}

/// Synchronous rotate-and-save (inside the isolate; also used by tests).
@visibleForTesting
bool rotateFileSync(String srcPath, String dstPath, int degrees) {
  final code = switch (degrees) {
    90 => cv.ROTATE_90_CLOCKWISE,
    180 => cv.ROTATE_180,
    270 => cv.ROTATE_90_COUNTERCLOCKWISE,
    _ => null,
  };
  if (code == null) return false;
  final img = cv.imread(srcPath);
  if (img.isEmpty) return false;
  final r = cv.rotate(img, code);
  final ok = cv.imwrite(dstPath, r);
  img.dispose();
  r.dispose();
  return ok;
}
