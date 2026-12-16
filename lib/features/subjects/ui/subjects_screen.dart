import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../subjects_providers.dart';

class SubjectsScreen extends ConsumerWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(subjectGroupsProvider);
    final counts = ref.watch(photoCountsProvider);
    final countMap = counts.value ?? const <String, int>{};
    final general = ref.watch(generalItemsProvider).value ?? const [];
    final hasGeneral = general.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
      body: groups.isEmpty && !hasGeneral
          ? const Center(child: Text('No subjects yet. Import your timetable.'))
          : ListView.separated(
              itemCount: groups.length + (hasGeneral ? 1 : 0),
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                if (hasGeneral && i == 0) {
                  return ListTile(
                    leading: const Icon(Icons.layers_outlined),
                    title: const Text('General'),
                    subtitle: const Text('Shared across subjects'),
                    trailing: Text(
                      general.length == 1
                          ? '1 photo'
                          : '${general.length} photos',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    onTap: () => context.push('/general'),
                  );
                }
                final g = groups[i - (hasGeneral ? 1 : 0)];
                final n = g.classIds.fold<int>(
                  0,
                  (sum, id) => sum + (countMap[id] ?? 0),
                );
                return ListTile(
                  title: Text(g.title),
                  subtitle: Text(g.courseCodes.join(' · ')),
                  trailing: Text(
                    n == 1 ? '1 photo' : '$n photos',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  onTap: () => context.push('/subjects/${g.key}'),
                );
              },
            ),
    );
  }
}
