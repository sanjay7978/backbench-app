import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/exam_portion.dart';

/// All · CAT-1 · CAT-2 · FAT, with how many items the chosen view holds.
class ExamViewSelector extends StatelessWidget {
  const ExamViewSelector({
    super.key,
    required this.view,
    required this.count,
    required this.onChanged,
  });
  final ExamView view;
  final int count;
  final ValueChanged<ExamView> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SegmentedButton takes a Set because it can also allow several
          // choices; with one choice the set has exactly one element.
          SegmentedButton<ExamView>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: ExamView.all, label: Text('All')),
              ButtonSegment(value: ExamView.cat1, label: Text('CAT-1')),
              ButtonSegment(value: ExamView.cat2, label: Text('CAT-2')),
              ButtonSegment(value: ExamView.fat, label: Text('FAT')),
            ],
            selected: {view},
            onSelectionChanged: (s) => onChanged(s.first),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              count == 1 ? '1 item in this view' : '$count items in this view',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// R-K6: no exam dates yet, so there are no portions to pick from.
class SetExamDatesCard extends StatelessWidget {
  const SetExamDatesCard({super.key});

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: ListTile(
      dense: true,
      leading: const Icon(Icons.event_outlined),
      title: const Text('Set your CAT dates to see exam portions'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/settings/exams'),
    ),
  );
}
