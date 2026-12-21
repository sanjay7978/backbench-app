import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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

  static const _rows = [('CAT1', 'CAT-1'), ('CAT2', 'CAT-2'), ('FAT', 'FAT')];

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
      appBar: AppBar(title: const Text('Exam dates')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              'Splits each subject into CAT-1, CAT-2 and FAT portions and '
              'is used for deadlines like "quiz before CAT-1". Camera '
              'photos taken on exam days are not matched to a class.',
            ),
          ),
          for (final (name, label) in _rows)
            Builder(
              builder: (context) {
                final p = find(name);
                return ListTile(
                  title: Text(label),
                  subtitle: Text(
                    p == null ? 'Not set' : formatRange(p.startDate, p.endDate),
                  ),
                  onTap: () => _pick(context, ref, name, label, p),
                  trailing: p == null
                      ? null
                      : IconButton(
                          tooltip: 'Clear $label',
                          icon: const Icon(Icons.close),
                          onPressed: () async {
                            await ref
                                .read(scheduleChangesRepositoryProvider)
                                .deleteExamPeriod(p.semesterId, name);
                            await ref
                                .read(scanControllerProvider.notifier)
                                .rescanSoon();
                          },
                        ),
                );
              },
            ),
        ],
      ),
    );
  }
}
