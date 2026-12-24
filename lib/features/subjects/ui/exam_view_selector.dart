import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_segmented.dart';
import '../domain/exam_portion.dart';

/// All · CAT-1 · CAT-2 · FAT.
class ExamViewSelector extends StatelessWidget {
  const ExamViewSelector({
    super.key,
    required this.view,
    required this.onChanged,
  });
  final ExamView view;
  final ValueChanged<ExamView> onChanged;

  @override
  Widget build(BuildContext context) => AppSegmented<ExamView>(
    options: const {
      ExamView.all: 'All',
      ExamView.cat1: 'CAT-1',
      ExamView.cat2: 'CAT-2',
      ExamView.fat: 'FAT',
    },
    selected: view,
    onChanged: onChanged,
  );
}

/// R-K6: no exam dates yet, so there are no portions to pick from.
class SetExamDatesCard extends StatelessWidget {
  const SetExamDatesCard({super.key});

  @override
  Widget build(BuildContext context) => AppRow(
    margin: EdgeInsets.zero,
    icon: AppIcons.calendar,
    title: 'Set your CAT dates to see exam portions',
    onTap: () => context.push('/settings/exams'),
  );
}
