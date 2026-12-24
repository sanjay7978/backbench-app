import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../core/db/app_database.dart';
import '../../ingestion/scan_controller.dart';
import '../../timetable/data/timetable_providers.dart';
import '../data/settings_providers.dart';
import 'holidays_screen.dart' show formatRange;

/// CAT-1 / CAT-2 / FAT dates (stored as `periods` of kind exam). They split
/// photos into exam portions (section K), resolve "before CAT-1" in
/// deadlines, and camera photos taken on exam days are not matched to
/// classes (R-K8), so a change re-sorts camera photos once.
class ExamDatesScreen extends ConsumerWidget {
  const ExamDatesScreen({super.key});

  static const _rows = [
    ('CAT1', 'CAT-1', Accents.yellow),
    ('CAT2', 'CAT-2', Accents.lilac),
    ('FAT', 'FAT', Accents.coral),
  ];

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    String name,
    String label,
    Period? current,
  ) async {
    final semester = ref.read(activeTimetableProvider).value?.semester;
    if (semester == null) return;
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      initialDateRange: current == null
          ? null
          : DateTimeRange(start: current.startDate, end: current.endDate),
      helpText: '$label dates',
    );
    if (range == null) return;
    await ref
        .read(scheduleChangesRepositoryProvider)
        .setExamPeriod(semester.id, name, range.start, range.end);
    // R-K8 changes how exam-day camera photos are sorted: re-sort now.
    await ref.read(scanControllerProvider.notifier).rescanSoon();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periods = ref.watch(examPeriodsProvider).value ?? const <Period>[];
    Period? find(String name) {
      for (final p in periods) {
        if (p.name == name) return p;
      }
      return null;
    }

    return Scaffold(
      appBar: const AppHeader(title: 'Exam dates'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        children: [
          Text(
            'Sets the CAT-1, CAT-2 and FAT views in each subject, and what '
            '"before CAT-1" means in a deadline. Camera photos taken on exam '
            'days are not filed under a class. Tap a card to change its dates.',
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: AppColors.of(context).mute, height: 1.45),
          ),
          const SizedBox(height: 16),
          for (final (name, label, color) in _rows)
            _ExamCard(
              label: label,
              color: color,
              period: find(name),
              onTap: () => _pick(context, ref, name, label, find(name)),
              onClear: () async {
                await ref
                    .read(scheduleChangesRepositoryProvider)
                    .deleteExamPeriod(find(name)!.semesterId, name);
                await ref.read(scanControllerProvider.notifier).rescanSoon();
              },
            ),
        ],
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({
    required this.label,
    required this.color,
    required this.period,
    required this.onTap,
    required this.onClear,
  });
  final String label;
  final Color color;
  final Period? period; // null = not set yet
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final p = period;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: headingStyle(28, color: Accents.ink)),
                    Text(
                      p == null
                          ? 'Not set'
                          : formatRange(p.startDate, p.endDate),
                      style: Theme.of(context).textTheme.labelLarge!
                          .copyWith(color: Accents.ink),
                    ),
                  ],
                ),
              ),
              if (p != null)
                RoundIconButton(
                  tooltip: 'Clear $label',
                  icon: AppIcons.close,
                  color: Colors.white,
                  onPressed: onClear,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
