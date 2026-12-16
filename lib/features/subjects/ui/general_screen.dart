import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/important_grouping.dart';
import '../subjects_providers.dart';
import 'important_groups_view.dart';

/// R-I2: items that belong to several subjects (exam schedule, timetable...).
class GeneralScreen extends ConsumerWidget {
  const GeneralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final general = ref.watch(generalItemsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('General')),
      body: general.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            const Center(child: Text('Could not load this. Please reopen.')),
        data: (list) => list.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Nothing here. Photos that mention several of your '
                    'subjects, like an exam schedule, show up here.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ImportantGroupsView(
                groups: importantGroups(const [], [
                  for (final g in list) g.item,
                ]),
                sharedCounts: {
                  for (final g in list) g.item.assetId: g.classIds.length,
                },
              ),
      ),
    );
  }
}
