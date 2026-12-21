// Pure Dart (no Flutter): the shapes the academic-calendar parser produces.

/// What kind of day a calendar date is. Stored by name in `academic_days`,
/// so don't rename values without a migration.
enum DayKind { instructional, holiday, noInstruction, exam, weekend }

class CalendarDayEntry {
  const CalendarDayEntry({
    required this.date,
    required this.kind,
    this.label,
    this.examName,
  });

  /// Date-only (midnight).
  final DateTime date;
  final DayKind kind;

  /// e.g. "Pongal", "CAT-I".
  final String? label;

  /// CAT1 | CAT2 | FAT on exam days.
  final String? examName;

  CalendarDayEntry copyWith({
    DayKind? kind,
    String? label,
    String? examName,
    bool clearLabel = false,
    bool clearExamName = false,
  }) => CalendarDayEntry(
    date: date,
    kind: kind ?? this.kind,
    label: clearLabel ? null : (label ?? this.label),
    examName: clearExamName ? null : (examName ?? this.examName),
  );
}

class ParsedAcademicCalendar {
  const ParsedAcademicCalendar({
    this.days = const [],
    this.semesterStart,
    this.semesterEnd,
    this.warnings = const [],
  });

  final List<CalendarDayEntry> days;
  final DateTime? semesterStart;
  final DateTime? semesterEnd;
  final List<String> warnings;
}
