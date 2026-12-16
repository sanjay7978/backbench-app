// Pure grouping for the Dates tab and the "all deadlines" page.

import '../../../core/db/app_database.dart';

class DeadlineGroups {
  const DeadlineGroups({
    required this.thisWeek,
    required this.later,
    required this.past,
    required this.done,
  });

  /// Not done, due today .. today + 6 days.
  final List<Deadline> thisWeek;

  /// Not done, due after that.
  final List<Deadline> later;

  /// Not done and due before today.
  final List<Deadline> past;
  final List<Deadline> done;

  bool get isEmpty =>
      thisWeek.isEmpty && later.isEmpty && past.isEmpty && done.isEmpty;
}

/// Splits [all] into the four groups, each sorted by due date ([all] is
/// expected soonest-first already; done items come newest-first). [today] is
/// any moment of today's IST day.
DeadlineGroups groupDeadlines(List<Deadline> all, DateTime today) {
  final start = DateTime(today.year, today.month, today.day);
  final weekEnd = DateTime(start.year, start.month, start.day + 7);
  final sorted = [...all]..sort((a, b) => a.dueAt.compareTo(b.dueAt));
  final thisWeek = <Deadline>[], later = <Deadline>[];
  final past = <Deadline>[], done = <Deadline>[];
  for (final d in sorted) {
    if (d.isDone) {
      done.add(d);
    } else if (d.dueAt.isBefore(start)) {
      past.add(d);
    } else if (d.dueAt.isBefore(weekEnd)) {
      thisWeek.add(d);
    } else {
      later.add(d);
    }
  }
  return DeadlineGroups(
    thisWeek: thisWeek,
    later: later,
    past: past,
    done: done.reversed.toList(),
  );
}
