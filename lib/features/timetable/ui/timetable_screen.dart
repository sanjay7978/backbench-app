import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_loading.dart';
import '../../../app/widgets/app_sheet.dart';
import '../../../core/time/ist.dart' show formatMinutes, minutesOfDay;
import '../../calendar/calendar_providers.dart';
import '../../calendar/domain/calendar_day.dart';
import '../../calendar/ui/day_style.dart';
import '../../home/ui/session_tile.dart' show openVenueInMaps;
import '../../settings/data/settings_providers.dart';
import '../../subjects/subjects_providers.dart' show courseKeyOf;
import '../../subjects/ui/subject_color.dart';
import '../data/timetable_providers.dart';
import '../domain/labels.dart';
import '../domain/schedule.dart';
import '../domain/week.dart';
import 'review_screen.dart' show openTimetableEditor;
import 'timetable_view_providers.dart';

const _hourHeight = 84.0, _axisWidth = 34.0, _gap = 4.0;

/// The whole week as a time grid in the subjects' colours.
class TimetableScreen extends ConsumerWidget {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowProvider).value;
    final semester = ref.watch(
      activeTimetableProvider.select((t) => t.value?.semester.name),
    );
    return Scaffold(
      appBar: AppHeader(
        title: 'Full week',
        subtitle: semester,
        actions: [
          RoundIconButton(
            icon: AppIcons.note,
            tooltip: 'Edit timetable',
            onPressed: () => openTimetableEditor(context, ref),
          ),
        ],
      ),
      body: ref
          .watch(scheduleProvider)
          .when(
            loading: () => const AppLoading(),
            error: (_, _) => const EmptyPage(
              EmptyState.error(
                title: 'Could not load your timetable',
                body: 'Try re-importing it from Settings.',
              ),
            ),
            data: (s) => now == null
                ? const AppLoading()
                : s.slots.isEmpty
                ? const EmptyPage(
                    EmptyState(
                      icon: AppIcons.calendar,
                      color: Accents.yellow,
                      title: 'No classes in your timetable',
                    ),
                  )
                : _Week(schedule: s, now: now),
          ),
    );
  }
}

class _Week extends ConsumerStatefulWidget {
  const _Week({required this.schedule, required this.now});
  final Schedule schedule;
  final DateTime now;

  @override
  ConsumerState<_Week> createState() => _WeekState();
}

