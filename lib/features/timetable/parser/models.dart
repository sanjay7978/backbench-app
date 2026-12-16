// Pure Dart: no Flutter imports. Plain immutable value classes.
// Dart has no automatic value equality, so == / hashCode are written by hand
// (Object.hash combines the fields; listEquals-style helpers compare lists).

bool _listEq<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

class ParsedCourse {
  const ParsedCourse({
    required this.code,
    required this.title,
    this.type,
    this.classId,
    this.slots = const [],
    this.venue,
    this.faculty,
    this.school,
  });

  final String code;
  final String title;
  final String? type;
  final String? classId;
  final List<String> slots;
  final String? venue;
  final String? faculty;
  final String? school;

  Map<String, Object?> toJson() => {
    'code': code,
    'title': title,
    'type': type,
    'class_id': classId,
    'slots': slots,
    'venue': venue,
    'faculty': faculty,
    'school': school,
  };

  @override
  bool operator ==(Object other) =>
      other is ParsedCourse &&
      other.code == code &&
      other.title == title &&
      other.type == type &&
      other.classId == classId &&
      _listEq(other.slots, slots) &&
      other.venue == venue &&
      other.faculty == faculty &&
      other.school == school;

  @override
  int get hashCode => Object.hash(
    code,
    title,
    type,
    classId,
    Object.hashAll(slots),
    venue,
    faculty,
    school,
  );

  @override
  String toString() => 'ParsedCourse(${toJson()})';
}

class ParsedSession {
  const ParsedSession({
    required this.weekday,
    required this.startMin,
    required this.endMin,
    required this.slot,
    required this.courseCode,
    required this.kind,
    required this.venue,
    this.classId,
  });

  /// 1 = Monday .. 7 = Sunday (same as DateTime.weekday).
  final int weekday;

  /// Minutes since midnight, local (IST) time.
  final int startMin;
  final int endMin;
  final String slot;
  final String courseCode;
  final String kind;
  final String venue;
  final String? classId;

  Map<String, Object?> toJson() => {
    'weekday': weekday,
    'start_min': startMin,
    'end_min': endMin,
    'slot': slot,
    'course_code': courseCode,
    'kind': kind,
    'venue': venue,
    'class_id': classId,
  };

  @override
  bool operator ==(Object other) =>
      other is ParsedSession &&
      other.weekday == weekday &&
      other.startMin == startMin &&
      other.endMin == endMin &&
      other.slot == slot &&
      other.courseCode == courseCode &&
      other.kind == kind &&
      other.venue == venue &&
      other.classId == classId;

  @override
  int get hashCode => Object.hash(
    weekday,
    startMin,
    endMin,
    slot,
    courseCode,
    kind,
    venue,
    classId,
  );

  @override
  String toString() => 'ParsedSession(${toJson()})';
}

class ParseResult {
  const ParseResult({
    this.semesterName,
    this.semesterStart,
    this.courses = const [],
    this.sessions = const [],
    this.warnings = const [],
  });

  final String? semesterName;

  /// Earliest date-only line (VTOP's attendance date column); date part only.
  final DateTime? semesterStart;
  final List<ParsedCourse> courses;
  final List<ParsedSession> sessions;
  final List<String> warnings;

  Map<String, Object?> toJson() => {
    'semester_name': semesterName,
    'semester_start': semesterStart?.toIso8601String().substring(0, 10),
    'courses': courses.map((c) => c.toJson()).toList(),
    'sessions': sessions.map((s) => s.toJson()).toList(),
    'warnings': warnings,
  };

  @override
  bool operator ==(Object other) =>
      other is ParseResult &&
      other.semesterName == semesterName &&
      other.semesterStart == semesterStart &&
      _listEq(other.courses, courses) &&
      _listEq(other.sessions, sessions) &&
      _listEq(other.warnings, warnings);

  @override
  int get hashCode => Object.hash(
    semesterName,
    semesterStart,
    Object.hashAll(courses),
    Object.hashAll(sessions),
    Object.hashAll(warnings),
  );
}
