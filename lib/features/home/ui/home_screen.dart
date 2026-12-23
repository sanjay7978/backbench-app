import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../calendar/calendar_providers.dart';
import '../../calendar/domain/calendar_day.dart';
import '../../calendar/domain/day_kind_rules.dart';
import '../../deadlines/deadlines_providers.dart';
import '../../deadlines/ui/deadline_list.dart';
import '../../deadlines/ui/quick_add_sheet.dart';
import '../../timetable/domain/schedule.dart';
import '../../timetable/domain/labels.dart';
import '../../timetable/ui/timetable_view_providers.dart';
import '../../ingestion/scan_controller.dart';
import '../../settings/data/settings_providers.dart';
import '../../subjects/domain/exam_portion.dart';
import '../../subjects/domain/view_items.dart';
import '../../subjects/subjects_providers.dart';
import '../../updates/update_card.dart';
import 'gallery_status_card.dart';
import 'session_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(scheduleProvider);
    final now = ref.watch(nowProvider).value;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add deadline',
        onPressed: () => showQuickAddSheet(context, ref),
        child: const Icon(Icons.add),
      ),
      appBar: AppBar(
        title: const Text(kAppName),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            // push (not go) keeps Home underneath so Back returns to it.
            onPressed: () => context.push('/settings'),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'reimport') context.push('/import');
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'reimport',
                child: Text('Re-import timetable'),
              ),
            ],
          ),
        ],
      ),
      body: schedule.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load your timetable. Try re-importing it.'),
          ),
        ),
        data: (s) => now == null
            ? const Center(child: CircularProgressIndicator())
            : _HomeBody(schedule: s, now: now),
      ),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.schedule, required this.now});
  final Schedule schedule;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cancelledToday = ref.watch(cancelledTodayProvider).value ?? const {};
    final changes = ref.read(scheduleChangesRepositoryProvider);
    final scan = ref.read(scanControllerProvider.notifier);
    final days = ref.watch(dayResolverProvider);
    final todayInfo = days.infoOn(now);
    final next = schedule.nextSlot(
      now,
      cancelledToday: cancelledToday,
      // Holidays, exam days and weekends have no classes.
      isInstructional: (d) => days.kindOn(d) == DayKind.instructional,
    );
    final today = todayInfo.kind == DayKind.instructional
        ? schedule.todaySlots(now)
        : const <ClassSlot>[];
    // The next class today (if any) gets an outline in the Today list.
    final nextToday = (next != null && next.daysAhead == 0) ? next.slot : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const UpdateCard(),
        const GalleryStatusCard(),
        _ExamBanner(today: DateTime(now.year, now.month, now.day)),
        _NextClassCard(next: next, now: now),
        const SizedBox(height: 24),
        Text(
          'Today · ${weekdayName(now.weekday)}',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (todayInfo.kind != DayKind.instructional)
          _DayOffCard(info: todayInfo)
        else if (today.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No classes today. Enjoy the free day!'),
            ),
          )
        else
          for (final slot in today)
            SessionTile(
              slot: slot,
              status: schedule.status(slot, now),
              isNext: identical(slot, nextToday),
              cancelled: cancelledToday.contains(slot.classId),
              // R-D2.6: photos at that time are no longer matched to it.
              onCancel: slot.classId == null
                  ? null
                  : () async {
                      await changes.cancel(now, slot.classId!);
                      await scan.rescanSoon();
                    },
              onUndoCancel: slot.classId == null
                  ? null
                  : () async {
                      await changes.undoCancel(now, slot.classId!);
                      await scan.rescanSoon();
                    },
            ),
        const SizedBox(height: 24),
        const _ComingUp(),
        const SizedBox(height: 72), // keeps the last card clear of the FAB
      ],
    );
  }
}

