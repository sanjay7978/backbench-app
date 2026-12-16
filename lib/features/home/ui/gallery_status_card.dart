import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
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
          Card(
            child: ListTile(
              leading: const Icon(Icons.error_outline),
              title: Text(scan.error!),
            ),
          )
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
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(body),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: onPressed,
                child: Text(action),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress});
  final ScanProgress? progress;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final known = p != null && p.total > 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Phase 2 (R-O1): phase 1 is finished, so "found" is already
            // known; quality checking continues in the background.
            if (p != null && p.phase == ScanPhase.reading) ...[
              Text('Found ${_n(p.inbox)} likely class photos'),
              Text(
                'Reading text in photos ${_n(p.processed)}/${_n(p.total)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ] else if (p != null && p.phase == ScanPhase.quality) ...[
              Text('Found ${_n(p.inbox)} likely class photos'),
              Text(
                'Checking photo quality ${_n(p.processed)}/${_n(p.total)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ] else
              Text(
                known
                    ? 'Reading photo info ${_n(p.processed)}/${_n(p.total)} · '
                          '${_n(p.inbox)} likely class photos so far'
                    : 'Checking your photos…',
              ),
            const SizedBox(height: 8),
            // value: null = indeterminate animation until we know the total.
            LinearProgressIndicator(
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
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        'Scanned ${_n(p.processed)} photos · '
        'Found ${_n(p.inbox)} likely class photos',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
