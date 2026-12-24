// CLIP image preprocessing. Pure Dart (`image` package), no Flutter imports.
// The function is top-level and takes plain bytes so it can run in
// Isolate.run without capturing anything.

import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Decodes [bytes], resizes the shortest side to [size], centre
/// crops to [size] x [size], normalises with [mean]/[std] and returns NCHW
/// float32 data of length 3 * size * size. Null when the bytes do not decode.
Float32List? preprocessForClip(
  Uint8List bytes, {
  required int size,
  required List<double> mean,
  required List<double> std,
}) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  // Apply the EXIF orientation so a portrait photo is not fed sideways.
  var im = img.bakeOrientation(decoded);
  final scale = size / (im.width < im.height ? im.width : im.height);
  final w = (im.width * scale).round().clamp(size, 1 << 20);
  final h = (im.height * scale).round().clamp(size, 1 << 20);
  // The model was trained on photos shrunk with every pixel blended in. The
  // package's cubic mode only samples a few, which turns the text of a laptop
  // screen into scribbles that look like a whiteboard; averaging does not.
  im = img.copyResize(
    im,
    width: w,
    height: h,
    interpolation: w < im.width
        ? img.Interpolation.average
        : img.Interpolation.cubic,
  );
  final x0 = (w - size) ~/ 2, y0 = (h - size) ~/ 2;
  final out = Float32List(3 * size * size);
  final plane = size * size;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final p = im.getPixel(x0 + x, y0 + y);
      final i = y * size + x;
      out[i] = (p.r / 255.0 - mean[0]) / std[0];
      out[plane + i] = (p.g / 255.0 - mean[1]) / std[1];
      out[2 * plane + i] = (p.b / 255.0 - mean[2]) / std[2];
    }
  }
  return out;
}
