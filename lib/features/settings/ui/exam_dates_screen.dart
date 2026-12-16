import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../timetable/data/timetable_providers.dart';
import '../data/settings_providers.dart';
import 'holidays_screen.dart' show formatRange;

/// CAT-1 / CAT-2 / FAT dates (stored as `periods` of kind exam). Used by the
/// deadline parser for "before CAT-1". Editing them does not re-sort photos.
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
              'Used for deadlines like "quiz before CAT-1". '
              'Photos are not re-sorted when you change these.',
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
                          onPressed: () => ref
                              .read(scheduleChangesRepositoryProvider)
                              .deleteExamPeriod(p.semesterId, name),
                        ),
                );
              },
            ),
        ],
      ),
    );
  }
}
