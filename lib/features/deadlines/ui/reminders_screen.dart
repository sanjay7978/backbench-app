import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/theme.dart';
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

  /// "Evening before, 8:00 pm" with a Change button; grey while off.
  Widget _timeRow(
    String title,
    int minutes,
    bool enabled,
    ReminderSettings Function(int) change,
  ) {
    Future<void> pick() async {
      final m = await _pickTime(minutes);
      if (m != null) await _save(change(m));
    }

    final mute = AppColors.of(context).mute;
    return AppRow(
      title: title,
      titleStyle: enabled ? null : TextStyle(color: mute),
      subtitle: formatMinutes(minutes),
      onTap: enabled ? pick : null,
      trailing: Text(
        'Change',
        style: Theme.of(context).textTheme.labelLarge!
            .copyWith(color: enabled ? null : mute),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: const AppHeader(title: 'Reminders'),
      body: s == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              children: [
                Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    title: const Text('Remind me about deadlines'),
                    value: s.enabled,
                    onChanged: _toggle,
                  ),
                ),
                _timeRow(
                  'Evening before',
                  s.eveningMin,
                  s.enabled,
                  (m) => s.copyWith(eveningMin: m),
                ),
                _timeRow(
                  'Same day',
                  s.morningMin,
                  s.enabled,
                  (m) => s.copyWith(morningMin: m),
                ),
                const SizedBox(height: 6),
                Text(
                  'Reminders may arrive a few minutes late to save battery.',
                  style: text.bodyMedium!.copyWith(
                    color: AppColors.of(context).mute,
                    height: 1.45,
                  ),
                ),
                if (s.enabled) const _BackgroundHintCard(),
                if (kDebugMode) ...[
                  const SizedBox(height: 24),
                  AppRow(
                    icon: AppIcons.bell,
                    title: 'Send a test reminder in 2 minutes',
                    onTap: _sendTest,
                  ),
                ],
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
    final c = AppColors.of(context);
    final style = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: c.mute, height: 1.45);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(kBackgroundHintTitle),
        AppCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(kBackgroundHintBody, style: style),
              const SizedBox(height: 8),
              Text(
                backgroundSettingSteps(brand),
                style: style.copyWith(color: c.ink),
              ),
              const SizedBox(height: 14),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: c.ink,
                  foregroundColor: c.background,
                ),
                onPressed: () => ref.read(deviceInfoProvider).openAppSettings(),
                child: const Text('Open settings'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () async {
                  await ref
                      .read(appKvProvider)
                      .setString(kBackgroundHintDoneKey, 'true');
                  ref.invalidate(backgroundHintProvider);
                },
                child: const Text("I've done this"),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
