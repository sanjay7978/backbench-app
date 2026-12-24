import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_sheet.dart';
import '../../subjects/subjects_providers.dart';
import '../../subjects/ui/subject_color.dart';

/// Bottom sheet listing every class grouped by course. Returns the chosen
/// class id, or null if dismissed.
Future<String?> pickClass(
  BuildContext context, {
  String? title,
  String? currentClassId,
}) {
  return showAppSheet<String>(
    context,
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
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: AppSheetBody(
        title: title ?? 'Move to subject',
        children: [
          const SizedBox(height: 14),
          for (final g in groups)
            for (final id in g.classIds)
              if (infos[id] != null)
                AppRow(
                  color: AppColors.of(context).soft,
                  stripe: ref.watch(subjectColorProvider(g.key)),
                  title: g.title,
                  subtitle: infos[id]!.label,
                  trailing: id == currentClassId
                      ? const AppIcon(AppIcons.check)
                      : const SizedBox.shrink(),
                  onTap: () => Navigator.of(context).pop(id),
                ),
        ],
      ),
    );
  }
}
