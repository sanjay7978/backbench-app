import 'dart:typed_data';

import 'package:backbench/features/ingestion/board/board_geometry.dart';
import 'package:backbench/features/ingestion/pipeline_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const tl = BoardPoint(10, 10),
      tr = BoardPoint(110, 20),
      br = BoardPoint(100, 90),
      bl = BoardPoint(5, 80);

  test('orderCorners: any input order gives TL, TR, BR, BL', () {
    for (final input in [
      [br, tl, bl, tr],
      [tr, bl, br, tl],
      [tl, tr, br, bl],
    ]) {
      expect(orderCorners(input), [tl, tr, br, bl]);
    }
  });

  test('polygonArea and areaRatio', () {
    const sq = [
      BoardPoint(0, 0),
      BoardPoint(10, 0),
      BoardPoint(10, 10),
      BoardPoint(0, 10),
    ];
    expect(polygonArea(sq), 100);
    expect(areaRatio(sq, 20, 20), closeTo(0.25, 1e-9));
    expect(areaRatio(sq, 0, 20), 0);
  });

  test('isConvex rejects a bow-tie and a dent', () {
    expect(isConvex([tl, tr, br, bl]), isTrue);
    expect(isConvex([tl, br, tr, bl]), isFalse); // bow-tie
    expect(
      isConvex(const [
        BoardPoint(0, 0),
        BoardPoint(10, 0),
        BoardPoint(5, 3), // dent
        BoardPoint(10, 10),
        BoardPoint(0, 10),
      ]),
      isFalse,
    );
  });

  test('cropSize: opposite-edge max, capped, never upscaled', () {
    const q = [
      BoardPoint(0, 0),
      BoardPoint(400, 0),
      BoardPoint(400, 200),
      BoardPoint(0, 200),
    ];
    expect(cropSize(q), (width: 400, height: 200));
    final capped = cropSize(q, maxLongSide: 200);
    expect(capped, (width: 200, height: 100));
  });

  test('classifyBoardType rule', () {
    expect(classifyBoardType(40, 0.1), BoardType.blackboard);
    expect(classifyBoardType(200, 0.05), BoardType.whiteboard);
    expect(classifyBoardType(200, 0.2), BoardType.projectorScreen);
    expect(classifyBoardType(200, 0.8), BoardType.unknown);
    expect(classifyBoardType(120, 0.05), BoardType.unknown);
    // dark but strongly coloured is not a blackboard
    expect(classifyBoardType(40, 0.9), BoardType.unknown);
  });

  test('regionStats: bright square on a dark surround', () {
    const w = 40, h = 40;
    final bgr = Uint8List(w * h * 3);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final inside = x >= 10 && x < 30 && y >= 10 && y < 30;
        final v = inside ? 220 : 30;
        final i = (y * w + x) * 3;
        bgr[i] = bgr[i + 1] = bgr[i + 2] = v;
      }
    }
    final st = regionStats(bgr, w, h, const [
      BoardPoint(10, 10),
      BoardPoint(30, 10),
      BoardPoint(30, 30),
      BoardPoint(10, 30),
    ], step: 1)!;
    expect(st.insideLuma, closeTo(220, 1));
    expect(st.outsideLuma, closeTo(30, 1));
    expect(st.contrast, greaterThan(PipelineConfig.boardMinContrast));
    expect(st.insideSat, 0);
  });

  test('boardConfidence is bounded and grows with contrast', () {
    expect(boardConfidence(0, 1), 0);
    expect(boardConfidence(1000, 1), 1);
    expect(boardConfidence(1000, 2), 1);
    expect(boardConfidence(30, 1), lessThan(boardConfidence(50, 1)));
  });
}
