import 'dart:io';

import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late TimetableRepository repo;
  late String paste;
  late TimetableDraft draft;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TimetableRepository(db);
    paste = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    draft = TimetableDraft.fromParseResult(parseVtopTimetable(paste));
  });
  tearDown(() => db.close());

  Future<List<int>> counts() async => [
    (await db.select(db.semesters).get()).length,
    (await db.select(db.courses).get()).length,
    (await db.select(db.classSections).get()).length,
    (await db.select(db.sessions).get()).length,
  ];

  test('save sample', () async {
    await repo.saveSemester(draft, rawPaste: paste);
    expect(await counts(), [1, 11, 11, 29]);
    final sem = await db.select(db.semesters).getSingle();
    expect(sem.name, 'Winter Semester 2026-27');
    expect(sem.isActive, isTrue);
    expect(sem.rawPaste, paste);
    expect(sem.startDate, DateTime(2026, 11, 2));
    final monday = await repo.sessionsForWeekday(1);
    expect(monday, isNotEmpty);
    expect(
      monday.map((s) => s.startMin),
      orderedEquals([...monday.map((s) => s.startMin)]..sort()),
    );
    expect(monday.every((s) => s.classId != null), isTrue);
    final active = await repo.watchActiveTimetable().first;
    expect(active!.sessions.length, 29);
  });

  test('re-save is idempotent', () async {
    await repo.saveSemester(draft, rawPaste: paste);
    final before = (await db.select(db.classSections).get())
        .map((c) => c.classId)
        .toSet();
    await repo.saveSemester(draft, rawPaste: paste);
    final after = (await db.select(db.classSections).get())
        .map((c) => c.classId)
        .toSet();
    expect(after, before);
    expect(await counts(), [1, 11, 11, 29]);
  });

  test('removing a course keeps media/deadlines with null classId', () async {
    await repo.saveSemester(draft, rawPaste: paste);
    final classId = draft.courses
        .firstWhere((c) => c.code == 'BCSE301L')
        .classId!;
    await db
        .into(db.mediaItems)
        .insert(
          MediaItemsCompanion.insert(
            assetId: 'a1',
            source: MediaSource.values.first,
            classId: Value(classId),
          ),
        );
    await db
        .into(db.deadlines)
        .insert(
          DeadlinesCompanion.insert(
            classId: Value(classId),
            kind: DeadlineKind.values.first,
            title: 'Quiz',
            dueAt: DateTime(2026, 12, 20),
            source: DeadlineSource.values.first,
            createdAt: DateTime(2026, 12, 1),
          ),
        );
    final trimmed = draft.copyWith(
      courses: draft.courses.where((c) => c.code != 'BCSE301L').toList(),
      sessions: draft.sessions
          .where((s) => s.courseCode != 'BCSE301L')
          .toList(),
    );
    await repo.saveSemester(trimmed, rawPaste: paste);
    expect((await db.select(db.mediaItems).getSingle()).classId, isNull);
    expect((await db.select(db.deadlines).getSingle()).classId, isNull);
    final c = await counts();
    expect(c.sublist(0, 3), [1, 10, 10]);
    expect(
      c[3],
      draft.sessions.where((s) => s.courseCode != 'BCSE301L').length,
    );
  });

  test('second semester name flips isActive', () async {
    await repo.saveSemester(draft, rawPaste: paste);
    await repo.saveSemester(
      const TimetableDraft(semesterName: 'Fall Semester 2027-28'),
      rawPaste: 'x',
    );
    final sems = await db.select(db.semesters).get();
    expect(sems.length, 2);
    expect(sems.where((s) => s.isActive).single.name, 'Fall Semester 2027-28');
    expect(await repo.sessionsForWeekday(1), isEmpty);
  });

  test('null semester name falls back', () async {
    await repo.saveSemester(const TimetableDraft(), rawPaste: '');
    expect(
      (await db.select(db.semesters).getSingle()).name,
      'Current semester',
    );
  });
}
