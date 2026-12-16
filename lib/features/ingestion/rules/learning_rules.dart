// Section M (learning from corrections), pure Dart. Needs
// `tz.initializeTimeZones()` for the IST conversion.

import 'package:timezone/timezone.dart' as tz;

import '../../../core/db/enums.dart';
import '../../../core/time/ist.dart';
import '../../timetable/domain/schedule.dart';
import '../ingestion_config.dart';
import 'time_rules.dart';

/// R-M3: this many camera photos of one block moved to the same other class.
const slotOverrideMinMoves = 3;

/// R-M4: neighbours within this many minutes of the moved photo.
const lectureNeighbourWindow = Duration(minutes: 20);

/// R-M5: Inbox items older than this stop counting in the badge.
const inboxBadgeMaxAge = Duration(days: 30);

/// A photo the user filed under [toClassId] (latest user event per asset).
class UserMove {
  const UserMove(this.assetId, this.takenAt, this.toClassId);
  final String assetId;
  final DateTime takenAt;
  final String toClassId;
}

/// R-M3: should "weekday + start -> class" be learned?
///
/// [moves] are the user's moves of camera photos (current semester), already
/// including the latest one. [slots] are the timetable blocks with the
/// current overrides applied. The block is found for [latest] (same grace
/// windows as R-D1); the moves counted are those that fall in the same
/// merged block and went to [latest]'s class, which must differ from the
/// block's class. Returns one override per underlying slot of the merged
/// block (so a two-period theory block is covered as a whole), or an empty
/// list when the pattern is not there.
List<SlotOverrideSpec> detectSlotOverrides({
  required List<UserMove> moves,
  required UserMove latest,
  required List<ClassSlot> slots,
  int minMoves = slotOverrideMinMoves,
}) {
  final usable = slots.where((s) => s.classId != null).toList();
  final blocks = mergeBlocks(usable);

  ClassSlot? blockOf(DateTime taken) {
    final t = tz.TZDateTime.from(taken.toUtc(), ist);
    final m = minutesOfDay(t);
    ClassSlot? best;
    var bestDist = 1 << 30;
    for (final b in blocks) {
      if (b.weekday != t.weekday) continue;
      if (m < b.startMin - IngestionConfig.earlyGraceMin ||
          m > b.endMin + IngestionConfig.lateGraceMin) {
        continue;
      }
      final d = m < b.startMin
          ? b.startMin - m
          : m > b.endMin
          ? m - b.endMin
          : 0;
      if (d < bestDist) {
        best = b;
        bestDist = d;
      }
    }
    return best;
  }

  final block = blockOf(latest.takenAt);
  if (block == null || block.classId == latest.toClassId) return const [];
  final ids = <String>{};
  for (final mv in moves) {
    if (mv.toClassId != latest.toClassId) continue;
    final b = blockOf(mv.takenAt);
    if (b == null ||
        b.weekday != block.weekday ||
        b.startMin != block.startMin) {
      continue;
    }
    ids.add(mv.assetId);
  }
  if (ids.length < minMoves) return const [];
  return [
    for (final s in usable)
      if (s.weekday == block.weekday &&
          s.classId == block.classId &&
          s.startMin >= block.startMin &&
          s.endMin <= block.endMin)
        SlotOverrideSpec(s.weekday, s.startMin, latest.toClassId),
  ];
}

/// Photos from one camera-like origin or the same chat/screenshot source
/// belong together (R-M4 "same source group").
String sourceGroup(MediaSource s) => switch (s) {
  MediaSource.camera || MediaSource.inApp => 'camera',
  _ => s.name,
};

/// A candidate for R-M4 (plain data, so the rule needs no database).
class NeighbourCandidate {
  const NeighbourCandidate({
    required this.assetId,
    required this.takenAt,
    required this.source,
    required this.status,
    required this.userCorrected,
    this.classId,
  });
  final String assetId;
  final DateTime? takenAt;
  final MediaSource source;
  final MediaStatus status;
  final bool userCorrected;
  final String? classId;
}

/// R-M4: asset ids of the other photos of the same lecture: same source
/// group, within [window] of [movedAt], status inbox/auto/pending, not
/// user-owned (R-00), and not already filed under [toClassId].
List<String> lectureNeighbours({
  required String movedId,
  required DateTime movedAt,
  required MediaSource movedSource,
  required String toClassId,
  required Iterable<NeighbourCandidate> candidates,
  Duration window = lectureNeighbourWindow,
}) => [
  for (final c in candidates)
    if (c.assetId != movedId &&
        c.takenAt != null &&
        !c.userCorrected &&
        c.status != MediaStatus.user &&
        const {
          MediaStatus.inbox,
          MediaStatus.auto,
          MediaStatus.pending,
        }.contains(c.status) &&
        sourceGroup(c.source) == sourceGroup(movedSource) &&
        c.takenAt!.difference(movedAt).abs() <= window &&
        !(c.status == MediaStatus.auto && c.classId == toClassId))
      c.assetId,
];

/// R-M5: Inbox badge number. Items taken more than [inboxBadgeMaxAge] ago
/// stay in the Inbox but do not count. Items without a taken time count.
int inboxBadgeCount(Iterable<DateTime?> takenAts, DateTime now) {
  final cutoff = now.toUtc().subtract(inboxBadgeMaxAge);
  var n = 0;
  for (final t in takenAts) {
    if (t == null || !t.toUtc().isBefore(cutoff)) n++;
  }
  return n;
}

/// R-I7: short reason chip for an ignored/duplicate row.
String ignoredReason({
  required MediaStatus status,
  required List<String> tags,
  required bool userCorrected,
}) {
  if (status == MediaStatus.duplicate) return 'Duplicate of a better copy';
  if (tags.contains('R-E1')) return 'Blurry (R-E1)';
  if (tags.contains('R-E3')) return 'Too dark or bright (R-E3)';
  final other = tags.where((t) => t.startsWith('R-')).firstOrNull;
  if (other != null) return 'Not study material ($other)';
  return userCorrected ? 'Removed by you' : 'Not study material';
}
