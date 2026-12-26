import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/app_info.dart';
import '../../../app/theme_mode.dart';
import '../../feedback/report_problem.dart';
import '../../inbox/ui/inbox_controller.dart' show ignoredItemsProvider;
import '../../ingestion/gallery/gallery_source.dart';
import '../../ingestion/ingestion_providers.dart';
import '../../ingestion/scan_controller.dart';
import '../../updates/update_card.dart';
import '../../widgets/widgets_sheet.dart';
import 'appearance_sheet.dart';
import '../../timetable/ui/review_screen.dart' show openTimetableEditor;
import 'delete_all_data.dart';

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
    final ignored = ref.watch(ignoredItemsProvider).value?.length;
    return Scaffold(
      appBar: const AppHeader(title: 'Settings'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        children: [
          const SectionTitle('Gallery', top: 8),
          AppRow(
            icon: AppIcons.refresh,
            title: 'Rescan gallery',
            subtitle: scan.running
                ? 'Scanning… Tap to see the progress'
                : scan.lastRunAt == null
                ? 'Not scanned yet'
                : 'Last scan: ${_fmt(scan.lastRunAt!)}',
            onTap: scan.running
                ? () => context.push('/scanning')
                : () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final canScan =
                        await ref.read(consentVersionProvider.future) != null &&
                        await ref.read(galleryPermissionProvider.future) !=
                            GalleryPermission.denied;
                    if (!context.mounted) return;
                    if (canScan) {
                      // Not awaited: the next screen shows its progress.
                      unawaited(
                        ref.read(scanControllerProvider.notifier).startFull(),
                      );
                      unawaited(context.push('/scanning'));
                      return;
                    }
                    await ref.read(scanControllerProvider.notifier).startFull();
                    if (!context.mounted) return;
                    final s = ref.read(scanControllerProvider);
                    if (s.error != null) {
                      messenger.showSnackBar(SnackBar(content: Text(s.error!)));
                    } else if (s.lastRunAt == null) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Allow photo access from Home to scan.',
                          ),
                        ),
                      );
                    }
                  },
          ),
          AppRow(
            icon: AppIcons.image,
            title: 'Ignored photos',
            subtitle: ignored == null
                ? 'Rescue photos that were left out'
                : '$ignored photo${ignored == 1 ? '' : 's'}',
            onTap: () => context.push('/settings/ignored'),
          ),
          AppRow(
            icon: AppIcons.folder,
            title: 'Folders to skip',
            subtitle: 'Never scan these gallery folders',
            onTap: () => context.push('/settings/folders'),
          ),
          const SectionTitle('Semester'),
          AppRow(
            icon: AppIcons.calendar,
            title: 'Exam dates',
            subtitle: 'CAT-1, CAT-2 and FAT',
            onTap: () => context.push('/settings/exams'),
          ),
          AppRow(
            icon: AppIcons.home,
            title: 'Holidays and leave',
            subtitle: 'Days with no classes to sort',
            onTap: () => context.push('/settings/holidays'),
          ),
          AppRow(
            icon: AppIcons.calendar,
            title: 'Academic calendar',
            subtitle: 'Holidays and exam weeks from VIT',
            onTap: () => context.push('/settings/calendar'),
          ),
          AppRow(
            icon: AppIcons.note,
            title: 'Edit timetable',
            subtitle: 'Add, change or remove courses and classes',
            onTap: () => openTimetableEditor(context, ref),
          ),
          AppRow(
            icon: AppIcons.checklist,
            title: 'Re-import timetable',
            subtitle: 'Replaces this semester',
            onTap: () => context.push('/import'),
          ),
          const SectionTitle('Privacy'),
          AppRow(
            icon: AppIcons.lock,
            title: 'Privacy policy',
            subtitle: 'What is read, and what goes online',
            onTap: () => context.push('/settings/privacy'),
          ),
          AppRow(
            icon: AppIcons.trash,
            title: 'Delete all data',
            subtitle: 'Start again. Your gallery is not touched',
            onTap: () => confirmDeleteAllData(context, ref),
          ),
          const SectionTitle('App'),
          AppRow(
            icon: AppIcons.moon,
            title: 'Appearance',
            subtitle: themeModeLabel(
              ref.watch(themeModeProvider).value ?? ThemeMode.system,
            ),
            onTap: () => showAppearanceSheet(context),
          ),
          AppRow(
            icon: AppIcons.home,
            title: 'Home-screen widgets',
            subtitle: "Today's classes and the next deadline",
            onTap: () => showWidgetsSheet(context),
          ),
          AppRow(
            icon: AppIcons.bell,
            title: 'Reminders',
            subtitle: 'When to be reminded about deadlines',
            onTap: () => context.push('/settings/reminders'),
          ),
          AppRow(
            icon: AppIcons.warning,
            title: 'Report a problem',
            subtitle: 'Send a message about what went wrong',
            onTap: () => showReportProblem(context, ref, where: 'Settings'),
          ),
          const VersionTile(),
          // Shows the MIT notice of the bundled scene model too (main.dart).
          AppRow(
            icon: AppIcons.info,
            title: 'Licences',
            subtitle: 'Open-source software used by $kAppName',
            onTap: () =>
                showLicensePage(context: context, applicationName: kAppName),
          ),
        ],
      ),
    );
  }
}
