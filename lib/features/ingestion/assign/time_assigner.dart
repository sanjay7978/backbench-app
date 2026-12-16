// Pure Dart: assigns a camera photo to a class from its timestamp alone.

import 'package:timezone/timezone.dart' as tz;

import '../../../core/time/ist.dart';
import '../../timetable/domain/schedule.dart';

/// Photos up to this long before a class starts still count as "near".
const bufferBeforeMin = 10;

/// ...and this long after it ends.
const bufferAfterMin = 15;

const insideConfidence = 0.9;
const bufferConfidence = 0.6;

enum TimeStatus { auto, inbox, none }

class TimeAssignment {
  const TimeAssignment({
    this.classId,
    this.suggestedClassId,
    required this.confidence,
    required this.status,
    this.matchedSession,
  });

  const TimeAssignment.none()
    : classId = null,
      suggestedClassId = null,
      confidence = 0,
      status = TimeStatus.none,
      matchedSession = null;

  /// Set only when [status] is auto.
  final String? classId;

  /// Set when [status] is inbox (the class we would guess).
  final String? suggestedClassId;
  final double confidence;
  final TimeStatus status;
  final ClassSlot? matchedSession;

  @override
  String toString() =>
      'TimeAssignment($status, class=$classId, suggest=$suggestedClassId, '
      '$confidence, ${matchedSession?.courseCode})';
}

/// [weekSessions] are display-ready blocks from `buildClassSlots` (adjacent
/// lab periods already merged, so a photo mid L37+L38 is "inside"). Blocks
/// without a classId are ignored.
///
/// Rules: inside [start, end] -> auto 0.9. Otherwise within
/// [start - 10, start) or (end, end + 15] -> inbox 0.6 suggesting that class.
/// When several classes match, the one nearest to the photo wins (distance to
/// its [start, end]); on a tie the class that just ended wins (board photos
/// are usually taken at the end of a class). Several classes containing the
/// photo at once (clashing slots) also go to the inbox, not auto.
TimeAssignment assignByTime(DateTime takenAtUtc, List<ClassSlot> weekSessions) {
  final t = tz.TZDateTime.from(takenAtUtc, ist);
  final m = minutesOfDay(t);
  // Fractional minutes so seconds count at the boundaries.
  final minutes = m + t.second / 60.0;

  final inside = <ClassSlot>[];
  final near = <(ClassSlot, double)>[];
  for (final s in weekSessions) {
    if (s.weekday != t.weekday || s.classId == null) continue;
    if (minutes >= s.startMin && minutes <= s.endMin) {
      inside.add(s);
    } else if (minutes >= s.startMin - bufferBeforeMin &&
        minutes < s.startMin) {
      near.add((s, s.startMin - minutes));
    } else if (minutes > s.endMin && minutes <= s.endMin + bufferAfterMin) {
      near.add((s, minutes - s.endMin));
    }
  }

  if (inside.length == 1) {
    final s = inside.first;
    return TimeAssignment(
      classId: s.classId,
      confidence: insideConfidence,
      status: TimeStatus.auto,
      matchedSession: s,
    );
  }
  if (inside.length > 1) {
    final s = ([
      ...inside,
    ]..sort((a, b) => b.startMin.compareTo(a.startMin))).first;
    return TimeAssignment(
      suggestedClassId: s.classId,
      confidence: bufferConfidence,
      status: TimeStatus.inbox,
      matchedSession: s,
    );
  }
  if (near.isEmpty) return const TimeAssignment.none();

  near.sort((a, b) {
    final d = a.$2.compareTo(b.$2);
    if (d != 0) return d;
    return a.$1.endMin.compareTo(b.$1.endMin); // earlier-ending = just ended
  });
  final best = near.first.$1;
  return TimeAssignment(
    suggestedClassId: best.classId,
    confidence: bufferConfidence,
    status: TimeStatus.inbox,
    matchedSession: best,
  );
}
