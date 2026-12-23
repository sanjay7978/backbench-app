import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/messenger.dart';
import '../../timetable/data/timetable_providers.dart';
import 'calendar_sync_providers.dart';
import 'calendar_sync_service.dart';

/// Checks for a new academic calendar at app start and when another semester's
/// timetable is imported (the service itself limits it to once a day). Never
/// delays the UI. Wraps the app like ReminderBootstrap.
class CalendarSyncHook extends ConsumerStatefulWidget {
  const CalendarSyncHook({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<CalendarSyncHook> createState() => _CalendarSyncHookState();
}

class _CalendarSyncHookState extends ConsumerState<CalendarSyncHook> {
  /// Runs one after another, so two never write at once.
  Future<void> _running = Future.value();

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      activeTimetableProvider.select((t) => t.value?.semester.id),
      (_, semesterId) {
        if (semesterId != null) _running = _running.then((_) => _run());
      },
      fireImmediately: true,
    );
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
