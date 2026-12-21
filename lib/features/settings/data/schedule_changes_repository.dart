import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../ingestion/rules/source_rules.dart' show normalizeFolder;

/// User-entered changes to the timetable that the scanner reads: holidays
/// (R-D2.3), personal leave (R-D2.7) and "cancelled today" (R-D2.6). All of
/// them change the scan context fingerprint, so a rescan re-sorts old photos.
class ScheduleChangesRepository {
  ScheduleChangesRepository(this._db);
  final AppDatabase _db;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Holidays and personal leave of [semesterId], soonest first (live).
  Stream<List<Period>> watchHolidaysAndLeave(int semesterId) =>
      (_db.select(_db.periods)
            ..where(
              (p) =>
                  p.semesterId.equals(semesterId) &
                  (p.kind.equals(PeriodKind.holiday.name) |
                      (p.kind.equals(PeriodKind.pause.name) &
                          p.scope.equals(PeriodScope.personal.name))),
            )
            ..orderBy([(p) => OrderingTerm.asc(p.startDate)]))
          .watch();

  Future<int> addHoliday(
    int semesterId,
    DateTime start,
    DateTime end, {
    String? name,
  }) => _addPeriod(
    semesterId,
    PeriodKind.holiday,
    PeriodScope.academic,
    start,
    end,
    (name == null || name.trim().isEmpty) ? 'Holiday' : name.trim(),
  );

  /// "I'm away" (R-D2.7).
  Future<int> addLeave(
    int semesterId,
    DateTime start,
    DateTime end, {
    String? name,
  }) => _addPeriod(
    semesterId,
    PeriodKind.pause,
    PeriodScope.personal,
    start,
    end,
    (name == null || name.trim().isEmpty) ? 'Away' : name.trim(),
  );

  Future<int> _addPeriod(
    int semesterId,
    PeriodKind kind,
    PeriodScope scope,
    DateTime start,
    DateTime end,
    String name,
  ) => _db
      .into(_db.periods)
      .insert(
        PeriodsCompanion.insert(
          semesterId: semesterId,
          kind: kind,
          name: name,
          startDate: _dateOnly(start),
          endDate: _dateOnly(end),
          scope: Value(scope),
        ),
      );

  // --- Exam dates (M4b) ----------------------------------------------------
  // Stored as periods of kind `exam`. They are part of the scan fingerprint
  // (R-K8), so editing them re-sorts camera photos on the next scan.

  /// The valid exam period names.
  static const examNames = ['CAT1', 'CAT2', 'FAT'];

  Stream<List<Period>> watchExamPeriods(int semesterId) =>
      (_db.select(_db.periods)
            ..where(
              (p) =>
                  p.semesterId.equals(semesterId) &
                  p.kind.equals(PeriodKind.exam.name),
            )
            ..orderBy([(p) => OrderingTerm.asc(p.startDate)]))
          .watch();

  /// Creates or replaces the exam period called [name] (CAT1 / CAT2 / FAT).
  Future<void> setExamPeriod(
    int semesterId,
    String name,
    DateTime start,
    DateTime end,
  ) async {
    if (!examNames.contains(name)) {
      throw ArgumentError.value(name, 'name', 'must be one of $examNames');
    }
    await _db.transaction(() async {
      await deleteExamPeriod(semesterId, name);
      await _addPeriod(
        semesterId,
        PeriodKind.exam,
        PeriodScope.academic,
        start,
        end,
        name,
      );
    });
  }

  Future<void> deleteExamPeriod(int semesterId, String name) =>
      (_db.delete(_db.periods)..where(
            (p) =>
                p.semesterId.equals(semesterId) &
                p.kind.equals(PeriodKind.exam.name) &
                p.name.equals(name),
          ))
          .go();

  Future<void> deletePeriod(int id) =>
      (_db.delete(_db.periods)..where((p) => p.id.equals(id))).go();

  /// Class ids cancelled on [day] (an IST calendar date), live.
  Stream<Set<String>> watchCancelledOn(DateTime day) {
    final d = _dateOnly(day);
    return (_db.select(_db.sessionExceptions)
          ..where((e) => e.date.equals(d) & e.kind.equals('cancelled')))
        .watch()
        .map((rows) => {for (final r in rows) r.classId});
  }

  /// R-D2.6: [classId] does not meet on [day]. Idempotent.
  Future<void> cancel(DateTime day, String classId) async {
    final d = _dateOnly(day);
    final exists =
        await (_db.select(_db.sessionExceptions)..where(
              (e) =>
                  e.date.equals(d) &
                  e.classId.equals(classId) &
                  e.kind.equals('cancelled'),
            ))
            .get();
    if (exists.isNotEmpty) return;
    await _db
        .into(_db.sessionExceptions)
        .insert(SessionExceptionsCompanion.insert(date: d, classId: classId));
  }

  Future<void> undoCancel(DateTime day, String classId) =>
      (_db.delete(_db.sessionExceptions)..where(
            (e) =>
                e.date.equals(_dateOnly(day)) &
                e.classId.equals(classId) &
                e.kind.equals('cancelled'),
          ))
          .go();

  /// Distinct normalized relative paths ("dcim/camera/") of every stored
  /// photo with how many photos each holds, for the R-C6 settings list.
  Future<Map<String, int>> galleryFolders() async {
    final m = _db.mediaItems;
    final count = m.assetId.count();
    final rows =
        await (_db.selectOnly(m)
              ..addColumns([m.relativePath, count])
              ..where(m.relativePath.isNotNull())
              ..groupBy([m.relativePath]))
            .get();
    final out = <String, int>{};
    for (final r in rows) {
      final path = normalizeFolder(r.read(m.relativePath));
      if (path.isEmpty) continue;
      out[path] = (out[path] ?? 0) + r.read(count)!;
    }
    return out;
  }
}
