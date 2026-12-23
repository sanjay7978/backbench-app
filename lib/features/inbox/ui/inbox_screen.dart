import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../media/ui/asset_thumbnail.dart';
import '../../media/ui/move_followups.dart';
import '../../media/ui/subject_picker.dart';
import '../../media/ui/undo_snackbar.dart';
import '../../ingestion/ingestion_repository.dart';
import '../../subjects/subjects_providers.dart';
import '../../timetable/ui/timetable_view_providers.dart';
import '../../../core/time/ist.dart';
import '../domain/review_inbox.dart';
import 'inbox_controller.dart';

class InboxScreen extends ConsumerWidget {
  /// [older]: the "Older photos" list, i.e. everything beyond the first cards.
  const InboxScreen({super.key, this.older = false});
  final bool older;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(inboxItemsProvider);
    final split = ref.watch(inboxSplitProvider);
    final entries = (older ? split?.older : split?.shown) ?? const [];
    final selected = ref.watch(inboxSelectionProvider);
    final selection = ref.read(inboxSelectionProvider.notifier);
    final selecting = selected.isNotEmpty;
    // Batch actions only touch the photos on this screen.
    final list = [for (final e in entries) e.item];

    Future<void> assign(Set<String> ids) async {
      final to = await pickClass(context, title: 'Assign to subject');
      if (to == null || !context.mounted) return;
      final label = ref.read(classInfosProvider)[to]?.label ?? 'subject';
      selection.clear();
      final rows = [
        for (final m in list)
          if (ids.contains(m.assetId)) m,
      ];
      final msg = ids.length == 1
          ? 'Assigned to $label'
          : '${ids.length} photos assigned to $label';
      final snapshot = await runUndoable(
        context,
        ref,
        message: msg,
        action: (repo) => repo.assignToClass(ids, to),
      );
      if (snapshot == null || !context.mounted) return;
      await afterUserMove(
        context,
        ref,
        moved: rows,
        toClassId: to,
        moveSnapshot: snapshot,
        moveMessage: msg,
      );
    }

    Future<void> hide(Set<String> ids, String message) async {
      selection.clear();
      await runUndoable(
        context,
        ref,
        message: message,
        action: (repo) => repo.ignore(ids),
      );
    }

