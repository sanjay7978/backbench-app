import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_loading.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_sheet.dart';
import '../../../app/widgets/app_header.dart';
import '../../../core/db/app_database.dart';
import '../../deadlines/deadlines_providers.dart';
import '../../deadlines/ui/deadline_list.dart';
import '../../home/ui/session_tile.dart' show openVenueInMaps;
import '../../settings/data/settings_providers.dart';
import '../../subjects/domain/exam_portion.dart';
import '../../subjects/subjects_providers.dart' show courseKeyOf;
import '../../subjects/ui/subject_color.dart';
import '../../timetable/domain/labels.dart';
import '../../timetable/domain/schedule.dart';
import '../../timetable/ui/timetable_view_providers.dart';
import '../../timetable/data/timetable_providers.dart';
import '../calendar_providers.dart';
import '../domain/calendar_day.dart';
import 'day_style.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// The VIT-style month calendar: each day is coloured by what it is.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  /// Changes when "Today" is tapped; the month pager listens to it.
  final _todayTaps = ValueNotifier(0);

  @override
  void dispose() {
    _todayTaps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(nowProvider).value;
    final semester = ref.watch(
      activeTimetableProvider.select((t) => t.value?.semester),
    );
    if (now == null) {
      return const Scaffold(body: SafeArea(child: AppLoading()));
    }
    final today = _dateOnly(now);

    // Months shown: the semester when known, else +-6 months around today.
    var first = DateTime(today.year, today.month - 6);
    var last = DateTime(today.year, today.month + 6);
    final sStart = semester?.startDate, sEnd = semester?.endDate;
    if (sStart != null && sEnd != null && !sEnd.isBefore(sStart)) {
      first = DateTime(sStart.year, sStart.month);
      last = DateTime(sEnd.year, sEnd.month);
    }

    return Scaffold(
      appBar: AppHeader(
        title: 'Calendar',
        eyebrow: longDay(today),
        large: true,
        actions: [
          HeaderButton(label: 'Today', onPressed: () => _todayTaps.value++),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
        children: [
          // The key makes the pager restart when the month range changes
          // (e.g. when the semester dates change).
          _MonthPager(
            key: ValueKey('$first-$last'),
            first: first,
            last: last,
            today: today,
            todayTaps: _todayTaps,
          ),
          const SizedBox(height: 12),
          const _Legend(),
          _Exams(today: today),
          const _Deadlines(),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final style = Theme.of(context).textTheme.labelSmall!
        .copyWith(fontWeight: FontWeight.w400);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final k in DayKind.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Container(
                key: Key('legend-${k.name}'),
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: dayKindColor(c, k),
                  borderRadius: BorderRadius.circular(4),
                  border: k == DayKind.instructional
                      ? Border.all(color: c.line)
                      : null,
                ),
              ),
              Text(dayKindName(k), style: style),
            ],
          ),
      ],
    );
  }
}

/// Days left until each exam. Shows nothing until exam dates are set.
class _Exams extends ConsumerWidget {
  const _Exams({required this.today});
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(examScheduleProvider);
    final exams = [
      (name: 'CAT-1', span: s.cat1, color: Accents.yellow),
      (name: 'CAT-2', span: s.cat2, color: Accents.lilac),
      (name: 'FAT', span: s.fat, color: Accents.coral),
    ].where((e) => e.span != null).toList();
    if (exams.isEmpty) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;

