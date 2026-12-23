// Pure Dart quality maths on the (small, grayscale) board crop: sharpness,
// exposure and glare. The OpenCV cropper only supplies the gray bytes.
// Quality lowers confidence; nothing here ever drops a photo.

import 'dart:typed_data';

import '../pipeline_config.dart';

class BoardQuality {
  const BoardQuality({
    required this.sharpness,
    required this.meanLuma,
    required this.clippedFraction,
    required this.glareRatio,
  });

  /// Variance of the 4-neighbour Laplacian on the crop resized to
  /// [PipelineConfig.boardQualityLongSide]: the same formula and scale as
  /// the phase 2 blur score, so "normalised by crop size" = "same size".
  final double sharpness;

  /// Mean luma 0..255 of the crop.
  final double meanLuma;

  /// Share of pixels at or beyond the clipping limits (exposure).
  final double clippedFraction;

  /// Share of the crop covered by glare blobs.
  final double glareRatio;
}

/// Laplacian variance of a grayscale image (row-major, [w] x [h]).
double laplacianVariance(Uint8List g, int w, int h) {
  if (w < 3 || h < 3) return 0;
  var sum = 0.0, sumSq = 0.0;
  final n = (w - 2) * (h - 2);
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final l = g[i - w] + g[i + w] + g[i - 1] + g[i + 1] - 4 * g[i];
      sum += l;
      sumSq += l * l;
    }
  }
  final mean = sum / n;
  return sumSq / n - mean * mean;
}

/// Mean luma and clipped share.
({double mean, double clipped}) exposure(Uint8List g) {
  if (g.isEmpty) return (mean: 0, clipped: 0);
  var total = 0, clipped = 0;
  for (final v in g) {
    total += v;
    if (v <= PipelineConfig.exposureClipLow ||
        v >= PipelineConfig.exposureClipHigh) {
      clipped++;
    }
  }
  return (mean: total / g.length, clipped: clipped / g.length);
}

/// Glare blobs of a grayscale image.
class GlareResult {
  const GlareResult(this.mask, this.ratio, this.backgroundLevel, this.apply);

  /// 255 on glare pixels, 0 elsewhere (row-major, same size as the image).
  final Uint8List mask;

  /// Glare pixels / all pixels.
  final double ratio;

  /// Mean luma of the non-glare pixels: what the mask is filled with.
  final int backgroundLevel;

  /// False when the saturated area is so large that the board itself is
  /// blown out ([PipelineConfig.glareMaxMaskRatio]); then nothing is filled.
  final bool apply;
}

/// 4-connected blobs of saturated pixels ([PipelineConfig.glareLevel]) that
/// cover at least [PipelineConfig.glareMinBlobRatio] of the image.
GlareResult findGlare(Uint8List g, int w, int h) {
  final n = w * h;
  final mask = Uint8List(n);
  if (n == 0) return GlareResult(mask, 0, 0, false);
  final seen = Uint8List(n);
  final minBlob = (PipelineConfig.glareMinBlobRatio * n).ceil();
  final stack = <int>[];
  final blob = <int>[];
  var glare = 0;
  for (var s = 0; s < n; s++) {
    if (seen[s] != 0 || g[s] < PipelineConfig.glareLevel) continue;
    blob.clear();
    stack
      ..clear()
      ..add(s);
    seen[s] = 1;
    while (stack.isNotEmpty) {
      final i = stack.removeLast();
      blob.add(i);
      final x = i % w, y = i ~/ w;
      void visit(int j) {
        if (seen[j] == 0 && g[j] >= PipelineConfig.glareLevel) {
          seen[j] = 1;
          stack.add(j);
        }
      }

      if (x > 0) visit(i - 1);
      if (x < w - 1) visit(i + 1);
      if (y > 0) visit(i - w);
      if (y < h - 1) visit(i + w);
    }
    if (blob.length >= minBlob) {
      for (final i in blob) {
        mask[i] = 255;
      }
      glare += blob.length;
    }
  }
  var rest = 0, restN = 0;
  for (var i = 0; i < n; i++) {
    if (mask[i] == 0) {
      rest += g[i];
      restN++;
    }
  }
  final ratio = glare / n;
  return GlareResult(
    mask,
    ratio,
    restN == 0 ? 0 : (rest / restN).round(),
    glare > 0 && ratio <= PipelineConfig.glareMaxMaskRatio,
  );
}

/// All quality numbers of one small grayscale crop.
BoardQuality measureQuality(Uint8List gray, int w, int h) {
  final e = exposure(gray);
  return BoardQuality(
    sharpness: laplacianVariance(gray, w, h),
    meanLuma: e.mean,
    clippedFraction: e.clipped,
    glareRatio: findGlare(gray, w, h).ratio,
  );
}
