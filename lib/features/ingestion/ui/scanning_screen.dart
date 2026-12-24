import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../../app/theme.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../core/db/enums.dart';
import '../../subjects/subjects_providers.dart';
import '../../subjects/ui/subject_color.dart';
import '../ingestion_providers.dart';
import '../scan_controller.dart';
import '../scanner.dart';

/// "1234" -> "1,234".
String groupDigits(int v) => v.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (m) => '${m[1]},',
);

/// How many photos are in each status (live).
final statusCountsProvider = StreamProvider.autoDispose<Map<MediaStatus, int>>(
  (ref) => ref.watch(ingestionRepositoryProvider).watchCountsByStatus(),
);

/// What a running scan is doing: the line under the big number, and which of
/// the four steps it is.
({String of, String step}) scanStep(ScanProgress p) {
  final n = groupDigits(p.total);
  return switch (p.phase) {
    ScanPhase.quality => (
      of: 'of $n photos checked',
      step: 'Step 2 of 4: checking photo quality.',
    ),
    ScanPhase.reading => (
      of: 'of $n photos read',
      step: 'Step 3 of 4: reading the text in them.',
    ),
    // Photos of one day are sorted together, so this step counts days.
    ScanPhase.sorting => (
      of: 'of $n day${p.total == 1 ? '' : 's'} sorted',
      step: 'Step 4 of 4: putting photos into your subjects, day by day.',
    ),
    _ => (
      of: 'of $n photos found',
      step: 'Step 1 of 4: looking at photo dates and folders.',
    ),
  };
}

/// Full-screen progress of a gallery scan: a big count, and the photos landing
/// in each subject. The scan belongs to [ScanController], so leaving this
/// screen does not stop it.
class ScanningScreen extends ConsumerStatefulWidget {
  const ScanningScreen({super.key});

  @override
  ConsumerState<ScanningScreen> createState() => _ScanningScreenState();
}

class _ScanningScreenState extends ConsumerState<ScanningScreen> {
  // The result of an earlier scan. A scan takes a moment to start, and until
  // then the old result must not show up as "done".
  late final ScanState? _before;

  @override
  void initState() {
    super.initState();
    final s = ref.read(scanControllerProvider);
    _before = s.running ? null : s;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final scan = ref.watch(scanControllerProvider);
    final failed =
        !scan.running &&
        scan.error != null &&
        !identical(scan.error, _before?.error);
    final done =
        !scan.running &&
        !failed &&
        scan.summary != null &&
        !identical(scan.summary, _before?.summary);

    final p = done ? scan.summary : scan.progress;
    final counted = !failed && p != null && p.total > 0;
    final step = scan.running && counted ? scanStep(p) : null;

    final String title, body;
    if (failed) {
      title = 'The scan stopped';
      body = scan.error!;
    } else if (done) {
      title = counted ? 'photos checked' : 'Your photos are up to date';
      body = 'All done. Your class photos are in their subjects.';
    } else {
      title = step?.of ?? 'Checking your photos…';
      body =
          '${step == null ? '' : '${step.step} '}'
          'Keep $kAppName open; this can take a few minutes.';
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 56, 18, 8),
                children: [
                  if (counted) ...[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        groupDigits(p.processed),
                        style: headingStyle(96, color: c.ink, height: 0.9),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(title, style: headingStyle(28, color: c.ink)),
                  const SizedBox(height: 10),
                  Text(
                    body,
                    style: text.bodyMedium!.copyWith(
                      color: c.mute,
                      height: 1.45,
                    ),
                  ),
                  if (!failed) ...[
                    const SizedBox(height: 22),
                    LinearProgressIndicator(
                      minHeight: 18,
                      borderRadius: BorderRadius.circular(9),
                      color: Accents.yellow,
                      // null = moving bar until the total is known.
                      value: done
                          ? 1
                          : counted
                          ? (p.processed / p.total).clamp(0.0, 1.0)
                          : null,
                    ),
                  ],
                  const SizedBox(height: 28),
                  _Found(done: done),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
              child: SizedBox(
                width: double.infinity,
                child: done || failed
                    ? FilledButton(
                        onPressed: () => context.go('/'),
                        child: const Text('Go to Home'),
                      )
                    : OutlinedButton(
                        onPressed: () => context.go('/'),
                        child: const Text('Go to Home while it runs'),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the photos went so far: one row per subject, then the Inbox and the
/// ignored ones. Rows open their screen once the scan is done.
class _Found extends ConsumerWidget {
  const _Found({required this.done});
  final bool done;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final byClass = ref.watch(photoCountsProvider).value;
    final byStatus = ref.watch(statusCountsProvider).value;
    if (byClass == null || byStatus == null) return const SizedBox.shrink();

    final subjects = [
      for (final g in ref.watch(subjectGroupsProvider))
        (g, g.classIds.fold(0, (n, id) => n + (byClass[id] ?? 0))),
    ].where((e) => e.$2 > 0).toList();
    final inbox = byStatus[MediaStatus.inbox] ?? 0;
    // The same photos as Settings > Ignored photos.
    final ignored =
        (byStatus[MediaStatus.ignored] ?? 0) +
        (byStatus[MediaStatus.duplicate] ?? 0);
    String photos(int n) => '${groupDigits(n)} photo${n == 1 ? '' : 's'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (g, n) in subjects)
          AppRow(
            stripe: ref.watch(subjectColorProvider(g.key)),
            title: g.title,
            subtitle: done ? photos(n) : '${groupDigits(n)} found so far',
            onTap: done ? () => context.go('/subjects/${g.key}') : null,
          ),
        if (subjects.isEmpty && !done)
          const AppRow(
            icon: AppIcons.folder,
            title: 'Your subjects',
            subtitle: 'Photos appear here in the last step',
          ),
        if (inbox > 0)
          AppRow(
            icon: AppIcons.inbox,
            title: 'Inbox',
            subtitle: '${photos(inbox)} for you to check',
            onTap: done ? () => context.go('/inbox') : null,
          ),
        if (ignored > 0)
          AppRow(
            icon: AppIcons.image,
            title: 'Ignored photos',
            subtitle: '${photos(ignored)} left out',
            onTap: done ? () => context.push('/settings/ignored') : null,
          ),
      ],
    );
  }
}
