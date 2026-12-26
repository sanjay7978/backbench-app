import '../parser/models.dart';

/// What the review screen edits and the repository saves. It reuses the
/// parser's value classes, so there is no second set of models to keep in sync.
class TimetableDraft {
  const TimetableDraft({
    this.semesterName,
    this.semesterStart,
    this.courses = const [],
    this.sessions = const [],
  });

  factory TimetableDraft.fromParseResult(ParseResult r) => TimetableDraft(
    semesterName: r.semesterName,
    semesterStart: r.semesterStart,
    courses: r.courses,
    sessions: r.sessions,
  );

  final String? semesterName;

  /// Date only (midnight, local). Null when the paste had no attendance dates.
  final DateTime? semesterStart;
  final List<ParsedCourse> courses;
  final List<ParsedSession> sessions;

  /// Same content (order counts), to tell whether anything was edited.
  bool sameAs(TimetableDraft o) =>
      ParseResult(
        semesterName: semesterName,
        semesterStart: semesterStart,
        courses: courses,
        sessions: sessions,
      ) ==
      ParseResult(
        semesterName: o.semesterName,
        semesterStart: o.semesterStart,
        courses: o.courses,
        sessions: o.sessions,
      );

  TimetableDraft copyWith({
    String? semesterName,
    DateTime? semesterStart,
    List<ParsedCourse>? courses,
    List<ParsedSession>? sessions,
  }) => TimetableDraft(
    semesterName: semesterName ?? this.semesterName,
    semesterStart: semesterStart ?? this.semesterStart,
    courses: courses ?? this.courses,
    sessions: sessions ?? this.sessions,
  );
}
