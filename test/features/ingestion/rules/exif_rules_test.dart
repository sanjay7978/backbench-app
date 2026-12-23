import 'dart:typed_data';

import 'package:backbench/features/ingestion/rules/exif_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'exif_fixture.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);
  // 11:30:48 IST.
  final at = DateTime.utc(2026, 12, 10, 6, 0, 48);

  test('camera maker and matching time: a camera photo', () {
    expect(
      exifSaysCamera(jpegWithExif(taken: '2026:12:10 11:30:48'), at),
      isTrue,
    );
    // The gallery's date can be a little later (when the file was written).
    expect(
      exifSaysCamera(jpegWithExif(taken: '2026:12:10 11:29:10'), at),
      isTrue,
    );
  });

  test('an old photo saved again now is not a photo of this moment', () {
    expect(
      exifSaysCamera(jpegWithExif(taken: '2026:12:09 11:30:48'), at),
      isFalse,
    );
  });

  test('needs both the maker and the time', () {
    expect(
      exifSaysCamera(
        jpegWithExif(make: null, taken: '2026:12:10 11:30:48'),
        at,
      ),
      isFalse,
    );
    expect(exifSaysCamera(jpegWithExif(taken: null), at), isFalse);
    expect(exifSaysCamera(jpegWithExif(taken: 'garbage'), at), isFalse);
  });

  test('no EXIF, not a JPEG, empty file', () {
    expect(exifSaysCamera(jpegWithExif(make: null, taken: null), at), isFalse);
    expect(exifSaysCamera(Uint8List.fromList([1, 2, 3]), at), isFalse);
    expect(exifSaysCamera(Uint8List(0), at), isFalse);
  });

  test('works on the first part of a larger file', () {
    final all = jpegWithExif(taken: '2026:12:10 11:30:48', side: 900);
    final head = Uint8List.sublistView(all, 0, all.length ~/ 2);
    expect(exifSaysCamera(head, at), isTrue);
  });
}
