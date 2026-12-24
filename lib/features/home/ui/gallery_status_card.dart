import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../../app/theme.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../ingestion/gallery/gallery_source.dart';
import '../../ingestion/ingestion_providers.dart';
import '../../ingestion/scan_controller.dart';
import '../../ingestion/scanner.dart';

String _n(int v) => v.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (m) => '${m[1]},',
);

/// Top of Home: consent/permission prompts, then scan progress or summary.
/// Renders nothing when there is nothing to say.
class GalleryStatusCard extends ConsumerWidget {
  const GalleryStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(consentVersionProvider);
    if (consent.isLoading) return const SizedBox.shrink();

    if (consent.value == null) {
      return _PromptCard(
        title: 'Sort your class photos',
        body: '$kAppName can file your class photos by subject.',
        action: 'Set up',
        onPressed: () => context.push('/consent'),
      );
    }

    final perm = ref.watch(galleryPermissionProvider).value;
    if (perm == GalleryPermission.denied) {
      return _PromptCard(
        title: 'Sort your class photos',
        body: '$kAppName needs access to your photos.',
        action: 'Open settings',
        onPressed: () => ref.read(gallerySourceProvider).openSystemSettings(),
      );
    }

    final scan = ref.watch(scanControllerProvider);
    return Column(
      children: [
        if (perm == GalleryPermission.limited)
          _PromptCard(
            title: 'Only selected photos are visible to $kAppName',
            body: 'Choose more photos so none of your class photos are missed.',
            action: 'Choose more photos',
            onPressed: () async {
              await ref.read(gallerySourceProvider).presentLimitedPicker();
              ref.invalidate(galleryPermissionProvider);
              // Newly shared photos may be old, so redo the full scan.
              ref.read(scanControllerProvider.notifier).startFull();
            },
          ),
        if (scan.running)
          _ProgressCard(progress: scan.progress)
        else if (scan.error != null)
          AppRow(icon: AppIcons.warning, title: scan.error!)
        else if (scan.summary != null)
          _SummaryLine(p: scan.summary!),
      ],
    );
  }
}

class _PromptCard extends StatelessWidget {
  const _PromptCard({
    required this.title,
    required this.body,
    required this.action,
    required this.onPressed,
  });
  final String title, body, action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              body,
              style: text.bodyMedium!.copyWith(color: c.mute, height: 1.45),
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: c.ink,
                foregroundColor: c.background,
              ),
              onPressed: onPressed,
              child: Text(action),
            ),
          ],
        ),
      ),
    );
  }
}

/// Scan progress. A scan runs in three phases, each with its own count.
class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress});
  final ScanProgress? progress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = progress;
    final known = p != null && p.total > 0;
    final found = p == null ? '' : '${_n(p.inbox)} likely class photos';
    final what = switch (p?.phase) {
      null => null,
      ScanPhase.reading => 'Reading the text in them. Found $found.',
      ScanPhase.quality => 'Checking photo quality. Found $found.',
      _ => 'Looking at photo dates and folders. $found so far.',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (known) ...[
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(_n(p.processed), style: text.displayLarge),
              ),
              const SizedBox(height: 6),
              Text('of ${_n(p.total)} photos', style: text.titleLarge),
            ] else
              Text('Checking your photos…', style: text.titleLarge),
            if (known && what != null) ...[
              const SizedBox(height: 6),
              Text(
                what,
                style: text.bodyMedium!.copyWith(
                  color: AppColors.of(context).mute,
                  height: 1.45,
                ),
              ),
            ],
            const SizedBox(height: 16),
            // value: null = indeterminate animation until we know the total.
            LinearProgressIndicator(
              minHeight: 18,
              borderRadius: BorderRadius.circular(9),
              color: Accents.yellow,
              value:
                  known ||
                      p?.phase == ScanPhase.quality ||
                      p?.phase == ScanPhase.reading
                  ? (p!.total == 0 ? 1.0 : p.processed / p.total).clamp(
                      0.0,
                      1.0,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.p});
  final ScanProgress p;

  @override
  Widget build(BuildContext context) {
    if (p.processed == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        'Scanned ${_n(p.processed)} photos · '
        'Found ${_n(p.inbox)} likely class photos',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
