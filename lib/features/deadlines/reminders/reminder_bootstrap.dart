import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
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
      // not dropped, and open the tapped deadline. The 'test' payload from
      // Settings never reaches here: deadlineTapProvider only emits
      // 'deadline:<id>' payloads.
      ref.listenManual(deadlineTapProvider, (_, next) {
        final id = next.value;
        if (id != null) ref.read(routerProvider).push('/deadline/$id');
      }, fireImmediately: true);
    } catch (e, st) {
      // Reminders are optional; never crash the app over them.
      debugPrint('Reminder bootstrap failed: $e\n$st');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
