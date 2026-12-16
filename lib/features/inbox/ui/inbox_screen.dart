import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../../core/db/app_database.dart';
import '../../media/ui/asset_thumbnail.dart';
import '../../media/ui/move_followups.dart';
import '../../media/ui/subject_picker.dart';
import '../../media/ui/undo_snackbar.dart';
import '../../subjects/subjects_providers.dart';
import '../domain/inbox_grouping.dart';
import 'inbox_controller.dart';

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(inboxItemsProvider);
    final selected = ref.watch(inboxSelectionProvider);
    final selection = ref.read(inboxSelectionProvider.notifier);
    final selecting = selected.isNotEmpty;
    final list = items.value ?? const <MediaItem>[];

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
                title: const Text('Inbox'),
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
          data: (list) => list.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Nothing to sort. Photos taken just before or after class land here.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : _Grid(
                  items: list,
                  selected: selected,
                  onAcceptGroup: (ids) => runUndoable(
                    context,
                    ref,
                    message: ids.length == 1
                        ? '1 photo filed'
                        : '${ids.length} photos filed',
                    action: (repo) => repo.acceptSuggestions(ids),
                  ),
                  onAssignOne: (id, classId) async {
                    final row = list.where((m) => m.assetId == id).firstOrNull;
                    final msg =
                        'Assigned to ${ref.read(classInfosProvider)[classId]?.label ?? 'subject'}';
                    final snapshot = await runUndoable(
                      context,
                      ref,
                      message: msg,
                      action: (repo) => repo.assignToClass([id], classId),
                    );
                    if (snapshot == null || row == null || !context.mounted) {
                      return;
                    }
                    await afterUserMove(
                      context,
                      ref,
                      moved: [row],
                      toClassId: classId,
                      moveSnapshot: snapshot,
                      moveMessage: msg,
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _Grid extends ConsumerWidget {
  const _Grid({
    required this.items,
    required this.selected,
    required this.onAssignOne,
    required this.onAcceptGroup,
  });
  final List<MediaItem> items;
  final Set<String> selected;
  final void Function(String assetId, String classId) onAssignOne;
  final void Function(Set<String> assetIds) onAcceptGroup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final infos = ref.watch(classInfosProvider);
    final selection = ref.read(inboxSelectionProvider.notifier);
    final selecting = selected.isNotEmpty;
    final groups = groupInbox(items);
    final order = [
      for (final g in groups)
        for (final m in g.items) m.assetId,
    ];
    final text = Theme.of(context).textTheme;
    return CustomScrollView(
      slivers: [
        for (final g in groups) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      g.isOther
                          ? 'Other (${g.items.length})'
                          : '${groupWhenLabel(g)} · '
                                '${infos[g.classId]?.label ?? 'Subject'}',
                      style: text.titleSmall,
                    ),
                  ),
                  if (!g.isOther && !selecting)
                    TextButton(
                      onPressed: () =>
                          onAcceptGroup({for (final m in g.items) m.assetId}),
                      child: Text('Accept (${g.items.length})'),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 130,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: g.items.length,
              itemBuilder: (context, i) => _tile(
                context,
                g.items[i],
                infos,
                order,
                selection,
                selecting,
              ),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }

  Widget _tile(
    BuildContext context,
    MediaItem m,
    Map<String, ClassInfo> infos,
    List<String> order,
    InboxSelection selection,
    bool selecting,
  ) {
    final isSel = selected.contains(m.assetId);
    // R-I5: up to two one-tap guesses, best first.
    final suggestions = [
      for (final id in {m.suggestedClassId, m.secondSuggestedClassId})
        if (id != null && infos[id] != null) infos[id]!,
    ];
    return GestureDetector(
      onTap: () => selecting
          ? selection.toggle(m.assetId)
          : context.push('/photo/${m.assetId}', extra: order),
      onLongPress: () => selection.toggle(m.assetId),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AssetThumbnail(m.assetId),
          if (isSel)
            ColoredBox(
              color: Theme.of(context).colorScheme.primary.withAlpha(90),
            ),
          if (selecting)
            Positioned(
              top: 4,
              right: 4,
              child: Icon(
                isSel ? Icons.check_circle : Icons.circle_outlined,
                color: Colors.white,
                shadows: const [Shadow(blurRadius: 4)],
              ),
            ),
          if (suggestions.isNotEmpty && !selecting)
            Positioned(
              left: 2,
              right: 2,
              bottom: 2,
              child: Align(
                alignment: Alignment.bottomLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, c) in suggestions.indexed)
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          // The first guess is filled, the second is plain.
                          backgroundColor: i == 0
                              ? Theme.of(context).colorScheme.primaryContainer
                              : null,
                          label: Text(c.label),
                          labelStyle: Theme.of(context).textTheme.labelSmall,
                          onPressed: () => onAssignOne(m.assetId, c.classId),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
