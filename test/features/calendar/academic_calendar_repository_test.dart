import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/calendar/data/academic_calendar_repository.dart';
import 'package:backbench/features/calendar/domain/calendar_day.dart';
import 'package:backbench/features/settings/data/schedule_changes_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

CalendarDayEntry d(int day, DayKind k, {String? label, String? exam}) =>
    CalendarDayEntry(
      date: DateTime(2027, 1, day),
      kind: k,
      label: label,
      examName: exam,
    );

void main() {
  late AppDatabase db;
  late AcademicCalendarRepository repo;
  late ScheduleChangesRepository changes;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = AcademicCalendarRepository(db);
    changes = ScheduleChangesRepository(db);
    await db
        .into(db.semesters)
        .insert(
          SemestersCompanion.insert(
            name: 'S',
            importedAt: DateTime(2026, 11, 1),
            isActive: const Value(true),
          ),
        );
  });
  tearDown(() => db.close());

  ParsedAcademicCalendar cal() => ParsedAcademicCalendar(
    semesterStart: DateTime(2027, 1, 4),
    semesterEnd: DateTime(2027, 5, 1),
    days: [
      d(13, DayKind.instructional),
      d(14, DayKind.holiday, label: 'Bhogi'),
      d(15, DayKind.holiday, label: 'Pongal'),
      d(18, DayKind.exam, exam: 'CAT1'),
      d(19, DayKind.exam, exam: 'CAT1'),
    ],
  );

  test('replaceSemester writes days, periods and semester dates', () async {
    // A manual CAT1 and personal leave exist beforehand.
    await changes.setExamPeriod(
      1,
      'CAT1',
      DateTime(2027, 2, 1),
      DateTime(2027, 2, 3),
    );
    await changes.addLeave(1, DateTime(2027, 1, 14), DateTime(2027, 1, 14));

    await repo.replaceSemester(1, cal());

    expect((await db.select(db.academicDays).get()).length, 5);
    final periods = await db.select(db.periods).get();
    final cat1 = periods.where((p) => p.name == 'CAT1').single;
    expect(cat1.startDate, DateTime(2027, 1, 18));
    expect(cat1.origin, 'calendar');
    final hol = periods.singleWhere((p) => p.kind == PeriodKind.holiday);
    expect(hol.name, 'Bhogi');
    expect(hol.endDate, DateTime(2027, 1, 15));
    expect(periods.where((p) => p.scope == PeriodScope.personal).length, 1);
    final sem = await db.select(db.semesters).getSingle();
    expect(sem.startDate, DateTime(2027, 1, 4));
    expect(sem.endDate, DateTime(2027, 5, 1));
  });

  test('re-import replaces only calendar rows; clear removes them', () async {
    await changes.addHoliday(
      1,
      DateTime(2027, 3, 1),
      DateTime(2027, 3, 1),
      name: 'Mine',
    );
    await repo.replaceSemester(1, cal());
    await repo.replaceSemester(
      1,
      ParsedAcademicCalendar(days: [d(20, DayKind.holiday, label: 'New')]),
    );
    var periods = await db.select(db.periods).get();
    expect(periods.map((p) => p.name).toSet(), {'Mine', 'New'});
    expect((await db.select(db.academicDays).get()).length, 1);

    await repo.clearSemester(1);
    periods = await db.select(db.periods).get();
    expect(periods.map((p) => p.name), ['Mine']);
    expect(await db.select(db.academicDays).get(), isEmpty);
  });

  test('dayKindOn: imported row, else fallback', () async {
    await repo.replaceSemester(1, cal());
    expect(await repo.dayKindOn(1, DateTime(2027, 1, 14)), DayKind.holiday);
    expect(await repo.dayKindOn(1, DateTime(2027, 1, 18)), DayKind.exam);
    expect(await repo.dayKindOn(1, DateTime(2027, 1, 16)), DayKind.weekend);
    expect(
      await repo.dayKindOn(1, DateTime(2027, 1, 21)),
      DayKind.instructional,
    );
    final r = await repo
        .watchRange(1, DateTime(2027, 1, 14), DateTime(2027, 1, 15))
        .first;
    expect(r.length, 2);
  });
}
