import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ingestion/ingestion_providers.dart' show appKvProvider;
import '../../subjects/subjects_providers.dart';
import '../data/suggestion_service.dart';
import '../deadlines_providers.dart';
import '../domain/deadline_labels.dart';
import '../reminders/reminder_service.dart';
import 'deadline_ui.dart';
import 'quick_add_sheet.dart';

/// "Add 'Quiz 2 on 18 Nov' to Data Privacy?" with Add / Edit / Dismiss
/// (R-L6: nothing is created without a tap). [onChanged] runs after any of
/// the three so the parent can reload its suggestions.
class SuggestionCard extends ConsumerWidget {
  const SuggestionCard({
    super.key,
    required this.suggestion,
    required this.onChanged,
  });
  final MediaSuggestion suggestion;
  final VoidCallback onChanged;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final s = suggestion;
    final messenger = ScaffoldMessenger.of(context);
    final reminders = await defaultRemindersFor(
      ref.read(appKvProvider),
      s.dueAt,
      s.minutes == null,
    );
    // R-L7: addOrLink links the photo instead of adding a duplicate.
    final r = await ref
        .read(deadlineActionsProvider)
        .addOrLink(s.toDraft(reminders: reminders));
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          r.linked
              ? 'Linked to the existing ${deadlineKindLabel(s.kind).toLowerCase()}'
              : 'Added',
        ),
      ),
    );
    onChanged();
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final s = suggestion;
    final saved = await showQuickAddSheet(context, ref, initial: s.toDraft());
    if (saved == null) return;
    // The user's version replaces the suggestion.
    await ref
        .read(deadlinesRepositoryProvider)
        .dismissSuggestion(s.assetId, s.date, s.kind);
    onChanged();
  }

  Future<void> _dismiss(WidgetRef ref) async {
    final s = suggestion;
    await ref
        .read(deadlinesRepositoryProvider)
        .dismissSuggestion(s.assetId, s.date, s.kind);
    onChanged();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = suggestion;
    final theme = Theme.of(context);
    final subject = ref.watch(classInfosProvider)[s.classId]?.title;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(deadlineKindIcon(s.kind), size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    subject == null
                        ? "Add '${s.title}'?"
                        : "Add '${s.title}' to $subject?",
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 28, top: 2),
              child: Text(
                formatDue(s.dueAt, s.minutes == null),
                style: theme.textTheme.bodySmall,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _dismiss(ref),
                  child: const Text('Dismiss'),
                ),
                TextButton(
                  onPressed: () => _edit(context, ref),
                  child: const Text('Edit'),
                ),
                FilledButton(
                  onPressed: () => _add(context, ref),
                  child: const Text('Add'),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "From your screenshots": up to 3 cards, the rest behind "Show N more".
class SuggestionsSection extends ConsumerStatefulWidget {
  const SuggestionsSection({super.key, required this.courseKey});
  final String courseKey;

  @override
  ConsumerState<SuggestionsSection> createState() => _SuggestionsSectionState();
}

class _SuggestionsSectionState extends ConsumerState<SuggestionsSection> {
  static const _collapsedCount = 3;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final provider = courseSuggestionsProvider(widget.courseKey);
    final items = ref.watch(provider).value ?? const [];
    if (items.isEmpty) return const SizedBox.shrink();
    final shown = _all ? items : items.take(_collapsedCount).toList();
    final hidden = items.length - shown.length;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            'From your screenshots',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        for (final s in shown)
          SuggestionCard(
            // Same photo + day + kind is the dismissal identity (R-L6).
            key: ValueKey('${s.assetId}|${s.date}|${s.kind.name}'),
            suggestion: s,
            onChanged: () => ref.invalidate(provider),
          ),
        if (hidden > 0)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: TextButton(
              onPressed: () => setState(() => _all = true),
              child: Text('Show $hidden more'),
            ),
          ),
      ],
    );
  }
}

/// Suggestion cards for the photo shown in the viewer (at most 2, so the
/// photo stays visible).
class PhotoSuggestions extends ConsumerWidget {
  const PhotoSuggestions({super.key, required this.assetId});
  final String assetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = mediaSuggestionsProvider(assetId);
    final items = ref.watch(provider).value ?? const [];
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final s in items.take(2))
          SuggestionCard(
            key: ValueKey('${s.assetId}|${s.date}|${s.kind.name}'),
            suggestion: s,
            onChanged: () => ref.invalidate(provider),
          ),
      ],
    );
  }
}
