import '../parser/models.dart';

/// What the review screen edits and the repository saves. It reuses the
/// parser's value classes, so there is no second set of models to keep in sync.
class TimetableDraft {
  const TimetableDraft({
    this.semesterName,
    this.courses = const [],
    this.sessions = const [],
  });

  factory TimetableDraft.fromParseResult(ParseResult r) => TimetableDraft(
    semesterName: r.semesterName,
    courses: r.courses,
    sessions: r.sessions,
  );

  final String? semesterName;
  final List<ParsedCourse> courses;
  final List<ParsedSession> sessions;

  TimetableDraft copyWith({
    String? semesterName,
    List<ParsedCourse>? courses,
    List<ParsedSession>? sessions,
  }) => TimetableDraft(
    semesterName: semesterName ?? this.semesterName,
    courses: courses ?? this.courses,
    sessions: sessions ?? this.sessions,
  );
}
