import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_field.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_sheet.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../ingestion/ingestion_providers.dart';
import '../../subjects/subjects_providers.dart';
import '../domain/why.dart';

/// "Why is this here?" plus the text found in the photo.
Future<void> showWhySheet(BuildContext context, MediaItem item) =>
    showAppSheet<void>(context, builder: (_) => _WhySheet(item: item));

class _WhySheet extends ConsumerWidget {
  const _WhySheet({required this.item});
  final MediaItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final infos = ref.watch(classInfosProvider);
    final text = Theme.of(context).textTheme;
    final lines = explain(
      item.assignDebug,
      userMoved: item.status == MediaStatus.user || item.userCorrected,
      docType: item.docType,
      classLabels: {for (final e in infos.entries) e.key: e.value.label},
    );
    final ocr = item.ocrText?.trim() ?? '';
    Widget box(Widget child) => Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.of(context).soft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: AppSheetBody(
        title: 'Why is this here?',
        children: [
          const SizedBox(height: 14),
          for (final l in lines)
            box(
              Row(
                spacing: 12,
                children: [
                  const AppIcon(AppIcons.check),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.title, style: text.titleSmall),
                        Text(l.text, style: text.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          // Material: the tile's tap ripple needs one to paint on.
          Material(
            color: AppColors.of(context).soft,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 14),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              shape: const Border(),
              iconColor: AppColors.of(context).ink,
              title: Text('Text found in the photo', style: text.titleSmall),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: SelectableText(
                    ocr.isEmpty ? 'No text was read from this photo.' : ocr,
                    style: text.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Edit the photo's note (searched together with its text, R-G3).
Future<void> showNoteSheet(BuildContext context, MediaItem item) =>
    showAppSheet<void>(context, builder: (_) => _NoteSheet(item: item));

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
  Widget build(BuildContext context) => AppSheetBody(
    title: 'Note',
    children: [
      AppField(
        'Your note (searchable)',
        child: TextField(
          controller: _controller,
          autofocus: true,
          minLines: 4,
          maxLines: 8,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'e.g. sir said important for CAT',
          ),
        ),
      ),
      const SizedBox(height: 14),
      FilledButton(onPressed: _save, child: const Text('Save note')),
    ],
  );
}
