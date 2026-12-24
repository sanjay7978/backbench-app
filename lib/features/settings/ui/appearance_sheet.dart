import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/theme_mode.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_sheet.dart';

/// Settings > Appearance: same as the phone, always light or always dark.
Future<void> showAppearanceSheet(BuildContext context) =>
    showAppSheet<void>(context, builder: (_) => const _AppearanceSheet());

class _AppearanceSheet extends ConsumerWidget {
  const _AppearanceSheet();

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    ThemeMode mode,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      await ref.read(themeModeProvider.notifier).choose(mode);
    } catch (e, st) {
      debugPrint('Saving the appearance failed: $e\n$st');
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save that. Please try again.')),
      );
    }
    if (context.mounted) nav.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    return AppSheetBody(
      title: 'Appearance',
      children: [
        const SizedBox(height: 14),
        for (final m in ThemeMode.values)
          Semantics(
            selected: m == current,
            child: AppRow(
              color: AppColors.of(context).soft,
              title: themeModeLabel(m),
              trailing: m == current
                  ? const AppIcon(AppIcons.check)
                  : const SizedBox.shrink(),
              onTap: () => _choose(context, ref, m),
            ),
          ),
      ],
    );
  }
}
