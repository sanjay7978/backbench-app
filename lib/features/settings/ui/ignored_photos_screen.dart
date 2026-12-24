import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_loading.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/theme.dart';
import '../../../app/widgets/app_header.dart';
import '../../../core/db/app_database.dart';
import '../../inbox/ui/inbox_controller.dart';
import '../../ingestion/rules/learning_rules.dart';
import '../../media/ui/photo_tile.dart';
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
            ? AppHeader(
                oneLine: true,
                leading: RoundIconButton(
                  tooltip: 'Cancel',
                  icon: AppIcons.close,
                  onPressed: selection.clear,
                ),
                title: '${selected.length} selected',
                actions: [
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      textStyle: Theme.of(context).textTheme.titleMedium,
                    ),
                    onPressed: () =>
                        selection.selectAll(list.map((m) => m.assetId)),
                    child: const Text('Select all'),
                  ),
                ],
              )
            : const AppHeader(
                title: 'Ignored photos',
                subtitle: 'Nothing here was deleted',
              ),
        bottomNavigationBar: !selecting
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      FilledButton(
                        onPressed: () => rescue(selected),
                        child: const Text('Rescue to Inbox'),
                      ),
                      OutlinedButton(
                        onPressed: () => assign(selected),
                        child: const Text('Assign to subject'),
                      ),
                    ],
                  ),
                ),
              ),
        body: items.when(
          loading: () => const AppLoading(),
          error: (e, _) => const EmptyPage(
            EmptyState.error(
              title: 'Could not load ignored photos',
              body: 'Please reopen the app.',
            ),
          ),
          data: (list) => list.isEmpty
              ? const EmptyPage(
                  EmptyState(
                    icon: AppIcons.image,
                    color: Accents.sky,
                    title: 'Nothing ignored',
                    body:
                        'Blurry, dark and non-class photos show up here so '
                        'you can rescue them.',
                  ),
                )
              : CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                      sliver: SliverGrid.builder(
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 130,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent:
                              104 +
                              5 +
                              MediaQuery.textScalerOf(context).scale(16),
                        ),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final m = list[i];
                          return PhotoTile(
                            assetId: m.assetId,
                            caption: ignoredReason(
                              status: m.status,
                              tags: m.tags,
                              userCorrected: m.userCorrected,
                            ),
                            onTap: () => selecting
                                ? selection.toggle(m.assetId)
                                : context.push(
                                    '/photo/${m.assetId}',
                                    extra: [for (final x in list) x.assetId],
                                  ),
                            onLongPress: () => selection.toggle(m.assetId),
                            badges: [
                              if (selecting)
                                Positioned.fill(
                                  child: SelectMark(
                                    selected: selected.contains(m.assetId),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                    if (!selecting)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'Long-press to select several.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(color: AppColors.of(context).mute),
                          ),
                        ),
                      )
                    else
                      const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  ],
                ),
        ),
      ),
    );
  }
}
