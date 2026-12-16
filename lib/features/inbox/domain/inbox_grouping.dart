// Pure Dart: groups Inbox items into bursts (same IST day + same suggested
// class), because class photos are taken in a row.

import 'package:timezone/timezone.dart' as tz;

import '../../../core/db/app_database.dart';
import '../../../core/time/ist.dart';

class InboxGroup {
  const InboxGroup({
    required this.classId,
    required this.day,
    required this.start,
    required this.end,
    required this.items,
  });

  /// Suggested class; null for the "Other" group.
  final String? classId;

  /// IST calendar date (midnight, IST); null for the "Other" group.
  final tz.TZDateTime? day;

  /// IST time of the first / last photo; null for the "Other" group.
  final tz.TZDateTime? start;
  final tz.TZDateTime? end;

  /// Newest first.
  final List<MediaItem> items;

  bool get isOther => classId == null;
}

/// Groups by (IST date, suggested class). Items without a suggestion or
/// without a taken time form one trailing "Other" group. Groups are ordered
/// newest first; items inside a group newest first.
List<InboxGroup> groupInbox(Iterable<MediaItem> items) {
  final byKey = <(DateTime, String), List<MediaItem>>{};
  final other = <MediaItem>[];
  for (final m in items) {
    final t = m.takenAt;
    final c = m.suggestedClassId;
    if (t == null || c == null) {
      other.add(m);
      continue;
    }
    final l = tz.TZDateTime.from(t, ist);
    byKey.putIfAbsent((DateTime(l.year, l.month, l.day), c), () => []).add(m);
  }

  int newestFirst(MediaItem a, MediaItem b) =>
      (b.takenAt ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
        a.takenAt ?? DateTime.fromMillisecondsSinceEpoch(0),
      );

  final groups = <InboxGroup>[];
  for (final e in byKey.entries) {
    final list = e.value..sort(newestFirst);
    final newest = tz.TZDateTime.from(list.first.takenAt!, ist);
    final oldest = tz.TZDateTime.from(list.last.takenAt!, ist);
    groups.add(
      InboxGroup(
        classId: e.key.$2,
        day: tz.TZDateTime(ist, e.key.$1.year, e.key.$1.month, e.key.$1.day),
        start: oldest,
        end: newest,
        items: list,
      ),
    );
  }
  groups.sort((a, b) => b.end!.compareTo(a.end!));
  if (other.isNotEmpty) {
    other.sort(newestFirst);
    groups.add(
      InboxGroup(
        classId: null,
        day: null,
        start: null,
        end: null,
        items: other,
      ),
    );
  }
  return groups;
}

const _wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _mon = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _hm(tz.TZDateTime t) => formatMinutes(minutesOfDay(t));

/// "Tue 1 Dec · 16:30–16:44" (just the time when start == end).
String groupWhenLabel(InboxGroup g) {
  final d = g.day!;
  final date = '${_wd[d.weekday - 1]} ${d.day} ${_mon[d.month - 1]}';
  final a = _hm(g.start!), b = _hm(g.end!);
  return a == b ? '$date · $a' : '$date · $a–$b';
}
