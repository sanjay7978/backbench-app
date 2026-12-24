import 'dart:io';

import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/deadlines/data/deadlines_repository.dart';
import 'package:backbench/features/deadlines/data/suggestion_service.dart';
import 'package:backbench/features/deadlines/domain/nl_deadline_parser.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:backbench/features/timetable/domain/schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  late AppDatabase db;
  late DeadlinesRepository repo;
  late SuggestionService service;
  late String classId;
  // "Now": Wed 16 Dec 2026, 10:00 IST.
  final now = DateTime.utc(2026, 12, 16, 4, 30);
  // IST noon of a given day, as the UTC instant the DB stores.
  DateTime istNoon(int day) => DateTime.utc(2026, 12, day, 6, 30);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = DeadlinesRepository(db);
    service = SuggestionService(
      db,
      repo,
      classSlots: () => const [],
      examDates: () => const ExamDates(),
      clock: () => now,
    );
    final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    await TimetableRepository(db).saveSemester(
      TimetableDraft.fromParseResult(parseVtopTimetable(raw)),
      rawPaste: raw,
    );
    classId = (await db.select(db.classSections).get())
        .firstWhere((c) => c.courseCode == 'BCSE318L')
        .classId;
  });
  tearDown(() => db.close());

  Future<MediaItem> addMedia(
    String id,
    String? text, {
    required DateTime takenAt,
    String? cls,
    MediaStatus status = MediaStatus.auto,
    List<String> tags = const ['has_date'],
  }) async {
    await db
        .into(db.mediaItems)
        .insert(
          MediaItemsCompanion.insert(
            assetId: id,
            source: MediaSource.screenshot,
            status: Value(status),
            ocrText: Value(text),
            takenAt: Value(takenAt),
            classId: Value(cls),
            tags: Value(tags),
          ),
        );
    return (db.select(
      db.mediaItems,
    )..where((m) => m.assetId.equals(id))).getSingle();
  }

  test('future date: suggested with kind, day and title', () async {
    final m = await addMedia(
      'a',
      'Quiz 2 on 20 Dec',
      takenAt: istNoon(14),
      cls: classId,
    );
    final s = await service.forMedia(m);
    expect(s, hasLength(1));
    expect(s.single.kind, DeadlineKind.quiz);
    expect(s.single.date, DateTime(2026, 12, 20));
    expect(s.single.title, 'Quiz 2 on 20 Dec');
    expect(s.single.assetId, 'a');
    expect(s.single.classId, classId);
  });

  test(
    'Inbox screenshot: subject taken from the course title in the text',
    () async {
      final r = parseVtopTimetable(
        File('test/fixtures/timetables/vtop_sample_anon.txt')
            .readAsStringSync(),
      );
      final withSlots = SuggestionService(
        db,
        repo,
        classSlots: () =>
            buildClassSlots(sessions: r.sessions, courses: r.courses),
        examDates: () => const ExamDates(),
        clock: () => now,
      );
      final m = await addMedia(
        'inbox1',
        'Data privacy quiz 1 on 23rd dec',
        takenAt: istNoon(16),
        status: MediaStatus.inbox,
      );
      final s = (await withSlots.forMedia(m)).single;
      expect(s.classId, classId);
      expect(s.date, DateTime(2026, 12, 23));
    },
  );

  test('R-L4: a date before today is not suggested', () async {
    final m = await addMedia('a', 'Quiz 2 on 10 Dec', takenAt: istNoon(5));
    expect(await service.forMedia(m), isEmpty);
  });

  test('R-L3: "tomorrow" resolves against the photo time, not now', () async {
    // Taken 15 Dec: tomorrow = 16 Dec = today, still suggested.
    final fresh = await addMedia('a', 'Quiz tomorrow', takenAt: istNoon(15));
    final s = await service.forMedia(fresh);
    expect(s.single.date, DateTime(2026, 12, 16));
    // Taken 10 Dec: tomorrow = 11 Dec, already past.
    final old = await addMedia('b', 'Quiz tomorrow', takenAt: istNoon(10));
    expect(await service.forMedia(old), isEmpty);
  });

  test('R-L6: dismissed suggestions stay hidden', () async {
    final m = await addMedia('a', 'Quiz 2 on 20 Dec', takenAt: istNoon(14));
    final s = (await service.forMedia(m)).single;
    await repo.dismissSuggestion('a', s.date, s.kind);
    expect(await service.forMedia(m), isEmpty);
  });

  test(
    'R-L7: an existing deadline is not suggested; the photo is linked',
    () async {
      final m = await addMedia(
        'a',
        'Quiz 2 on 20 Dec',
        takenAt: istNoon(14),
        cls: classId,
      );
      final id = await repo.add(
        DeadlineDraft(
          classId: classId,
          kind: DeadlineKind.quiz,
          title: 'Quiz 2',
          dueAt: DateTime(2026, 12, 20),
        ),
      );
      expect(await service.forMedia(m), isEmpty);
      expect(await repo.watchMedia(id).first, ['a']);
    },
  );

  test('no OCR text: nothing', () async {
    final m = await addMedia('a', null, takenAt: istNoon(14));
    expect(await service.forMedia(m), isEmpty);
  });

  test('forClasses: only filed has_date items, newest first', () async {
    await addMedia(
      'old',
      'Quiz 1 on 19 Dec',
      takenAt: istNoon(10),
      cls: classId,
    );
    await addMedia('new', 'DA due 25 Dec', takenAt: istNoon(14), cls: classId);
    await addMedia(
      'nodate',
      'Quiz on 21 Dec',
      takenAt: istNoon(15),
      cls: classId,
      tags: const [],
    );
    await addMedia(
      'gone',
      'Quiz on 22 Dec',
      takenAt: istNoon(15),
      cls: classId,
      status: MediaStatus.ignored,
    );
    await addMedia('other', 'Quiz on 23 Dec', takenAt: istNoon(15), cls: null);
    final s = await service.forClasses({classId});
    expect([for (final x in s) x.assetId], ['new', 'old']);
    expect(await service.forClasses({}), isEmpty);
  });
}
