// Reads and writes `course_profiles` (schema 8): one row per class with its
// venue, faculty, syllabus modules and learned words. Plain functions over
// AppDatabase, used by the timetable import, the scanner and the Course
// topics screen.

import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../ingestion/decide/course_match.dart';
import '../../ingestion/decide/keyword_profile.dart' show KeywordProfile;
import '../../ingestion/ingestion_config.dart';
import '../../ingestion/pipeline_config.dart';
import 'syllabus_parser.dart';

/// 'theory', 'lab', 'soft_skill' or 'other' from the VTOP course type
/// ("Theory Only", "Lab Only", "Soft Skill", "Embedded Theory and Lab"...),
/// falling back to the code's last letter.
String componentOf(String? type, String courseCode) {
  final t = (type ?? '').toLowerCase();
  if (t.contains('soft')) return 'soft_skill';
  if (t.contains('lab') && !t.contains('theory')) return 'lab';
  if (t.contains('theory')) return 'theory';
  if (courseCode.endsWith('L')) return 'theory';
  if (courseCode.endsWith('P')) return 'lab';
  return 'other';
}

String _facultyKey(String? f) =>
    (f ?? '').toUpperCase().replaceAll(RegExp('[^A-Z]+'), ' ').trim();

/// Classes whose faculty teaches 2+ of the user's courses. Theory and lab of
/// one course (same base code) count once: the same teacher there says
/// nothing about which of the user's courses a name belongs to.
Set<String> facultyShared(
  Iterable<({String classId, String courseCode, String? faculty})> classes,
) {
  final courses = <String, Set<String>>{}; // faculty -> base codes
  for (final c in classes) {
    final k = _facultyKey(c.faculty);
    if (k.isEmpty) continue;
    final base = c.courseCode.length > 1
        ? c.courseCode.substring(0, c.courseCode.length - 1)
        : c.courseCode;
    (courses[k] ??= {}).add(base);
  }
  return {
    for (final c in classes)
      if ((courses[_facultyKey(c.faculty)]?.length ?? 0) >= 2) c.classId,
  };
}

/// Learned words of a class profile as stored: the heaviest
/// [PipelineConfig.learnedTermsMax], scaled down while the profile has fewer
/// than [IngestionConfig.profileFullItems] items (a small profile is a weak
/// guide, as with the old keyword model).
Map<String, double> learnedFrom(KeywordProfile p) {
  if (p.terms.isEmpty) return const {};
  final cap = (p.n / IngestionConfig.profileFullItems).clamp(0.0, 1.0);
  final top = p.terms.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return {
    for (final e in top.take(PipelineConfig.learnedTermsMax))
      e.key: double.parse((e.value * cap).toStringAsFixed(3)),
  };
}

Map<String, double> _decodeLearned(String json) {
  try {
    return {
      for (final e in (jsonDecode(json) as Map).entries)
        '${e.key}': (e.value as num).toDouble(),
    };
  } catch (_) {
    return const {};
  }
}

/// Rebuilds the profile of every class of [semesterId] after a timetable
/// import. [previous] are the profiles that existed before, by course code:
/// a class whose code is unchanged keeps its syllabus and learned words.
/// Call inside the import's transaction, after the class sections are saved.
Future<void> rebuildCourseProfiles(
  AppDatabase db,
  int semesterId, {
  required DateTime now,
  Map<String, CourseProfile> previous = const {},
}) async {
  final sections = await (db.select(
    db.classSections,
  )..where((c) => c.semesterId.equals(semesterId))).get();
  final courses = {
    for (final c in await (db.select(
      db.courses,
    )..where((c) => c.semesterId.equals(semesterId))).get())
      c.code: c,
  };
  final shared = facultyShared([
    for (final s in sections)
      (classId: s.classId, courseCode: s.courseCode, faculty: s.faculty),
  ]);
  for (final s in sections) {
    final course = courses[s.courseCode];
    final old = previous[s.courseCode];
    await db
        .into(db.courseProfiles)
        .insertOnConflictUpdate(
          CourseProfilesCompanion.insert(
            classId: s.classId,
            courseCode: s.courseCode,
            title: course?.title ?? s.courseCode,
            component: componentOf(course?.type, s.courseCode),
            faculty: Value(s.faculty),
            venue: Value(s.venue),
            facultyShared: Value(shared.contains(s.classId)),
            syllabusRaw: Value(old?.syllabusRaw),
            modules: Value(old?.modules ?? '[]'),
            learnedTerms: Value(old?.learnedTerms ?? '{}'),
            updatedAt: now.toUtc(),
          ),
        );
  }
}

/// Builds the profiles when some class has none (a phone upgraded from
/// schema 7 has no profiles until the timetable is imported again).
Future<void> ensureCourseProfiles(
  AppDatabase db,
  int semesterId, {
  required DateTime now,
}) async {
  final sections = await (db.select(
    db.classSections,
  )..where((c) => c.semesterId.equals(semesterId))).get();
  final have = await profilesByCode(db, semesterId);
  if (sections.every((s) => have.containsKey(s.courseCode))) return;
  await rebuildCourseProfiles(db, semesterId, now: now, previous: have);
}

/// The profile rows of the classes in [semesterId], by course code (read
/// before a re-import replaces the class sections).
Future<Map<String, CourseProfile>> profilesByCode(
  AppDatabase db,
  int semesterId,
) async {
  final q = db.select(db.courseProfiles).join([
    innerJoin(
      db.classSections,
      db.classSections.classId.equalsExp(db.courseProfiles.classId),
    ),
  ])..where(db.classSections.semesterId.equals(semesterId));
  return {
    for (final r in await q.get())
      r.readTable(db.courseProfiles).courseCode: r.readTable(db.courseProfiles),
  };
}

/// Parses [raw] and stores it as the syllabus of [classId]. Returns what was
/// parsed. An empty [raw] clears the syllabus.
Future<ParsedSyllabus> saveSyllabus(
  AppDatabase db,
  String classId,
  String raw, {
  required DateTime now,
}) async {
  final text = raw.trim();
  final parsed = parseSyllabus(text);
  final section = await (db.select(
    db.classSections,
  )..where((c) => c.classId.equals(classId))).getSingleOrNull();
  if (section != null) {
    await ensureCourseProfiles(db, section.semesterId, now: now);
  }
  await (db.update(
    db.courseProfiles,
  )..where((p) => p.classId.equals(classId))).write(
    CourseProfilesCompanion(
      syllabusRaw: Value(text.isEmpty ? null : text),
      modules: Value(encodeModules(parsed.profileModules)),
      updatedAt: Value(now.toUtc()),
    ),
  );
  return parsed;
}

/// Copies the learned words of [classId] into its profile row.
Future<void> writeLearnedTerms(
  AppDatabase db,
  String classId,
  KeywordProfile profile, {
  required DateTime now,
}) => (db.update(db.courseProfiles)..where((p) => p.classId.equals(classId)))
    .write(
      CourseProfilesCompanion(
        learnedTerms: Value(jsonEncode(learnedFrom(profile))),
        updatedAt: Value(now.toUtc()),
      ),
    );

CourseProfileData profileData(CourseProfile row) => CourseProfileData(
  modules: decodeModules(row.modules),
  learned: _decodeLearned(row.learnedTerms),
);

/// Fingerprint (hashed by the caller) of what the sorter reads from a profile, for the scan
/// context hash: saving a syllabus changes it, learning new words does not.
String profileFingerprint(CourseProfile row) =>
    '${row.classId}|${row.venue}|${row.facultyShared}|${row.modules}';
