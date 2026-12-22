// Pure Dart: turns Inbox rows (+ their evidence rows) into review cards,
// groups them by IST day and finds "similar" photos (same session).

import 'package:timezone/timezone.dart' as tz;

import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../../core/time/ist.dart';

/// What the card asks the user.
enum ReviewKind {
  /// "Which course?" (bucket review_course, or no evidence row at all).
  course,

  /// "Is this class material?" (bucket review_keep).
  keep,
}

class ReviewEntry {
  const ReviewEntry({
    required this.item,
    required this.kind,
    required this.chips,
    required this.sessionKey,
  });

  final MediaItem item;
  final ReviewKind kind;

  /// Up to two class ids, best guess first.
  final List<String> chips;

  /// Photos with the same non-null key were taken in one lecture.
  final String? sessionKey;

  String get assetId => item.assetId;

  /// Dated notices come first inside a day.
  bool get isAnnouncement =>
      item.docType == DocType.announcement || item.tags.contains('has_date');
}

/// Top two course guesses: evidence first, then what media_items suggests;
/// distinct, non-null, at most two.
List<String> chooseChips(MediaItem m, PhotoEvidenceRow? e) => [
  ...{
    e?.topClassId,
    e?.secondClassId,
    m.suggestedClassId,
    m.secondSuggestedClassId,
  }.whereType<String>(),
].take(2).toList();

/// Rows without an evidence row (older data) behave like review_course.
List<ReviewEntry> buildEntries(
  Iterable<MediaItem> items,
  Map<String, PhotoEvidenceRow> evidence,
) => [
  for (final m in items)
    ReviewEntry(
      item: m,
      kind: evidence[m.assetId]?.bucket == 'review_keep'
          ? ReviewKind.keep
          : ReviewKind.course,
      chips: chooseChips(m, evidence[m.assetId]),
      sessionKey: evidence[m.assetId]?.sessionKey,
    ),
];

class ReviewDay {
  const ReviewDay(this.day, this.entries);

  /// IST midnight of the day; null for photos without a taken time.
  final tz.TZDateTime? day;
  final List<ReviewEntry> entries;
}

/// Sections by IST day, newest first; undated photos form a last section.
/// Inside a day: announcements first, then by time (newest first).
List<ReviewDay> groupByDay(Iterable<ReviewEntry> entries) {
  final byDay = <DateTime?, List<ReviewEntry>>{};
  for (final e in entries) {
    final t = e.item.takenAt;
    final l = t == null ? null : tz.TZDateTime.from(t, ist);
    byDay
        .putIfAbsent(
          l == null ? null : DateTime(l.year, l.month, l.day),
          () => [],
        )
        .add(e);
  }
  int byTime(ReviewEntry a, ReviewEntry b) =>
      (b.item.takenAt?.millisecondsSinceEpoch ?? 0).compareTo(
        a.item.takenAt?.millisecondsSinceEpoch ?? 0,
      );
  int order(ReviewEntry a, ReviewEntry b) {
    if (a.isAnnouncement != b.isAnnouncement) return a.isAnnouncement ? -1 : 1;
    return byTime(a, b);
  }

  final keys = byDay.keys.whereType<DateTime>().toList()
    ..sort((a, b) => b.compareTo(a));
  return [
    for (final k in keys)
      ReviewDay(
        tz.TZDateTime(ist, k.year, k.month, k.day),
        byDay[k]!..sort(order),
      ),
    if (byDay[null] != null) ReviewDay(null, byDay[null]!..sort(byTime)),
  ];
}

const _wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _mon = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
];

/// "Today · 6 to review", "Mon 14 Dec · 3 to review", "Undated · 2 to review".
String dayHeader(ReviewDay d, tz.TZDateTime now) {
  final n = '${d.entries.length} to review';
  final day = d.day;
  if (day == null) return 'Undated · $n';
  final today = tz.TZDateTime(ist, now.year, now.month, now.day);
  final label = day == today
      ? 'Today'
      : '${_wd[day.weekday - 1]} ${day.day} ${_mon[day.month - 1]}';
  return '$label · $n';
}

/// Other Inbox photos from the same session as [answered] (empty when it has
/// no session key). Inbox only: filed photos are not in [all].
List<ReviewEntry> similarTo(ReviewEntry answered, Iterable<ReviewEntry> all) {
  final key = answered.sessionKey;
  if (key == null) return const [];
  return [
    for (final e in all)
      if (e.sessionKey == key && e.assetId != answered.assetId) e,
  ];
}
