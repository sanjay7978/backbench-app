import 'dart:math';
import 'dart:typed_data';

import 'package:backbench/features/ingestion/ingestion_config.dart';
import 'package:backbench/features/ingestion/quality/image_quality.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart';

/// Random coarse gray blocks (seeded): structured like a real scene at the
/// 9x8 hash scale, with sharp edges.
Image blocks(int seed, {int size = 256}) {
  final rnd = Random(seed);
  const n = 8;
  final v = List.generate(n * n, (_) => 30 + rnd.nextInt(200));
  final img = Image(width: size, height: size);
  for (final p in img) {
    final c = v[(p.y * n ~/ size) * n + (p.x * n ~/ size)];
    p.setRgb(c, c, c);
  }
  return img;
}

Image checker({int size = 256}) {
  final img = Image(width: size, height: size);
  for (final p in img) {
    final c = ((p.x ~/ 8 + p.y ~/ 8) % 2 == 0) ? 20 : 235;
    p.setRgb(c, c, c);
  }
  return img;
}

void main() {
  test('blur score: sharp checkerboard far above its blurred copy', () {
    final sharp = checker();
    final blurred = gaussianBlur(checker(), radius: 12);
    final s = blurScore(sharp), b = blurScore(blurred);
    expect(s, greaterThan(b * 10));
    expect(b, lessThan(IngestionConfig.blurSoft));
    expect(s, greaterThan(IngestionConfig.blurSoft));
  });

  test('blur score resizes images to a 512 long side (R-E)', () {
    expect(
      blurScore(checker(size: 512)),
      greaterThan(IngestionConfig.blurSoft),
    );
    // Flat image has no edges.
    expect(blurScore(Image(width: 100, height: 50)), 0);
  });

  test('dHash: 16 hex chars; identical and brightened images are close', () {
    final a = blocks(1);
    final h = dHash(a);
    expect(h, matches(RegExp(r'^[0-9a-f]{16}$')));
    expect(hamming(h, dHash(blocks(1))), 0);
    final bright = blocks(1);
    for (final p in bright) {
      p.setRgb(min(255, p.r + 12), min(255, p.g + 12), min(255, p.b + 12));
    }
    expect(hamming(h, dHash(bright)), lessThanOrEqualTo(4));
  });

  test('dHash: different image is far away', () {
    expect(hamming(dHash(blocks(1)), dHash(blocks(2))), greaterThan(20));
  });

  test('hamming counts bits', () {
    expect(hamming('0000000000000000', 'ffffffffffffffff'), 64);
    expect(hamming('0000000000000001', '0000000000000003'), 1);
  });

  test('analyzeBytes decodes PNG and JPEG, returns null for junk', () {
    final img = checker();
    for (final bytes in [encodePng(img), encodeJpg(img)]) {
      final r = analyzeBytes(Uint8List.fromList(bytes))!;
      expect(r.blurScore, greaterThan(IngestionConfig.blurSoft));
      expect(r.dhash.length, 16);
    }
    expect(analyzeBytes(Uint8List.fromList([1, 2, 3])), isNull);
  });
}
