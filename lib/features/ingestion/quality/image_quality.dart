// Pure Dart (only package:image): blur score, brightness and difference hash
// for a photo thumbnail (R-E). Top-level functions so they can run inside Isolate.run.

import 'dart:typed_data';

import 'package:image/image.dart';

import '../ingestion_config.dart';

/// Result of [analyzeBytes].
class QualityResult {
  const QualityResult(this.blurScore, this.dhash, this.brightness);
  final double blurScore;
  final String dhash;

  /// Mean luminance 0..255 of the analysis image (R-E3).
  final double brightness;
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

/// Scales so the long side is [IngestionConfig.analysisLongSide] (R-E), so
/// scores are comparable across photos of different resolution.
Image _analysisImage(Image img) {
  const side = IngestionConfig.analysisLongSide;
  final long = img.width > img.height ? img.width : img.height;
  if (long == side) return img;
  return img.width >= img.height
      ? copyResize(img, width: side, interpolation: Interpolation.average)
      : copyResize(img, height: side, interpolation: Interpolation.average);
}

({double blur, double brightness}) _blurAndBrightness(Image img) {
  final small = _analysisImage(img);
  final w = small.width, h = small.height;
  final g = _luma(small);
  var total = 0.0;
  for (final v in g) {
    total += v;
  }
  final brightness = g.isEmpty ? 0.0 : total / g.length;
  if (w < 3 || h < 3) return (blur: 0, brightness: brightness);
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
  return (blur: sumSq / n - mean * mean, brightness: brightness);
}

/// Variance of the 3x3 Laplacian on a grayscale copy whose long side is
/// 512 px (R-E). Higher = sharper.
double blurScore(Image img) => _blurAndBrightness(img).blur;

/// Mean luminance 0..255 on the same 512 px analysis image (R-E3).
double meanBrightness(Image img) => _blurAndBrightness(img).brightness;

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
    final q = _blurAndBrightness(img);
    return QualityResult(q.blur, dHash(img), q.brightness);
  } catch (_) {
    return null;
  }
}
