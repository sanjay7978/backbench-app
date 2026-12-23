import 'dart:io';

import 'package:backbench/app/app.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/app_kv.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/features/ingestion/gallery/photo_manager_source.dart';
import 'package:backbench/features/subjects/syllabus/course_profile_store.dart';
import 'package:backbench/features/subjects/syllabus/syllabus_feed.dart';
import 'package:backbench/features/subjects/syllabus/syllabus_sync.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../ingestion/fake_gallery_source.dart';

class FakeFeed implements SyllabusFeed {
  final Map<String, OnlineSyllabus> online = {};
  final List<Set<String>> asked = [];
  bool offline = false;

  void put(String code, int version, String topic) =>
      online[code] = OnlineSyllabus(
        code,
        version,
        'Module:1 $topic 5 hours\n$topic, Basics\n',
      );

  @override
  Future<List<OnlineSyllabus>> fetch(Set<String> codes) async {
    asked.add(codes);
    if (offline) throw const SocketException('offline');
    return [
      for (final c in codes)
        if (online[c] != null) online[c]!,
    ];
  }
}

void main() {
  setUpAll(tzdata.initializeTimeZones);
  late AppDatabase db;
  late FakeFeed feed;
  late DateTime now;
  late int semester;

  Future<void> import(AppDatabase db) async {
    final paste = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    await TimetableRepository(db, clock: () => now).saveSemester(
      TimetableDraft.fromParseResult(parseVtopTimetable(paste)),
      rawPaste: paste,
    );
  }

  setUp(() {
    now = DateTime.utc(2026, 12, 24, 9);
    feed = FakeFeed();
  });

  group('service', () {
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await import(db);
      semester = (await db.select(db.semesters).getSingle()).id;
    });
    tearDown(() => db.close());

    SyllabusSyncService service({bool off = false}) => SyllabusSyncService(
      feed: off ? null : feed,
      db: db,
      kv: AppKvStore(db),
      now: () => now,
    );
    Future<CourseProfile> profile(String code) async =>
        (await profilesByCode(db, semester))[code]!;

    test('fills the courses that have a syllabus online', () async {
      feed.put('BCSE305L', 1, 'Interrupt Handling');
      expect(await service().syncIfDue(semester), {'BCSE305L'});
      expect(feed.asked.single, hasLength(11));
      final p = await profile('BCSE305L');
      expect(p.syllabusRaw, startsWith('Module:1 Interrupt Handling'));
      expect(p.modules, contains('Interrupt Handling'));
      expect((await profile('BCSE301L')).syllabusRaw, isNull);
    });

    test('once a day; a newer version replaces a downloaded one', () async {
      feed.put('BCSE305L', 1, 'Interrupt Handling');
      await service().syncIfDue(semester);
      feed.put('BCSE305L', 2, 'Watchdog Timer');
      expect(await service().syncIfDue(semester), isEmpty);
      expect(feed.asked, hasLength(1));
      now = now.add(const Duration(hours: 25));
      expect(await service().syncIfDue(semester), {'BCSE305L'});
      expect((await profile('BCSE305L')).modules, contains('Watchdog Timer'));
      // Nothing new the day after: no re-check of the photos.
      now = now.add(const Duration(hours: 25));
      expect(await service().syncIfDue(semester), isEmpty);
    });

    test(
      'a pasted or edited syllabus is never replaced or asked for',
      () async {
        final own = await profile('BCSE305L');
        await saveSyllabus(
          db,
          own.classId,
          'Module:1 Mine 5 hours\nMine\n',
          now: now,
        );
        feed
          ..put('BCSE305L', 1, 'Online')
          ..put('BCSE317L', 1, 'Online');
        expect(await service().syncIfDue(semester), {'BCSE317L'});
        expect(feed.asked.single, isNot(contains('BCSE305L')));
        expect((await profile('BCSE305L')).syllabusRaw, contains('Mine'));

        // Edit the downloaded one: it is the user's own from now on.
        final other = await profile('BCSE317L');
        await saveSyllabus(
          db,
          other.classId,
          'Module:1 Edited 5 hours\nEdited\n',
          now: now,
        );
        feed.put('BCSE317L', 2, 'Newer');
        now = now.add(const Duration(days: 2));
        expect(await service().syncIfDue(semester), isEmpty);
        expect((await profile('BCSE317L')).syllabusRaw, contains('Edited'));
      },
    );

    test('offline: nothing changes, and the next start tries again', () async {
      feed
        ..put('BCSE305L', 1, 'Interrupt Handling')
        ..offline = true;
      expect(await service().syncIfDue(semester), isEmpty);
      feed.offline = false;
      expect(await service().syncIfDue(semester), {'BCSE305L'});
    });

    test('text without topics is not saved', () async {
      feed.online['BCSE305L'] = const OnlineSyllabus('BCSE305L', 1, 'Oops');
      expect(await service().syncIfDue(semester), isEmpty);
      expect((await profile('BCSE305L')).syllabusRaw, isNull);
    });

    test('no backend: no work at all', () async {
      expect(await service(off: true).syncIfDue(semester), isEmpty);
    });
  });

  test('parseSyllabusRows skips rows it cannot read', () {
    final rows = parseSyllabusRows(
      '[{"course_code":"BCSE301L","version":2,"syllabus":"x"},'
      '{"course_code":"BCSE302L"}]',
    );
    expect(rows.map((r) => (r.courseCode, r.version)), [('BCSE301L', 2)]);
  });

  testWidgets('importing a timetable fetches its syllabi right away', (
    t,
  ) async {
    db = AppDatabase(NativeDatabase.memory());
    feed.put('BCSE305L', 1, 'Interrupt Handling');
    Future<void> settle() async {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
    }

    await t.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          gallerySourceProvider.overrideWithValue(FakeGallerySource(const [])),
          syllabusFeedProvider.overrideWithValue(feed),
        ],
        child: const App(),
      ),
    );
    await settle();
    expect(feed.asked, isEmpty); // no timetable yet
    await t.runAsync(() => import(db));
    await settle();
    await settle();
    expect(feed.asked, hasLength(1));
    final raw = await t.runAsync(
      () async => [
        for (final p in await db.select(db.courseProfiles).get())
          if (p.syllabusRaw != null) p.courseCode,
      ],
    );
    expect(raw, ['BCSE305L']);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });
}