    Future<void> acceptAll(Set<String> ids) async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Accept all suggestions?'),
          content: Text(
            'File ${ids.length} photo${ids.length == 1 ? '' : 's'} into '
            'their suggested subjects?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('File them'),
            ),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
      await runUndoable(
        context,
        ref,
        message: '${ids.length} photos filed',
        action: (repo) => repo.acceptSuggestions(ids),
      );
    }

    // One user answer on a review card: one photo, or a whole group. [classId] null = "Not class
    // material" (ignored). Both go through the same repository methods the
    // batch actions use, so they are logged as user corrections and the photo
    // becomes user-owned.
    Future<void> answer(List<ReviewEntry> es, {String? classId}) async {
      final e = es.first;
      final many = es.length > 1;
      Future<UndoSnapshot> apply(IngestionRepository repo, Set<String> ids) =>
          classId == null ? repo.ignore(ids) : repo.assignToClass(ids, classId);
      final label = classId == null
          ? (many
                ? '${es.length} photos marked as not class material'
                : 'Marked as not class material')
          : '${many ? '${es.length} photos assigned' : 'Assigned'} to ${ref.read(classInfosProvider)[classId]?.label ?? 'subject'}';
      final snapshot = await runUndoable(
        context,
        ref,
        message: label,
        action: (repo) => apply(repo, {for (final x in es) x.assetId}),
      );
      if (snapshot == null || !context.mounted) return;

      // A group card already answered for every photo taken together.
      final similar = many ? const <ReviewEntry>[] : similarTo(e, entries);
      if (similar.isEmpty) {
        if (classId != null) {
          await afterUserMove(
            context,
            ref,
            moved: [for (final x in es) x.item],
            toClassId: classId,
            moveSnapshot: snapshot,
            moveMessage: label,
          );
        }
        return;
      }
      // Offer the same answer for the photos taken together with this one. This replaces
      // the Undo snackbar (a SnackBar can carry only one action).
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(label),
            duration: const Duration(seconds: 8),
            action: SnackBarAction(
              label:
                  'Apply to ${similar.length} similar '
                  '${similar.length == 1 ? 'photo' : 'photos'}',
              onPressed: () {
                if (!context.mounted) return;
                // Re-read: some of them may have been answered meanwhile.
                final now = ref.read(inboxEntriesProvider).value ?? const [];
                final left = {for (final x in now) x.assetId};
                final ids = {
                  for (final s in similar)
                    if (left.contains(s.assetId)) s.assetId,
                };
                if (ids.isEmpty) return;
                runUndoable(
                  context,
                  ref,
                  message: ids.length == 1
                      ? '1 photo updated'
                      : '${ids.length} photos updated',
                  action: (repo) => apply(repo, ids),
                );
              },
            ),
          ),
        );
    }

    final suggested = {
      for (final m in list)
        if (m.suggestedClassId != null) m.assetId,
    };

    // PopScope: the system Back button leaves selection mode first.
    return PopScope(
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) selection.clear();
      },
      child: Scaffold(
        appBar: selecting
            ? AppBar(
                leading: IconButton(
                  tooltip: 'Cancel',
                  icon: const Icon(Icons.close),
                  onPressed: selection.clear,
                ),
                title: Text('${selected.length} selected'),
                actions: [
                  IconButton(
                    tooltip: 'Select all',
                    icon: const Icon(Icons.select_all),
                    onPressed: () =>
                        selection.selectAll(list.map((m) => m.assetId)),
                  ),
                  IconButton(
                    tooltip: 'Assign to subject',
                    icon: const Icon(Icons.drive_file_move_outlined),
                    onPressed: () => assign(selected),
                  ),
                  IconButton(
                    tooltip: 'Ignore',
                    icon: const Icon(Icons.visibility_off_outlined),
                    onPressed: () => hide(
                      selected,
                      selected.length == 1
                          ? 'Ignored 1 photo'
                          : 'Ignored ${selected.length} photos',
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove from $kAppName',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => hide(
                      selected,
                      'Removed from $kAppName (still in your gallery)',
                    ),
                  ),
                ],
              )
            : AppBar(
                title: Text(older ? 'Older photos' : 'Inbox'),
                actions: [
                  if (suggested.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => acceptAll(suggested),
                      icon: const Icon(Icons.done_all),
                      label: Text('Accept all (${suggested.length})'),
                    ),
                ],
              ),
        body: items.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => const Center(
            child: Text('Could not load the Inbox. Please reopen the app.'),
          ),
          data: (all) => all.isNotEmpty && split == null
              ? const Center(child: CircularProgressIndicator())
              : entries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      older
                          ? 'No older photos are waiting.'
                          : 'Nothing to sort. Photos $kAppName is not sure about land here.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : _ReviewList(
                  entries: entries,
                  olderCount: older ? 0 : split!.older.length,
                  selected: selected,
                  onFile: (es, classId) => answer(es, classId: classId),
                  onNotClassMaterial: answer,
                  onOther: (es) async {
                    final to = await pickClass(
                      context,
                      title: 'Assign to subject',
                    );
                    if (to != null && context.mounted) {
                      await answer(es, classId: to);
                    }
                  },
                ),
        ),
      ),
    );
  }
}

/// The day-sectioned list of review cards.
class _ReviewList extends ConsumerStatefulWidget {
  const _ReviewList({
    required this.entries,
    required this.olderCount,
    required this.selected,
    required this.onFile,
    required this.onNotClassMaterial,
    required this.onOther,
  });
  final List<ReviewEntry> entries;

  /// Photos waiting in "Older photos"; 0 shows no link.
  final int olderCount;
  final Set<String> selected;
  final void Function(List<ReviewEntry> es, String classId) onFile;
  final void Function(List<ReviewEntry> es) onNotClassMaterial;
  final void Function(List<ReviewEntry> es) onOther;

  @override
  ConsumerState<_ReviewList> createState() => _ReviewListState();
}

