import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/inbox/ui/inbox_controller.dart';
import 'widgets/app_bottom_bar.dart';
import 'widgets/app_icon.dart';

/// Bottom navigation around the Home / Subjects / Calendar / Inbox branches.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inbox = ref.watch(inboxBadgeProvider);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomBar(
        selected: navigationShell.currentIndex,
        // Tapping the current tab again returns to that branch's root.
        onSelected: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
        items: [
          (icon: AppIcons.home, label: 'Home', badge: 0),
          (icon: AppIcons.folder, label: 'Subjects', badge: 0),
          (icon: AppIcons.calendar, label: 'Calendar', badge: 0),
          (icon: AppIcons.inbox, label: 'Inbox', badge: inbox),
        ],
      ),
    );
  }
}
