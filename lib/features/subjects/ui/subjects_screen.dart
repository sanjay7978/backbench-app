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
    return Scaffold(
      appBar: AppBar(title: const Text('Subjects')),
      body: groups.isEmpty
          ? const Center(child: Text('No subjects yet. Import your timetable.'))
          : ListView.separated(
              itemCount: groups.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final g = groups[i];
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
