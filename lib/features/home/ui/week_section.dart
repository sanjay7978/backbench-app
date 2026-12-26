import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_cards.dart';
import '../../calendar/calendar_providers.dart';
import '../../calendar/domain/calendar_day.dart';
import '../../calendar/domain/day_kind_rules.dart';
import '../../calendar/ui/day_style.dart';
import '../../ingestion/scan_controller.dart';
import '../../settings/data/settings_providers.dart';
import '../../timetable/domain/labels.dart';
import '../../timetable/domain/schedule.dart';
import '../../timetable/domain/week.dart';
import 'session_tile.dart';
import 'week_strip.dart';

/// The week on Home: a strip of days, and the classes of the chosen day. Opens
/// on today, and goes back to today when the date changes.
class WeekSection extends StatefulWidget {
  const WeekSection({
    super.key,
    required this.schedule,
    required this.now,
    required this.nextToday,
  });
  final Schedule schedule;
  final DateTime now;

  /// Gets the "Next" tag.
  final ClassSlot? nextToday;

  @override
  State<WeekSection> createState() => _WeekSectionState();
}

class _WeekSectionState extends State<WeekSection> {
  /// Null = the opening day.
  DateTime? _picked;

  /// Which side the new day slides in from: 1 = right, -1 = left.
  var _direction = 1;

  /// How far the finger has moved the list; null = no finger on it.
  double? _drag;

  @override
  void didUpdateWidget(WeekSection old) {
    super.didUpdateWidget(old);
    if (dateOnly(old.now) != dateOnly(widget.now)) _picked = null;
  }

  void _select(DateTime day, DateTime from) {
    if (day == from) return;
    HapticFeedback.selectionClick();
    setState(() {
      _direction = day.isAfter(from) ? 1 : -1;
      _picked = day;
    });
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(widget.now);
    final week = weekDays(today, widget.schedule);
    final picked = _picked;
    // A changed timetable can take the chosen Saturday away.
    final day = picked != null && week.contains(picked)
        ? picked
        : openingDay(today, week);
    final index = week.indexOf(day);
    final still = MediaQuery.disableAnimationsOf(context);
    Duration ms(int n) => still ? Duration.zero : Duration(milliseconds: n);

    void onDragEnd(DragEndDetails d) {
      final moved = _drag ?? 0, speed = d.primaryVelocity ?? 0;
      setState(() => _drag = null);
      final step = moved < -60 || speed < -350
          ? 1
          : moved > 60 || speed > 350
          ? -1
          : 0;
      final to = index + step;
      if (step != 0 && to >= 0 && to < week.length) _select(week[to], day);
    }

    final drag = _drag ?? 0;
    // Pulling past the first or last day moves the list less.
    final atEnd =
        (drag > 0 && index == 0) || (drag < 0 && index == week.length - 1);
    final key = ValueKey(day);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        WeekStrip(
          days: week,
          today: today,
          selected: day,
          schedule: widget.schedule,
          onSelected: (d) => _select(d, day),
        ),
        SectionTitle(
          top: 14,
          day == today
              ? 'Today'
              : day == DateTime(today.year, today.month, today.day + 1)
              ? 'Tomorrow'
              : longDay(day),
          trailing: day != today && week.contains(today)
              ? _LinkButton('Back to today', () => _select(today, day))
              : _LinkButton('Full week', () => context.push('/timetable')),
        ),
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: (_) => setState(() => _drag = 0),
          onHorizontalDragUpdate: (d) =>
              setState(() => _drag = (_drag ?? 0) + (d.primaryDelta ?? 0)),
          onHorizontalDragCancel: () => setState(() => _drag = null),
          onHorizontalDragEnd: onDragEnd,
          child: AnimatedContainer(
            // Follows the finger at once, and glides back when let go.
            duration: _drag == null ? ms(220) : Duration.zero,
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(
              still ? 0 : drag * (atEnd ? 0.15 : 0.6),
              0,
              0,
            ),
            child: AnimatedSize(
              duration: ms(240),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              child: AnimatedSwitcher(
                duration: ms(260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                // The old day lies on top without adding to the height.
                layoutBuilder: (current, previous) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final p in previous)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(child: ExcludeSemantics(child: p)),
                      ),
                    ?current,
                  ],
                ),
                transitionBuilder: (child, animation) {
                  final side = child.key == key ? _direction : -_direction;
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset(side * 0.35, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: _DayClasses(
                  key: key,
                  day: day,
                  isToday: day == today,
                  schedule: widget.schedule,
                  now: widget.now,
                  nextToday: widget.nextToday,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton(this.label, this.onPressed);
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      textStyle: Theme.of(context).textTheme.labelLarge!
          .copyWith(decoration: TextDecoration.underline),
    ),
    onPressed: onPressed,
    child: Text(label),
  );
}

class _DayClasses extends ConsumerWidget {
  const _DayClasses({
    super.key,
    required this.day,
    required this.isToday,
    required this.schedule,
    required this.now,
    required this.nextToday,
  });
  final DateTime day, now;
  final bool isToday;
  final Schedule schedule;
  final ClassSlot? nextToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(dayResolverProvider).infoOn(day);
    final slots = info.kind == DayKind.instructional
        ? schedule.todaySlots(day)
        : const <ClassSlot>[];
    return SizedBox(
      width: double.infinity, // short lists can be swiped anywhere too
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (info.kind != DayKind.instructional)
            // The big card above already names today's holiday or exam.
            isToday
                ? const AppRow(title: 'Pick another day to see its classes.')
                : AppRow(
                    stripe: dayKindColorOrNull(info.kind),
                    title: info.kind == DayKind.exam
                        ? '${examDisplayName(info.examName ?? info.label)} '
                              'exam day'
                        : info.label ?? dayKindName(info.kind),
                    subtitle: 'No classes on this day',
                  )
          else if (slots.isEmpty)
            AppRow(
              title: isToday
                  ? 'No classes today. Enjoy the free day!'
                  : 'No classes on this day.',
            ),
          for (final slot in slots)
            isToday ? _todayTile(ref, slot) : SessionTile(slot: slot),
        ],
      ),
    );
  }

  Widget _todayTile(WidgetRef ref, ClassSlot slot) {
    final cancelled = ref.watch(cancelledTodayProvider).value ?? const {};
    final changes = ref.read(scheduleChangesRepositoryProvider);
    final scan = ref.read(scanControllerProvider.notifier);
    final id = slot.classId;
    return SessionTile(
      slot: slot,
      now: now,
      status: schedule.status(slot, now),
      isNext: identical(slot, nextToday),
      cancelled: cancelled.contains(id),
      // R-D2.6: photos at that time are no longer matched to it.
      onCancel: id == null
          ? null
          : () async {
              await changes.cancel(now, id);
              await scan.rescanSoon();
            },
      onUndoCancel: id == null
          ? null
          : () async {
              await changes.undoCancel(now, id);
              await scan.rescanSoon();
            },
    );
  }
}
