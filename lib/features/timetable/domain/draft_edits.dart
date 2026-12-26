// Pure Dart: the changes the review screen makes to a timetable draft.

import '../parser/models.dart';
import '../parser/session_merge.dart';
import 'timetable_draft.dart';
import 'vit_slots.dart';

bool _blank(String? v) {
  final t = v?.trim().toUpperCase();
  return t == null || t.isEmpty || t == 'NIL' || t == 'UNKNOWN';
}

/// Adds [course] with the weekly classes of its slots.
TimetableDraft addCourse(TimetableDraft d, ParsedCourse course) => d.copyWith(
  courses: [...d.courses, course],
  sessions: [...d.sessions, ...sessionsForSlots(course, course.slots)],
);

/// Replaces the course of the same code. Its weekly classes follow: a new slot
/// adds its classes, a removed one takes them away, and a new room goes to the
/// classes that were in the old one. Classes edited by hand are kept.
TimetableDraft updateCourse(TimetableDraft d, ParsedCourse updated) {
  final old = d.courses.firstWhere((c) => c.code == updated.code);
  final removed = old.slots.toSet().difference(updated.slots.toSet());
  final added = updated.slots.where((s) => !old.slots.contains(s));
  final sessions = <ParsedSession>[];
  for (final s in d.sessions) {
    if (s.courseCode != updated.code) {
      sessions.add(s);
      continue;
    }
    // An edited block can carry several names, e.g. "L37+L38".
    final names = s.slot.split('+');
    if (s.slot.isNotEmpty && names.every(removed.contains)) continue;
    final followsRoom = _blank(s.venue) || s.venue == old.venue;
    sessions.add(followsRoom ? withSession(s, venue: updated.venue ?? '') : s);
  }
  return d.copyWith(
    courses: [for (final c in d.courses) c.code == updated.code ? updated : c],
    sessions: [...sessions, ...sessionsForSlots(updated, added)],
  );
}

/// Removes the course and every class of it.
TimetableDraft removeCourse(TimetableDraft d, String code) => d.copyWith(
  courses: [
    for (final c in d.courses)
      if (c.code != code) c,
  ],
  sessions: [
    for (final s in d.sessions)
      if (s.courseCode != code) s,
  ],
);

ParsedSession withSession(
  ParsedSession s, {
  int? weekday,
  String? venue,
  String? courseCode,
}) => ParsedSession(
  weekday: weekday ?? s.weekday,
  startMin: s.startMin,
  endMin: s.endMin,
  slot: s.slot,
  courseCode: courseCode ?? s.courseCode,
  kind: s.kind,
  venue: venue ?? s.venue,
  // The class number belongs to the course.
  classId: courseCode == null || courseCode == s.courseCode ? s.classId : null,
);

/// True when [part] is one of the periods joined into [block]
/// (see mergeAdjacent).
bool isPartOf(ParsedSession part, ParsedSession block) =>
    part.weekday == block.weekday &&
    part.courseCode == block.courseCode &&
    part.kind == block.kind &&
    part.startMin >= block.startMin &&
    part.endMin <= block.endMin;

/// Replaces every period of [block] by [edited]; null removes the block. With
/// unchanged times the periods stay separate, as VTOP lists them.
TimetableDraft replaceBlock(
  TimetableDraft d,
  ParsedSession block,
  ParsedSession? edited,
) {
  final sameTime =
      edited != null &&
      edited.startMin == block.startMin &&
      edited.endMin == block.endMin;
  return d.copyWith(
    sessions: [
      for (final s in d.sessions)
        if (!isPartOf(s, block))
          s
        else if (sameTime)
          withSession(
            s,
            weekday: edited.weekday,
            venue: edited.venue,
            courseCode: edited.courseCode,
          ),
      if (edited != null && !sameTime) edited,
    ],
  );
}

/// Pairs of classes of different courses that are on at the same time. A lab of
/// several periods counts as one class.
List<(ParsedSession, ParsedSession)> overlaps(List<ParsedSession> sessions) {
  final sorted = mergeAdjacent(sessions)..sort(compareSessions);
  return [
    for (var i = 0; i < sorted.length; i++)
      for (var j = i + 1; j < sorted.length; j++)
        if (sorted[i].weekday == sorted[j].weekday &&
            sorted[i].courseCode != sorted[j].courseCode &&
            sorted[j].startMin < sorted[i].endMin)
          (sorted[i], sorted[j]),
  ];
}

/// Fills in what an incomplete import lacks from the [saved] courses. Title,
/// type and school belong to the course code; the teacher is only taken over
/// for a class in the same slots.
TimetableDraft fillFromSaved(TimetableDraft d, List<ParsedCourse> saved) {
  final byCode = {for (final c in saved) c.code: c};
  return d.copyWith(
    courses: [
      for (final c in d.courses)
        if (byCode[c.code] case final old?)
          ParsedCourse(
            code: c.code,
            title: _blank(c.title) ? old.title : c.title,
            type: c.type ?? old.type,
            classId: c.classId,
            slots: c.slots,
            venue: c.venue,
            faculty: _blank(c.faculty) && _sameSet(c.slots, old.slots)
                ? old.faculty
                : c.faculty,
            school: c.school ?? old.school,
          )
        else
          c,
    ],
  );
}

bool _sameSet(List<String> a, List<String> b) =>
    a.isNotEmpty && a.toSet().containsAll(b) && b.toSet().containsAll(a);
