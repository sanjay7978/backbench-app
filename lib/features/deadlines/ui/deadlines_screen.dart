import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
      appBar: AppBar(title: const Text('Deadlines')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add deadline',
        onPressed: () => showQuickAddSheet(context, ref),
        child: const Icon(Icons.add),
      ),
      body: all.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Could not load deadlines.')),
        data: (rows) => DeadlineGroupsView(
          deadlines: rows,
          showSubject: true,
          showPast: false, // this page is about what is coming up
          emptyText:
              'No upcoming deadlines. Tap + to add a quiz, DA or review.',
        ),
      ),
    );
  }
}
