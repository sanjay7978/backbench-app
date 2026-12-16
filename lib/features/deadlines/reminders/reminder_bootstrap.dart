import 'dart:async';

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
  StreamSubscription<String>? _taps;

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
      // Open the tapped deadline. We subscribe to the raw stream (not a
      // StreamProvider) so tapping the same deadline twice still fires: a
      // provider would skip an identical consecutive value. The stream also
      // replays the tap that launched the app.
      _taps = ref.read(reminderSchedulerProvider).taps.listen((payload) {
        final id = deadlineIdFromPayload(payload);
        if (id != null) ref.read(routerProvider).push('/deadline/$id');
      });
    } catch (e, st) {
      // Reminders are optional; never crash the app over them.
      debugPrint('Reminder bootstrap failed: $e\n$st');
    }
  }

  @override
  void dispose() {
    _taps?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
