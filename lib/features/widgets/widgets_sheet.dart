import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_info.dart';
import '../../app/messenger.dart';
import '../../app/theme.dart';
import '../../app/widgets/app_cards.dart';
import '../../app/widgets/app_icon.dart';
import '../../app/widgets/app_sheet.dart';
import 'home_widgets.dart';

/// Settings > Home-screen widgets: adds one with a tap.
Future<void> showWidgetsSheet(BuildContext context) =>
    showAppSheet<void>(context, builder: (_) => const _WidgetsSheet());

class _WidgetsSheet extends ConsumerWidget {
  const _WidgetsSheet();

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    HomeWidgetKind kind,
  ) async {
    var asked = false;
    try {
      asked = await ref.read(homeWidgetsProvider).add(kind);
    } catch (e, st) {
      debugPrint('Adding a widget failed: $e\n$st');
    }
    if (context.mounted) Navigator.of(context).pop();
    // Otherwise Android now asks "Add to home screen?" itself.
    if (!asked) {
      rootMessengerKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text(
            'Your phone only adds widgets by hand: press and hold an empty '
            'spot on your home screen, then choose Widgets.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    Widget row(HomeWidgetKind kind, AppIcons icon, String title, String text) =>
        AppRow(
          color: c.soft,
          icon: icon,
          title: title,
          subtitle: text,
          trailing: const AppIcon(AppIcons.plus),
          onTap: () => _add(context, ref, kind),
        );
    return AppSheetBody(
      title: 'Home-screen widgets',
      children: [
        const SizedBox(height: 14),
        row(
          HomeWidgetKind.today,
          AppIcons.calendar,
          'Today',
          "Today's classes, and your deadlines on a second tab",
        ),
        row(
          HomeWidgetKind.nextDeadline,
          AppIcons.bell,
          'Next deadline',
          'What is due next, and the days left',
        ),
        const SizedBox(height: 10),
        Text(
          'Nothing happens? Press and hold an empty spot on your home screen, '
          'then choose Widgets and $kAppName.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
