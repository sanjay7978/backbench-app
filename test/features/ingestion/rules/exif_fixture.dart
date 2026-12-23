import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// A JPEG whose EXIF has [make] and DateTimeOriginal [taken] (null = left out).
Uint8List jpegWithExif({
  String? make = 'vivo',
  required String? taken,
  int side = 32,
}) {
  final image = img.Image(width: side, height: side);
  for (final p in image) {
    p.setRgb((p.x * 7) % 256, (p.y * 13) % 256, (p.x * p.y) % 256);
  }
  if (make != null) image.exif.imageIfd['Make'] = img.IfdValueAscii(make);
  if (taken != null) {
    image.exif.exifIfd['DateTimeOriginal'] = img.IfdValueAscii(taken);
  }
  return img.encodeJpg(image);
}
