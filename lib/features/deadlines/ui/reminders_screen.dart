import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/ist.dart' show formatMinutes;
import '../../ingestion/ingestion_providers.dart' show appKvProvider;
import '../deadlines_providers.dart';
import '../domain/reminder_plan.dart';
import '../reminders/background_hint.dart';
import '../reminders/reminder_service.dart';

/// Settings -> Reminders: on/off and the two default reminder times.
class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  ReminderSettings? _s;

  @override
  void initState() {
    super.initState();
    loadReminderSettings(ref.read(appKvProvider)).then((s) {
      if (mounted) setState(() => _s = s);
    });
  }

  Future<void> _save(ReminderSettings s) async {
    setState(() => _s = s);
    await saveReminderSettings(ref.read(appKvProvider), s);
    // Existing deadlines get the new times.
    await ref.read(reminderServiceProvider).rescheduleAll();
  }

  Future<void> _toggle(bool on) async {
    if (on) {
      // Android 13+ needs the user's OK to show notifications.
      await ref.read(reminderSchedulerProvider).requestPermission();
    }
    await _save(_s!.copyWith(enabled: on));
  }

  Future<int?> _pickTime(int minutes) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    return t == null ? null : t.hour * 60 + t.minute;
  }

  Future<void> _sendTest() async {
    final scheduler = ref.read(reminderSchedulerProvider);
    await scheduler.requestPermission();
    await scheduler.schedule(
      id: 999999990,
      at: DateTime.now().add(const Duration(minutes: 2)),
      title: 'Test reminder',
      body: 'Backbench reminders work',
      payload: 'test',
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Test reminder set for 2 minutes.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: s == null
          ? const SizedBox.shrink()
          : ListView(
              children: [
                if (s.enabled) const _BackgroundHintCard(),
                SwitchListTile(
                  title: const Text('Remind me about deadlines'),
                  value: s.enabled,
                  onChanged: _toggle,
                ),
                ListTile(
                  enabled: s.enabled,
                  title: const Text('Evening before'),
                  subtitle: Text(formatMinutes(s.eveningMin)),
                  onTap: () async {
                    final m = await _pickTime(s.eveningMin);
                    if (m != null) await _save(s.copyWith(eveningMin: m));
                  },
                ),
                ListTile(
                  enabled: s.enabled,
                  title: const Text('Same day'),
                  subtitle: Text(formatMinutes(s.morningMin)),
                  onTap: () async {
                    final m = await _pickTime(s.morningMin);
                    if (m != null) await _save(s.copyWith(morningMin: m));
                  },
                ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Reminders may arrive a few minutes late to save battery.',
                  ),
                ),
                if (kDebugMode)
                  ListTile(
                    leading: const Icon(Icons.bug_report_outlined),
                    title: const Text('Send a test reminder in 2 minutes'),
                    onTap: _sendTest,
                  ),
              ],
            ),
    );
  }
}

/// Shown on vivo/Oppo/Xiaomi-style phones whose battery manager deletes
/// scheduled reminders of background apps (see background_hint.dart).
class _BackgroundHintCard extends ConsumerWidget {
  const _BackgroundHintCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brand = ref.watch(backgroundHintProvider).value;
    if (brand == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      color: theme.colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your phone may block reminders',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'To save battery, your phone can stop Backbench in the '
              'background and drop its reminders. Allow it to run in the '
              'background:',
            ),
            const SizedBox(height: 8),
            Text(backgroundSettingSteps(brand)),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () async {
                    await ref
                        .read(appKvProvider)
                        .setString(kBackgroundHintDoneKey, 'true');
                    ref.invalidate(backgroundHintProvider);
                  },
                  child: const Text("I've done this"),
                ),
                FilledButton.tonal(
                  onPressed: () =>
                      ref.read(deviceInfoProvider).openAppSettings(),
                  child: const Text('Open settings'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