class _WeekState extends ConsumerState<_Week>
    with SingleTickerProviderStateMixin {
  // The classes come in day by day when the screen opens.
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final ScrollController _scroll;

  int get _firstHour =>
      widget.schedule.slots.map((s) => s.startMin).reduce(math.min) ~/ 60;
  int get _lastHour =>
      (widget.schedule.slots.map((s) => s.endMin).reduce(math.max) / 60).ceil();

  @override
  void initState() {
    super.initState();
    // Opens with the current hour near the top.
    final now = minutesOfDay(widget.now) / 60;
    _scroll = ScrollController(
      initialScrollOffset: now > _firstHour && now < _lastHour
          ? (now - _firstHour - 1).clamp(0, 24) * _hourHeight
          : 0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else if (_intro.isDismissed) {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final today = dateOnly(widget.now);
    final week = weekDays(today, widget.schedule);
    final first = _firstHour, last = _lastHour;
    final cancelled = ref.watch(cancelledTodayProvider).value ?? const {};

    // The grid has fixed sizes. Screen readers and the sheet have every
    // detail, and Home shows the same classes in full-size text.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Row(
              spacing: _gap,
              children: [
                const SizedBox(width: _axisWidth - _gap),
                for (final d in week)
                  Expanded(
                    child: _DayHeading(day: d, isToday: d == today),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(
                12,
                8,
                12,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              child: SizedBox(
                height: (last - first) * _hourHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var h = first; h <= last; h++)
                      Positioned(
                        top: (h - first) * _hourHeight - 8,
                        left: 0,
                        right: 0,
                        height: 16,
                        child: ExcludeSemantics(
                          child: Row(
                            children: [
                              SizedBox(
                                width: _axisWidth,
                                child: Text(
                                  '$h',
                                  textAlign: TextAlign.center,
                                  style: text.labelSmall!.copyWith(
                                    color: c.mute,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(height: 1, color: c.line),
                              ),
                            ],
                          ),
                        ),
                      ),
                    Positioned.fill(
                      left: _axisWidth,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: _gap,
                        children: [
                          for (final (i, d) in week.indexed)
                            Expanded(
                              child: _DayColumn(
                                day: d,
                                slots: widget.schedule.todaySlots(d),
                                firstMinute: first * 60,
                                lastMinute: last * 60,
                                minute: d == today
                                    ? minutesOfDay(widget.now)
                                    : null,
                                cancelled: d == today ? cancelled : const {},
                                intro: _intro.drive(
                                  CurveTween(
                                    curve: Interval(
                                      0.5 * i / week.length,
                                      0.5 + 0.5 * i / week.length,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayHeading extends ConsumerWidget {
  const _DayHeading({required this.day, required this.isToday});
  final DateTime day;
  final bool isToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final info = ref.watch(dayResolverProvider).infoOn(day);
    final off = info.kind != DayKind.instructional;
    final fill = isToday
        ? Accents.yellow
        : off
        ? dayKindColor(c, info.kind)
        : null;
    final ink = isToday ? Accents.ink : onDayKindColor(c, info.kind);
    return Semantics(
      header: true,
      excludeSemantics: true,
      label: [
        longDay(day),
        if (isToday) 'today',
        if (off) info.label ?? dayKindName(info.kind),
      ].join(', '),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            FittedBox(
              child: Text(
                weekdayShort(day.weekday),
                style: text.labelSmall!.copyWith(color: ink),
              ),
            ),
            FittedBox(
              child: Text(
                '${day.day}',
                style: headingStyle(18, color: ink, height: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayColumn extends ConsumerWidget {
  const _DayColumn({
    required this.day,
    required this.slots,
    required this.firstMinute,
    required this.lastMinute,
    required this.minute,
    required this.cancelled,
    required this.intro,
  });
  final DateTime day;
  final List<ClassSlot> slots;
  final int firstMinute, lastMinute;

  /// The time now, only for today.
  final int? minute;
  final Set<String> cancelled;
  final Animation<double> intro;

  double _y(int min) => (min - firstMinute) / 60 * _hourHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final off =
        ref.watch(dayResolverProvider).kindOn(day) != DayKind.instructional;
    final m = minute;
    final showNow = m != null && m >= firstMinute && m <= lastMinute;
    return LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.none,
        children: [
          if (showNow)
            Positioned(
              top: _y(m) - 1,
              left: 0,
              right: 0,
              height: 2,
              child: const ColoredBox(color: Accents.badge),
            ),
          for (final p in placeSlots(slots))
            Positioned(
              top: _y(p.slot.startMin),
              height: _y(p.slot.endMin) - _y(p.slot.startMin) - 2,
              left: box.maxWidth * p.lane / p.lanes,
              width: box.maxWidth / p.lanes,
              child: FadeTransition(
                opacity: intro,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.25),
                    end: Offset.zero,
                  ).animate(intro),
                  child: _ClassBlock(
                    slot: p.slot,
                    day: day,
                    elapsed: m == null ? 0 : slotProgress(p.slot, m),
                    dimmed: off || cancelled.contains(p.slot.classId),
                    note: cancelled.contains(p.slot.classId)
                        ? 'cancelled today'
                        : off
                        ? 'no classes on this day'
                        : null,
                  ),
                ),
              ),
            ),
          if (showNow)
            Positioned(
              key: const Key('now-line'),
              top: _y(m) - 5,
              left: -5,
              child: const IgnorePointer(
                child: SizedBox.square(
                  dimension: 10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Accents.badge,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ClassBlock extends ConsumerWidget {
  const _ClassBlock({
    required this.slot,
    required this.day,
    required this.elapsed,
    required this.dimmed,
    required this.note,
  });
  final ClassSlot slot;
  final DateTime day;

  /// How much of the class is over; that part is shaded while it is on.
  final double elapsed;
  final bool dimmed;
  final String? note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final color = ref.watch(subjectColorProvider(courseKeyOf(slot.courseCode)));
    final small = Theme.of(context).textTheme.labelSmall!;
    final ink = dimmed ? c.mute : Accents.ink;
    final lab = kindLabel(slot.kind) == 'Lab';
    return Semantics(
      button: true,
      excludeSemantics: true,
      onTap: () => _showClass(context, slot, day),
      label: [
        slot.title,
        kindLabel(slot.kind),
        weekdayName(day.weekday),
        '${formatMinutes(slot.startMin)} to ${formatMinutes(slot.endMin)}',
        if (slot.slotLabel.isNotEmpty) 'slot ${slot.slotLabel}',
        ?slot.venue,
        ?note,
      ].join(', '),
      child: Material(
        color: dimmed ? c.soft : color,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _showClass(context, slot, day),
          child: Container(
            // The line of the current time runs behind the blocks: across the
            // title it would look crossed out.
            decoration: dimmed || elapsed <= 0 || elapsed >= 1
                ? null
                : BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [elapsed, elapsed],
                      colors: [
                        Accents.ink.withValues(alpha: 0.16),
                        Colors.transparent,
                      ],
                    ),
                  ),
            padding: const EdgeInsets.fromLTRB(5, 5, 3, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _BlockTitle(
                    slot.title,
                    small.copyWith(
                      fontSize: 10.5,
                      height: 1.12,
                      color: ink,
                      decoration: note == 'cancelled today'
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
                if (lab)
                  Text('Lab', style: small.copyWith(fontSize: 10, color: ink)),
                for (final line in [
                  if (slot.slotLabel.isNotEmpty) slot.slotLabel,
                  ?slot.venue,
                ])
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      line,
                      style: small.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: ink,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A class title in a narrow block: whole lines only, long words shortened.
class _BlockTitle extends StatelessWidget {
  const _BlockTitle(this.title, this.style);
  final String title;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final painter = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      );
      Size measure(String s) {
        painter
          ..text = TextSpan(text: s, style: style)
          ..layout();
        return painter.size;
      }

      final lines = box.maxHeight ~/ measure('A').height;
      final short = shortenWords(
        title,
        (s) => measure(s).width <= box.maxWidth,
      );
      painter.dispose();
      return Text(
        short,
        maxLines: math.max(1, lines),
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    },
  );
}

void _showClass(BuildContext context, ClassSlot slot, DateTime day) {
  showAppSheet<void>(
    context,
    builder: (sheet) => AppSheetBody(
      title: slot.title,
      children: [
        const SizedBox(height: 4),
        Text(
          [slot.courseCode, kindLabel(slot.kind)].join(' · '),
          style: Theme.of(sheet).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        for (final (icon, title, subtitle) in [
          (
            AppIcons.calendar,
            '${weekdayName(day.weekday)}, '
                '${formatMinutes(slot.startMin)} to '
                '${formatMinutes(slot.endMin)}',
            slot.slotLabel.isEmpty ? null : 'Slot ${slot.slotLabel}',
          ),
          if (slot.venue != null) (AppIcons.navigate, slot.venue!, null),
          if (slot.faculty != null) (AppIcons.note, slot.faculty!, null),
        ])
          AppRow(
            color: AppColors.of(sheet).soft,
            icon: icon,
            title: title,
            subtitle: subtitle,
          ),
        const SizedBox(height: 8),
        Row(
          spacing: 8,
          children: [
            if (slot.venue != null)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => openVenueInMaps(context, slot.venue!),
                  child: const Text('Open in Maps'),
                ),
              ),
            Expanded(
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(sheet);
                  context.go('/subjects/${courseKeyOf(slot.courseCode)}');
                },
                child: const Text('Open subject'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
