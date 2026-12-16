import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../inbox/ui/inbox_controller.dart';
import '../../ingestion/rules/learning_rules.dart';
import '../../media/ui/asset_thumbnail.dart';
import '../../media/ui/subject_picker.dart';
import '../../media/ui/undo_snackbar.dart';
import '../../subjects/subjects_providers.dart';

/// R-I7: photos the pipeline ignored (or marked duplicate), each with the
/// reason, so a wrongly ignored class photo can be rescued.
class IgnoredPhotosScreen extends ConsumerWidget {
  const IgnoredPhotosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(ignoredItemsProvider);
    final selected = ref.watch(ignoredSelectionProvider);
    final selection = ref.read(ignoredSelectionProvider.notifier);
    final selecting = selected.isNotEmpty;
    final list = items.value ?? const <MediaItem>[];

    Future<void> rescue(Set<String> ids) async {
      selection.clear();
      await runUndoable(
        context,
        ref,
        message: ids.length == 1
            ? 'Moved 1 photo to the Inbox'
            : 'Moved ${ids.length} photos to the Inbox',
        action: (repo) => repo.rescueToInbox(ids),
      );
    }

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
                    tooltip: 'Rescue to Inbox',
                    icon: const Icon(Icons.move_to_inbox_outlined),
                    onPressed: () => rescue(selected),
                  ),
                  IconButton(
                    tooltip: 'Assign to subject',
                    icon: const Icon(Icons.drive_file_move_outlined),
                    onPressed: () => assign(selected),
                  ),
                ],
              )
            : AppBar(title: const Text('Ignored photos')),
        body: items.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => const Center(
            child: Text(
              'Could not load ignored photos. Please reopen the app.',
            ),
          ),
          data: (list) => list.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Nothing ignored. Blurry, dark and non-class photos '
                      'show up here so you can rescue them.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 130,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final m = list[i];
                    final isSel = selected.contains(m.assetId);
                    return GestureDetector(
                      onTap: () => selecting
                          ? selection.toggle(m.assetId)
                          : context.push(
                              '/photo/${m.assetId}',
                              extra: [for (final x in list) x.assetId],
                            ),
                      onLongPress: () => selection.toggle(m.assetId),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AssetThumbnail(m.assetId),
                          if (isSel)
                            ColoredBox(
                              color: Theme.of(context).colorScheme.primary
                                  .withAlpha(90),
                            ),
                          if (selecting)
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Icon(
                                isSel
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                                color: Colors.white,
                                shadows: const [Shadow(blurRadius: 4)],
                              ),
                            ),
                          Positioned(
                            left: 2,
                            right: 2,
                            bottom: 2,
                            child: Align(
                              alignment: Alignment.bottomLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Chip(
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  label: Text(
                                    ignoredReason(
                                      status: m.status,
                                      tags: m.tags,
                                      userCorrected: m.userCorrected,
                                    ),
                                  ),
                                  labelStyle: Theme.of(context)
                                      .textTheme
                                      .labelSmall,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
