import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../ingestion/ingestion_providers.dart';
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
