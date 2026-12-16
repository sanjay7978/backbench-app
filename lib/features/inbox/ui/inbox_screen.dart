import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../../core/db/app_database.dart';
import '../../media/ui/asset_thumbnail.dart';
import '../../media/ui/subject_picker.dart';
import '../../media/ui/undo_snackbar.dart';
import '../../subjects/subjects_providers.dart';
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
      await runUndoable(
        context,
        ref,
        message: ids.length == 1
            ? 'Assigned to $label'
            : '${ids.length} photos assigned to $label',
        action: (repo) => repo.assignToClass(ids, to),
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
            : AppBar(title: const Text('Inbox')),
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
                  onAssignOne: (id, classId) => runUndoable(
                    context,
                    ref,
                    message:
                        'Assigned to ${ref.read(classInfosProvider)[classId]?.label ?? 'subject'}',
                    action: (repo) => repo.assignToClass([id], classId),
                  ),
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
  });
  final List<MediaItem> items;
  final Set<String> selected;
  final void Function(String assetId, String classId) onAssignOne;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final infos = ref.watch(classInfosProvider);
    final selection = ref.read(inboxSelectionProvider.notifier);
    final selecting = selected.isNotEmpty;
    final order = [for (final m in items) m.assetId];
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 130,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final m = items[i];
        final isSel = selected.contains(m.assetId);
        final suggestion = m.suggestedClassId == null
            ? null
            : infos[m.suggestedClassId];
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
              if (suggestion != null && !selecting)
                Positioned(
                  left: 2,
                  right: 2,
                  bottom: 2,
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ActionChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(suggestion.label),
                        labelStyle: Theme.of(context).textTheme.labelSmall,
                        onPressed: () =>
                            onAssignOne(m.assetId, suggestion.classId),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
