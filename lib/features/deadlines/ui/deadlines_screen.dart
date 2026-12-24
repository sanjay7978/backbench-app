import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_loading.dart';
import '../../../app/theme.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_header.dart';
import '../deadlines_providers.dart';
import 'deadline_list.dart';
import 'quick_add_sheet.dart';

/// "See all" from Home: every upcoming deadline across subjects, plus Done.
class DeadlinesScreen extends ConsumerWidget {
  const DeadlinesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(allDeadlinesProvider);
    return Scaffold(
      appBar: AppHeader(
        title: 'Deadlines',
        actions: [
          RoundIconButton(
            tooltip: 'Add deadline',
            icon: AppIcons.plus,
            color: Accents.yellow,
            onPressed: () => showQuickAddSheet(context, ref),
          ),
        ],
      ),
      body: all.when(
        loading: () => const AppLoading(),
        error: (_, _) => const EmptyPage(
          EmptyState.error(title: 'Could not load deadlines'),
        ),
        data: (rows) => DeadlineGroupsView(
          deadlines: rows,
          showSubject: true,
          showPast: false, // this page is about what is coming up
          emptyTitle: 'No upcoming deadlines',
          emptyText: 'Add one in your own words.',
          emptyAction: FilledButton(
            onPressed: () => showQuickAddSheet(context, ref),
            child: const Text('Add deadline'),
          ),
          hint: 'Swipe right to mark done, left to delete.',
        ),
      ),
    );
  }
}
