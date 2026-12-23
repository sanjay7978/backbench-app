// Pure Dart: turns Inbox rows (+ their evidence rows) into review cards,
// groups them by IST day and joins photos taken together (one card, one
// answer).

import 'package:timezone/timezone.dart' as tz;

import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../../core/time/ist.dart';
import '../../ingestion/pipeline_config.dart';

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
    this.slotClassId,
  });

  final MediaItem item;
  final ReviewKind kind;

  /// Up to two class ids, best guess first.
  final List<String> chips;

  /// Photos with the same non-null key were taken in one lecture.
  final String? sessionKey;

  /// The class whose slot the photo was taken in, if any.
  final String? slotClassId;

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
      slotClassId: evidence[m.assetId]?.slotClassId,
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

/// Photos taken together: one card, one answer. Never empty.
class ReviewGroup {
  const ReviewGroup(this.entries);
  final List<ReviewEntry> entries;

  ReviewEntry get cover => entries.first;
  int get length => entries.length;
  Set<String> get assetIds => {for (final e in entries) e.assetId};

  /// "Is this class material?" is asked if any photo needs it.
  ReviewKind get kind => entries.any((e) => e.kind == ReviewKind.keep)
      ? ReviewKind.keep
      : ReviewKind.course;

  /// The two courses guessed most often; a first guess counts double.
  List<String> get chips {
    final votes = <String, int>{};
    for (final e in entries) {
      for (final (i, id) in e.chips.indexed) {
        votes[id] = (votes[id] ?? 0) + (i == 0 ? 2 : 1);
      }
    }
    // Ties keep the order of first appearance (the sort must be stable).
    final ids = votes.keys.toList();
    final order = {for (final (i, id) in ids.indexed) id: i};
    ids.sort((a, b) {
      final v = votes[b]!.compareTo(votes[a]!);
      return v != 0 ? v : order[a]!.compareTo(order[b]!);
    });
    return ids.take(2).toList();
  }
}

/// Sources whose time is when the image was received or saved, not taken:
/// forwards that arrive together can be about different subjects.
const _notTakenHere = {
  MediaSource.whatsapp,
  MediaSource.otherChat,
  MediaSource.download,
  MediaSource.shared,
};

/// Joins photos taken together, keeping the order of [entries]:
/// * photos of one lecture session (same [ReviewEntry.sessionKey]);
/// * other photos from the same folder and IST day, each less than
///   [PipelineConfig.sessionGapMin] minutes after the one before.
/// Photos from two different class slots are never joined, and dated notices
/// and forwarded or downloaded images always keep their own card.
List<ReviewGroup> groupTakenTogether(Iterable<ReviewEntry> entries) {
  final list = entries.toList();
  final buckets = <String, List<ReviewEntry>>{};
  for (final e in list) {
    final t = e.item.takenAt;
    if (t == null ||
        e.isAnnouncement ||
        _notTakenHere.contains(e.item.source)) {
      continue;
    }
    final l = tz.TZDateTime.from(t, ist);
    final day = '${l.year}-${l.month}-${l.day}';
    final key = e.sessionKey != null
        ? 'session|${e.sessionKey}|$day'
        : 'folder|${e.item.source.name}|${e.item.relativePath ?? ''}|$day';
    buckets.putIfAbsent(key, () => []).add(e);
  }

  final groupOf = <String, List<ReviewEntry>>{}; // asset id -> its group
  for (final b in buckets.values) {
    b.sort((x, y) => x.item.takenAt!.compareTo(y.item.takenAt!));
    List<ReviewEntry>? cur;
    String? slot; // the class slot of the current group, once known
    for (final e in b) {
      final near =
          cur != null &&
          (e.sessionKey != null ||
              e.item.takenAt!.difference(cur.last.item.takenAt!) <
                  const Duration(minutes: PipelineConfig.sessionGapMin));
      final sameSlot =
          slot == null || e.slotClassId == null || slot == e.slotClassId;
      if (!near || !sameSlot) {
        cur = [];
        slot = null;
      }
      cur.add(e);
      slot ??= e.slotClassId;
      groupOf[e.assetId] = cur;
    }
  }

  final done = <String>{};
  final out = <ReviewGroup>[];
  for (final e in list) {
    if (!done.add(e.assetId)) continue;
    final ids = {
      for (final g in groupOf[e.assetId] ?? [e]) g.assetId,
    };
    done.addAll(ids);
    // Members in list order, so the cover is the newest photo.
    out.add(
      ReviewGroup([
        for (final x in list)
          if (ids.contains(x.assetId)) x,
      ]),
    );
  }
  return out;
}

/// The other Inbox photos taken together with [answered], see
/// [groupTakenTogether]. Inbox only: filed photos are not in [all].
List<ReviewEntry> similarTo(ReviewEntry answered, Iterable<ReviewEntry> all) {
  final group = groupTakenTogether(all)
      .where((g) => g.assetIds.contains(answered.assetId))
      .firstOrNull;
  return [
    for (final e in group?.entries ?? const <ReviewEntry>[])
      if (e.assetId != answered.assetId) e,
  ];
}

/// What the Inbox asks about now, and what waits in "Older photos".
class InboxSplit {
  const InboxSplit({
    required this.shown,
    required this.older,
    required this.cards,
  });

  final List<ReviewEntry> shown, older;

  /// The review cards behind [shown] (photos taken together share one).
  final List<ReviewGroup> cards;
}

/// Splits the Inbox so it never asks about more than [maxCards] cards:
/// dated notices of the last [PipelineConfig.inboxNoticeDays] days first, then
/// the newest photos. A card is never cut in two. When cards are answered, the
/// next ones move up on their own, because this is computed from what is left.
InboxSplit splitInbox(
  List<ReviewEntry> entries,
  tz.TZDateTime now, {
  int maxCards = PipelineConfig.inboxMaxCards,
}) {
  final since = now.subtract(
    const Duration(days: PipelineConfig.inboxNoticeDays),
  );
  bool urgent(ReviewGroup g) =>
      g.cover.isAnnouncement && (g.cover.item.takenAt?.isAfter(since) ?? false);
  final cards = [
    for (final d in groupByDay(entries)) ...groupTakenTogether(d.entries),
  ];
  final top = [
    ...cards.where(urgent),
    ...cards.where((g) => !urgent(g)),
  ].take(maxCards).toList();
  final ids = {for (final g in top) ...g.assetIds};
  return InboxSplit(
    shown: [
      for (final e in entries)
        if (ids.contains(e.assetId)) e,
    ],
    older: [
      for (final e in entries)
        if (!ids.contains(e.assetId)) e,
    ],
    cards: top,
  );
}
