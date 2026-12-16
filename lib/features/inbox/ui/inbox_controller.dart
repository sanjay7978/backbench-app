import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../ingestion/ingestion_providers.dart';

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
