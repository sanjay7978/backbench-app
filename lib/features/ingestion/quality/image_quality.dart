// Pure Dart (only package:image): blur score and difference hash for a
// photo thumbnail. Top-level functions so they can run inside Isolate.run.

import 'dart:typed_data';

import 'package:image/image.dart';

/// Blur scores below this count as "very blurry". Photos are only flagged
/// and sorted last, never hidden. Tunable: re-pick it from the evals
/// (project brief section 12) once we have labelled blurry/sharp photos.
const kBlurryThreshold = 60.0;

/// Result of [analyzeBytes].
class QualityResult {
  const QualityResult(this.blurScore, this.dhash);
  final double blurScore;
  final String dhash;
}

/// Luminance (0..255) of every pixel, row-major.
Float64List _luma(Image img) {
  final out = Float64List(img.width * img.height);
  var i = 0;
  for (final p in img) {
    out[i++] = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
  }
  return out;
}

/// Variance of the 3x3 Laplacian on a grayscale copy whose long side is 256.
/// Higher = sharper. Resizing first makes scores comparable across photos
/// of different resolution.
double blurScore(Image img) {
  final long = img.width > img.height ? img.width : img.height;
  final small = long == 256
      ? img
      : (img.width >= img.height
            ? copyResize(img, width: 256, interpolation: Interpolation.average)
            : copyResize(
                img,
                height: 256,
                interpolation: Interpolation.average,
              ));
  final w = small.width, h = small.height;
  if (w < 3 || h < 3) return 0;
  final g = _luma(small);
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

/// 64-bit difference hash as 16 hex chars: shrink to 9x8 grayscale, then
/// each bit says "is this pixel brighter than its right neighbour".
String dHash(Image img) {
  final s = copyResize(
    img,
    width: 9,
    height: 8,
    interpolation: Interpolation.average,
  );
  final g = _luma(s);
  final sb = StringBuffer();
  for (var y = 0; y < 8; y++) {
    var byte = 0;
    for (var x = 0; x < 8; x++) {
      byte = (byte << 1) | (g[y * 9 + x] > g[y * 9 + x + 1] ? 1 : 0);
    }
    sb.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return sb.toString();
}

/// Number of differing bits between two 16-char hex hashes.
int hamming(String a, String b) {
  var d = 0;
  for (var i = 0; i < a.length && i < b.length; i += 2) {
    var x =
        int.parse(a.substring(i, i + 2), radix: 16) ^
        int.parse(b.substring(i, i + 2), radix: 16);
    while (x != 0) {
      d += x & 1;
      x >>= 1;
    }
  }
  return d;
}

/// Decodes JPEG/PNG bytes; null when undecodable. Safe for Isolate.run.
QualityResult? analyzeBytes(Uint8List bytes) {
  try {
    final img = decodeImage(bytes);
    if (img == null) return null;
    return QualityResult(blurScore(img), dHash(img));
  } catch (_) {
    return null;
  }
}
