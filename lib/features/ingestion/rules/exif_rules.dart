import 'dart:typed_data';

import 'package:image/image.dart' show decodeJpgExif;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/time/ist.dart';
import '../ingestion_config.dart';

/// Bytes at the start of a JPEG that hold its EXIF block (at most 64 KB).
const exifHeadBytes = 128 * 1024;

/// Was this picture taken with a camera at [createdAt]? True when its EXIF
/// names a camera maker and its capture time agrees with the gallery's date.
/// Other apps (ChatGPT, scanners...) save the photos you take inside them in
/// their own folder, so the folder alone cannot tell. Screenshots, generated
/// and forwarded images have no such EXIF.
bool exifSaysCamera(Uint8List head, DateTime createdAt) {
  try {
    final exif = decodeJpgExif(head);
    if (exif == null) return false;
    final make = exif.imageIfd['Make']?.toString().trim() ?? '';
    final taken = _parseExifTime(
      exif.exifIfd['DateTimeOriginal']?.toString() ?? '',
    );
    if (make.isEmpty || taken == null) return false;
    return taken.difference(createdAt).abs() <=
        const Duration(minutes: IngestionConfig.exifTimeToleranceMin);
  } catch (_) {
    return false; // not a JPEG, or broken EXIF
  }
}

/// "2026:12:10 11:30:48" is the camera's wall clock, i.e. IST.
DateTime? _parseExifTime(String s) {
  final m = RegExp(r'^(\d{4}):(\d{2}):(\d{2}) (\d{2}):(\d{2}):(\d{2})')
      .firstMatch(s.trim());
  if (m == null) return null;
  final v = [for (var i = 1; i <= 6; i++) int.parse(m.group(i)!)];
  return tz.TZDateTime(ist, v[0], v[1], v[2], v[3], v[4], v[5]);
}
