import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_loading.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/theme.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../core/db/app_database.dart';
import '../../media/media_providers.dart';
import '../../media/ui/photo_tile.dart';
import '../../subjects/subjects_providers.dart';
import '../../subjects/ui/subject_color.dart';
import '../data/deadlines_repository.dart';
import '../deadlines_providers.dart';
import '../domain/deadline_labels.dart';
import '../domain/reminder_plan.dart' show reminderTimes;
import 'quick_add_sheet.dart';

/// Full-screen detail of one deadline (route `/deadline/:id`).
class DeadlineDetailScreen extends ConsumerWidget {
  const DeadlineDetailScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(deadlineProvider(id));
    return Scaffold(
      appBar: const AppHeader(title: 'Deadline'),
      body: d.when(
        loading: () => const AppLoading(),
        error: (_, _) =>
            const EmptyPage(EmptyState.error(title: 'Could not load this')),
        data: (row) => row == null
            ? EmptyPage(
                EmptyState(
                  icon: AppIcons.calendar,
                  color: Accents.coral,
                  title: 'That deadline no longer exists',
                  action: OutlinedButton(
                    onPressed: () => context.pushReplacement('/deadlines'),
                    child: const Text('All deadlines'),
                  ),
                ),
              )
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
        persist: false, // else it stays until swiped away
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
    final now = ref.watch(coarseNowProvider) ?? DateTime.now();
    final info = ref.watch(classInfosProvider)[row.classId];
    final media = ref.watch(deadlineMediaProvider(row.id)).value ?? const [];
    final note = (row.note ?? '').trim();
    final sent = row.calendarEventId == 'intent';

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
      children: [
        OnAccent(
          child: _TopCard(
            row: row,
            now: now,
            subject: info == null
                ? 'No subject'
                : '${info.title} · ${info.kind}',
            color: ref.watch(classColorProvider(row.classId)),
          ),
        ),
        const SizedBox(height: 14),
        if (note.isNotEmpty)
          AppRow(icon: AppIcons.note, title: 'Note', subtitle: note),
        AppRow(
          icon: AppIcons.bell,
          title: 'Reminders',
          subtitle: _reminderText(),
        ),
        AppRow(
          icon: AppIcons.calendar,
          title: 'Phone calendar',
          subtitle: sent ? 'Sent to your calendar app' : 'Not added yet',
          trailing: TextButton(
            style: TextButton.styleFrom(
              backgroundColor: AppColors.of(context).soft,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onPressed: () => _calendar(context, ref),
            child: Text(
              sent ? 'Add again' : 'Add',
              semanticsLabel: 'Add to calendar',
            ),
          ),
        ),
        if (media.isNotEmpty) ...[
          SectionTitle(media.length == 1 ? 'Source photo' : 'Source photos'),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: photoGrid(context),
            itemCount: media.length,
            itemBuilder: (context, i) => _SourcePhoto(
              media[i],
              onTap: () => context.push('/photo/${media[i]}', extra: media),
            ),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () =>
              ref.read(deadlineActionsProvider).setDone(row.id, !row.isDone),
          child: Text(row.isDone ? 'Mark undone' : 'Mark done'),
        ),
        const SizedBox(height: 8),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _edit(context, ref),
                child: const Text('Edit'),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                style: dangerOutlinedStyle(context),
                onPressed: () => _delete(context, ref),
                child: const Text('Delete'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Kind, title, subject and a large countdown, in the subject's colour.
class _TopCard extends StatelessWidget {
  const _TopCard({
    required this.row,
    required this.now,
    required this.subject,
    required this.color,
  });
  final Deadline row;
  final DateTime now;
  final String subject;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = text.bodyMedium!.copyWith(color: Accents.ink);
    return Card(
      margin: EdgeInsets.zero,
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTag(
              deadlineKindLabel(row.kind),
              color: Accents.ink,
              textColor: Colors.white,
            ),
            const SizedBox(height: 12),
            Text(
              row.title,
              style: headingStyle(34, color: Accents.ink, height: 1.05)
                  .copyWith(
                    decoration: row.isDone ? TextDecoration.lineThrough : null,
                  ),
            ),
            const SizedBox(height: 4),
            Text(subject, style: text.titleSmall),
            const SizedBox(height: 20),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                row.isDone
                    ? 'Done'
                    : countdownLabel(row.dueAt, row.allDay, now),
                style: headingStyle(54, color: Accents.ink, height: 1),
              ),
            ),
            const SizedBox(height: 4),
            Text(formatDue(row.dueAt, row.allDay), style: ink),
          ],
        ),
      ),
    );
  }
}

/// A photo the deadline came from, with where it came from below.
class _SourcePhoto extends ConsumerWidget {
  const _SourcePhoto(this.assetId, {required this.onTap});
  final String assetId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(mediaItemProvider(assetId)).value;
    return PhotoTile(
      assetId: assetId,
      caption: item == null ? '' : photoSourceLabel(item.source),
      onTap: onTap,
    );
  }
}
