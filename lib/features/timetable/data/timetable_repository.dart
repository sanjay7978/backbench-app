import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../subjects/syllabus/course_profile_store.dart';
import '../domain/schedule.dart';
import '../domain/timetable_draft.dart';
import '../parser/models.dart';

/// Everything about the active semester, in one object for the UI.
class ActiveTimetable {
  const ActiveTimetable({
    required this.semester,
    required this.courses,
    required this.classSections,
    required this.sessions,
  });
  final Semester semester;
  final List<Course> courses;
  final List<ClassSection> classSections;
  final List<SessionRow> sessions;

  /// Display-ready class blocks (adjacent lab periods merged), used by Home
  /// and by the gallery scanner's time matching.
  List<ClassSlot> classSlots() =>
      buildClassSlots(sessions: parsedSessions, courses: parsedCourses);

  /// Everything as the review screen edits it.
  TimetableDraft toDraft() => TimetableDraft(
    semesterName: semester.name,
    semesterStart: semester.startDate,
    courses: parsedCourses,
    sessions: parsedSessions,
  );

  List<ParsedCourse> get parsedCourses {
    // Faculty lives on the class section; the course row has the title.
    final sectionByCode = {for (final c in classSections) c.courseCode: c};
    return [
      for (final c in courses)
        ParsedCourse(
          code: c.code,
          title: c.title,
          type: c.type,
          classId: sectionByCode[c.code]?.classId,
          slots: sectionByCode[c.code]?.slots ?? const [],
          venue: sectionByCode[c.code]?.venue,
          faculty: sectionByCode[c.code]?.faculty,
          school: sectionByCode[c.code]?.school,
        ),
    ];
  }

  List<ParsedSession> get parsedSessions => [
    for (final s in sessions)
      ParsedSession(
        weekday: s.weekday,
        startMin: s.startMin,
        endMin: s.endMin,
        slot: s.slot,
        courseCode: s.courseCode,
        kind: s.kind,
        venue: s.venue ?? '',
        classId: s.classId,
      ),
  ];
}

/// Where an import goes when its semester name can't decide it.
enum ImportTarget {
  /// The semester with the import's name, or a new one of that name.
  byName,

  /// The active semester, whatever the import calls itself.
  activeSemester,

  /// A new semester, even if the default name is taken.
  newSemester,
}

