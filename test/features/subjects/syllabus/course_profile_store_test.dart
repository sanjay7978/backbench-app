// P3 section 1: course profiles built on timetable import and re-import.
import 'dart:convert';
import 'dart:io';

import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/decide/keyword_profile.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:backbench/features/subjects/syllabus/course_profile_store.dart';
import 'package:backbench/features/subjects/syllabus/syllabus_parser.dart';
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
  final now = DateTime.utc(2026, 12, 20);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TimetableRepository(db, clock: () => now);
    paste = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    draft = TimetableDraft.fromParseResult(parseVtopTimetable(paste));
  });
  tearDown(() => db.close());

  Future<Map<String, CourseProfile>> byCode() async => {
    for (final p in await db.select(db.courseProfiles).get()) p.courseCode: p,
  };

  test('import builds one profile per class', () async {
    await repo.saveSemester(draft, rawPaste: paste);
    final p = await byCode();
    expect(p, hasLength(11));
    final se = p['BCSE301L']!;
    expect(se.title, 'Software Engineering');
    expect(se.component, 'theory');
    expect(se.faculty, 'ARAVIN S M');
    expect(se.venue, 'SJT603');
    expect(se.syllabusRaw, isNull);
    expect(se.modules, '[]');
    expect(se.learnedTerms, '{}');
    expect(p['BCSE301P']!.component, 'lab');
    expect(p['BSTS302P']!.component, 'soft_skill');
    // Theory and lab of one course by one teacher do not make a shared name.
    expect(p.values.every((x) => !x.facultyShared), isTrue);
  });

  test('a faculty teaching two different courses is shared', () async {
    final courses = [
      for (final c in draft.courses)
        if (c.code == 'BCSE305L' || c.code == 'BCSE317L')
          ParsedCourse(
            code: c.code,
            title: c.title,
            type: c.type,
            classId: c.classId,
            slots: c.slots,
            venue: c.venue,
            faculty: 'SAME TEACHER',
            school: c.school,
          )
        else
          c,
    ];
    await repo.saveSemester(draft.copyWith(courses: courses), rawPaste: paste);
    final p = await byCode();
    expect(
      {
        for (final e in p.entries)
          if (e.value.facultyShared) e.key,
      },
      {'BCSE305L', 'BCSE317L'},
    );
  });

  test('re-import keeps the syllabus of an unchanged course code', () async {
    await repo.saveSemester(draft, rawPaste: paste);
    final id = (await byCode())['BCSE305L']!.classId;
    final text = File('test/fixtures/syllabus_synthetic/sample_theory.txt')
        .readAsStringSync();
    final parsed = await saveSyllabus(db, id, text, now: now);
    expect(parsed.modules, hasLength(4));
    await writeLearnedTerms(
      db,
      id,
      buildProfile(['FLANGE FLANGE', 'FLANGE']),
      now: now,
    );

    // Same course codes, new venue: venue refreshes, syllabus stays.
    final moved = [
      for (final c in draft.courses)
        c.code == 'BCSE305L'
            ? ParsedCourse(
                code: c.code,
                title: c.title,
                type: c.type,
                classId: c.classId,
                slots: c.slots,
                venue: 'SJT999',
                faculty: c.faculty,
                school: c.school,
              )
            : c,
    ];
    await repo.saveSemester(draft.copyWith(courses: moved), rawPaste: paste);
    var p = (await byCode())['BCSE305L']!;
    expect(p.venue, 'SJT999');
    expect(p.syllabusRaw, text.trim());
    expect(decodeModules(p.modules), hasLength(4));
    expect(jsonDecode(p.learnedTerms), contains('FLANGE'));

    // The course code of that class changes: the profile starts empty.
    final renamed = [
      for (final c in draft.courses)
        c.code == 'BCSE305L'
            ? ParsedCourse(
                code: 'BCSE399L',
                title: c.title,
                type: c.type,
                classId: c.classId,
                slots: c.slots,
                venue: c.venue,
                faculty: c.faculty,
                school: c.school,
              )
            : c,
    ];
    await repo.saveSemester(draft.copyWith(courses: renamed), rawPaste: paste);
    p = (await byCode())['BCSE399L']!;
    expect(p.syllabusRaw, isNull);
    expect(p.modules, '[]');
  });

  test('a class dropped by a re-import loses its profile', () async {
    await repo.saveSemester(draft, rawPaste: paste);
    await repo.saveSemester(
      draft.copyWith(
        courses: [
          for (final c in draft.courses)
            if (c.code != 'BCSE301L') c,
        ],
        sessions: [
          for (final s in draft.sessions)
            if (s.courseCode != 'BCSE301L') s,
        ],
      ),
      rawPaste: paste,
    );
    final p = await byCode();
    expect(p, hasLength(10));
    expect(p.containsKey('BCSE301L'), isFalse);
  });

  test('saving an empty text clears the syllabus', () async {
    await repo.saveSemester(draft, rawPaste: paste);
    final id = (await byCode())['BCSE305L']!.classId;
    await saveSyllabus(db, id, 'Module:1 Intro\n3 hours\nA, B, C', now: now);
    expect((await byCode())['BCSE305L']!.modules, isNot('[]'));
    final cleared = await saveSyllabus(db, id, '  ', now: now);
    expect(cleared.isEmpty, isTrue);
    final p = (await byCode())['BCSE305L']!;
    expect(p.syllabusRaw, isNull);
    expect(p.modules, '[]');
  });

  test(
    'ensureCourseProfiles builds them for a phone upgraded from v7',
    () async {
      await repo.saveSemester(draft, rawPaste: paste);
      await db.delete(db.courseProfiles).go();
      final sem = (await db.select(db.semesters).getSingle()).id;
      await ensureCourseProfiles(db, sem, now: now);
      expect(await byCode(), hasLength(11));
    },
  );

  test(
    'learned terms are copied from the keyword profile after a refresh',
    () async {
      await repo.saveSemester(draft, rawPaste: paste);
      final id = (await byCode())['BCSE305L']!.classId;
      // Five user-filed items teach the class a word.
      final ing = IngestionRepository(db, clock: () => now);
      for (var i = 0; i < 5; i++) {
        await ing.upsertMedia(
          MediaItemsCompanion.insert(
            assetId: 'm$i',
            source: MediaSource.screenshot,
            status: const Value(MediaStatus.user),
            classId: Value(id),
            textNorm: const Value('FLANGE GASKET'),
          ),
        );
      }
      await ing.refreshKeywordProfiles([id]);
      final terms =
          jsonDecode((await byCode())['BCSE305L']!.learnedTerms) as Map;
      expect(terms.keys, containsAll(['FLANGE', 'GASKET']));
    },
  );

  group('pure helpers', () {
    test('componentOf', () {
      expect(componentOf('Theory Only', 'ABCD101L'), 'theory');
      expect(componentOf('Lab Only', 'ABCD101P'), 'lab');
      expect(componentOf('Soft Skill', 'ABCD101P'), 'soft_skill');
      expect(componentOf('Embedded Theory and Lab', 'ABCD101L'), 'theory');
      expect(componentOf(null, 'ABCD101P'), 'lab');
      expect(componentOf(null, 'ABCD101E'), 'other');
    });

    test('learnedFrom keeps the top 60 and scales small profiles', () {
      final big = KeywordProfile({
        for (var i = 0; i < 100; i++) 'W$i': 100.0 - i,
      }, 5);
      final out = learnedFrom(big);
      expect(out, hasLength(60));
      expect(out['W0'], 100);
      expect(out.containsKey('W99'), isFalse);
      final small = learnedFrom(const KeywordProfile({'AB': 2}, 1));
      expect(small['AB'], closeTo(0.4, 1e-9)); // n = 1 of 5 items
    });
  });
}
