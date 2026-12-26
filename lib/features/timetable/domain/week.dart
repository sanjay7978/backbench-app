// Pure Dart (no Flutter): which days a week view shows, and where its classes
// go in the grid.

import 'schedule.dart';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// The days to show: Monday to Friday, plus Saturday or Sunday when the
/// timetable has classes then. It is the week of [today]; on a weekend without
/// classes it is the coming week.
List<DateTime> weekDays(DateTime today, Schedule schedule) {
  final shown = {
    1, 2, 3, 4, 5, //
    for (final s in schedule.slots) s.weekday,
  }.toList()..sort();
  final offset = shown.contains(today.weekday)
      ? 1 - today.weekday
      : 8 - today.weekday;
  return [
    // The DateTime constructor carries over the end of a month or year.
    for (final d in shown)
      DateTime(today.year, today.month, today.day + offset + d - 1),
  ];
}

/// The day a week view opens on: today, or the first day when today is not
/// shown.
DateTime openingDay(DateTime today, List<DateTime> week) =>
    week.contains(dateOnly(today)) ? dateOnly(today) : week.first;

/// How much of [slot] is over at [minute] of its day: 0 to 1.
double slotProgress(ClassSlot slot, int minute) {
  final length = slot.endMin - slot.startMin;
  if (length <= 0) return 1;
  return ((minute - slot.startMin) / length).clamp(0.0, 1.0);
}

/// A class in a day column. Classes at the same time share the width: this one
/// takes lane [lane] of [lanes].
class PlacedSlot {
  const PlacedSlot(this.slot, this.lane, this.lanes);
  final ClassSlot slot;
  final int lane, lanes;
}

/// Places the classes of one day, so that clashing ones stay visible.
List<PlacedSlot> placeSlots(List<ClassSlot> daySlots) {
  final sorted = [...daySlots]
    ..sort((a, b) => a.startMin.compareTo(b.startMin));
  final out = <PlacedSlot>[];
  var group = <(ClassSlot, int)>[]; // classes that overlap one another
  var laneEnds = <int>[];
  var groupEnd = 0;

  void close() {
    for (final (slot, lane) in group) {
      out.add(PlacedSlot(slot, lane, laneEnds.length));
    }
    group = [];
    laneEnds = [];
  }

  for (final s in sorted) {
    if (s.startMin >= groupEnd) close();
    var lane = laneEnds.indexWhere((end) => end <= s.startMin);
    if (lane < 0) {
      lane = laneEnds.length;
      laneEnds.add(s.endMin);
    } else {
      laneEnds[lane] = s.endMin;
    }
    group.add((s, lane));
    if (s.endMin > groupEnd) groupEnd = s.endMin;
  }
  close();
  return out;
}

/// Shortens the words of [title] that are wider than a narrow column, so they
/// don't break in the middle: "Software Engineering" -> "Software Engine.".
/// [fits] says whether a text fits on one line.
String shortenWords(String title, bool Function(String) fits) =>
    [for (final word in title.split(' ')) _shorten(word, fits)].join(' ');

String _shorten(String word, bool Function(String) fits) {
  if (fits(word)) return word;
  for (var n = word.length - 1; n > 3; n--) {
    final cut = '${word.substring(0, n)}.';
    if (fits(cut)) return cut;
  }
  return word.length <= 4 ? word : '${word.substring(0, 3)}.';
}
