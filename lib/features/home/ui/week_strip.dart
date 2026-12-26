import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../calendar/calendar_providers.dart';
import '../../calendar/domain/calendar_day.dart';
import '../../calendar/ui/day_style.dart';
import '../../subjects/subjects_providers.dart' show courseKeyOf;
import '../../subjects/ui/subject_color.dart';
import '../../timetable/domain/labels.dart';
import '../../timetable/domain/schedule.dart';

/// One button per day of the week, with a dot for each subject of that day.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.days,
    required this.today,
    required this.selected,
    required this.schedule,
    required this.onSelected,
  });
  final List<DateTime> days;
  final DateTime today, selected;
  final Schedule schedule;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    // Up to seven buttons share the width, so very large text cannot fit.
    maxScaleFactor: 1.3,
    child: Row(
      spacing: 6,
      children: [
        for (final d in days)
          Expanded(
            child: _DayButton(
              day: d,
              isToday: d == today,
              selected: d == selected,
              slots: schedule.todaySlots(d),
              onTap: () => onSelected(d),
            ),
          ),
      ],
    ),
  );
}

class _DayButton extends ConsumerWidget {
  const _DayButton({
    required this.day,
    required this.isToday,
    required this.selected,
    required this.slots,
    required this.onTap,
  });
  final DateTime day;
  final bool isToday, selected;
  final List<ClassSlot> slots;
  final VoidCallback onTap;

  static const _maxDots = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final info = ref.watch(dayResolverProvider).infoOn(day);
    final hasClasses = info.kind == DayKind.instructional;
    final fill = selected ? Accents.yellow : dayKindColor(c, info.kind);
    final ink = selected ? Accents.ink : onDayKindColor(c, info.kind);
    final subjects = {for (final s in slots) courseKeyOf(s.courseCode)};
    final radius = BorderRadius.circular(18);
    final n = slots.length;

    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      onTap: onTap,
      label: [
        longDay(day),
        if (isToday) 'today',
        if (!hasClasses)
          info.label ?? dayKindName(info.kind)
        else
          n == 0 ? 'no classes' : '$n ${n == 1 ? 'class' : 'classes'}',
      ].join(', '),
      child: AnimatedContainer(
        key: Key('week-${day.weekday}'),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: radius,
          border: Border.all(
            width: 2.5,
            color: isToday ? (selected ? Accents.ink : c.ink) : fill,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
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
                      style: headingStyle(22, color: ink, height: 1.2),
                    ),
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    height: 6,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 3,
                      children: [
                        if (hasClasses)
                          for (final key in subjects.take(_maxDots))
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                // A yellow subject would vanish on yellow.
                                color: selected
                                    ? Accents.ink
                                    : ref.watch(subjectColorProvider(key)),
                                shape: BoxShape.circle,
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
      ),
    );
  }
}
