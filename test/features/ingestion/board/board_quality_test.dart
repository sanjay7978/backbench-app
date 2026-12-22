import 'dart:typed_data';

import 'package:backbench/features/ingestion/board/board_quality.dart';
import 'package:backbench/features/ingestion/board/board_reading.dart';
import 'package:backbench/features/ingestion/board/ocr_retry.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _fill(int w, int h, int v) =>
    Uint8List(w * h)..fillRange(0, w * h, v);

void main() {
  test('laplacianVariance: flat = 0, checkerboard > flat', () {
    expect(laplacianVariance(_fill(20, 20, 100), 20, 20), 0);
    final c = Uint8List(400);
    for (var i = 0; i < 400; i++) {
      c[i] = ((i % 20) + (i ~/ 20)).isEven ? 0 : 255;
    }
    expect(laplacianVariance(c, 20, 20), greaterThan(1000));
    expect(laplacianVariance(Uint8List(4), 2, 2), 0);
  });

  test('exposure: mean and clipped share', () {
    final g = Uint8List.fromList([0, 0, 128, 255]);
    final e = exposure(g);
    expect(e.mean, closeTo(95.75, 1e-9));
    expect(e.clipped, 0.75);
  });

  test('findGlare: big saturated blob is masked, specks are not', () {
    const w = 40, h = 40;
    final g = _fill(w, h, 100);
    for (var y = 5; y < 15; y++) {
      for (var x = 5; x < 15; x++) {
        g[y * w + x] = 255; // 100 px blob = 6.25%
      }
    }
    g[30 * w + 30] = 255; // a single speck = 0.06%, below the blob limit
    final r = findGlare(g, w, h);
    expect(r.ratio, closeTo(100 / 1600, 1e-9));
    expect(r.mask[5 * w + 5], 255);
    expect(r.mask[30 * w + 30], 0);
    expect(r.apply, isTrue);
    expect(r.backgroundLevel, 100);
  });

  test('findGlare: a blown-out board is reported but not filled', () {
    final r = findGlare(_fill(20, 20, 255), 20, 20);
    expect(r.ratio, 1);
    expect(r.apply, isFalse);
  });

  test('measureQuality ties the parts together', () {
    final q = measureQuality(_fill(20, 20, 128), 20, 20);
    expect(q.sharpness, 0);
    expect(q.meanLuma, 128);
    expect(q.clippedFraction, 0);
    expect(q.glareRatio, 0);
  });

  group('OCR rotation retry (B12)', () {
    test('needsRotationRetry counts non-space characters', () {
      expect(needsRotationRetry(''), isTrue);
      expect(needsRotationRetry('a b c d e\nf g h i'), isTrue); // 9
      expect(needsRotationRetry('abcdefghij'), isFalse); // 10
    });

    test('pickBestOcr keeps the longest, earliest on a tie', () {
      final up = const OcrAttempt(0, 'ab', 'up');
      final r90 = const OcrAttempt(90, 'long enough text', '90');
      final r270 = const OcrAttempt(270, 'long enough text', '270');
      expect(pickBestOcr([up, r90, r270]).rotation, 90);
      expect(pickBestOcr([up, const OcrAttempt(90, 'ab', 'x')]).rotation, 0);
      expect(ocrRetryRotations, [90, 270]);
    });
  });

  test('BoardReading JSON round trip and none()', () {
    const r = BoardReading(
      type: 'whiteboard',
      areaRatio: 0.4,
      confidence: 0.7,
      sharpness: 55,
      meanLuma: 180,
      clippedFraction: 0.01,
      glareRatio: 0.02,
      ocrRotation: 90,
      ocrOnCrop: true,
    );
    final back = BoardReading.fromJson(r.toJson());
    expect(back.type, 'whiteboard');
    expect(back.sharpness, 55);
    expect(back.ocrRotation, 90);
    expect(back.ocrOnCrop, isTrue);
    expect(back.found, isTrue);
    expect(const BoardReading.none().found, isFalse);
  });
}