class _ReviewListState extends ConsumerState<_ReviewList> {
  /// Photos whose group the user split; each keeps its own card.
  final Set<String> _split = {};

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final days = groupByDay(widget.entries);
    final cards = [
      for (final d in days)
        [
          for (final g in groupTakenTogether(d.entries))
            if (g.assetIds.any(_split.contains))
              for (final e in g.entries) ReviewGroup([e])
            else
              g,
        ],
    ];
    final order = [
      for (final d in days)
        for (final e in d.entries) e.assetId,
    ];
    final now = nowIst(clock: ref.watch(clockProvider));
    final selection = ref.read(inboxSelectionProvider.notifier);
    final selecting = selected.isNotEmpty;
    // CustomScrollView + SliverList.builder builds only the visible cards,
    // which keeps a long Inbox fast.
    return CustomScrollView(
      slivers: [
        for (final (di, d) in days.indexed) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                dayHeader(d, now),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
          SliverList.builder(
            itemCount: cards[di].length,
            itemBuilder: (context, i) {
              final g = cards[di][i];
              final ids = g.assetIds;
              return _ReviewCard(
                // Key by asset so a card keeps its "kept" state when the
                // list reorders.
                key: ValueKey(g.cover.assetId),
                group: g,
                selected: ids.every(selected.contains),
                selecting: selecting,
                onToggle: () => selection.toggleAll(ids),
                onOpen: () =>
                    context.push('/photo/${g.cover.assetId}', extra: order),
                onSplit: () => setState(() => _split.addAll(ids)),
                onFile: (c) => widget.onFile(g.entries, c),
                onNotClassMaterial: () => widget.onNotClassMaterial(g.entries),
                onOther: () => widget.onOther(g.entries),
              );
            },
          ),
        ],
        if (widget.olderCount > 0 && !selecting)
          SliverToBoxAdapter(
            child: ListTile(
              leading: const Icon(Icons.history),
              title: Text(
                '${widget.olderCount} older '
                '${widget.olderCount == 1 ? 'photo' : 'photos'} waiting',
              ),
              subtitle: const Text('They move up as you answer'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/inbox/older'),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }
}

class _ReviewCard extends ConsumerStatefulWidget {
  const _ReviewCard({
    super.key,
    required this.group,
    required this.selected,
    required this.selecting,
    required this.onToggle,
    required this.onOpen,
    required this.onSplit,
    required this.onFile,
    required this.onNotClassMaterial,
    required this.onOther,
  });
  final ReviewGroup group;
  final bool selected;
  final bool selecting;
  final VoidCallback onToggle;
  final VoidCallback onOpen;
  final VoidCallback onSplit;
  final void Function(String classId) onFile;
  final VoidCallback onNotClassMaterial;
  final VoidCallback onOther;

  @override
  ConsumerState<_ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends ConsumerState<_ReviewCard> {
  // review_keep cards first ask "Is this class material?"; after Keep they
  // show the course chips like a review_course card.
  bool _kept = false;

  @override
  Widget build(BuildContext context) {
    final g = widget.group;
    final many = g.length > 1;
    final infos = ref.watch(classInfosProvider);
    final scheme = Theme.of(context).colorScheme;
    final chips = [
      for (final id in g.chips)
        if (infos[id] != null) infos[id]!,
    ];
    final asking = g.kind == ReviewKind.keep && !_kept;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: widget.selected ? scheme.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tap opens the photo (or toggles in selection mode); long-press
            // starts multi-select, as in the old grid.
            GestureDetector(
              onTap: widget.selecting ? widget.onToggle : widget.onOpen,
              onLongPress: widget.onToggle,
              child: SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: AssetThumbnail(g.cover.assetId),
                    ),
                    if (many)
                      Positioned(
                        left: 4,
                        bottom: 4,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Text(
                              '${g.length}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    if (widget.selecting)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Icon(
                          widget.selected
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: Colors.white,
                          shadows: const [Shadow(blurRadius: 4)],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: widget.selecting
                  ? const SizedBox(height: 96)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          asking
                              ? (many
                                    ? 'Are these class material?'
                                    : 'Is this class material?')
                              : (many
                                    ? 'Which course are these?'
                                    : 'Which course is this?'),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        if (many)
                          Text(
                            '${g.length} photos taken together',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        const SizedBox(height: 8),
                        // Wrap flows the chips onto a second line on narrow
                        // screens instead of overflowing.
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: asking
                              ? [
                                  FilledButton(
                                    onPressed: () =>
                                        setState(() => _kept = true),
                                    child: const Text('Keep'),
                                  ),
                                  OutlinedButton(
                                    onPressed: widget.onNotClassMaterial,
                                    child: const Text('Not class material'),
                                  ),
                                ]
                              : [
                                  for (final (i, c) in chips.indexed)
                                    ActionChip(
                                      // The best guess is filled.
                                      backgroundColor: i == 0
                                          ? scheme.primaryContainer
                                          : null,
                                      label: _ChipLabel(c),
                                      onPressed: () => widget.onFile(c.classId),
                                    ),
                                  ActionChip(
                                    label: const Text('Other…'),
                                    onPressed: widget.onOther,
                                  ),
                                ],
                        ),
                        if (many)
                          TextButton(
                            onPressed: widget.onSplit,
                            child: const Text('Show separately'),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two lines: short course title over "CODE · Theory".
class _ChipLabel extends StatelessWidget {
  const _ChipLabel(this.info);
  final ClassInfo info;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          info.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis, // long titles are cut, not wrapped
          style: text.labelSmall,
        ),
        Text(info.label, style: text.labelLarge),
      ],
    );
  }
}
