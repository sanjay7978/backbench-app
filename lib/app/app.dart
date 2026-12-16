import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/deadlines/reminders/reminder_bootstrap.dart';
import '../features/ingestion/ui/scan_lifecycle_hook.dart';
import 'app_info.dart';
import 'router.dart';
import 'theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: kAppName,
      theme: lightTheme,
      darkTheme: darkTheme,
      routerConfig: ref.watch(routerProvider),
      // builder wraps every screen, so the hook lives as long as the app.
      builder: (context, child) => ReminderBootstrap(
        child: ScanLifecycleHook(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
