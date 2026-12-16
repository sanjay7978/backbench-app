import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../media/ui/asset_thumbnail.dart';
import '../../subjects/subjects_providers.dart';
import '../data/deadlines_repository.dart';
import '../deadlines_providers.dart';
import '../domain/deadline_labels.dart';
import '../domain/reminder_plan.dart' show reminderTimes;
import 'deadline_ui.dart';
import 'quick_add_sheet.dart';

/// Full-screen detail of one deadline (route `/deadline/:id`).
class DeadlineDetailScreen extends ConsumerWidget {
  const DeadlineDetailScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(deadlineProvider(id));
    return Scaffold(
      appBar: AppBar(title: const Text('Deadline')),
      body: d.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Could not load this.')),
        data: (row) => row == null
            ? const Center(child: Text('This deadline no longer exists.'))
            : _Body(row: row),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.row});
  final Deadline row;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showQuickAddSheet(
      context,
      ref,
      initial: DeadlineDraft.fromRow(row),
      editId: row.id,
    );
    // We can only open the calendar app, never change the event afterwards.
    if (saved != null && row.calendarEventId == 'intent') {
      messenger.showSnackBar(
        const SnackBar(content: Text('Update the event in your calendar too')),
      );
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final actions = ref.read(deadlineActionsProvider);
    // Grab these before popping: the context is gone afterwards.
    final messenger = ScaffoldMessenger.of(context);
    final snapshot = await actions.delete(row.id);
    if (!context.mounted) return;
    context.pop();
    if (snapshot == null) return;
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

  Future<void> _calendar(BuildContext context, WidgetRef ref) async {
    final ok = await ref.read(deadlineActionsProvider).addToCalendar(row);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open your calendar app.')),
      );
    }
  }

  String _reminderText() {
    if (row.reminders.isEmpty) return 'Off';
    final times = reminderTimes(row.dueAt, row.reminders, DateTime(1970));
    return times.map((t) => formatDue(t, false)).join('\n');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = ref.watch(coarseNowProvider) ?? DateTime.now();
    final info = ref.watch(classInfosProvider)[row.classId];
    final media = ref.watch(deadlineMediaProvider(row.id)).value ?? const [];
    final note = (row.note ?? '').trim();

    Widget line(IconData icon, String label, String value) => ListTile(
      leading: Icon(icon),
      title: Text(label, style: theme.textTheme.labelMedium),
      subtitle: Text(value, style: theme.textTheme.bodyLarge),
    );

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            row.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              decoration: row.isDone ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
        line(deadlineKindIcon(row.kind), 'Type', deadlineKindLabel(row.kind)),
        line(
          Icons.calendar_today_outlined,
          'Due',
          '${formatDue(row.dueAt, row.allDay)} · '
              '${countdownLabel(row.dueAt, row.allDay, now)}'
              '${row.isDone ? ' · Done' : ''}',
        ),
        line(
          Icons.menu_book_outlined,
          'Subject',
          info == null ? 'No subject' : '${info.title} · ${info.kind}',
        ),
        if (note.isNotEmpty) line(Icons.notes, 'Note', note),
        line(Icons.notifications_outlined, 'Reminders', _reminderText()),
        line(
          Icons.event_available_outlined,
          'Calendar',
          row.calendarEventId == 'intent'
              ? 'Sent to your calendar app'
              : 'Not added',
        ),
        if (media.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Source photos', style: theme.textTheme.labelMedium),
          ),
          SizedBox(
            height: 96,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final a in media)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => context.push('/photo/$a', extra: media),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: AssetThumbnail(a),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => ref
                    .read(deadlineActionsProvider)
                    .setDone(row.id, !row.isDone),
                icon: Icon(row.isDone ? Icons.undo : Icons.check),
                label: Text(row.isDone ? 'Mark undone' : 'Mark done'),
              ),
              OutlinedButton.icon(
                onPressed: () => _edit(context, ref),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit'),
              ),
              OutlinedButton.icon(
                onPressed: () => _calendar(context, ref),
                icon: const Icon(Icons.event_outlined),
                label: const Text('Add to calendar'),
              ),
              OutlinedButton.icon(
                onPressed: () => _delete(context, ref),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
