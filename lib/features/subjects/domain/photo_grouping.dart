// Pure Dart: groups a subject's photos into IST date -> class session.

import 'package:timezone/timezone.dart' as tz;

import '../../../core/db/app_database.dart';
import '../../../core/time/ist.dart';
import '../../ingestion/assign/time_assigner.dart';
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
  final List<MediaItem> items = [];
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
      final slot = assignByTime(taken, mine).matchedSession;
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
  final out = days.values.toList()
    ..sort((a, b) => b.sortKey.compareTo(a.sortKey));
  for (final d in out) {
    d.sessions.sort((a, b) => b.startMin.compareTo(a.startMin));
  }
  return out;
}
