import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../deadlines/deadlines_providers.dart';
import '../../deadlines/domain/deadline_labels.dart' show formatDay;
import '../../deadlines/ui/deadline_list.dart';
import '../../home/ui/session_tile.dart';
import '../../timetable/domain/schedule.dart';
import '../../timetable/ui/timetable_view_providers.dart';
import '../../timetable/data/timetable_providers.dart';
import '../calendar_providers.dart';
import '../domain/calendar_day.dart';
import 'day_style.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// The VIT-style month calendar: each day is coloured by what it is.
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowProvider).value;
    final semester = ref.watch(
      activeTimetableProvider.select((t) => t.value?.semester),
    );
    final hasCalendar = ref.watch(hasAcademicCalendarProvider);
    if (now == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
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
      appBar: AppBar(title: const Text('Calendar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!hasCalendar) const _UploadCard(),
          // The key makes the pager restart when the month range changes
          // (e.g. right after importing a calendar).
          _MonthPager(
            key: ValueKey('$first-$last'),
            first: first,
            last: last,
            today: today,
          ),
          const SizedBox(height: 12),
          const _Legend(),
        ],
      ),
    );
  }
}

class _UploadCard extends StatelessWidget {
  const _UploadCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Upload your VIT academic calendar (PDF) to see holidays and '
              'CAT/FAT days',
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload'),
              onPressed: () => context.push('/calendar/import'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        for (final k in DayKind.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                key: Key('legend-${k.name}'),
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: dayKindColor(scheme, k),
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: scheme.outlineVariant),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                dayKindName(k),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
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
  });
  final DateTime first, last, today;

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
    // Open on today's month, or the nearest end of the range.
    final t =
        (widget.today.year - widget.first.year) * 12 +
        widget.today.month -
        widget.first.month;
    _page = t.clamp(0, _count - 1);
    _controller = PageController(initialPage: _page);
  }

  @override
  void dispose() {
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
    final theme = Theme.of(context);
    final cell = ((MediaQuery.sizeOf(context).width - 32) / 7).clamp(
      36.0,
      52.0,
    );
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              icon: const Icon(Icons.chevron_left),
              onPressed: _page > 0 ? () => _go(_page - 1) : null,
            ),
            Expanded(
              child: Text(
                '${monthNames[month.month - 1]} ${month.year}',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              icon: const Icon(Icons.chevron_right),
              onPressed: _page < _count - 1 ? () => _go(_page + 1) : null,
            ),
          ],
        ),
        Row(
          children: [
            for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
              Expanded(
                child: Center(
                  child: Text(d, style: theme.textTheme.labelMedium),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        // Always 6 rows tall so the page does not jump between months.
        SizedBox(
          height: cell * 6,
          child: PageView.builder(
            controller: _controller,
            itemCount: _count,
            onPageChanged: (p) => setState(() => _page = p),
            itemBuilder: (_, p) =>
                _MonthGrid(month: _monthOf(p), today: widget.today, cell: cell),
          ),
        ),
      ],
    );
  }
}

class _MonthGrid extends ConsumerWidget {
  const _MonthGrid({
    required this.month,
    required this.today,
    required this.cell,
  });
  final DateTime month, today;
  final double cell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(dayResolverProvider);
    final scheme = Theme.of(context).colorScheme;
    // Dates with a not-done deadline get a dot.
    final dueDays = {
      for (final d in ref.watch(allDeadlinesProvider).value ?? const [])
        if (!d.isDone) _dateOnly(d.dueAt),
    };
    // Monday-first: offset of the 1st within its week.
    final offset = DateTime(month.year, month.month).weekday - 1;
    final length = DateTime(month.year, month.month + 1, 0).day;

    Widget dayCell(int dayNum) {
      final date = DateTime(month.year, month.month, dayNum);
      final info = days.infoOn(date);
      final isToday = date == today;
      return Padding(
        padding: const EdgeInsets.all(1.5),
        child: InkWell(
          key: Key('day-${date.year}-${date.month}-${date.day}'),
          borderRadius: BorderRadius.circular(8),
          onTap: () => _showDaySheet(context, date),
          child: Ink(
            decoration: BoxDecoration(
              color: dayKindColor(scheme, info.kind),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isToday ? scheme.primary : scheme.outlineVariant,
                width: isToday ? 2 : 0.5,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$dayNum',
                  style: TextStyle(
                    fontWeight: isToday ? FontWeight.bold : null,
                  ),
                ),
                if (dueDays.contains(date))
                  Positioned(
                    bottom: 4,
                    child: Container(
                      key: Key('dot-${date.year}-${date.month}-${date.day}'),
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var row = 0; row < 6; row++)
          SizedBox(
            height: cell,
            child: Row(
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
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _DaySheet(date: date),
  );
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
    final isToday = now != null && _dateOnly(now) == date;
    final title = info.label == null
        ? dayKindName(info.kind)
        : '${dayKindName(info.kind)} · ${info.label}';

    // A plain scrollable Column (not a lazy ListView): the list is short and
    // every row should exist, e.g. for tests and screen readers.
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${formatDay(date)} ${date.year}',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(title, style: theme.textTheme.titleSmall),
            if (info.kind == DayKind.instructional) ...[
              const SizedBox(height: 16),
              Text('Classes', style: theme.textTheme.titleMedium),
              if (slots.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('No classes this day.'),
                ),
              for (final s in slots)
                SessionTile(
                  slot: s,
                  status: isToday && schedule != null
                      ? schedule.status(s, now)
                      : SlotStatus.upcoming,
                ),
            ],
            const SizedBox(height: 16),
            Text('Due', style: theme.textTheme.titleMedium),
            if (due.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Nothing due.'),
              )
            else
              for (final d in due)
                DeadlineTile(deadline: d, now: now ?? date, showSubject: true),
          ],
        ),
      ),
    );
  }
}
