import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/calendar/sync/calendar_sync_hook.dart';
import '../features/deadlines/reminders/reminder_bootstrap.dart';
import '../features/ingestion/ui/scan_lifecycle_hook.dart';
import '../features/subjects/syllabus/syllabus_sync.dart';
import '../features/widgets/widget_sync_hook.dart';
import 'app_info.dart';
import 'messenger.dart';
import 'router.dart';
import 'theme.dart';
import 'theme_mode.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: kAppName,
      scaffoldMessengerKey: rootMessengerKey,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system,
      routerConfig: ref.watch(routerProvider),
      // builder wraps every screen, so the hook lives as long as the app.
      builder: (context, child) => ReminderBootstrap(
        child: CalendarSyncHook(
          child: SyllabusSyncHook(
            child: WidgetSyncHook(
              child: ScanLifecycleHook(child: child ?? const SizedBox.shrink()),
            ),
          ),
        ),
      ),
    );
  }
}
