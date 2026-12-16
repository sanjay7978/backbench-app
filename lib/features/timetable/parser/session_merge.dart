import 'models.dart';

/// Joins back-to-back sessions of the same course/kind/day for display, e.g.
/// L37 14:00-14:50 + L38 14:51-15:40 -> one 14:00-15:40 block, slot "L37+L38".
/// The parser itself keeps one session per grid cell; this is display-only.
List<ParsedSession> mergeAdjacent(
  List<ParsedSession> sessions, {
  int maxGapMin = 10,
}) {
  final sorted = [...sessions]
    ..sort((a, b) {
      final d = a.weekday.compareTo(b.weekday);
      return d != 0 ? d : a.startMin.compareTo(b.startMin);
    });
  final out = <ParsedSession>[];
  for (final s in sorted) {
    // Look for an already-built block this session continues. Searching
    // backwards lets different courses interleave without blocking a merge.
    var merged = false;
    for (var i = out.length - 1; i >= 0; i--) {
      final prev = out[i];
      if (prev.weekday != s.weekday) break;
      if (prev.courseCode == s.courseCode &&
          prev.kind == s.kind &&
          s.startMin - prev.endMin <= maxGapMin &&
          s.startMin >= prev.startMin) {
        out[i] = ParsedSession(
          weekday: prev.weekday,
          startMin: prev.startMin,
          endMin: s.endMin > prev.endMin ? s.endMin : prev.endMin,
          slot: '${prev.slot}+${s.slot}',
          courseCode: prev.courseCode,
          kind: prev.kind,
          venue: prev.venue,
          classId: prev.classId,
        );
        merged = true;
        break;
      }
    }
    if (!merged) out.add(s);
  }
  return out;
}
