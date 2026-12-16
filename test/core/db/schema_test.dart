import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> addSemester() => db
      .into(db.semesters)
      .insert(
        SemestersCompanion.insert(
          name: 'Fall 2026',
          importedAt: DateTime(2026),
        ),
      );

  Future<void> addClass(int sem, String id) => db
      .into(db.classSections)
      .insert(
        ClassSectionsCompanion.insert(
          classId: id,
          semesterId: sem,
          courseCode: 'BCSE301L',
          slots: ['F1', 'TF1'],
        ),
      );

  test('deleting a class_section nulls media/deadline classId', () async {
    final sem = await addSemester();
    await addClass(sem, 'C1');
    await db
        .into(db.mediaItems)
        .insert(
          MediaItemsCompanion.insert(
            assetId: 'a1',
            source: MediaSource.camera,
            classId: const Value('C1'),
          ),
        );
    await db
        .into(db.deadlines)
        .insert(
          DeadlinesCompanion.insert(
            kind: DeadlineKind.quiz,
            title: 'Quiz 1',
            dueAt: DateTime(2026, 12, 20),
            source: DeadlineSource.manual,
            createdAt: DateTime(2026, 12, 1),
            classId: const Value('C1'),
          ),
        );

    await (db.delete(
      db.classSections,
    )..where((c) => c.classId.equals('C1'))).go();

    final media = await db.select(db.mediaItems).getSingle();
    final deadline = await db.select(db.deadlines).getSingle();
    expect(media.classId, isNull);
    expect(media.status, MediaStatus.inbox); // default
    expect(deadline.classId, isNull);
    expect(deadline.reminders, isEmpty); // default '[]'
  });

  test('deleting a semester cascades', () async {
    final sem = await addSemester();
    await db
        .into(db.courses)
        .insert(
          CoursesCompanion.insert(
            semesterId: sem,
            code: 'BCSE301L',
            title: 'Software Engineering',
          ),
        );
    await addClass(sem, 'C1');
    await db
        .into(db.sessions)
        .insert(
          SessionsCompanion.insert(
            semesterId: sem,
            classId: const Value('C1'),
            courseCode: 'BCSE301L',
            weekday: 1,
            startMin: 480,
            endMin: 530,
            slot: 'F1',
            kind: 'TH',
          ),
        );

    await (db.delete(db.semesters)..where((s) => s.id.equals(sem))).go();

    expect(await db.select(db.courses).get(), isEmpty);
    expect(await db.select(db.classSections).get(), isEmpty);
    expect(await db.select(db.sessions).get(), isEmpty);
  });

  test('FTS5 is available', () async {
    final opts = await db.customSelect('PRAGMA compile_options').get();
    // ignore: avoid_print
    print(opts.map((r) => r.data.values.first).toList());
    await db.customStatement('CREATE VIRTUAL TABLE t USING fts5(x)');
    await db.customStatement("INSERT INTO t(x) VALUES ('hello world')");
    final hit = await db
        .customSelect("SELECT x FROM t WHERE t MATCH 'hello'")
        .get();
    expect(hit, hasLength(1));
  });
}
