import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/theme.dart';
import '../../../core/db/app_database.dart';
import '../../subjects/subjects_providers.dart';
import '../../subjects/ui/subject_color.dart';
import '../deadlines_providers.dart';
import '../domain/deadline_grouping.dart';
import '../domain/deadline_labels.dart';

/// One deadline as a card: day of the month in the subject's colour, title,
/// (subject,) kind and date, and a countdown. Tap opens the detail screen.
class DeadlineTile extends ConsumerWidget {
  const DeadlineTile({
    super.key,
    required this.deadline,
    required this.now,
    this.showSubject = false,
    this.color,
  });
  final Deadline deadline;
  final DateTime now;
  final bool showSubject;

  /// Card colour, when it is not on the page background.
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = deadline;
    final c = AppColors.of(context);
    final subject = showSubject
        ? ref.watch(classInfosProvider)[d.classId]?.title
        : null;
    // Finished and past deadlines lose their colour.
    final over =
        d.isDone ||
        DateUtils.dateOnly(d.dueAt).isBefore(DateUtils.dateOnly(now));
    return AppRow(
      color: color,
      leading: DateTile(
        d.dueAt.day,
        color: over ? c.soft : ref.watch(classColorProvider(d.classId)),
        textColor: over ? c.ink : null,
      ),
      title: d.title,
      titleStyle: d.isDone
          ? TextStyle(decoration: TextDecoration.lineThrough, color: c.mute)
          : null,
      subtitle: [
        ?subject,
        deadlineKindLabel(d.kind),
        formatDue(d.dueAt, d.allDay),
      ].join(' · '),
      trailing: d.isDone
          ? const SizedBox.shrink()
          : AppTag(
              countdownLabel(d.dueAt, d.allDay, now),
              // On a grey card the default grey tag would disappear.
              color: color == null ? null : c.card,
            ),
      onTap: () => context.push('/deadline/${d.id}'),
    );
  }
}

/// This week / Later / Past / Done (collapsed) with swipe actions.
/// [header] goes above the groups (suggestion cards).
class DeadlineGroupsView extends ConsumerWidget {
  const DeadlineGroupsView({
    super.key,
    required this.deadlines,
    required this.emptyTitle,
    required this.emptyText,
    this.showSubject = false,
    this.showPast = true,
    this.header = const [],
    this.emptyAction,
    this.hint,
  });

  /// Button under the empty text.
  final Widget? emptyAction;

  /// Small line under a list that is not empty.
  final String? hint;
  final List<Deadline> deadlines;
  final String emptyTitle;
  final String emptyText;
  final bool showSubject;
  final bool showPast;
  final List<Widget> header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final now = ref.watch(coarseNowProvider);
    if (today == null || now == null) return const SizedBox.shrink();
    final g = groupDeadlines(deadlines, today);

    List<Widget> section(String name, List<Deadline> items) => [
      if (items.isNotEmpty) ...[
        SectionTitle(name),
        for (final d in items)
          _SwipeRow(
            deadline: d,
            child: DeadlineTile(
              deadline: d,
              now: now,
              showSubject: showSubject,
            ),
          ),
      ],
    ];

    final visible = [
      ...g.thisWeek,
      ...g.later,
      ...g.done,
      if (showPast) ...g.past,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 88), // room for the FAB
      children: [
        ...header,
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: EmptyState(
              icon: AppIcons.check,
              color: Accents.mint,
              title: emptyTitle,
              body: emptyText,
              action: emptyAction,
            ),
          ),
        ...section('This week', g.thisWeek),
        ...section('Later', g.later),
        if (showPast) ...section('Past', g.past),
        if (g.done.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: ExpansionTile(
              collapsedBackgroundColor: AppColors.of(context).card,
              collapsedShape: _doneShape,
              shape: _doneShape,
              tilePadding: const EdgeInsets.symmetric(horizontal: 14),
              childrenPadding: const EdgeInsets.only(top: 8),
              // Collapsed by default; a ValueKey keeps its state across rebuilds.
              key: const ValueKey('done-section'),
              title: Text('Done (${g.done.length})'),
              children: [
                for (final d in g.done)
                  _SwipeRow(
                    deadline: d,
                    child: DeadlineTile(
                      deadline: d,
                      now: now,
                      showSubject: showSubject,
                    ),
                  ),
              ],
            ),
          ),
        if (hint != null && visible.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              hint!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: AppColors.of(context).mute),
            ),
          ),
      ],
    );
  }
}

final _doneShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(18),
);

/// Swipe right = done (or not done again), swipe left = delete; both offer
/// Undo in a snackbar.
class _SwipeRow extends ConsumerWidget {
  const _SwipeRow({required this.deadline, required this.child});
  final Deadline deadline;
  final Widget child;

  Future<bool> _onSwipe(
    BuildContext context,
    WidgetRef ref,
    DismissDirection dir,
  ) async {
    final d = deadline;
    final actions = ref.read(deadlineActionsProvider);
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (dir == DismissDirection.startToEnd) {
      final done = !d.isDone;
      await actions.setDone(d.id, done);
      messenger.showSnackBar(
        SnackBar(
          content: Text(done ? 'Marked done' : 'Marked not done'),
          persist: false, // else it stays until swiped away
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => actions.setDone(d.id, !done),
          ),
        ),
      );
    } else {
      final snapshot = await actions.delete(d.id);
      if (snapshot != null) {
        messenger.showSnackBar(
          SnackBar(
            content: const Text('Deadline deleted'),
            persist: false, // else it stays until swiped away
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => actions.undoDelete(snapshot),
            ),
          ),
        );
      }
    }
    // Never let Dismissible remove the row itself: the live list query does
    // that when the database changes. (Removing it here and again from the
    // stream would trip Flutter's "dismissed widget still in tree" check.)
    return false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget bg(String label, Color color, Alignment align) => Container(
      margin: const EdgeInsets.only(bottom: 8), // same as the card on top
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      alignment: align,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall!
            .copyWith(color: Accents.ink),
      ),
    );
    return Dismissible(
      key: ValueKey('deadline-${deadline.id}'),
      confirmDismiss: (dir) => _onSwipe(context, ref, dir),
      background: bg(
        deadline.isDone ? 'Not done' : 'Done',
        Accents.mint,
        Alignment.centerLeft,
      ),
      secondaryBackground: bg('Delete', Accents.coral, Alignment.centerRight),
      child: child,
    );
  }
}
