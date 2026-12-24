import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/dashed_border.dart';
import '../../../app/widgets/app_cards.dart';
import '../../ingestion/ingestion_providers.dart' show appKvProvider;
import '../../subjects/subjects_providers.dart';
import '../data/suggestion_service.dart';
import '../deadlines_providers.dart';
import '../domain/deadline_labels.dart';
import '../reminders/reminder_service.dart';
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
    final saved = await showQuickAddSheet(
      // The photo viewer is dark in both modes; the app-level context keeps
      // the sheet in the phone's mode.
      Navigator.of(context, rootNavigator: true).context,
      ref,
      initial: s.toDraft(),
    );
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
    final text = Theme.of(context).textTheme;
    final subject = ref.watch(classInfosProvider)[s.classId]?.title;
    const tight = EdgeInsets.symmetric(horizontal: 8);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CustomPaint(
        foregroundPainter: DashedBorder(AppColors.of(context).line),
        child: Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject == null
                      ? "Add '${s.title}'?"
                      : "Add '${s.title}' to $subject?",
                  style: text.titleMedium,
                ),
                Text(
                  formatDue(s.dueAt, s.minutes == null),
                  style: text.bodySmall,
                ),
                const SizedBox(height: 10),
                Row(
                  spacing: 6,
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(padding: tight),
                        onPressed: () => _add(context, ref),
                        child: const Text('Add'),
                      ),
                    ),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(padding: tight),
                        onPressed: () => _edit(context, ref),
                        child: const Text('Edit'),
                      ),
                    ),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(padding: tight),
                        onPressed: () => _dismiss(ref),
                        child: const Text('Dismiss'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('From your screenshots', top: 16),
        for (final s in shown)
          SuggestionCard(
            // Same photo + day + kind is the dismissal identity (R-L6).
            key: ValueKey('${s.assetId}|${s.date}|${s.kind.name}'),
            suggestion: s,
            onChanged: () => ref.invalidate(provider),
          ),
        if (hidden > 0)
          TextButton(
            onPressed: () => setState(() => _all = true),
            child: Text('Show $hidden more'),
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
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          for (final s in items.take(2))
            SuggestionCard(
              key: ValueKey('${s.assetId}|${s.date}|${s.kind.name}'),
              suggestion: s,
              onChanged: () => ref.invalidate(provider),
            ),
        ],
      ),
    );
  }
}
