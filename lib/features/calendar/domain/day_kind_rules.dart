// Pure Dart: what kind of day is a date when no calendar was imported?

import 'calendar_day.dart';

/// A manual period reduced to what the day rules need.
class ManualPeriod {
  const ManualPeriod({
    required this.kind,
    required this.name,
    required this.start,
    required this.end,
    this.personal = false,
  });

  /// 'exam' | 'holiday' | 'pause' (PeriodKind names).
  final String kind;
  final String name;
  final DateTime start;
  final DateTime end;

  /// Personal leave does not change the academic day.
  final bool personal;

  bool covers(DateTime d) => !d.isBefore(start) && !d.isAfter(end);
}

/// The day kind of [day] from manual periods only: exam -> exam, holiday ->
/// holiday, academic pause -> noInstruction, Sat/Sun -> weekend, else
/// instructional. Personal leave is ignored (you are away, the day is not).
DayKind fallbackDayKind(DateTime day, Iterable<ManualPeriod> periods) =>
    fallbackDay(day, periods).kind;

/// Same as [fallbackDayKind] but also returns the period's name as label.
DayInfo fallbackDay(DateTime day, Iterable<ManualPeriod> periods) {
  final d = DateTime(day.year, day.month, day.day);
  ManualPeriod? exam, holiday, pause;
  for (final p in periods) {
    if (p.personal || !p.covers(d)) continue;
    switch (p.kind) {
      case 'exam':
        exam ??= p;
      case 'holiday':
        holiday ??= p;
      case 'pause':
        pause ??= p;
    }
  }
  // Exam wins over holiday, holiday over a pause.
  if (exam != null) {
    return DayInfo(DayKind.exam, label: exam.name, examName: exam.name);
  }
  if (holiday != null) return DayInfo(DayKind.holiday, label: holiday.name);
  if (pause != null) return DayInfo(DayKind.noInstruction, label: pause.name);
  if (d.weekday >= DateTime.saturday) return const DayInfo(DayKind.weekend);
  return const DayInfo(DayKind.instructional);
}

/// What the app knows about one date.
class DayInfo {
  const DayInfo(this.kind, {this.label, this.examName});
  final DayKind kind;
  final String? label;
  final String? examName;
}

/// Imported calendar rows + manual periods, answering "what is this day?"
/// without touching the database (the UI feeds it from providers).
class DayResolver {
  DayResolver({
    Iterable<CalendarDayEntry> imported = const [],
    Iterable<ManualPeriod> periods = const [],
  }) : _imported = {for (final e in imported) _key(e.date): e},
       _periods = List.unmodifiable(periods);

  final Map<int, CalendarDayEntry> _imported;
  final List<ManualPeriod> _periods;

  /// True when a calendar PDF has been imported for the semester.
  bool get hasImported => _imported.isNotEmpty;

  static int _key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  DayInfo infoOn(DateTime day) {
    final row = _imported[_key(day)];
    final fb = fallbackDay(day, _periods);
    bool plain(DayKind k) => k == DayKind.instructional || k == DayKind.weekend;
    // An imported special day (holiday, exam...) wins; otherwise a period the
    // user added by hand after importing still counts.
    if (row != null && !plain(row.kind)) {
      return DayInfo(row.kind, label: row.label, examName: row.examName);
    }
    if (!plain(fb.kind)) return fb;
    if (row != null) {
      return DayInfo(row.kind, label: row.label, examName: row.examName);
    }
    return fb;
  }

  DayKind kindOn(DateTime day) => infoOn(day).kind;
}

/// "Holiday · Pongal — no classes today", "CAT-1 exam day", "Weekend".
String describeDay(DayInfo info) {
  final label = info.label;
  switch (info.kind) {
    case DayKind.instructional:
      return 'Instructional day';
    case DayKind.holiday:
      return label == null
          ? 'Holiday — no classes today'
          : 'Holiday · $label — no classes today';
    case DayKind.noInstruction:
      return label == null
          ? 'No instruction today'
          : 'No instruction · $label — no classes today';
    case DayKind.exam:
      return '${examDisplayName(info.examName ?? label)} exam day';
    case DayKind.weekend:
      return 'Weekend';
  }
}

/// CAT1 -> "CAT-1"; anything else is returned as is ("Exam" when null).
String examDisplayName(String? name) => switch (name) {
  'CAT1' => 'CAT-1',
  'CAT2' => 'CAT-2',
  null => 'Exam',
  _ => name,
};

/// Home / Next class only apply the timetable on instructional days.
bool isInstructionalKind(DayKind k) => k == DayKind.instructional;
