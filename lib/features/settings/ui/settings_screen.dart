import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../feedback/report_problem.dart';
import '../../ingestion/scan_controller.dart';
import '../../updates/update_card.dart';

String _fmt(DateTime t) {
  final l = t.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${l.year}-${two(l.month)}-${two(l.day)} ${two(l.hour)}:${two(l.minute)}';
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scan = ref.watch(scanControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Rescan gallery'),
            subtitle: Text(
              scan.running
                  ? 'Scanning…'
                  : scan.lastRunAt == null
                  ? 'Not scanned yet'
                  : 'Last scan: ${_fmt(scan.lastRunAt!)}',
            ),
            enabled: !scan.running,
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              await ref.read(scanControllerProvider.notifier).startFull();
              if (!context.mounted) return;
              final s = ref.read(scanControllerProvider);
              if (s.error != null) {
                messenger.showSnackBar(SnackBar(content: Text(s.error!)));
              } else if (s.lastRunAt == null) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Allow photo access from Home to scan.'),
                  ),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.visibility_off_outlined),
            title: const Text('Ignored photos'),
            subtitle: const Text('Rescue photos that were left out'),
            onTap: () => context.push('/settings/ignored'),
          ),
          ListTile(
            leading: const Icon(Icons.folder_off_outlined),
            title: const Text('Folders to skip'),
            subtitle: const Text('Never scan these gallery folders'),
            onTap: () => context.push('/settings/folders'),
          ),
          ListTile(
            leading: const Icon(Icons.beach_access_outlined),
            title: const Text('Holidays & leave'),
            subtitle: const Text('Days with no classes to sort'),
            onTap: () => context.push('/settings/holidays'),
          ),
          ListTile(
            leading: const Icon(Icons.event_note_outlined),
            title: const Text('Exam dates'),
            subtitle: const Text('CAT-1, CAT-2 and FAT'),
            onTap: () => context.push('/settings/exams'),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month_outlined),
            title: const Text('Academic calendar'),
            subtitle: const Text('Holidays and exam weeks from VIT'),
            onTap: () => context.push('/settings/calendar'),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Reminders'),
            subtitle: const Text('When to be reminded about deadlines'),
            onTap: () => context.push('/settings/reminders'),
          ),
          ListTile(
            leading: const Icon(Icons.feedback_outlined),
            title: const Text('Report a problem'),
            subtitle: const Text('Send a message about what went wrong'),
            onTap: () => showReportProblem(context, ref, where: 'Settings'),
          ),
          const VersionTile(),
          // Shows the MIT notice of the bundled scene model too (main.dart).
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Licences'),
            subtitle: const Text('Open-source software used by $kAppName'),
            onTap: () =>
                showLicensePage(context: context, applicationName: kAppName),
          ),
        ],
      ),
    );
  }
}
