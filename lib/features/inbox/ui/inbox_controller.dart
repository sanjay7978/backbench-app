import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/ist.dart';
import '../../ingestion/ingestion_providers.dart';
import '../../ingestion/rules/learning_rules.dart' show inboxBadgeCount;
import '../../timetable/ui/timetable_view_providers.dart';
import '../domain/review_inbox.dart';

/// Inbox items, newest first (live).
final inboxItemsProvider = StreamProvider<List<MediaItem>>(
  (ref) => ref.watch(ingestionRepositoryProvider).watchInbox(),
);

/// Which inbox items are selected. Non-empty = selection mode.
class InboxSelection extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  // State is replaced (never mutated) so listeners see the change.
  void toggle(String id) =>
      state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};

  /// Selects all of [ids], or unselects them when all are selected already.
  void toggleAll(Set<String> ids) => state = ids.every(state.contains)
      ? state.difference(ids)
      : {...state, ...ids};

  void selectAll(Iterable<String> ids) => state = {...ids};

  void clear() => state = const {};
}

final inboxSelectionProvider = NotifierProvider<InboxSelection, Set<String>>(
  InboxSelection.new,
);

/// Ignored + duplicate items for Settings -> Ignored photos (R-I7), live.
final ignoredItemsProvider = StreamProvider<List<MediaItem>>(
  (ref) => ref.watch(ingestionRepositoryProvider).watchIgnored(),
);

/// Selection on the Ignored photos screen.
final ignoredSelectionProvider = NotifierProvider<InboxSelection, Set<String>>(
  InboxSelection.new,
);

/// Inbox rows turned into review cards. Re-reads the evidence whenever the
/// inbox changes; Riverpod keeps the previous value while it reloads, so the
/// list does not flash.
final inboxEntriesProvider = FutureProvider<List<ReviewEntry>>((ref) async {
  final items = await ref.watch(inboxItemsProvider.future);
  final evidence = await ref
      .read(ingestionRepositoryProvider)
      .evidenceByIds(items.map((m) => m.assetId));
  return buildEntries(items, evidence);
});

/// The number on the Inbox tab: cards asked about now. R-M5: cards older than
/// 30 days are shown but not counted.
final inboxBadgeProvider = Provider<int>((ref) {
  final cards = ref.watch(inboxSplitProvider)?.cards ?? const [];
  return inboxBadgeCount([
    for (final c in cards) c.cover.item.takenAt,
  ], ref.watch(clockProvider)());
});

/// The Inbox in two parts: the cards it asks about now, and the older rest.
/// Null until the Inbox has loaded once.
final inboxSplitProvider = Provider<InboxSplit?>((ref) {
  final entries = ref.watch(inboxEntriesProvider).value;
  if (entries == null) return null;
  return splitInbox(entries, nowIst(clock: ref.watch(clockProvider)));
});
