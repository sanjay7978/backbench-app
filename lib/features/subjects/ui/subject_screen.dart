import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_loading.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_segmented.dart';
import '../../../app/theme.dart';
import '../../../core/db/app_database.dart';
import '../../deadlines/deadlines_providers.dart';
import '../../export/ui/export_flow.dart';
import '../../deadlines/ui/deadline_list.dart';
import '../../deadlines/ui/quick_add_sheet.dart';
import '../../deadlines/ui/suggestion_card.dart';
import '../../media/ui/photo_tile.dart';
import '../../settings/data/settings_providers.dart';
import '../../timetable/ui/timetable_view_providers.dart' show nowProvider;
import '../domain/exam_portion.dart';
import '../domain/important_grouping.dart';
import '../domain/photo_grouping.dart';
import '../domain/view_items.dart';
import '../subjects_providers.dart';
import 'exam_view_selector.dart';
import 'important_groups_view.dart';
import 'subject_color.dart';

class SubjectScreen extends ConsumerStatefulWidget {
  const SubjectScreen({super.key, required this.courseKey});
  final String courseKey;

  @override
  ConsumerState<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends ConsumerState<SubjectScreen> {
  /// The user's pick. Null = nobody chose yet, so the default (the next
  /// exam's portion, if it is close) applies. It lives in this State, so it
  /// stays while the page is open and resets when the page is left.
  ExamView? _picked;

  @override
  Widget build(BuildContext context) {
    final courseKey = widget.courseKey;
    final group = ref
        .watch(subjectGroupsProvider)
        .where((g) => g.key == courseKey)
        .firstOrNull;
    final schedule = ref.watch(examScheduleProvider);
    final loaded = ref.watch(examPeriodsProvider).hasValue;
    // select() makes this rebuild only when the IST day changes.
    final today = ref.watch(
      nowProvider.select(
        (n) => n.value == null
            ? null
            : DateTime(n.value!.year, n.value!.month, n.value!.day),
      ),
    );
    // Without exam dates the portions are undefined: always All (R-K6).
    final view = !schedule.hasPortions
        ? ExamView.all
        : _picked ??
              (today == null ? ExamView.all : defaultView(schedule, today));
    final count = ref.watch(
      _viewCountProvider((courseKey: courseKey, view: view)),
    );
    final color = ref.watch(subjectColorProvider(courseKey));
    // DefaultTabController wires the TabBar and TabBarView together.
    final page = DefaultTabController(
      length: 3,
      child: Scaffold(
        floatingActionButton: _DatesFab(courseKey: courseKey),
        body: Column(
          children: [
            // Keeps the status bar in the subject's colour while the rest of
            // the header scrolls away.
            ColoredBox(
              color: color,
              child: SizedBox(
                width: double.infinity,
                height: MediaQuery.paddingOf(context).top,
              ),
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                // NestedScrollView scrolls the header together with the list
                // of whichever tab is open.
                child: NestedScrollView(
                  headerSliverBuilder: (context, _) => [
                    SliverToBoxAdapter(
                      child: _SubjectHeader(
                        title: group?.title ?? courseKey,
                        color: color,
                        classes: [
                          if (group != null)
                            for (final c in classesOf(
                              group,
                              ref.watch(classInfosProvider),
                            ))
                              if (c.slots.isNotEmpty)
                                [
                                  if (c.kind.isNotEmpty) c.kind,
                                  c.slots.join('+'),
                                  ?c.venue,
                                ].join(' · '),
                        ],
                        count: count,
                        onTopics: () =>
                            context.push('/subjects/$courseKey/topics'),
                        onExport: () => exportSubjectPdf(
                          context,
                          ref,
                          courseKey: courseKey,
                          view: view,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                      sliver: SliverList.list(
                        children: [
                          if (schedule.hasPortions) ...[
                            ExamViewSelector(
                              view: view,
                              onChanged: (v) => setState(() => _picked = v),
                            ),
                            const SizedBox(height: 12),
                          ] else if (loaded) ...[
                            const SetExamDatesCard(), // R-K6
                            const SizedBox(height: 12),
                          ],
                          const AppTabBar(
                            labels: ['Photos', 'Important', 'Dates'],
                          ),
                        ],
                      ),
                    ),
                  ],
                  body: TabBarView(
                    children: [
                      _ClassPhotos(courseKey: courseKey, view: view),
                      _Important(courseKey: courseKey, view: view),
                      _Dates(courseKey: courseKey, view: view),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    // Dark status bar icons: the subject colours are bright in both modes.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: page,
    );
  }
}

/// The coloured top of the page: buttons, subject name, number of items.
class _SubjectHeader extends StatelessWidget {
  const _SubjectHeader({
    required this.title,
    required this.color,
    required this.classes,
    required this.count,
    required this.onTopics,
    required this.onExport,
  });
  final String title;
  final Color color;

  /// One line per class, e.g. "Theory · F1+TF1 · SJT603".
  final List<String> classes;
  final int count;
  final VoidCallback onTopics, onExport;

  @override
  Widget build(BuildContext context) => OnAccent(
    child: Builder(
      builder: (context) {
        final text = Theme.of(context).textTheme;
        return Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(32),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 8,
                children: [
                  RoundIconButton(
                    icon: AppIcons.back,
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  const Spacer(),
                  RoundIconButton(
                    icon: AppIcons.checklist,
                    tooltip: 'Course topics',
                    onPressed: onTopics,
                  ),
                  RoundIconButton(
                    icon: AppIcons.pdf,
                    // A null onPressed disables the button; the tooltip says
                    // why.
                    tooltip: count == 0
                        ? 'Nothing to export in this view'
                        : 'Export PDF',
                    onPressed: count == 0 ? null : onExport,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: text.headlineLarge!.copyWith(height: 1),
                ),
              ),
              const SizedBox(height: 8),
              for (final line in classes)
                Text(
                  line,
                  style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
                ),
              Text(
                count == 1
                    ? '1 item in this view'
                    : '$count items in this view',
                style: text.bodyMedium,
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// Items shown in a view (photos + General), for the count under the selector.
final _viewCountProvider = Provider.autoDispose
    .family<int, ({String courseKey, ExamView view})>((ref, a) {
      final photos = ref.watch(subjectPhotosProvider(a.courseKey)).value;
      final general = ref.watch(subjectGeneralProvider(a.courseKey));
      return itemsInView(
        photos ?? const [],
        [for (final g in general) g.item],
        a.view,
        ref.watch(examScheduleProvider),
      ).length;
    });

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
          : FloatingActionButton.extended(
              tooltip: 'Add deadline',
              onPressed: () =>
                  showQuickAddSheet(context, ref, courseCode: courseKey),
              icon: const AppIcon(AppIcons.plus),
              label: const Text('Add deadline'),
            ),
    );
  }
}

/// Quizzes, DAs, reviews... of this subject (theory + lab).
class _Dates extends ConsumerWidget {
  const _Dates({required this.courseKey, required this.view});
  final String courseKey;
  final ExamView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(courseDeadlinesProvider(courseKey));
    final schedule = ref.watch(examScheduleProvider);
    return rows.when(
      loading: () => const AppLoading(),
      error: (_, _) => const EmptyPage(
        EmptyState.error(title: 'Could not load dates', body: 'Please reopen.'),
      ),
      data: (items) => DeadlineGroupsView(
        deadlines: [
          for (final d in items)
            if (deadlineInView(d.dueAt, view, schedule)) d,
        ],
        emptyTitle: 'No dates yet',
        emptyText: 'Tap + to add a quiz, DA or review.',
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
  const _Important({required this.courseKey, required this.view});
  final String courseKey;
  final ExamView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(subjectPhotosProvider(courseKey));
    final mine = {
      for (final g in ref.watch(subjectGeneralProvider(courseKey)))
        g.item.assetId: g,
    };
    final schedule = ref.watch(examScheduleProvider);
    bool shown(MediaItem m) =>
        inView((takenAt: m.takenAt, docType: m.docType), view, schedule);
    return photos.when(
      loading: () => const AppLoading(),
      error: (e, _) => const EmptyPage(
        EmptyState.error(title: 'Could not load this', body: 'Please reopen.'),
      ),
      data: (all) {
        final items = all.where(shown).toList();
        final groups = importantGroups(items, [
          for (final g in mine.values)
            if (shown(g.item)) g.item,
        ]);
        if (groups.isEmpty) {
          return const EmptyPage(
            EmptyState(
              icon: AppIcons.checklist,
              color: Accents.lilac,
              title: 'Nothing important yet',
              body:
                  'Syllabus, rubrics, schedules and "important topics" '
                  'screenshots show up here.',
            ),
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

class _ClassPhotos extends ConsumerStatefulWidget {
  const _ClassPhotos({required this.courseKey, required this.view});
  final String courseKey;
  final ExamView view;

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
    final schedule = ref.watch(examScheduleProvider);
    return photos.when(
      loading: () => const AppLoading(),
      error: (e, _) => const EmptyPage(
        EmptyState.error(
          title: 'Could not load photos',
          body: 'Please reopen.',
        ),
      ),
      data: (all) {
        // Filter first: a duplicate copy follows its own time, which is
        // within seconds of its primary's.
        final items = classPhotoItems([
          for (final m in all)
            if (inView(
              (takenAt: m.takenAt, docType: m.docType),
              widget.view,
              schedule,
            ))
              m,
        ]);
        if (items.isEmpty) {
          return EmptyPage(
            widget.view == ExamView.all
                ? const EmptyState(
                    icon: AppIcons.image,
                    color: Accents.sky,
                    title: 'No class photos yet',
                    body:
                        'Photos taken during this class show up here '
                        'automatically.',
                  )
                : const EmptyState(
                    icon: AppIcons.calendar,
                    color: Accents.lilac,
                    title: 'No class photos in this exam portion',
                  ),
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
        final text = Theme.of(context).textTheme;
        return CustomScrollView(
          slivers: [
            for (final d in days)
              for (final (si, s) in d.sessions.indexed) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (si == 0) ...[
                          Text(d.header, style: text.titleSmall),
                          const SizedBox(height: 2),
                        ],
                        Text(s.label, style: text.bodySmall),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  sliver: SliverGrid.builder(
                    gridDelegate: photoGrid(context),
                    itemCount: tilesOf[s]!.length,
                    itemBuilder: (context, i) {
                      final t = tilesOf[s]![i];
                      final id = t.item.assetId;
                      return PhotoTile(
                        assetId: id,
                        caption: photoClock(t.item) ?? '',
                        onTap: () => context.push('/photo/$id', extra: order),
                        // Long-press is the second way to fold/unfold a cluster.
                        onLongPress: t.hidden > 0 || t.expandedRep
                            ? () => _toggle(t.repId)
                            : null,
                        badges: [
                          if (isBlurry(t.item))
                            const Positioned(
                              left: 6,
                              bottom: 6,
                              child: PhotoBadge('blurry'),
                            ),
                          if (t.hidden > 0 || t.expandedRep)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _toggle(t.repId),
                                // The padding makes the small badge easier to
                                // hit.
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    14,
                                    18,
                                    6,
                                    6,
                                  ),
                                  child: PhotoBadge(
                                    t.expandedRep ? 'hide' : '+${t.hidden}',
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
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
