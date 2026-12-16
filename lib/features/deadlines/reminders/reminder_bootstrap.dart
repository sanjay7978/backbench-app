import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../deadlines_providers.dart';

/// Initialises the notification plugin and re-schedules reminders once at app
/// start. Runs after the first frame so it never delays the UI. Wraps the app
/// (see App's `builder`), like ScanLifecycleHook.
class ReminderBootstrap extends ConsumerStatefulWidget {
  const ReminderBootstrap({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<ReminderBootstrap> createState() => _ReminderBootstrapState();
}

class _ReminderBootstrapState extends ConsumerState<ReminderBootstrap> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    if (!mounted) return;
    try {
      await ref.read(reminderSchedulerProvider).init();
      await ref.read(reminderServiceProvider).rescheduleAll();
      // Keep the tap stream subscribed so a launch-by-notification payload is
      // not dropped. M4c: listen to it and push the deadline route.
      ref.listenManual(deadlineTapProvider, (_, _) {});
    } catch (e, st) {
      // Reminders are optional; never crash the app over them.
      debugPrint('Reminder bootstrap failed: $e\n$st');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
