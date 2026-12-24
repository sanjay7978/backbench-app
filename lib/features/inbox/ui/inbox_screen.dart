import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_loading.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/theme.dart';
import '../../../app/app_info.dart';
import '../../media/ui/asset_thumbnail.dart';
import '../../media/ui/photo_tile.dart';
import '../../media/ui/move_followups.dart';
import '../../media/ui/subject_picker.dart';
import '../../media/ui/undo_snackbar.dart';
import '../../ingestion/ingestion_repository.dart';
import '../../subjects/subjects_providers.dart';
import '../../subjects/ui/subject_color.dart';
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
            OutlinedButton(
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
            persist: false, // else it stays until swiped away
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
            : AppHeader(
                title: older ? 'Older photos' : 'Inbox',
                large: !older,
                eyebrow: older || split == null
                    ? null
                    : '${split.cards.length} to review',
                subtitle: older ? '${entries.length} waiting' : null,
                actions: [
                  if (suggested.isNotEmpty)
                    HeaderButton(
                      onPressed: () => acceptAll(suggested),
                      label: 'Accept all (${suggested.length})',
                    ),
                ],
              ),
        bottomNavigationBar: !selecting
            ? null
            : Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
                child: Row(
                  spacing: 6,
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          textStyle: Theme.of(context).textTheme.labelMedium,
                        ),
                        onPressed: () => assign(selected),
                        child: const Text('Assign to subject'),
                      ),
                    ),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          textStyle: Theme.of(context).textTheme.labelMedium,
                        ),
                        onPressed: () => hide(
                          selected,
                          selected.length == 1
                              ? 'Ignored 1 photo'
                              : 'Ignored ${selected.length} photos',
                        ),
                        child: const Text('Ignore'),
                      ),
                    ),
                    RoundIconButton(
                      tooltip: 'Remove from $kAppName',
                      icon: AppIcons.trash,
                      onPressed: () => hide(
                        selected,
                        'Removed from $kAppName (still in your gallery)',
                      ),
                    ),
                  ],
                ),
              ),
        body: items.when(
          loading: () => const AppLoading(),
          error: (e, _) => const EmptyPage(
            EmptyState.error(
              title: 'Could not load the Inbox',
              body: 'Please reopen the app.',
            ),
          ),
          data: (all) => all.isNotEmpty && split == null
              ? const AppLoading()
              : entries.isEmpty
              ? EmptyPage(
                  EmptyState(
                    icon: AppIcons.check,
                    color: Accents.mint,
                    title: older ? 'No older photos' : 'Nothing to sort',
                    body: older
                        ? 'No older photos are waiting.'
                        : 'Photos $kAppName is not sure about land here.',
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
    if (selecting) {
      final all = [for (final c in cards) ...c];
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 130,
          mainAxisExtent: 104,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: all.length,
        itemBuilder: (context, i) => _SelectTile(
          key: ValueKey(all[i].cover.assetId),
          group: all[i],
          selected: all[i].assetIds.every(selected.contains),
          onToggle: () => selection.toggleAll(all[i].assetIds),
        ),
      );
    }
    // CustomScrollView + SliverList.builder builds only the visible cards,
    // which keeps a long Inbox fast.
    return CustomScrollView(
      slivers: [
        for (final (di, d) in days.indexed) ...[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverToBoxAdapter(
              child: SectionTitle(dayLabel(d, now), top: di == 0 ? 8 : 14),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverList.builder(
              itemCount: cards[di].length,
              itemBuilder: (context, i) {
                final g = cards[di][i];
                final ids = g.assetIds;
                return _ReviewCard(
                  // Key by asset so a card keeps its "kept" state when the
                  // list reorders.
                  key: ValueKey(g.cover.assetId),
                  group: g,
                  onSelect: () => selection.toggleAll(ids),
                  onOpen: () =>
                      context.push('/photo/${g.cover.assetId}', extra: order),
                  onSplit: () => setState(() => _split.addAll(ids)),
                  onFile: (c) => widget.onFile(g.entries, c),
                  onNotClassMaterial: () =>
                      widget.onNotClassMaterial(g.entries),
                  onOther: () => widget.onOther(g.entries),
                );
              },
            ),
          ),
        ],
        if (widget.olderCount > 0)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverList.list(
              children: [
                const SectionTitle('Also waiting', top: 14),
                AppRow(
                  title:
                      '${widget.olderCount} older '
                      '${widget.olderCount == 1 ? 'photo' : 'photos'}',
                  subtitle: 'They move up as you answer',
                  onTap: () => context.push('/inbox/older'),
                ),
              ],
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }
}

/// One photo (or group) in selection mode: yellow ring and tick when chosen.
class _SelectTile extends StatelessWidget {
  const _SelectTile({
    super.key,
    required this.group,
    required this.selected,
    required this.onToggle,
  });
  final ReviewGroup group;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: group.length == 1 ? 'Photo' : '${group.length} photos',
    child: GestureDetector(
      onTap: onToggle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            if (selected)
              const BoxShadow(color: Accents.yellow, spreadRadius: 4),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AssetThumbnail(group.cover.assetId),
            ),
            if (group.length > 1)
              Positioned(
                right: 6,
                bottom: 6,
                child: PhotoBadge('${group.length}'),
              ),
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? Accents.yellow : const Color(0x66000000),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: selected
                    ? const AppIcon(
                        AppIcons.check,
                        size: 14,
                        color: Accents.ink,
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ReviewCard extends ConsumerStatefulWidget {
  const _ReviewCard({
    super.key,
    required this.group,
    required this.onSelect,
    required this.onOpen,
    required this.onSplit,
    required this.onFile,
    required this.onNotClassMaterial,
    required this.onOther,
  });
  final ReviewGroup group;

  /// Long-press: starts selecting several photos.
  final VoidCallback onSelect;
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
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final chips = [
      for (final id in g.chips)
        if (infos[id] != null) infos[id]!,
    ];
    final asking = g.kind == ReviewKind.keep && !_kept;
    final clock = photoClock(g.cover.item);
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  spacing: 12,
                  children: [
                    // Tap opens the photo; long-press starts multi-select.
                    GestureDetector(
                      onTap: widget.onOpen,
                      onLongPress: widget.onSelect,
                      child: SizedBox(
                        width: 96,
                        height: 86,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: AssetThumbnail(g.cover.assetId),
                            ),
                            if (many)
                              Positioned(
                                right: 6,
                                bottom: 6,
                                child: PhotoBadge('${g.length}'),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            asking
                                ? (many
                                      ? 'Are these class material?'
                                      : 'Is this class material?')
                                : (many
                                      ? 'Which subject are these?'
                                      : 'Which subject is this?'),
                            style: text.titleMedium,
                          ),
                          Text(
                            [
                              many
                                  ? '${g.length} photos taken together'
                                  : photoSourceLabel(g.cover.item.source),
                              ?clock,
                            ].join(', '),
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // IntrinsicHeight: all buttons as tall as the tallest one.
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 6,
                    children: asking
                        ? [
                            _AnswerButton(
                              color: c.ink,
                              textColor: c.background,
                              onPressed: () => setState(() => _kept = true),
                              child: const Text('Keep'),
                            ),
                            _AnswerButton(
                              onPressed: widget.onNotClassMaterial,
                              child: const Text(
                                'Not class material',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ]
                        : [
                            // The best guess comes first.
                            for (final info in chips)
                              _AnswerButton(
                                flex: 4,
                                color: ref.watch(
                                  classColorProvider(info.classId),
                                ),
                                textColor: Accents.ink,
                                onPressed: () => widget.onFile(info.classId),
                                child: _ClassName(info),
                              ),
                            _AnswerButton(
                              flex: chips.isEmpty ? 1 : 2,
                              onPressed: widget.onOther,
                              // One line, smaller with a large text size.
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  chips.isEmpty ? 'Choose subject' : 'Other',
                                ),
                              ),
                            ),
                          ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (many)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: TextButton(
              onPressed: widget.onSplit,
              style: TextButton.styleFrom(
                textStyle: text.labelMedium!.copyWith(
                  decoration: TextDecoration.underline,
                ),
              ),
              child: Text('Show these ${g.length} separately'),
            ),
          ),
      ],
    );
  }
}

/// One answer on a review card; the answers share the card's width.
class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    this.flex = 1,
    this.color,
    this.textColor,
    required this.onPressed,
    required this.child,
  });
  final int flex;
  final Color? color, textColor; // default: soft with normal text
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Expanded(
      flex: flex,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: color ?? c.soft,
          foregroundColor: textColor ?? c.ink,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          textStyle: Theme.of(context).textTheme.labelMedium,
        ),
        onPressed: onPressed,
        child: child,
      ),
    );
  }
}

/// Two lines: short course title over "CODE · Theory".
class _ClassName extends StatelessWidget {
  const _ClassName(this.info);
  final ClassInfo info;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        info.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis, // long titles are cut, not wrapped
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          info.label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    ],
  );
}
