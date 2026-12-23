// Pure Dart geometry and statistics for the board stage (S4): no OpenCV, no
// Flutter, so every rule here is unit-tested. The OpenCV classes only fetch
// pixels and call these functions.

import 'dart:math' as math;
import 'dart:typed_data';

import '../pipeline_config.dart';

/// A point in image pixels.
class BoardPoint {
  const BoardPoint(this.x, this.y);
  final double x, y;

  BoardPoint scaled(double f) => BoardPoint(x * f, y * f);

  @override
  String toString() => 'BoardPoint($x, $y)';
}

/// Orders four corners clockwise from the top-left: top-left has the
/// smallest x+y, bottom-right the largest, top-right the smallest y-x,
/// bottom-left the largest y-x.
List<BoardPoint> orderCorners(List<BoardPoint> pts) {
  assert(pts.length == 4);
  BoardPoint pick(double Function(BoardPoint) key, {required bool min}) {
    var best = pts.first;
    for (final p in pts) {
      if (min ? key(p) < key(best) : key(p) > key(best)) best = p;
    }
    return best;
  }

  return [
    pick((p) => p.x + p.y, min: true), // top-left
    pick((p) => p.y - p.x, min: true), // top-right
    pick((p) => p.x + p.y, min: false), // bottom-right
    pick((p) => p.y - p.x, min: false), // bottom-left
  ];
}

/// Polygon area (shoelace formula).
double polygonArea(List<BoardPoint> pts) {
  var a = 0.0;
  for (var i = 0; i < pts.length; i++) {
    final p = pts[i], q = pts[(i + 1) % pts.length];
    a += p.x * q.y - q.x * p.y;
  }
  return a.abs() / 2;
}

/// Share of the frame the quadrilateral covers.
double areaRatio(List<BoardPoint> quad, int width, int height) =>
    width <= 0 || height <= 0 ? 0 : polygonArea(quad) / (width * height);

/// True when the polygon turns the same way at every corner.
bool isConvex(List<BoardPoint> pts) {
  var sign = 0;
  for (var i = 0; i < pts.length; i++) {
    final a = pts[i], b = pts[(i + 1) % pts.length];
    final c = pts[(i + 2) % pts.length];
    final cross = (b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x);
    if (cross == 0) continue;
    final s = cross > 0 ? 1 : -1;
    if (sign == 0) sign = s;
    if (s != sign) return false;
  }
  return sign != 0;
}

/// Is (x, y) inside the convex polygon [pts] (any winding)?
bool insideConvex(List<BoardPoint> pts, double x, double y) {
  var sign = 0;
  for (var i = 0; i < pts.length; i++) {
    final a = pts[i], b = pts[(i + 1) % pts.length];
    final cross = (b.x - a.x) * (y - a.y) - (b.y - a.y) * (x - a.x);
    if (cross == 0) continue;
    final s = cross > 0 ? 1 : -1;
    if (sign == 0) sign = s;
    if (s != sign) return false;
  }
  return true;
}

double _dist(BoardPoint a, BoardPoint b) =>
    math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));

/// Size of the flat crop of an ordered [quad] (TL, TR, BR, BL): the longer of
/// each pair of opposite edges, scaled down so the long side is at most
/// [maxLongSide]. Never scaled up (no new detail would appear).
({int width, int height}) cropSize(
  List<BoardPoint> quad, {
  int maxLongSide = PipelineConfig.boardCropLongSide,
}) {
  var w = math.max(_dist(quad[0], quad[1]), _dist(quad[3], quad[2]));
  var h = math.max(_dist(quad[0], quad[3]), _dist(quad[1], quad[2]));
  final long = math.max(w, h);
  if (long > maxLongSide) {
    final f = maxLongSide / long;
    w *= f;
    h *= f;
  }
  return (width: math.max(1, w.round()), height: math.max(1, h.round()));
}

/// Mean luma (0..255) and saturation (0..1) inside a region, and the mean
/// luma outside it.
class RegionStats {
  const RegionStats(this.insideLuma, this.outsideLuma, this.insideSat);
  final double insideLuma, outsideLuma, insideSat;

  /// Inside minus outside: positive = a bright region on a darker surround.
  double get contrast => insideLuma - outsideLuma;
}

/// Samples an interleaved BGR image ([w] x [h]) every [step] px and returns
/// inside / outside means for the convex [quad]; null when a side got no
/// sample.
RegionStats? regionStats(
  Uint8List bgr,
  int w,
  int h,
  List<BoardPoint> quad, {
  int step = 4,
}) {
  var inN = 0, outN = 0;
  var inL = 0.0, outL = 0.0, inS = 0.0;
  for (var y = 0; y < h; y += step) {
    for (var x = 0; x < w; x += step) {
      final i = (y * w + x) * 3;
      final b = bgr[i], g = bgr[i + 1], r = bgr[i + 2];
      final luma = 0.299 * r + 0.587 * g + 0.114 * b;
      if (insideConvex(quad, x + 0.5, y + 0.5)) {
        inN++;
        inL += luma;
        final mx = math.max(r, math.max(g, b));
        final mn = math.min(r, math.min(g, b));
        inS += mx == 0 ? 0 : (mx - mn) / mx;
      } else {
        outN++;
        outL += luma;
      }
    }
  }
  if (inN == 0 || outN == 0) return null;
  return RegionStats(inL / inN, outL / outN, inS / inN);
}

/// Board types the fallback can tell apart (a trained detector adds
/// `monitor` and `paper`).
abstract final class BoardType {
  static const projectorScreen = 'projector_screen';
  static const whiteboard = 'whiteboard';
  static const blackboard = 'blackboard';
  static const monitor = 'monitor';
  static const paper = 'paper';
  static const unknown = 'unknown';
}

/// Type rule on the region's mean luma and saturation (thresholds in
/// [PipelineConfig]). Best effort: it only labels the crop, nothing gates on
/// it.
String classifyBoardType(double meanLuma, double meanSat) {
  if (meanLuma <= PipelineConfig.boardDarkMaxLuma &&
      meanSat <= PipelineConfig.boardDarkMaxSat) {
    return BoardType.blackboard;
  }
  if (meanLuma >= PipelineConfig.boardBrightMinLuma) {
    if (meanSat <= PipelineConfig.boardWhiteboardMaxSat) {
      return BoardType.whiteboard;
    }
    if (meanSat <= PipelineConfig.boardProjectorMaxSat) {
      return BoardType.projectorScreen;
    }
  }
  return BoardType.unknown;
}

/// Detection confidence: how clearly the region stands out from its
/// surround times how well the contour fills its quadrilateral.
double boardConfidence(double absContrast, double solidity) =>
    (absContrast / PipelineConfig.boardContrastFull).clamp(0.0, 1.0) *
    solidity.clamp(0.0, 1.0);