/// Shown instead of today's class list on a holiday, exam day or weekend.
class _DayOffCard extends StatelessWidget {
  const _DayOffCard({required this.info});
  final DayInfo info;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (color, icon) = switch (info.kind) {
      DayKind.exam => (scheme.errorContainer, Icons.edit_note),
      DayKind.holiday => (scheme.tertiaryContainer, Icons.celebration_outlined),
      DayKind.noInstruction => (
        scheme.secondaryContainer,
        Icons.event_busy_outlined,
      ),
      _ => (scheme.surfaceContainerHighest, Icons.weekend_outlined),
    };
    return Card(
      color: color,
      child: ListTile(leading: Icon(icon), title: Text(describeDay(info))),
    );
  }
}

/// "CAT-1 in 9 days · 3 subjects with photos", shown only when an exam
/// starts within [_bannerDays] days. Tap opens Subjects.
class _ExamBanner extends ConsumerWidget {
  const _ExamBanner({required this.today});
  final DateTime today;

  static const _bannerDays = 21;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(examScheduleProvider);
    final next = schedule.nextExam(today);
    if (next == null) return const SizedBox.shrink();
    final days = next.start.difference(today).inDays;
    if (days > _bannerDays) return const SizedBox.shrink();

    final view = switch (next.name) {
      'CAT-1' => ExamView.cat1,
      'CAT-2' => ExamView.cat2,
      _ => ExamView.fat,
    };
    final groups = ref.watch(subjectGroupsProvider);
    final keyOfClass = {
      for (final g in groups)
        for (final id in g.classIds) id: g.key,
    };
    final n = subjectsWithPhotosIn(
      ref.watch(filedMetaProvider).value ?? const [],
      (id) => keyOfClass[id],
      view,
      schedule,
    );
    final when = days == 0
        ? '${next.name} starts today'
        : '${next.name} in $days ${days == 1 ? 'day' : 'days'}';
    final text = n == 0
        ? when
        : '$when · $n ${n == 1 ? 'subject' : 'subjects'} with photos';
    return Card(
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: ListTile(
        leading: const Icon(Icons.school_outlined),
        title: Text(text),
        trailing: const Icon(Icons.chevron_right),
        // Subjects is a tab of the bottom bar, so go() (not push) switches it.
        onTap: () => context.go('/subjects'),
      ),
    );
  }
}

class _NextClassCard extends StatelessWidget {
  const _NextClassCard({required this.next, required this.now});
  final NextSlot? next;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final n = next;
    if (n == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No classes in your timetable.'),
        ),
      );
    }
    final s = n.slot;
    final onColor = scheme.onPrimaryContainer;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: onColor),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Next class', style: theme.textTheme.labelMedium),
                    const SizedBox(height: 4),
                    Text(
                      s.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: onColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${s.timeRange} · ${describeNext(n, now)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: onColor,
                      ),
                    ),
                    if (s.venue != null) Text(s.venue!),
                    if (s.faculty != null) Text(s.faculty!),
                  ],
                ),
              ),
              if (s.venue != null)
                IconButton.filledTonal(
                  tooltip: 'Navigate',
                  icon: const Icon(Icons.directions),
                  onPressed: () => openVenueInMaps(context, s.venue!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The next 5 deadlines across subjects. It is its own widget so it watches
/// only what it needs (the deadline query and a 15-minute clock) and Home does
/// not rebuild when a deadline changes.
class _ComingUp extends ConsumerWidget {
  const _ComingUp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final rows = ref.watch(upcomingDeadlinesProvider(5)).value ?? const [];
    final now = ref.watch(coarseNowProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Coming up', style: theme.textTheme.titleMedium),
            ),
            TextButton(
              onPressed: () => context.push('/deadlines'),
              child: const Text('See all'),
            ),
          ],
        ),
        if (rows.isEmpty || now == null)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Nothing due. Tap + to add a quiz, DA or review.'),
            ),
          )
        else
          Card(
            child: Column(
              children: [
                for (final d in rows)
                  DeadlineTile(deadline: d, now: now, showSubject: true),
              ],
            ),
          ),
      ],
    );
  }
}
