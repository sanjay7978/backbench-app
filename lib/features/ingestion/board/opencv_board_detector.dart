// OpenCV fallback board detector (S4): the largest bright (or, for a
// blackboard, dark) convex quadrilateral covering 10-90% of the frame. A
// trained detector replaces this by implementing [BoardDetector].
//
// All OpenCV work runs in a short-lived isolate (`Isolate.run`) so the UI
// isolate never waits on it. `package:opencv_dart` binds to a native library
// through dart:ffi, which works in any isolate; the Mat objects never leave
// the isolate (only plain numbers come back).

import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;

import '../pipeline_config.dart';
import 'board_geometry.dart';
import 'board_region.dart';

class OpenCvBoardDetector implements BoardDetector {
  const OpenCvBoardDetector();

  @override
  Future<BoardRegion?> detect(String path) =>
      Isolate.run(() => detectBoardSync(path));
}

/// Synchronous detection (called inside the isolate; also used by tests).
/// `cv.imread` applies the EXIF orientation, so the returned quad is in the
/// upright image's pixels.
@visibleForTesting
BoardRegion? detectBoardSync(String path) {
  final mats = <cv.Mat>[];
  T keep<T extends cv.Mat>(T m) {
    mats.add(m);
    return m;
  }

  try {
    final full = keep(cv.imread(path));
    if (full.isEmpty) throw FormatException('cannot decode $path');
    final fw = full.cols, fh = full.rows;
    final scale = math.min(
      1.0,
      PipelineConfig.boardDetectLongSide / math.max(fw, fh),
    );
    final small = scale < 1
        ? keep(
            cv.resize(full, (
              (fw * scale).round(),
              (fh * scale).round(),
            ), interpolation: cv.INTER_AREA),
          )
        : full;
    final w = small.cols, h = small.rows;
    final bgr = Uint8List.fromList(small.data);
    final gray = keep(cv.cvtColor(small, cv.COLOR_BGR2GRAY));
    final blur = keep(cv.gaussianBlur(gray, (5, 5), 0));
    final k3 = keep(cv.getStructuringElement(cv.MORPH_RECT, (3, 3)));
    final k5 = keep(cv.getStructuringElement(cv.MORPH_RECT, (5, 5)));

    // Three candidate masks: strong edges (a frame or a bright/dark edge),
    // Otsu "bright" regions and Otsu "dark" regions.
    final edges = keep(
      cv.dilate(
        keep(
          cv.canny(
            blur,
            PipelineConfig.boardCannyLow,
            PipelineConfig.boardCannyHigh,
          ),
        ),
        k3,
      ),
    );
    cv.Mat otsu(int type) {
      final (_, m) = cv.threshold(blur, 0, 255, type | cv.THRESH_OTSU);
      keep(m);
      return keep(cv.morphologyEx(m, cv.MORPH_CLOSE, k5));
    }

    final masks = [edges, otsu(cv.THRESH_BINARY), otsu(cv.THRESH_BINARY_INV)];

    final frameArea = (w * h).toDouble();
    BoardRegion? best;
    for (final mask in masks) {
      final (contours, _) = cv.findContours(
        mask,
        cv.RETR_LIST,
        cv.CHAIN_APPROX_SIMPLE,
      );
      for (var i = 0; i < contours.length; i++) {
        final c = contours[i];
        final cArea = cv.contourArea(c);
        // Cheap pre-filter before the polygon fit.
        if (cArea < PipelineConfig.boardMinArea * frameArea * 0.5) continue;
        final approx = cv.approxPolyDP(
          c,
          PipelineConfig.boardPolyEpsilon * cv.arcLength(c, true),
          true,
        );
        if (approx.length != 4) continue;
        final quad = orderCorners([
          for (var j = 0; j < 4; j++)
            BoardPoint(approx[j].x.toDouble(), approx[j].y.toDouble()),
        ]);
        if (!isConvex(quad)) continue;
        final ratio = areaRatio(quad, w, h);
        if (ratio < PipelineConfig.boardMinArea ||
            ratio > PipelineConfig.boardMaxArea) {
          continue;
        }
        if (best != null && ratio <= best.areaRatio) continue;
        final st = regionStats(bgr, w, h, quad);
        if (st == null) continue;
        final type = classifyBoardType(st.insideLuma, st.insideSat);
        final bright = st.contrast >= PipelineConfig.boardMinContrast;
        final darkBoard =
            type == BoardType.blackboard &&
            -st.contrast >= PipelineConfig.boardMinContrast;
        if (!bright && !darkBoard) continue;
        final qArea = polygonArea(quad);
        best = BoardRegion(
          quad: [for (final p in quad) p.scaled(1 / scale)],
          areaRatio: ratio,
          type: type,
          confidence: boardConfidence(
            st.contrast.abs(),
            qArea == 0 ? 0 : cArea / qArea,
          ),
          imageWidth: fw,
          imageHeight: fh,
        );
      }
    }
    return best;
  } finally {
    for (final m in mats) {
      m.dispose();
    }
  }
}
