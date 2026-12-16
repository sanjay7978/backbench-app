// Pure Dart: groups a subject's photos into IST date -> class session.

import 'package:timezone/timezone.dart' as tz;

import '../../../core/db/app_database.dart';
import '../../../core/time/ist.dart';
import '../../ingestion/ingestion_config.dart';
import '../../ingestion/rules/duplicate_rules.dart';
import '../../ingestion/rules/source_rules.dart';
import '../../ingestion/rules/time_rules.dart';
import '../../timetable/domain/labels.dart';
import '../../timetable/domain/schedule.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Mon, 18 Nov" for an IST date.
String formatDayHeader(DateTime d) =>
    '${weekdayShort(d.weekday)}, ${d.day} ${_months[d.month - 1]}';

/// "Mon, 18 Nov 2026 · 08:20" for an instant, shown in IST.
String formatPhotoTime(DateTime instant) {
  final t = tz.TZDateTime.from(instant, ist);
  return '${formatDayHeader(t)} ${t.year} · '
      '${formatMinutes(minutesOfDay(t))}';
}

class SessionGroup {
  SessionGroup(this.label, this.startMin);

  /// "08:00 Theory", or "Other" when no class block matches the photo time.
  final String label;
  final int startMin;

  /// Every photo of the session in display order (cluster by cluster), so
  /// the viewer can swipe through all of them.
  final List<MediaItem> items = [];

  /// Near-duplicate clusters, sharp ones first. Filled by [groupPhotos].
  final List<PhotoCluster> clusters = [];
}

/// Near-duplicate photos: [best] (the sharpest) is shown, [others] are
/// collapsed behind a "+N" badge.
class PhotoCluster {
  PhotoCluster(this.best, this.others);
  final MediaItem best;
  final List<MediaItem> others;
  List<MediaItem> get all => [best, ...others];
}

bool isBlurry(MediaItem m) =>
    m.blurScore != null && m.blurScore! < IngestionConfig.blurSoft; // R-E2

/// Groups near-duplicates with the R-E4/R-E5 rules (see [findDuplicates]);
/// photos without a duplicate become one-photo clusters. The primary shown
/// is the sharpest (camera original wins over copies).
List<PhotoCluster> clusterDuplicates(List<MediaItem> items) {
  final byId = {for (final m in items) m.assetId: m};
  final groups = findDuplicates([
    for (final m in items)
      DupItem(
        id: m.assetId,
        source: IngestSource.fromMediaSource(m.source),
        takenAt: m.takenAt,
        phash: m.phash,
        blurScore: m.blurScore,
      ),
  ]);
  final grouped = <String>{};
  final out = <PhotoCluster>[];
  for (final g in groups) {
    final others = [for (final id in g.duplicateIds) byId[id]!]
      // Sharp first; unknown score counts as sharp. Stable for ties.
      ..sort(
        (a, b) => (b.blurScore ?? double.infinity).compareTo(
          a.blurScore ?? double.infinity,
        ),
      );
    out.add(PhotoCluster(byId[g.primaryId]!, others));
    grouped
      ..add(g.primaryId)
      ..addAll(g.duplicateIds);
  }
  for (final m in items) {
    if (!grouped.contains(m.assetId)) out.add(PhotoCluster(m, const []));
  }
  return out;
}

class DayGroup {
  DayGroup(this.header, this.sortKey);
  final String header;

  /// yyyymmdd as an int; 0 for photos without a date.
  final int sortKey;
  final List<SessionGroup> sessions = [];
}

/// [items] must be newest first. Days are newest first; inside a day, the
/// latest class comes first and "Other" last.
List<DayGroup> groupPhotos(List<MediaItem> items, List<ClassSlot> slots) {
  final days = <int, DayGroup>{};
  for (final item in items) {
    final taken = item.takenAt;
    final DayGroup day;
    SessionGroup? session;
    if (taken == null) {
      day = days.putIfAbsent(0, () => DayGroup('Unknown date', 0));
    } else {
      final t = tz.TZDateTime.from(taken, ist);
      final key = t.year * 10000 + t.month * 100 + t.day;
      day = days.putIfAbsent(key, () => DayGroup(formatDayHeader(t), key));
      final mine = slots.where((s) => s.classId == item.classId).toList();
      final cands = timeCandidates(taken, mine);
      final slot = cands.isEmpty ? null : cands.first.slot;
      if (slot != null) {
        final label = '${formatMinutes(slot.startMin)} ${kindLabel(slot.kind)}';
        session = day.sessions.where((s) => s.label == label).firstOrNull;
        if (session == null) {
          session = SessionGroup(label, slot.startMin);
          day.sessions.add(session);
        }
      }
    }
    if (session == null) {
      session = day.sessions.where((s) => s.startMin < 0).firstOrNull;
      if (session == null) {
        session = SessionGroup('Other', -1);
        day.sessions.add(session);
      }
    }
    session.items.add(item);
  }
  for (final d in days.values) {
    for (final s in d.sessions) {
      // Position of each cluster's best photo in the newest-first input.
      final pos = {for (var i = 0; i < s.items.length; i++) s.items[i]: i};
      final clusters = clusterDuplicates(s.items)
        ..sort((a, b) => pos[a.best]!.compareTo(pos[b.best]!));
      // Blurry clusters go after sharp ones (stable partition).
      s.clusters
        ..addAll(clusters.where((c) => !isBlurry(c.best)))
        ..addAll(clusters.where((c) => isBlurry(c.best)));
      s.items
        ..clear()
        ..addAll([for (final c in s.clusters) ...c.all]);
    }
  }
  final out = days.values.toList()
    ..sort((a, b) => b.sortKey.compareTo(a.sortKey));
  for (final d in out) {
    d.sessions.sort((a, b) => b.startMin.compareTo(a.startMin));
  }
  return out;
}
