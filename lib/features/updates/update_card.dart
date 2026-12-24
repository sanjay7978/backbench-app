import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../app/widgets/app_cards.dart';
import '../../app/widgets/app_icon.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../app/app_info.dart';
import '../ingestion/ingestion_providers.dart' show appKvProvider;
import '../timetable/ui/timetable_view_providers.dart' show clockProvider;
import 'update_check.dart';

/// Null outside release builds; tests override it.
final releaseFeedProvider = Provider<ReleaseFeed?>(
  (_) => kReleaseMode ? GitHubReleaseFeed() : null,
);

final updateCheckerProvider = Provider<UpdateChecker>(
  (ref) => UpdateChecker(
    feed: ref.watch(releaseFeedProvider),
    kv: ref.watch(appKvProvider),
    installed: kAppVersion,
    now: ref.watch(clockProvider),
  ),
);

/// The version the Home card offers, or null for no card.
final updateNoticeProvider = FutureProvider<String?>((ref) async {
  final checker = ref.watch(updateCheckerProvider);
  final v = await checker.newerVersion();
  return v == null || await checker.isHidden(v) ? null : v;
});

/// Opens the download in the browser. Shows a SnackBar if that fails.
Future<void> openUpdateDownload(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final ok = await launchUrl(
      updateDownloadUri,
      mode: LaunchMode.externalApplication,
    );
    if (!ok) throw StateError('launchUrl returned false');
  } catch (e, st) {
    debugPrint('Could not open the download: $e\n$st');
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not open your browser.')),
    );
  }
}

/// "New version available" on Home; takes no space when there is none.
class UpdateCard extends ConsumerWidget {
  const UpdateCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(updateNoticeProvider).value;
    if (version == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New version available', style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              '$kAppName $version is out. Download it and install it over this '
              'one. Don’t uninstall first, or you’ll lose your data.',
              style: text.bodySmall,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () async {
                    await ref.read(updateCheckerProvider).hide(version);
                    ref.invalidate(updateNoticeProvider);
                  },
                  child: const Text('Later'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: c.ink,
                    foregroundColor: c.background,
                  ),
                  onPressed: () => openUpdateDownload(context),
                  child: const Text('Download'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Settings row: the installed version, and a check on tap.
class VersionTile extends ConsumerWidget {
  const VersionTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canCheck = ref.watch(releaseFeedProvider) != null;
    return AppRow(
      icon: AppIcons.info,
      title: 'Version $kAppVersion',
      subtitle: canCheck ? 'Check for a new version' : null,
      onTap: !canCheck
          ? null
          : () async {
              final messenger = ScaffoldMessenger.of(context);
              SnackBar bar;
              try {
                final v = await ref
                    .read(updateCheckerProvider)
                    .newerVersion(force: true);
                bar = v == null
                    ? const SnackBar(
                        content: Text('You have the newest version.'),
                      )
                    : SnackBar(
                        content: Text('$kAppName $v is available.'),
                        persist: false, // else it stays until swiped away
                        action: SnackBarAction(
                          label: 'Download',
                          onPressed: () {
                            if (context.mounted) openUpdateDownload(context);
                          },
                        ),
                      );
              } catch (_) {
                bar = const SnackBar(
                  content: Text('Could not check. Are you online?'),
                );
              }
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(bar);
            },
    );
  }
}
