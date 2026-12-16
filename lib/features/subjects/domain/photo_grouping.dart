// Pure Dart: groups a subject's photos into IST date -> class session.

import 'package:timezone/timezone.dart' as tz;

import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../../core/time/ist.dart';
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

/// R-E2: the scanner tags soft-blurry photos `blurry`.
bool isBlurry(MediaItem m) => m.tags.contains('blurry');

/// Folds `duplicate` rows behind their primary using `duplicateOf` (set by
/// the scanner's R-E4/R-E5 pass); everything else is a one-photo cluster.
/// A copy whose primary is not in [items] shows up on its own.
List<PhotoCluster> clusterDuplicates(List<MediaItem> items) {
  final ids = {for (final m in items) m.assetId};
  final copies = <String, List<MediaItem>>{};
  final out = <PhotoCluster>[];
  final primaries = <MediaItem>[];
  for (final m in items) {
    final p = m.duplicateOf;
    if (m.status == MediaStatus.duplicate && p != null && ids.contains(p)) {
      copies.putIfAbsent(p, () => []).add(m);
    } else {
      primaries.add(m);
    }
  }
  for (final m in primaries) {
    final others = [...?copies[m.assetId]]
      // Sharp first; unknown score counts as sharp. Stable for ties.
      ..sort(
        (a, b) => (b.blurScore ?? double.infinity).compareTo(
          a.blurScore ?? double.infinity,
        ),
      );
    out.add(PhotoCluster(m, others));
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
  // Copies (status duplicate) sit in the session of their primary, whatever
  // their own time or class says.
  final ids = {for (final m in items) m.assetId};
  bool isCopy(MediaItem m) =>
      m.status == MediaStatus.duplicate &&
      m.duplicateOf != null &&
      ids.contains(m.duplicateOf);
  final copiesOf = <String, List<MediaItem>>{};
  for (final m in items.where(isCopy)) {
    copiesOf.putIfAbsent(m.duplicateOf!, () => []).add(m);
  }
  for (final item in items.where((m) => !isCopy(m))) {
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
    session.items
      ..add(item)
      ..addAll(copiesOf[item.assetId] ?? const []);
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
