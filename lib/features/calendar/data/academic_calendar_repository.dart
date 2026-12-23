import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../domain/calendar_day.dart';
import '../domain/day_kind_rules.dart';
import '../domain/derive_periods.dart';

/// Stores an imported academic calendar and the periods derived from it.
class AcademicCalendarRepository {
  AcademicCalendarRepository(this._db);
  final AppDatabase _db;

  /// Marks periods that came from the calendar (null = entered by hand).
  static const originCalendar = 'calendar';

  static DateTime _date(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Replaces everything the calendar contributed for [semesterId], in one
  /// transaction: the day rows, the holiday periods, and the exam periods.
  /// Personal leave (scope personal) is never touched.
  Future<void> replaceSemester(int semesterId, ParsedAcademicCalendar cal) =>
      _db.transaction(() async {
        await _deleteCalendarRows(semesterId);

        // One row per date; a later entry for the same date wins.
        final byDate = {for (final e in cal.days) _date(e.date): e};
        await _db.batch((b) {
          b.insertAll(_db.academicDays, [
            for (final e in byDate.values)
              AcademicDaysCompanion.insert(
                semesterId: semesterId,
                date: _date(e.date),
                kind: e.kind,
                label: Value(e.label),
                examName: Value(e.examName),
              ),
          ]);
        });

        final derived = derivePeriods(byDate.values);
        // An imported exam replaces a period of that name, manual or not.
        for (final p in derived.where((p) => p.isExam)) {
          await (_db.delete(_db.periods)..where(
                (r) =>
                    r.semesterId.equals(semesterId) &
                    r.kind.equals(PeriodKind.exam.name) &
                    r.name.equals(p.name),
              ))
              .go();
        }
        await _db.batch((b) {
          b.insertAll(_db.periods, [
            for (final p in derived)
              PeriodsCompanion.insert(
                semesterId: semesterId,
                kind: p.isExam ? PeriodKind.exam : PeriodKind.holiday,
                name: p.name,
                startDate: p.start,
                endDate: p.end,
                scope: Value(PeriodScope.academic),
                origin: const Value(originCalendar),
              ),
          ]);
        });

        final start = cal.semesterStart, end = cal.semesterEnd;
        if (start != null || end != null) {
          await (_db.update(
            _db.semesters,
          )..where((s) => s.id.equals(semesterId))).write(
            SemestersCompanion(
              startDate: start == null
                  ? const Value.absent()
                  : Value(_date(start)),
              endDate: end == null ? const Value.absent() : Value(_date(end)),
            ),
          );
        }
      });

  /// Has a calendar been imported for [semesterId]?
  Future<bool> hasDays(int semesterId) async {
    final row =
        await (_db.select(_db.academicDays)
              ..where((d) => d.semesterId.equals(semesterId))
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  /// Removes the imported days and the periods they produced.
  Future<void> clearSemester(int semesterId) =>
      _db.transaction(() => _deleteCalendarRows(semesterId));

  Future<void> _deleteCalendarRows(int semesterId) async {
    await (_db.delete(
      _db.academicDays,
    )..where((d) => d.semesterId.equals(semesterId))).go();
    await (_db.delete(_db.periods)..where(
          (p) =>
              p.semesterId.equals(semesterId) & p.origin.equals(originCalendar),
        ))
        .go();
  }

  /// Imported days with `from <= date <= to` (date-only), live.
  Stream<List<AcademicDay>> watchRange(
    int semesterId,
    DateTime from,
    DateTime to,
  ) =>
      (_db.select(_db.academicDays)
            ..where(
              (d) =>
                  d.semesterId.equals(semesterId) &
                  d.date.isBetweenValues(_date(from), _date(to)),
            )
            ..orderBy([(d) => OrderingTerm.asc(d.date)]))
          .watch();

  /// Every imported day of the semester, live.
  Stream<List<AcademicDay>> watchAll(int semesterId) =>
      (_db.select(_db.academicDays)
            ..where((d) => d.semesterId.equals(semesterId))
            ..orderBy([(d) => OrderingTerm.asc(d.date)]))
          .watch();

  /// All periods of the semester (holidays, exams, leave), live.
  Stream<List<Period>> watchPeriods(int semesterId) => (_db.select(
    _db.periods,
  )..where((p) => p.semesterId.equals(semesterId))).watch();

  /// The resolver for the whole semester (imported rows + manual periods).
  Future<DayResolver> loadResolver(int semesterId) async {
    final days = await (_db.select(
      _db.academicDays,
    )..where((d) => d.semesterId.equals(semesterId))).get();
    final periods = await (_db.select(
      _db.periods,
    )..where((p) => p.semesterId.equals(semesterId))).get();
    return buildDayResolver(days, periods);
  }

  Future<DayKind> dayKindOn(int semesterId, DateTime date) async =>
      (await loadResolver(semesterId)).kindOn(date);
}

/// Builds a [DayResolver] from database rows.
DayResolver buildDayResolver(List<AcademicDay> days, List<Period> periods) =>
    DayResolver(
      imported: [
        for (final d in days)
          CalendarDayEntry(
            date: d.date,
            kind: d.kind,
            label: d.label,
            examName: d.examName,
          ),
      ],
      periods: [
        for (final p in periods)
          ManualPeriod(
            kind: p.kind.name,
            name: p.name,
            start: p.startDate,
            end: p.endDate,
            personal: p.scope == PeriodScope.personal,
          ),
      ],
    );