    // Days are counted in UTC so a clock change can never shift them.
    DateTime utc(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    String left(ExamSpan e) {
      final days = utc(e.start).difference(utc(today)).inDays;
      if (days > 0) return '$days';
      return today.isAfter(e.end) ? 'Done' : 'Now';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Exams'),
        Row(
          spacing: 8,
          children: [
            for (final e in exams)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: e.color,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          left(e.span!),
                          semanticsLabel: int.tryParse(left(e.span!)) == null
                              ? null
                              : '${left(e.span!)} days to',
                          style: headingStyle(
                            34,
                            color: Accents.ink,
                            height: 1,
                          ),
                        ),
                      ),
                      Text(
                        e.name,
                        style: text.labelLarge!.copyWith(color: Accents.ink),
                      ),
                      Text(
                        '${e.span!.start.day} '
                        '${monthNames[e.span!.start.month - 1].substring(0, 3)}',
                        style: text.labelSmall!.copyWith(
                          color: Accents.ink,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The next deadlines; the same rows as "Coming up" on Home.
class _Deadlines extends ConsumerWidget {
  const _Deadlines();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(upcomingDeadlinesProvider(5)).value ?? const [];
    final now = ref.watch(coarseNowProvider);
    if (rows.isEmpty || now == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Deadlines'),
        for (final d in rows)
          DeadlineTile(deadline: d, now: now, showSubject: true),
      ],
    );
  }
}

/// Header (month, arrows) + a swipeable page per month.
class _MonthPager extends ConsumerStatefulWidget {
  const _MonthPager({
    super.key,
    required this.first,
    required this.last,
    required this.today,
    required this.todayTaps,
  });
  final DateTime first, last, today;
  final Listenable todayTaps;

  @override
  ConsumerState<_MonthPager> createState() => _MonthPagerState();
}

class _MonthPagerState extends ConsumerState<_MonthPager> {
  late final PageController _controller;
  late int _page;

  int get _count =>
      (widget.last.year - widget.first.year) * 12 +
      widget.last.month -
      widget.first.month +
      1;

  DateTime _monthOf(int page) =>
      DateTime(widget.first.year, widget.first.month + page);

  @override
  void initState() {
    super.initState();
    _page = _todayPage;
    _controller = PageController(initialPage: _page);
    widget.todayTaps.addListener(_goToday);
  }

  /// Today's month, or the nearest end of the range.
  int get _todayPage =>
      ((widget.today.year - widget.first.year) * 12 +
              widget.today.month -
              widget.first.month)
          .clamp(0, _count - 1);

  void _goToday() => _go(_todayPage);

  @override
  void dispose() {
    widget.todayTaps.removeListener(_goToday);
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) => _controller.animateToPage(
    page,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final month = _monthOf(_page);
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    Widget arrow(String tooltip, AppIcons icon, int page) => IconButton(
      tooltip: tooltip,
      icon: AppIcon(icon),
      onPressed: page < 0 || page >= _count ? null : () => _go(page),
    );
    return Column(
      children: [
        Row(
          children: [
            arrow('Previous month', AppIcons.back, _page - 1),
            Expanded(
              child: Text(
                '${monthNames[month.month - 1]} ${month.year}',
                textAlign: TextAlign.center,
                style: headingStyle(20, color: c.ink),
              ),
            ),
            arrow('Next month', AppIcons.forward, _page + 1),
          ],
        ),
        Row(
          spacing: _gap,
          children: [
            for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
              Expanded(
                child: Text(
                  d,
                  textAlign: TextAlign.center,
                  style: text.labelSmall!.copyWith(
                    color: c.mute,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: _gap),
        // Grows or shrinks to the number of weeks of the month shown.
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: _weeksOf(month) * (_cell + _gap) - _gap,
          child: PageView.builder(
            controller: _controller,
            itemCount: _count,
            onPageChanged: (p) => setState(() => _page = p),
            // The scroll view only prevents an overflow error while the
            // height above is still changing.
            itemBuilder: (_, p) => SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: _MonthGrid(month: _monthOf(p), today: widget.today),
            ),
          ),
        ),
      ],
    );
  }
}

const _cell = 46.0, _gap = 5.0;

/// Monday-first: empty cells before the 1st.
int _offsetOf(DateTime month) => DateTime(month.year, month.month).weekday - 1;

int _lengthOf(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

int _weeksOf(DateTime month) =>
    ((_offsetOf(month) + _lengthOf(month)) / 7).ceil();

class _MonthGrid extends ConsumerWidget {
  const _MonthGrid({required this.month, required this.today});
  final DateTime month, today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(dayResolverProvider);
    final c = AppColors.of(context);
    final style = Theme.of(context).textTheme.titleMedium!;
    // Dates with a not-done deadline get a dot.
    final dueDays = {
      for (final d in ref.watch(allDeadlinesProvider).value ?? const [])
        if (!d.isDone) _dateOnly(d.dueAt),
    };
    final offset = _offsetOf(month), length = _lengthOf(month);

    Widget dayCell(int dayNum) {
      final date = DateTime(month.year, month.month, dayNum);
      final info = days.infoOn(date);
      final isToday = date == today;
      final radius = BorderRadius.circular(14);
      final color = onDayKindColor(c, info.kind);
      return InkWell(
        key: Key('day-${date.year}-${date.month}-${date.day}'),
        borderRadius: radius,
        onTap: () => _showDaySheet(context, date),
        child: Ink(
          decoration: BoxDecoration(
            color: dayKindColor(c, info.kind),
            borderRadius: radius,
            border: isToday ? Border.all(color: color, width: 3) : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                '$dayNum',
                textScaler: TextScaler.noScaling, // the cell has a fixed size
                style: style.copyWith(color: color),
              ),
              if (dueDays.contains(date))
                Positioned(
                  bottom: 5,
                  child: Container(
                    key: Key('dot-${date.year}-${date.month}-${date.day}'),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      // Red would vanish on the coral of an exam day.
                      color: info.kind == DayKind.exam
                          ? Accents.ink
                          : Accents.badge,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Column(
      spacing: _gap,
      children: [
        for (var row = 0; row < _weeksOf(month); row++)
          SizedBox(
            height: _cell,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: () {
                      final n = row * 7 + col - offset + 1;
                      return n < 1 || n > length
                          ? const SizedBox.shrink()
                          : dayCell(n);
                    }(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

void _showDaySheet(BuildContext context, DateTime date) {
  showAppSheet<void>(context, builder: (_) => _DaySheet(date: date));
}

class _DaySheet extends ConsumerWidget {
  const _DaySheet({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final info = ref.watch(dayResolverProvider).infoOn(date);
    final now = ref.watch(nowProvider).value;
    final schedule = ref.watch(scheduleProvider).value;
    final slots = info.kind == DayKind.instructional && schedule != null
        ? schedule.todaySlots(date)
        : const <ClassSlot>[];
    final due = [
      for (final d
          in ref.watch(allDeadlinesProvider).value ?? const <Deadline>[])
        if (_dateOnly(d.dueAt) == date) d,
    ];
    final title = info.label == null
        ? dayKindName(info.kind)
        : '${dayKindName(info.kind)} · ${info.label}';

    // A plain scrollable Column (not a lazy ListView): the list is short and
    // every row should exist, e.g. for tests and screen readers.
    final soft = AppColors.of(context).soft;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${longDay(date)} ${date.year}',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: AppColors.of(context).mute,
            ),
          ),
          if (info.kind == DayKind.instructional) ...[
            const SectionTitle('Classes', top: 14),
            if (slots.isEmpty) const Text('No classes this day.'),
            for (final s in slots)
              AppRow(
                color: soft,
                stripe: ref.watch(
                  subjectColorProvider(courseKeyOf(s.courseCode)),
                ),
                title: s.title,
                subtitle: [
                  s.timeRange,
                  ?s.venue,
                  kindLabel(s.kind),
                ].join(' · '),
                trailing: s.venue == null
                    ? null
                    : IconButton(
                        tooltip: 'Navigate',
                        icon: const AppIcon(AppIcons.navigate),
                        onPressed: () => openVenueInMaps(context, s.venue!),
                      ),
              ),
          ],
          const SectionTitle('Due', top: 14),
          if (due.isEmpty)
            const Text('Nothing due.')
          else
            for (final d in due)
              DeadlineTile(
                deadline: d,
                now: now ?? date,
                showSubject: true,
                color: soft,
              ),
        ],
      ),
    );
  }
}