class TimetableRepository {
  TimetableRepository(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  static const fallbackName = 'Current semester';

  /// Saves (replaces) a semester from [draft]. Returns the semester id.
  ///
  /// [rawPaste] is the text it was read from; null for an edit, which keeps
  /// the stored text. Photos and deadlines stay with their course as long as
  /// the course code is still there, also when its class number changed or is
  /// missing in the import.
  Future<int> saveSemester(
    TimetableDraft draft, {
    required String? rawPaste,
    ImportTarget target = ImportTarget.byName,
  }) {
    // transaction(): all steps commit together or not at all.
    return _db.transaction(() async {
      // 1. Find or create the semester, make it the only active one.
      final semesters = await _db.select(_db.semesters).get();
      final active = semesters.where((s) => s.isActive).firstOrNull;
      var name = draft.semesterName ?? fallbackName;
      if (target == ImportTarget.newSemester) {
        final taken = {for (final s in semesters) s.name};
        final base = name;
        for (var n = 2; taken.contains(name); n++) {
          name = '$base $n';
        }
      }
      final existing = target == ImportTarget.activeSemester && active != null
          ? active
          : semesters.where((s) => s.name == name).firstOrNull;
      await (_db.update(_db.semesters))
          .write(const SemestersCompanion(isActive: Value(false)));
      final int semesterId;
      final companion = SemestersCompanion(
        name: Value(existing?.name ?? name),
        importedAt: rawPaste == null && existing != null
            ? const Value.absent()
            : Value(_now()),
        isActive: const Value(true),
        rawPaste: rawPaste == null ? const Value.absent() : Value(rawPaste),
        // An import without dates must not forget the known start.
        startDate: Value(draft.semesterStart ?? existing?.startDate),
      );
      if (existing == null) {
        semesterId = await _db.into(_db.semesters).insert(companion);
      } else {
        semesterId = existing.id;
        await (_db.update(
          _db.semesters,
        )..where((s) => s.id.equals(semesterId))).write(companion);
      }

      // The class number each course has now, by course code.
      final savedIds = {
        for (final c in await (_db.select(
          _db.classSections,
        )..where((c) => c.semesterId.equals(semesterId))).get())
          c.courseCode: c.classId,
      };

      // Courses without a class id keep their saved one, else get a stable
      // local one. It includes the
      // semester id so two semesters can never share (and steal) a class row.
      // De-duplicate by code (the table's primary key is semester + code).
      final byCode = <String, _Resolved>{};
      for (final c in draft.courses) {
        final id =
            c.classId ?? savedIds[c.code] ?? 'LOCAL-$semesterId-${c.code}';
        byCode[c.code] = _Resolved(c, id);
      }
      final classIds = {for (final r in byCode.values) r.classId};

      // Course profiles of the old import, by course code: a re-import keeps
      // the syllabus of a course whose code is unchanged.
      final previousProfiles = await profilesByCode(_db, semesterId);

      // Sessions go first: the old rows are replaced wholesale.
      await (_db.delete(
        _db.sessions,
      )..where((s) => s.semesterId.equals(semesterId))).go();

      // 2. Upsert courses and class sections (class id keeps its identity).
      for (final r in byCode.values) {
        await _db
            .into(_db.courses)
            .insertOnConflictUpdate(
              CoursesCompanion.insert(
                semesterId: semesterId,
                code: r.course.code,
                title: r.course.title,
                type: Value(r.course.type),
              ),
            );
        await _db
            .into(_db.classSections)
            .insertOnConflictUpdate(
              ClassSectionsCompanion.insert(
                classId: r.classId,
                semesterId: semesterId,
                courseCode: r.course.code,
                slots: r.course.slots,
                venue: Value(r.course.venue),
                faculty: Value(r.course.faculty),
                school: Value(r.course.school),
              ),
            );
      }

      // A course whose class number changed (e.g. a local one replaced by
      // VTOP's) takes its photos, deadlines and learned words along.
      for (final r in byCode.values) {
        final old = savedIds[r.course.code];
        if (old != null && old != r.classId && !classIds.contains(old)) {
          await _moveClass(old, r.classId);
        }
      }

      // 3. Drop class sections that are no longer present. Media/deadlines
      // referencing them fall back to NULL via the schema's FK rules.
      await (_db.delete(_db.classSections)..where(
            (c) =>
                c.semesterId.equals(semesterId) & c.classId.isNotIn(classIds),
          ))
          .go();

      // 5. Courses with no class section left.
      await (_db.delete(_db.courses)..where(
            (c) =>
                c.semesterId.equals(semesterId) & c.code.isNotIn(byCode.keys),
          ))
          .go();

      // Course profiles (venue, faculty, syllabus) for every class.
      await rebuildCourseProfiles(
        _db,
        semesterId,
        now: _now(),
        previous: previousProfiles,
      );

      // 4. Insert the new sessions.
      for (final s in draft.sessions) {
        await _db
            .into(_db.sessions)
            .insert(
              SessionsCompanion.insert(
                semesterId: semesterId,
                classId: Value(byCode[s.courseCode]?.classId ?? s.classId),
                courseCode: s.courseCode,
                weekday: s.weekday,
                startMin: s.startMin,
                endMin: s.endMin,
                slot: s.slot,
                kind: s.kind,
                venue: Value(s.venue),
              ),
            );
      }
      return semesterId;
    });
  }

  /// Points everything filed under class [from] to class [to].
  Future<void> _moveClass(String from, String to) async {
    Future<void> move(TableInfo table, List<String> columns) async {
      for (final column in columns) {
        // OR REPLACE: a link the new class already has is not an error.
        await _db.customUpdate(
          'UPDATE OR REPLACE ${table.actualTableName} '
          'SET $column = ? WHERE $column = ?',
          variables: [Variable(to), Variable(from)],
          updates: {table},
        );
      }
    }

    await move(_db.mediaItems, [
      'class_id',
      'suggested_class_id',
      'second_suggested_class_id',
    ]);
    await move(_db.photoEvidence, ['top_class_id', 'second_class_id']);
    await move(_db.mediaLinks, ['class_id']);
    await move(_db.slotOverrides, ['class_id']);
    await move(_db.sessionExceptions, ['class_id']);
    await move(_db.deadlines, ['class_id']);
    await move(_db.classKeywords, ['class_id']);
    await move(_db.assignmentEvents, ['from_class_id', 'to_class_id']);
  }

  /// How many photos and deadlines are filed under [classIds].
  Future<({int photos, int deadlines})> filedUnder(
    Iterable<String> classIds,
  ) async {
    final photos = _db.mediaItems.assetId.count();
    final deadlines = _db.deadlines.id.count();
    final p =
        await (_db.selectOnly(_db.mediaItems)
              ..addColumns([photos])
              ..where(_db.mediaItems.classId.isIn(classIds)))
            .getSingle();
    final d =
        await (_db.selectOnly(_db.deadlines)
              ..addColumns([deadlines])
              ..where(_db.deadlines.classId.isIn(classIds)))
            .getSingle();
    return (photos: p.read(photos)!, deadlines: d.read(deadlines)!);
  }

  /// Emits the active timetable now and again after any change to the
  /// semesters, courses, class sections or sessions tables (so later edits
  /// of a single course or session also refresh the UI).
  Stream<ActiveTimetable?> watchActiveTimetable() async* {
    // async* + yield: a generator that produces a stream of values.
    yield await _loadActive();
    final changes = _db.tableUpdates(
      TableUpdateQuery.onAllTables([
        _db.semesters,
        _db.courses,
        _db.classSections,
        _db.sessions,
      ]),
    );
    await for (final _ in changes) {
      yield await _loadActive();
    }
  }

  /// One-shot read of the active timetable (null if none imported).
  Future<ActiveTimetable?> loadActive() => _loadActive();

  Future<ActiveTimetable?> _loadActive() async {
    final sem = await (_db.select(
      _db.semesters,
    )..where((s) => s.isActive.equals(true))).getSingleOrNull();
    if (sem == null) return null;
    return ActiveTimetable(
      semester: sem,
      courses: await (_db.select(
        _db.courses,
      )..where((c) => c.semesterId.equals(sem.id))).get(),
      classSections: await (_db.select(
        _db.classSections,
      )..where((c) => c.semesterId.equals(sem.id))).get(),
      sessions:
          await (_db.select(_db.sessions)
                ..where((s) => s.semesterId.equals(sem.id))
                ..orderBy([(s) => OrderingTerm.asc(s.startMin)]))
              .get(),
    );
  }

  /// Sessions of the active semester on [weekday] (1 = Mon .. 7 = Sun).
  Future<List<SessionRow>> sessionsForWeekday(int weekday) {
    final q =
        _db.select(_db.sessions).join([
            innerJoin(
              _db.semesters,
              _db.semesters.id.equalsExp(_db.sessions.semesterId),
            ),
          ])
          ..where(
            _db.semesters.isActive.equals(true) &
                _db.sessions.weekday.equals(weekday),
          )
          ..orderBy([OrderingTerm.asc(_db.sessions.startMin)]);
    return q.map((row) => row.readTable(_db.sessions)).get();
  }
}

class _Resolved {
  _Resolved(this.course, this.classId);
  final ParsedCourse course;
  final String classId;
}
