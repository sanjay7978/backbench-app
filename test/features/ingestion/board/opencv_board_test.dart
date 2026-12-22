// Synthetic-image test of the OpenCV fallback. Needs the native opencv_dart
// library; it is skipped (with the reason) if that cannot be loaded.

import 'dart:io';
import 'dart:math' as math;

import 'package:backbench/features/ingestion/board/board_geometry.dart';
import 'package:backbench/features/ingestion/board/opencv_board_cropper.dart';
import 'package:backbench/features/ingestion/board/opencv_board_detector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:opencv_dart/opencv_dart.dart' as cv;

/// A [bg]-grey frame with a [fg]-grey quadrilateral.
String _writeFrame(
  Directory dir,
  String name,
  List<(int, int)> quad, {
  int bg = 40,
  int fg = 220,
}) {
  final im = img.Image(width: 640, height: 480);
  img.fill(im, color: img.ColorRgb8(bg, bg, bg));
  img.fillPolygon(
    im,
    vertices: [for (final p in quad) img.Point(p.$1, p.$2)],
    color: img.ColorRgb8(fg, fg, fg),
  );
  final f = File('${dir.path}/$name.png')..writeAsBytesSync(img.encodePng(im));
  return f.path;
}

void main() {
  String? skip;
  late Directory dir;
  setUpAll(() {
    dir = Directory.systemTemp.createTempSync('board_test');
    try {
      cv.Mat.zeros(2, 2, cv.MatType.CV_8UC1).dispose();
    } catch (e) {
      skip = 'opencv_dart native library not available: $e';
    }
  });
  tearDownAll(() => dir.deleteSync(recursive: true));

  const quad = [(120, 80), (520, 110), (500, 400), (140, 380)];

  test('finds a bright quadrilateral on a dark background', () async {
    final path = _writeFrame(dir, 'bright', quad);
    final r = await const OpenCvBoardDetector().detect(path);
    expect(r, isNotNull);
    expect(r!.imageWidth, 640);
    final expected = [for (final p in quad) BoardPoint(p.$1 + 0.0, p.$2 + 0.0)];
    for (var i = 0; i < 4; i++) {
      final d = math.sqrt(
        math.pow(r.quad[i].x - expected[i].x, 2) +
            math.pow(r.quad[i].y - expected[i].y, 2),
      );
      expect(d, lessThan(12), reason: 'corner $i ${r.quad[i]}');
    }
    expect(r.areaRatio, closeTo(areaRatio(expected, 640, 480), 0.05));
    expect(r.type, BoardType.whiteboard);
    expect(r.confidence, greaterThan(0.5));
  }, skip: skip);

  test('a dark board on a lighter wall is a blackboard', () async {
    final path = _writeFrame(dir, 'dark', quad, bg: 200, fg: 40);
    final r = await const OpenCvBoardDetector().detect(path);
    expect(r?.type, BoardType.blackboard);
  }, skip: skip);

  test('no board in a flat image', () async {
    final im = img.Image(width: 320, height: 240);
    img.fill(im, color: img.ColorRgb8(90, 90, 90));
    final f = File('${dir.path}/flat.png')..writeAsBytesSync(img.encodePng(im));
    expect(await const OpenCvBoardDetector().detect(f.path), isNull);
  }, skip: skip);

  test('crop is a flat rectangle with quality numbers; rotate works', () async {
    final path = _writeFrame(dir, 'crop', quad);
    final region = (await const OpenCvBoardDetector().detect(path))!;
    final out = '${dir.path}/crop_out.jpg';
    final crop = await const OpenCvBoardCropper().crop(path, region, out);
    expect(crop, isNotNull);
    expect(File(out).existsSync(), isTrue);
    expect(crop!.width, greaterThan(300));
    expect(crop.height, greaterThan(200));
    // The crop shows the (bright) board only.
    expect(crop.quality.meanLuma, greaterThan(180));
    expect(crop.quality.glareRatio, 0);

    final rot = '${dir.path}/crop_rot.jpg';
    expect(await const OpenCvImageRotator().rotate(out, rot, 90), isTrue);
    final a = img.decodeImage(File(out).readAsBytesSync())!;
    final b = img.decodeImage(File(rot).readAsBytesSync())!;
    expect((b.width, b.height), (a.height, a.width));
    expect(await const OpenCvImageRotator().rotate(out, rot, 45), isFalse);
  }, skip: skip);
}
