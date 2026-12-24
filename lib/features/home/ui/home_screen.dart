import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_loading.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/app_info.dart';
import '../../../app/theme.dart';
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
      floatingActionButton: FloatingActionButton.extended(
        tooltip: 'Add deadline',
        onPressed: () => showQuickAddSheet(context, ref),
        icon: const AppIcon(AppIcons.plus),
        label: const Text('Add deadline'),
      ),
      appBar: AppHeader(
        title: kAppName,
        eyebrow: now == null ? '' : longDay(now),
        large: true,
        actions: [
          RoundIconButton(
            tooltip: 'Search',
            icon: AppIcons.search,
            onPressed: () => context.push('/search'),
          ),
          RoundIconButton(
            tooltip: 'Settings',
            icon: AppIcons.sliders,
            // push (not go) keeps Home underneath so Back returns to it.
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: schedule.when(
        loading: () => const AppLoading(),
        error: (e, _) => const EmptyPage(
          EmptyState.error(
            title: 'Could not load your timetable',
            body: 'Try re-importing it from Settings.',
          ),
        ),
        data: (s) =>
            now == null ? const AppLoading() : _HomeBody(schedule: s, now: now),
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

    final dayOff = todayInfo.kind != DayKind.instructional;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
      children: [
        const UpdateCard(),
        const GalleryStatusCard(),
        if (dayOff)
          _DayOffCard(info: todayInfo, next: next, now: now)
        else
          _NextClassCard(next: next, now: now),
        _ExamBanner(today: DateTime(now.year, now.month, now.day)),
        if (!dayOff) const SectionTitle('Today'),
        if (!dayOff && today.isEmpty)
          const AppRow(title: 'No classes today. Enjoy the free day!'),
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
        const _ComingUp(),
        const SizedBox(height: 72), // keeps the last card clear of the FAB
      ],
    );
  }
}

/// Shown instead of the next-class card and today's class list on a holiday,
/// exam day or weekend.
class _DayOffCard extends StatelessWidget {
  const _DayOffCard({
    required this.info,
    required this.next,
    required this.now,
  });
  final DayInfo info;
  final NextSlot? next;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final exam = info.kind == DayKind.exam;
    final title = exam
        ? describeDay(info)
        : info.label ??
              switch (info.kind) {
                DayKind.weekend => 'Weekend',
                DayKind.holiday => 'Holiday',
                _ => 'Free day',
              };
    final n = next;
    return OnAccent(
      child: Builder(
        // Builder: the texts below must read the OnAccent theme.
        builder: (context) {
          final text = Theme.of(context).textTheme;
          return AppCard(
            color: exam ? Accents.coral : Accents.lilac,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  exam ? 'All the best!' : 'No classes today',
                  style: text.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(title, style: headingStyle(34, height: 1.05)),
                if (n != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Next class ${describeNext(n, now)}, ${n.slot.title}.',
                    style: text.bodyMedium,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// "9 days to CAT-1, 3 subjects have material", shown only when an exam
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
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: OnAccent(
        child: Builder(
          builder: (context) {
            final text = Theme.of(context).textTheme;
            return Material(
              color: Accents.yellow,
              borderRadius: BorderRadius.circular(28),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                // Subjects is a tab of the bottom bar, so go() (not push)
                // switches it.
                onTap: () => context.go('/subjects'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    spacing: 16,
                    children: [
                      if (days > 0) Text('$days', style: text.displayLarge),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              days == 0
                                  ? '${next.name} starts today'
                                  : '${days == 1 ? 'day' : 'days'} to '
                                        '${next.name}',
                              style: text.titleMedium,
                            ),
                            if (n > 0)
                              Text(
                                n == 1
                                    ? '1 subject has material'
                                    : '$n subjects have material',
                                style: text.bodyMedium,
                              ),
                          ],
                        ),
                      ),
                      const AppIcon(AppIcons.forward, color: Accents.ink),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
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
    final n = next;
    if (n == null) return const AppRow(title: 'No classes in your timetable.');
    final s = n.slot;
    final text = Theme.of(context).textTheme;
    final body = text.bodyMedium!.copyWith(color: Accents.onMint, height: 1.5);
    const bold = TextStyle(fontWeight: FontWeight.w700);
    return FolderCard(
      color: Accents.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Next class',
                  style: text.titleMedium!.copyWith(color: Accents.onMint),
                ),
              ),
              AppTag(
                describeNext(n, now),
                color: Accents.onMint,
                textColor: Colors.white,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            s.title,
            style: headingStyle(31, color: Accents.onMint, height: 1.02),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 10,
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: s.timeRange.replaceFirst('–', ' to '),
                        style: bold,
                      ),
                      if (s.venue != null || s.faculty != null)
                        const TextSpan(text: '\n'),
                      if (s.venue != null) TextSpan(text: s.venue, style: bold),
                      if (s.venue != null && s.faculty != null)
                        const TextSpan(text: ', '),
                      if (s.faculty != null) TextSpan(text: s.faculty),
                    ],
                  ),
                  style: body,
                ),
              ),
              if (s.venue != null)
                IconButton(
                  tooltip: 'Navigate',
                  style: IconButton.styleFrom(
                    backgroundColor: Accents.ink,
                    foregroundColor: Colors.white,
                    fixedSize: const Size.square(56),
                  ),
                  icon: const AppIcon(AppIcons.navigate),
                  onPressed: () => openVenueInMaps(context, s.venue!),
                ),
            ],
          ),
        ],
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
    final rows = ref.watch(upcomingDeadlinesProvider(5)).value ?? const [];
    final now = ref.watch(coarseNowProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Coming up',
          trailing: TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              textStyle: Theme.of(context).textTheme.labelLarge!
                  .copyWith(decoration: TextDecoration.underline),
            ),
            onPressed: () => context.push('/deadlines'),
            child: const Text('See all'),
          ),
        ),
        if (rows.isEmpty || now == null)
          const EmptyState(
            icon: AppIcons.check,
            color: Accents.mint,
            title: 'Nothing due',
            body: 'Add a quiz, DA or presentation and get a reminder.',
          )
        else
          for (final d in rows)
            DeadlineTile(deadline: d, now: now, showSubject: true),
      ],
    );
  }
}
