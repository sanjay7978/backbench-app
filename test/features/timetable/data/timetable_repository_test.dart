import 'dart:io';

import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/models.dart';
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

  group('photos and deadlines stay with their course', () {
    late String classId;
    setUp(() async {
      await repo.saveSemester(draft, rawPaste: paste);
      classId = draft.courses.firstWhere((c) => c.code == 'BCSE301L').classId!;
      await db
          .into(db.mediaItems)
          .insert(
            MediaItemsCompanion.insert(
              assetId: 'a1',
              source: MediaSource.camera,
              classId: Value(classId),
              suggestedClassId: Value(classId),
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
      await db
          .into(db.classKeywords)
          .insert(
            ClassKeywordsCompanion.insert(
              classId: classId,
              term: 'agile',
              weight: 1,
              nItems: 3,
            ),
          );
      await (db.update(db.courseProfiles)
            ..where((p) => p.classId.equals(classId)))
          .write(const CourseProfilesCompanion(syllabusRaw: Value('Module 1')));
      await db
          .into(db.periods)
          .insert(
            PeriodsCompanion.insert(
              semesterId: 1,
              kind: PeriodKind.exam,
              name: 'CAT1',
              startDate: DateTime(2026, 12, 23),
              endDate: DateTime(2026, 12, 29),
            ),
          );
    });

    Future<void> expectFiledUnder(String id) async {
      final photo = await db.select(db.mediaItems).getSingle();
      expect(photo.classId, id);
      expect(photo.suggestedClassId, id);
      expect((await db.select(db.deadlines).getSingle()).classId, id);
      expect((await db.select(db.classKeywords).getSingle()).classId, id);
      final profile = await (db.select(
        db.courseProfiles,
      )..where((p) => p.classId.equals(id))).getSingle();
      expect(profile.syllabusRaw, 'Module 1');
      expect(await db.select(db.periods).get(), hasLength(1));
      expect(await repo.filedUnder([id]), (photos: 1, deadlines: 1));
    }

    TimetableDraft withoutIds(TimetableDraft d) => TimetableDraft(
      courses: [
        for (final c in d.courses)
          ParsedCourse(code: c.code, title: c.title, slots: c.slots),
      ],
      sessions: [
        for (final s in d.sessions)
          ParsedSession(
            weekday: s.weekday,
            startMin: s.startMin,
            endMin: s.endMin,
            slot: s.slot,
            courseCode: s.courseCode,
            kind: s.kind,
            venue: s.venue,
          ),
      ],
    );

    test(
      'after an edit, which keeps the pasted text and import date',
      () async {
        final before = await db.select(db.semesters).getSingle();
        final active = (await repo.loadActive())!;
        final edited = active.toDraft();
        await repo.saveSemester(
          edited.copyWith(sessions: edited.sessions.sublist(1)),
          rawPaste: null,
          target: ImportTarget.activeSemester,
        );
        await expectFiledUnder(classId);
        expect((await db.select(db.sessions).get()), hasLength(28));
        expect(await db.select(db.semesters).getSingle(), before);
      },
    );

    test('an unchanged edit saves exactly what was there', () async {
      final active = (await repo.loadActive())!;
      await repo.saveSemester(
        active.toDraft(),
        rawPaste: null,
        target: ImportTarget.activeSemester,
      );
      final again = (await repo.loadActive())!;
      // As text: the slot lists are equal but not the same objects.
      expect('${again.classSections}', '${active.classSections}');
      expect(again.courses, active.courses);
      expect(again.toDraft().sameAs(active.toDraft()), isTrue);
    });

    test('after an import without class numbers, name or dates', () async {
      await repo.saveSemester(
        withoutIds(draft),
        rawPaste: 'grid',
        target: ImportTarget.activeSemester,
      );
      await expectFiledUnder(classId);
      final sem = await db.select(db.semesters).getSingle();
      expect(sem.name, 'Winter Semester 2026-27');
      expect(sem.startDate, DateTime(2026, 11, 2));
      expect(await counts(), [1, 11, 11, 29]);
    });

    test('when the class number changes', () async {
      final next = draft.copyWith(
        courses: [
          for (final c in draft.courses)
            c.classId == classId
                ? ParsedCourse(
                    code: c.code,
                    title: c.title,
                    slots: c.slots,
                    classId: 'VL2026270599999',
                  )
                : c,
        ],
      );
      await repo.saveSemester(next, rawPaste: paste);
      await expectFiledUnder('VL2026270599999');
      expect(await counts(), [1, 11, 11, 29]);
      final linked = await db.select(db.sessions).get();
      expect(linked.where((s) => s.classId == classId), isEmpty);
    });

    test('a new unnamed semester leaves the old one alone', () async {
      for (final name in ['Current semester', 'Current semester 2']) {
        await repo.saveSemester(
          withoutIds(draft),
          rawPaste: 'grid',
          target: ImportTarget.newSemester,
        );
        expect((await repo.loadActive())!.semester.name, name);
      }
      expect(await counts(), [3, 33, 33, 87]);
      await expectFiledUnder(classId);
    });
  });
}
