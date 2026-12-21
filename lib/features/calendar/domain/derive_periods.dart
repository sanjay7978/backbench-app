// Pure Dart: turns day-by-day calendar entries into the periods the rest of
// the app already understands (holidays and CAT/FAT ranges).

import 'calendar_day.dart';

class DerivedPeriod {
  const DerivedPeriod({
    required this.isExam,
    required this.name,
    required this.start,
    required this.end,
  });

  /// true = exam period named CAT1/CAT2/FAT; false = academic holiday.
  final bool isExam;
  final String name;
  final DateTime start;
  final DateTime end;
}

DateTime _date(DateTime d) => DateTime(d.year, d.month, d.day);

/// Merges consecutive holiday / no-instruction days into holiday ranges
/// (weekends between them don't break a range) and gives one range per exam.
List<DerivedPeriod> derivePeriods(Iterable<CalendarDayEntry> entries) {
  final byDate = <DateTime, CalendarDayEntry>{
    for (final e in entries) _date(e.date): e,
  };
  final dates = byDate.keys.toList()..sort();

  final out = <DerivedPeriod>[];

  // Holidays.
  DateTime? start, last;
  String? name;
  void flush() {
    if (start != null) {
      out.add(
        DerivedPeriod(
          isExam: false,
          name: name ?? 'Holiday',
          start: start!,
          end: last!,
        ),
      );
    }
    start = last = name = null;
  }

  // Only Sat/Sun (that are not themselves exam/instructional entries) may
  // sit between two days of one range.
  bool bridgeable(DateTime from, DateTime to) {
    for (
      var d = DateTime(from.year, from.month, from.day + 1);
      d.isBefore(to);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      if (d.weekday < DateTime.saturday) return false;
      final k = byDate[d]?.kind;
      if (k == DayKind.instructional || k == DayKind.exam) return false;
    }
    return true;
  }

  for (final d in dates) {
    final e = byDate[d]!;
    if (e.kind != DayKind.holiday && e.kind != DayKind.noInstruction) continue;
    if (last != null && bridgeable(last!, d)) {
      last = d;
      name ??= e.label;
    } else {
      flush();
      start = last = d;
      name = e.label;
    }
  }
  flush();

  // Exams: one range per name, min..max date.
  final ranges = <String, (DateTime, DateTime)>{};
  for (final d in dates) {
    final e = byDate[d]!;
    final n = e.examName;
    if (e.kind != DayKind.exam || n == null) continue;
    final r = ranges[n];
    ranges[n] = r == null ? (d, d) : (r.$1, d);
  }
  for (final n in const ['CAT1', 'CAT2', 'FAT']) {
    final r = ranges[n];
    if (r != null) {
      out.add(DerivedPeriod(isExam: true, name: n, start: r.$1, end: r.$2));
    }
  }
  return out;
}
