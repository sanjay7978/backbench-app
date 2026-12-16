import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../subjects/subjects_providers.dart';

/// Bottom sheet listing every class grouped by course. Returns the chosen
/// class id, or null if dismissed.
Future<String?> pickClass(
  BuildContext context, {
  String? title,
  String? currentClassId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true, // lets the sheet grow taller than half screen
    showDragHandle: true,
    builder: (_) => _PickerSheet(title: title, currentClassId: currentClassId),
  );
}

class _PickerSheet extends ConsumerWidget {
  const _PickerSheet({this.title, this.currentClassId});
  final String? title;
  final String? currentClassId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(subjectGroupsProvider);
    final infos = ref.watch(classInfosProvider);
    final theme = Theme.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                title ?? 'Move to subject',
                style: theme.textTheme.titleMedium,
              ),
            ),
            for (final g in groups) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  g.title,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              for (final id in g.classIds)
                if (infos[id] != null)
                  ListTile(
                    title: Text(infos[id]!.label),
                    trailing: id == currentClassId
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => Navigator.of(context).pop(id),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}
