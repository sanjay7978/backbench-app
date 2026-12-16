import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../media/ui/asset_thumbnail.dart';
import '../domain/photo_grouping.dart';
import '../subjects_providers.dart';

class SubjectScreen extends ConsumerWidget {
  const SubjectScreen({super.key, required this.courseKey});
  final String courseKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = ref
        .watch(subjectGroupsProvider)
        .where((g) => g.key == courseKey)
        .firstOrNull;
    // DefaultTabController wires the TabBar and TabBarView together.
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(group?.title ?? courseKey),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Class Photos'),
              Tab(text: 'Important'),
              Tab(text: 'Dates'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ClassPhotos(courseKey: courseKey),
            const _Placeholder(
              'Screenshots like syllabus and rubrics appear here after text reading arrives.',
            ),
            const _Placeholder('Quizzes and deadlines will appear here.'),
          ],
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

class _ClassPhotos extends ConsumerWidget {
  const _ClassPhotos({required this.courseKey});
  final String courseKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(subjectPhotosProvider(courseKey));
    final slots = ref.watch(classSlotsProvider);
    return photos.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) =>
          const Center(child: Text('Could not load photos. Please reopen.')),
      data: (items) {
        if (items.isEmpty) {
          return const _Placeholder(
            'No class photos yet. Photos taken during this class show up here automatically.',
          );
        }
        final days = groupPhotos(items, slots);
        // Viewer swipes through all photos in the order shown on this page.
        final order = [
          for (final d in days)
            for (final s in d.sessions)
              for (final m in s.items) m.assetId,
        ];
        final theme = Theme.of(context);
        return CustomScrollView(
          slivers: [
            for (final d in days) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Text(d.header, style: theme.textTheme.titleMedium),
                ),
              ),
              for (final s in d.sessions) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Text(
                      s.label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 120,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                        ),
                    itemCount: s.items.length,
                    itemBuilder: (context, i) {
                      final id = s.items[i].assetId;
                      return GestureDetector(
                        onTap: () => context.push('/photo/$id', extra: order),
                        child: AssetThumbnail(id),
                      );
                    },
                  ),
                ),
              ],
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        );
      },
    );
  }
}
