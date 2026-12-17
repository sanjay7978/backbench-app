// Pure Dart: shrinks one photo for the PDF. Runs inside an isolate (top-level
// function, only bytes in and out), so decoding a 12 MP photo never freezes
// the UI.

import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Longest side of a page image, and the JPEG quality it is saved with.
/// ~1600 px keeps a board readable on a phone and a PDF of 100 photos small.
const exportMaxSide = 1600;
const exportJpegQuality = 80;

/// Decodes [bytes], applies the EXIF rotation, scales down so the long side
/// is at most [maxSide] (never up) and re-encodes as JPEG. Null when the
/// bytes are not an image we can decode.
Uint8List? prepareImage(
  Uint8List bytes, {
  int maxSide = exportMaxSide,
  int quality = exportJpegQuality,
}) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  // Phones store portrait photos sideways plus an orientation flag.
  var image = img.bakeOrientation(decoded);
  final long = image.width > image.height ? image.width : image.height;
  if (long > maxSide) {
    image = image.width >= image.height
        ? img.copyResize(image, width: maxSide)
        : img.copyResize(image, height: maxSide);
  }
  return img.encodeJpg(image, quality: quality);
}

/// [prepareImage] on a background isolate. Isolate.run copies the bytes in
/// and the result out; fine for a few MB.
Future<Uint8List?> prepareImageInIsolate(Uint8List bytes) =>
    Isolate.run(() => prepareImage(bytes));
