// Pure Dart (no Flutter): the academic calendar as the admin publishes it
// once per semester and every app downloads it. Shared by the Mac publish
// tool (tools/calendar/publish.dart) and the app, so keep it Flutter-free.

import 'calendar_day.dart';

/// What an event in the circular means for the days it covers.
/// `info` = an ordinary instructional day with a note (e.g. add/drop).
enum EventKind { holiday, noInstruction, exam, info }

class CalendarEvent {
  const CalendarEvent({
    required this.from,
    required this.to,
    required this.kind,
    required this.label,
    this.exam,
  });

  /// Date-only, inclusive.
  final DateTime from, to;
  final EventKind kind;
  final String label;

  /// CAT1 | CAT2 | FAT for exam events.
  final String? exam;

  Map<String, Object?> toJson() => {
    'from': _ymd(from),
    'to': _ymd(to),
    'kind': kind.name,
    'label': label,
    if (exam != null) 'exam': exam,
  };

  factory CalendarEvent.fromJson(Map<String, dynamic> j) => CalendarEvent(
    from: _parseYmd(j['from'] as String),
    to: _parseYmd(j['to'] as String),
    kind: EventKind.values.byName(j['kind'] as String),
    label: j['label'] as String,
    exam: j['exam'] as String?,
  );
}

class PublishedCalendar {
  const PublishedCalendar({
    this.schema = 1,
    required this.campus,
    required this.semester,
    this.version = 1,
    required this.source,
    required this.start,
    required this.end,
    required this.events,
  });

  /// Format version of this JSON; bump when it changes incompatibly.
  final int schema;

  /// 'vellore', 'chennai', ...
  final String campus;

  /// e.g. "Winter Semester 2026-27".
  final String semester;

  /// Bumped by every publish of the same semester, so apps know to update.
  final int version;

  /// Where it came from, shown in the app, e.g.
  /// "VIT circular VIT/VLR/Acad/2026/011 (07-09-2026)".
  final String source;

  /// First and last instructional day.
  final DateTime start, end;
  final List<CalendarEvent> events;

  PublishedCalendar copyWith({int? version}) => PublishedCalendar(
    schema: schema,
    campus: campus,
    semester: semester,
    version: version ?? this.version,
    source: source,
    start: start,
    end: end,
    events: events,
  );

  Map<String, Object?> toJson() => {
    'schema': schema,
    'campus': campus,
    'semester': semester,
    'version': version,
    'source': source,
    'start': _ymd(start),
    'end': _ymd(end),
    'events': [for (final e in events) e.toJson()],
  };

  factory PublishedCalendar.fromJson(Map<String, dynamic> j) =>
      PublishedCalendar(
        schema: j['schema'] as int? ?? 1,
        campus: j['campus'] as String,
        semester: j['semester'] as String,
        version: j['version'] as int? ?? 1,
        source: j['source'] as String? ?? '',
        start: _parseYmd(j['start'] as String),
        end: _parseYmd(j['end'] as String),
        events: [
          for (final e in j['events'] as List)
            CalendarEvent.fromJson(e as Map<String, dynamic>),
        ],
      );

  /// Last day any event or the semester covers (FAT runs past `end`).
  DateTime get lastDay {
    var last = end;
    for (final e in events) {
      if (e.kind != EventKind.info && e.to.isAfter(last)) last = e.to;
    }
    return last;
  }

  /// One entry per day from [start] to [lastDay].
  ///
  /// Defaults: Mon–Fri instructional, Sat/Sun weekend (the user's choice:
  /// Saturdays are not working days for now). Events override by priority
  /// holiday > no instruction > exam > note, so Republic Day inside the CAT-1
  /// week stays a holiday. Exams don't turn a Sunday into an exam day.
  ParsedAcademicCalendar expand() {
    const rank = {
      EventKind.info: 0,
      EventKind.exam: 1,
      EventKind.noInstruction: 2,
      EventKind.holiday: 3,
    };
    final days = <CalendarDayEntry>[];
    final last = lastDay;
    for (
      var d = _date(start);
      !d.isAfter(last);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      final weekend = d.weekday >= DateTime.saturday;
      var entry = CalendarDayEntry(
        date: d,
        kind: weekend ? DayKind.weekend : DayKind.instructional,
      );
      var best = -1;
      for (final e in events) {
        if (d.isBefore(_date(e.from)) || d.isAfter(_date(e.to))) continue;
        if (e.kind == EventKind.exam && d.weekday == DateTime.sunday) continue;
        final r = rank[e.kind]!;
        if (r <= best) continue;
        best = r;
        entry = switch (e.kind) {
          EventKind.holiday => CalendarDayEntry(
            date: d,
            kind: DayKind.holiday,
            label: e.label,
          ),
          EventKind.noInstruction => CalendarDayEntry(
            date: d,
            kind: DayKind.noInstruction,
            label: e.label,
          ),
          EventKind.exam => CalendarDayEntry(
            date: d,
            kind: DayKind.exam,
            label: e.label,
            examName: e.exam,
          ),
          // A note keeps the day's own kind (weekday or weekend).
          EventKind.info => entry.copyWith(label: e.label),
        };
      }
      // Days after the last instructional day that no exam covers are
      // not classes either.
      if (d.isAfter(end) && entry.kind == DayKind.instructional) {
        entry = entry.copyWith(kind: DayKind.noInstruction);
      }
      days.add(entry);
    }
    return ParsedAcademicCalendar(
      days: days,
      semesterStart: _date(start),
      semesterEnd: _date(end),
    );
  }
}

DateTime _date(DateTime d) => DateTime(d.year, d.month, d.day);

String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime _parseYmd(String s) {
  final p = s.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}
