import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/messenger.dart';
import 'calendar_sync_providers.dart';
import 'calendar_sync_service.dart';

/// Checks for a new academic calendar once per app start (the service itself
/// limits it to once a day). Runs after the first frame so it never delays the
/// UI. Wraps the app like ReminderBootstrap.
class CalendarSyncHook extends ConsumerStatefulWidget {
  const CalendarSyncHook({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<CalendarSyncHook> createState() => _CalendarSyncHookState();
}

class _CalendarSyncHookState extends ConsumerState<CalendarSyncHook> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    if (!mounted) return;
    final service = ref.read(calendarSyncServiceProvider);
    final result = await service.syncIfDue();
    if (result != SyncResult.updated) return;
    final name = await service.appliedSemester();
    // MaterialApp's messenger sits above this widget, so use its global key.
    rootMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text('Academic calendar updated: ${name ?? ''}')),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
