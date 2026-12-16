import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../ingestion/ingestion_providers.dart';
import '../../subjects/subjects_providers.dart';
import '../domain/why.dart';

/// "Why is this here?" plus the text found in the photo.
Future<void> showWhySheet(BuildContext context, MediaItem item) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _WhySheet(item: item),
    );

class _WhySheet extends ConsumerWidget {
  const _WhySheet({required this.item});
  final MediaItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final infos = ref.watch(classInfosProvider);
    final theme = Theme.of(context);
    final lines = explain(
      item.assignDebug,
      userMoved: item.status == MediaStatus.user || item.userCorrected,
      docType: item.docType,
      classLabels: {for (final e in infos.entries) e.key: e.value.label},
    );
    final ocr = item.ocrText?.trim() ?? '';
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text('Why is this here?', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final l in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.title,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(l.text),
                  ],
                ),
              ),
            const Divider(height: 24),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('Text found in the photo'),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: SelectableText(
                    ocr.isEmpty ? 'No text was read from this photo.' : ocr,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Edit the photo's note (searched together with its text, R-G3).
Future<void> showNoteSheet(BuildContext context, MediaItem item) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NoteSheet(item: item),
    );

class _NoteSheet extends ConsumerStatefulWidget {
  const _NoteSheet({required this.item});
  final MediaItem item;

  @override
  ConsumerState<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends ConsumerState<_NoteSheet> {
  late final _controller = TextEditingController(text: widget.item.note ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      await ref
          .read(ingestionRepositoryProvider)
          .setNote(widget.item.assetId, _controller.text);
      nav.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Note saved')));
    } catch (e, st) {
      debugPrint('Saving note failed: $e\n$st');
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the note.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    // Lifts the sheet above the keyboard.
    padding: EdgeInsets.fromLTRB(
      16,
      0,
      16,
      16 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Note',
            hintText: 'e.g. sir said important for CAT',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: _save, child: const Text('Save note')),
      ],
    ),
  );
}
