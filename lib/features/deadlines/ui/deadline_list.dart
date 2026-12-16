import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../subjects/subjects_providers.dart';
import '../deadlines_providers.dart';
import '../domain/deadline_grouping.dart';
import '../domain/deadline_labels.dart';
import 'deadline_ui.dart';

/// One deadline as a list row: kind icon, title, date (+ subject) and a
/// countdown chip. Tap opens the detail screen.
class DeadlineTile extends ConsumerWidget {
  const DeadlineTile({
    super.key,
    required this.deadline,
    required this.now,
    this.showSubject = false,
  });
  final Deadline deadline;
  final DateTime now;
  final bool showSubject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = deadline;
    final theme = Theme.of(context);
    final subject = showSubject
        ? ref.watch(classInfosProvider)[d.classId]?.title
        : null;
    return ListTile(
      leading: Icon(deadlineKindIcon(d.kind)),
      title: Text(
        d.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: d.isDone
            ? TextStyle(
                decoration: TextDecoration.lineThrough,
                color: theme.colorScheme.outline,
              )
            : null,
      ),
      subtitle: Text([?subject, formatDue(d.dueAt, d.allDay)].join(' · ')),
      trailing: d.isDone
          ? null
          : Chip(
              label: Text(countdownLabel(d.dueAt, d.allDay, now)),
              visualDensity: VisualDensity.compact,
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
    required this.emptyText,
    this.showSubject = false,
    this.showPast = true,
    this.header = const [],
  });
  final List<Deadline> deadlines;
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
    final theme = Theme.of(context);

    Widget title(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        t,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
    List<Widget> section(String name, List<Deadline> items) => [
      if (items.isNotEmpty) ...[
        title(name),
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
      padding: const EdgeInsets.only(bottom: 88), // room for the FAB
      children: [
        ...header,
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Text(emptyText, textAlign: TextAlign.center),
          ),
        ...section('This week', g.thisWeek),
        ...section('Later', g.later),
        if (showPast) ...section('Past', g.past),
        if (g.done.isNotEmpty)
          ExpansionTile(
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
      ],
    );
  }
}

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
    final scheme = Theme.of(context).colorScheme;
    Widget bg(IconData icon, Color color, Alignment align) => Container(
      color: color,
      alignment: align,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Icon(icon),
    );
    return Dismissible(
      key: ValueKey('deadline-${deadline.id}'),
      confirmDismiss: (dir) => _onSwipe(context, ref, dir),
      background: bg(
        deadline.isDone ? Icons.undo : Icons.check,
        scheme.primaryContainer,
        Alignment.centerLeft,
      ),
      secondaryBackground: bg(
        Icons.delete_outline,
        scheme.errorContainer,
        Alignment.centerRight,
      ),
      child: child,
    );
  }
}
