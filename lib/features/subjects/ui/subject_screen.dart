import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../deadlines/deadlines_providers.dart';
import '../../deadlines/ui/deadline_list.dart';
import '../../deadlines/ui/quick_add_sheet.dart';
import '../../deadlines/ui/suggestion_card.dart';
import '../../media/ui/asset_thumbnail.dart';
import '../domain/important_grouping.dart';
import '../domain/photo_grouping.dart';
import '../subjects_providers.dart';
import 'important_groups_view.dart';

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
        floatingActionButton: _DatesFab(courseKey: courseKey),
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
            _Important(courseKey: courseKey),
            _Dates(courseKey: courseKey),
          ],
        ),
      ),
    );
  }
}

/// "+" that adds a deadline to this subject; shown only on the Dates tab.
class _DatesFab extends ConsumerWidget {
  const _DatesFab({required this.courseKey});
  final String courseKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Built below DefaultTabController, so we can find its controller. It is a
    // ChangeNotifier: ListenableBuilder rebuilds us when the tab changes.
    final tabs = DefaultTabController.of(context);
    return ListenableBuilder(
      listenable: tabs,
      builder: (context, _) => tabs.index != 2
          ? const SizedBox.shrink()
          : FloatingActionButton(
              tooltip: 'Add deadline',
              onPressed: () =>
                  showQuickAddSheet(context, ref, courseCode: courseKey),
              child: const Icon(Icons.add),
            ),
    );
  }
}

/// Quizzes, DAs, reviews... of this subject (theory + lab).
class _Dates extends ConsumerWidget {
  const _Dates({required this.courseKey});
  final String courseKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(courseDeadlinesProvider(courseKey));
    return rows.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) =>
          const Center(child: Text('Could not load dates. Please reopen.')),
      data: (items) => DeadlineGroupsView(
        deadlines: items,
        emptyText: 'No dates yet. Tap + to add a quiz, DA or review.',
        // Dates found in screenshots of this subject (R-L6: ask, never auto-add).
        header: [SuggestionsSection(courseKey: courseKey)],
      ),
    );
  }
}

/// Syllabus, rubrics, schedules, important topics...: everything of this
/// course that is not a board / slide / notes photo, plus General items
/// linked to it (R-I2).
class _Important extends ConsumerWidget {
  const _Important({required this.courseKey});
  final String courseKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(subjectPhotosProvider(courseKey));
    final general = ref.watch(generalItemsProvider).value ?? const [];
    final group = ref
        .watch(subjectGroupsProvider)
        .where((g) => g.key == courseKey)
        .firstOrNull;
    return photos.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) =>
          const Center(child: Text('Could not load this. Please reopen.')),
      data: (items) {
        final mine = {
          for (final g in general)
            if (group != null && g.classIds.any(group.classIds.contains))
              g.item.assetId: g,
        };
        final groups = importantGroups(items, [
          for (final g in mine.values) g.item,
        ]);
        if (groups.isEmpty) {
          return const _Placeholder(
            'Nothing important yet. Syllabus, rubrics, schedules and '
            '"important topics" screenshots show up here.',
          );
        }
        return ImportantGroupsView(
          groups: groups,
          sharedCounts: {
            for (final e in mine.entries) e.key: e.value.classIds.length,
          },
        );
      },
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

class _ClassPhotos extends ConsumerStatefulWidget {
  const _ClassPhotos({required this.courseKey});
  final String courseKey;

  @override
  ConsumerState<_ClassPhotos> createState() => _ClassPhotosState();
}

class _ClassPhotosState extends ConsumerState<_ClassPhotos> {
  /// Asset ids of cluster representatives whose "+N" group is expanded.
  final _expanded = <String>{};

  void _toggle(String id) => setState(() {
    if (!_expanded.remove(id)) _expanded.add(id);
  });

  List<_Tile> _tiles(SessionGroup s) => [
    for (final c in s.clusters) ...[
      _Tile(
        c.best,
        c.best.assetId,
        hidden: _expanded.contains(c.best.assetId) ? 0 : c.others.length,
        expandedRep: _expanded.contains(c.best.assetId) && c.others.isNotEmpty,
      ),
      if (_expanded.contains(c.best.assetId))
        for (final o in c.others) _Tile(o, c.best.assetId),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final courseKey = widget.courseKey;
    final photos = ref.watch(subjectPhotosProvider(courseKey));
    final slots = ref.watch(classSlotsProvider);
    return photos.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) =>
          const Center(child: Text('Could not load photos. Please reopen.')),
      data: (all) {
        final items = classPhotoItems(all);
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
        // What each session's grid shows: one tile per cluster, plus the
        // hidden members of expanded clusters right after their tile.
        final tilesOf = {
          for (final d in days)
            for (final s in d.sessions) s: _tiles(s),
        };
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
                    itemCount: tilesOf[s]!.length,
                    itemBuilder: (context, i) {
                      final t = tilesOf[s]![i];
                      final id = t.item.assetId;
                      return GestureDetector(
                        onTap: () => context.push('/photo/$id', extra: order),
                        // Long-press is the second way to fold/unfold a cluster.
                        onLongPress: t.hidden > 0 || t.expandedRep
                            ? () => _toggle(t.repId)
                            : null,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AssetThumbnail(id),
                            if (isBlurry(t.item))
                              const Positioned(
                                left: 4,
                                bottom: 4,
                                child: _Badge('blurry'),
                              ),
                            if (t.hidden > 0 || t.expandedRep)
                              Positioned(
                                right: 4,
                                top: 4,
                                child: GestureDetector(
                                  onTap: () => _toggle(t.repId),
                                  child: _Badge(
                                    t.expandedRep ? 'hide' : '+${t.hidden}',
                                  ),
                                ),
                              ),
                          ],
                        ),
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

class _Tile {
  _Tile(this.item, this.repId, {this.hidden = 0, this.expandedRep = false});
  final MediaItem item;

  /// Asset id of the cluster's representative (key for expand/collapse).
  final String repId;

  /// Number of collapsed duplicates behind this tile.
  final int hidden;
  final bool expandedRep;
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      text,
      style: const TextStyle(color: Colors.white, fontSize: 11),
    ),
  );
}
