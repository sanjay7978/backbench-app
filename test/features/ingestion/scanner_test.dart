import 'dart:convert';
import 'dart:io';

import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/app_kv.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/content/content_analyzer.dart';
import 'package:backbench/features/ingestion/gallery/gallery_source.dart';
import 'package:backbench/features/ingestion/ingestion_config.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:backbench/features/ingestion/model/gallery_asset.dart';
import 'package:backbench/features/ingestion/scanner.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:backbench/features/ingestion/scene/scene_classifier.dart';
import 'package:backbench/features/subjects/syllabus/course_profile_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'fake_content_analyzer.dart';
import 'fake_gallery_source.dart';

void main() {
  late AppDatabase db;
  late IngestionRepository repo;
  late TimetableRepository timetable;
  late FakeGallerySource gallery;
  late Scanner scanner;
  late String bcse305l;
  late String otherClass;

  setUpAll(tzdata.initializeTimeZones);

  // IST wall time -> UTC instant. 2026-12-14 is a Monday.
  DateTime istAt(int month, int day, int h, int m, [int s = 0]) =>
      DateTime.fromMillisecondsSinceEpoch(
        tz.TZDateTime(
          tz.getLocation('Asia/Kolkata'),
          2026,
          month,
          day,
          h,
          m,
          s,
        ).millisecondsSinceEpoch,
        isUtc: true,
      );

  final edited = DateTime.utc(2026, 12, 1);

  GalleryAsset asset(
    String id,
    String path,
    DateTime t, {
    int w = 3000,
    int h = 4000,
    String? mime,
    bool video = false,
    DateTime? modified,
  }) => GalleryAsset(
    id: id,
    createdAt: t,
    width: w,
    height: h,
    relativePath: path,
    title: '$id.jpg',
    mimeType: mime,
    isVideo: video,
    modifiedAt: modified ?? edited,
  );

  GalleryAsset camera(String id, DateTime t) => asset(id, 'DCIM/Camera/', t);

  GalleryAsset screenshot(String id, DateTime t) =>
      asset(id, 'Pictures/Screenshots/', t, w: 1080, h: 2400);

  late GalleryAsset inside, near, shot, old;

  setUp(() async {
    final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    final draft = TimetableDraft.fromParseResult(parseVtopTimetable(raw));
    db = AppDatabase(NativeDatabase.memory());
    timetable = TimetableRepository(db);
    await timetable.saveSemester(draft, rawPaste: raw); // starts 2026-11-02
    final sections = await db.select(db.classSections).get();
    bcse305l = sections.firstWhere((c) => c.courseCode == 'BCSE305L').classId;
    otherClass = sections.firstWhere((c) => c.courseCode != 'BCSE305L').classId;

    inside = camera('inside', istAt(12, 14, 8, 20));
    near = camera('near', istAt(12, 14, 7, 52));
    shot = screenshot('shot', istAt(12, 15, 22, 0));
    old = camera(
      'old',
      DateTime.utc(2027, 7, 1, 3),
    ); // after semester end + 30 d

    gallery = FakeGallerySource([inside, near, shot, old]);
    repo = IngestionRepository(db);
    scanner = Scanner(
      gallery: gallery,
      db: db,
      repo: repo,
      timetable: timetable,
      clock: () => DateTime.utc(2026, 12, 16, 6),
    );
  });
  tearDown(() => db.close());

  Future<ScanProgress> run(Stream<ScanProgress> s) => s.last;
  Future<List<MediaItem>> rows() => db.select(db.mediaItems).get();
  Future<Map<String, MediaItem>> byId() async => {
    for (final r in await rows()) r.assetId: r,
  };
  Future<List<AssignmentEvent>> events([String? id]) async =>
      (await db.select(db.assignmentEvents).get())
          .where((e) => id == null || e.assetId == id)
          .toList();

  group('phase 1 (metadata, R-O1)', () {
    test(
      'suggests (never auto-files), parks screenshots, stores excluded',
      () async {
        final done = await run(scanner.fullScan());
        expect(done.phase, ScanPhase.done);
        // 'near' (early grace, no text) has P(study) < 0.35: ignored (restorable).
        expect((done.autoFiled, done.inbox, done.pending), (0, 1, 1));

        final m = await byId();
        expect(m.keys.toSet(), {'inside', 'near', 'shot', 'old'});
        // Time alone never files: class-time photos wait in the Inbox.
        expect(m['inside']!.status, MediaStatus.inbox);
        expect(m['inside']!.classId, isNull);
        expect(m['inside']!.suggestedClassId, bcse305l);
        expect(m['inside']!.secondSuggestedClassId, isNull);
        // assign_confidence = top P(course) (time prior only here).
        expect(m['inside']!.assignConfidence, greaterThan(0.5));
        expect(m['inside']!.assignSource, AssignSource.time);
        expect(m['inside']!.pipelineVersion, IngestionConfig.pipelineVersion);
        expect(m['inside']!.modifiedAt, edited);
        expect(m['near']!.status, MediaStatus.ignored);
        expect(m['shot']!.status, MediaStatus.pending);
        expect(m['shot']!.isScreenshot, isTrue);
        // R-C4: stored as a small `excluded` row tagged with the rule.
        expect(m['old']!.status, MediaStatus.excluded);
        expect(m['old']!.tags, ['R-C4']);
        expect(m['old']!.source, MediaSource.camera);
        expect(m['old']!.modifiedAt, edited);
        expect(m['old']!.pipelineVersion, IngestionConfig.pipelineVersion);
        // Hard excludes get an evidence row too (bucket `excluded`).
        final ev = (await repo.evidenceOf('old'))!;
        expect(ev.bucket, 'excluded');
        expect(ev.source, 'camera');
        expect(ev.pipelineVersion, IngestionConfig.pipelineVersion);
        expect(ev.pStudy, isNull);
      },
    );

    test('assign_debug lists the rules and time candidates', () async {
      await run(scanner.fullScan());
      final dbg = jsonDecode(
        (await byId())['inside']!.assignDebug!,
      ) as Map<String, dynamic>;
      expect(dbg['rules'], containsAll(['R-B2', 'R-D1']));
      final time = dbg['time'] as List;
      expect(time.single['classId'], bcse305l);
      expect(time.single['zone'], 'core');
      expect(dbg['quality'], isNotNull); // added by phase 2
    });

    test('overlap (R-D3) records both candidates, split by A3', () async {
      // 08:55 Monday: late grace of A1 (ends 08:50) and early grace of F1.
      gallery.assets.add(camera('overlap', istAt(12, 14, 8, 55)));
      await run(scanner.fullScan());
      final r = (await byId())['overlap']!;
      // A3: at the gap midpoint the time score is ~0.3, too weak for an
      // unread photo to reach the Inbox (it used to be 0.8 / 0.6), so it is
      // ignored and carries no suggestion. The candidates are still logged.
      expect(r.status, MediaStatus.ignored);
      final dbg = jsonDecode(r.assignDebug!) as Map<String, dynamic>;
      expect(dbg['rules'], contains('R-D3'));
      final time = dbg['time'] as List;
      expect(time, hasLength(2));
      expect(time[0]['score'], closeTo(0.35, 1e-9));
      expect(time[1]['score'], closeTo(0.30, 1e-9));
    });

    test('content-only sources and no-candidate photos are pending', () async {
      final t = istAt(12, 14, 8, 20); // inside class time, but no time trust
      gallery.assets.addAll([
        asset(
          'wa',
          'Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Images/',
          t,
        ),
        asset('dl', 'Download/', t),
        asset('tg', 'Telegram/Telegram Images/', t),
        asset('misc', 'Pictures/Random/', t),
        camera('sat', istAt(12, 19, 10, 0)), // Saturday: no class (R-D4)
      ]);
      await run(scanner.fullScan());
      final m = await byId();
      for (final id in ['wa', 'dl', 'tg', 'misc', 'sat']) {
        expect(m[id]!.status, MediaStatus.pending, reason: id);
        expect(m[id]!.suggestedClassId, isNull, reason: id);
      }
      expect(m['wa']!.source, MediaSource.whatsapp);
      expect(m['dl']!.source, MediaSource.download);
      expect(m['tg']!.source, MediaSource.otherChat);
      expect(m['misc']!.source, MediaSource.other);
      expect(jsonDecode(m['sat']!.assignDebug!)['rules'], contains('R-D4'));
    });

    test('excluded rows carry their rule: never-scan, tiny, video', () async {
      final t = istAt(12, 14, 8, 20);
      gallery.assets.addAll([
        asset('insta', 'Pictures/Instagram/', t),
        asset('hidden', 'Pictures/.thumbnails/', t),
        asset('tiny', 'DCIM/Camera/', t, w: 200, h: 200),
        asset('vid', 'DCIM/Camera/', t, video: true),
      ]);
      await run(scanner.fullScan());
      final m = await byId();
      expect(m['insta']!.status, MediaStatus.excluded);
      expect(m['insta']!.tags, ['R-C6']);
      expect(m['hidden']!.tags, ['R-C6']);
      expect(m['tiny']!.tags, ['R-C3']);
      expect(m['vid']!.tags, ['R-C1']);
      expect(m['insta']!.suggestedClassId, isNull);
    });

    test('pause periods exclude camera photos, not screenshots', () async {
      final sem = await db.select(db.semesters).getSingle();
      await db
          .into(db.periods)
          .insert(
            PeriodsCompanion.insert(
              semesterId: sem.id,
              kind: PeriodKind.pause,
              name: 'Holiday',
              startDate: DateTime(2026, 12, 14),
              endDate: DateTime(2026, 12, 15),
            ),
          );
      await run(scanner.fullScan());
      final m = await byId();
      expect(m['inside']!.status, MediaStatus.excluded);
      expect(m['inside']!.tags, ['R-C5']);
      expect(m['shot']!.status, MediaStatus.pending);
    });

    test('R-K8 exam periods exclude camera photos, not screenshots', () async {
      final sem = await db.select(db.semesters).getSingle();
      await db
          .into(db.periods)
          .insert(
            PeriodsCompanion.insert(
              semesterId: sem.id,
              kind: PeriodKind.exam,
              name: 'CAT1',
              startDate: DateTime(2026, 12, 14),
              endDate: DateTime(2026, 12, 15),
            ),
          );
      await run(scanner.fullScan());
      final m = await byId();
      expect(m['inside']!.status, MediaStatus.excluded);
      expect(m['inside']!.tags, ['R-K8']);
      expect(m['shot']!.status, MediaStatus.pending);
    });

    test(
      'editing exam dates changes the scan context (re-sort once)',
      () async {
        await run(scanner.fullScan());
        expect((await byId())['inside']!.status, isNot(MediaStatus.excluded));
        final sem = await db.select(db.semesters).getSingle();
        await db
            .into(db.periods)
            .insert(
              PeriodsCompanion.insert(
                semesterId: sem.id,
                kind: PeriodKind.exam,
                name: 'CAT1',
                startDate: DateTime(2026, 12, 14),
                endDate: DateTime(2026, 12, 15),
              ),
            );
        await run(scanner.incrementalScan());
        expect((await byId())['inside']!.tags, ['R-K8']);
      },
    );

    test('Found N is known before phase 2 starts', () async {
      final all = await scanner.fullScan().toList();
      final firstQuality = all.firstWhere((p) => p.phase == ScanPhase.quality);
      expect(firstQuality.inbox, 2); // inside + near
      expect(firstQuality.processed, 0);
      expect(all.last.phase, ScanPhase.done);
      expect(all.last.total, 4); // assets read in phase 1
    });

    test('progress is reported per page', () async {
      final s = Scanner(
        gallery: gallery,
        db: db,
        repo: repo,
        timetable: timetable,
        clock: () => DateTime.utc(2026, 12, 16, 6),
        pageSize: 2,
      );
      final all = await s.fullScan().toList();
      expect(all.first.phase, ScanPhase.counting);
      expect(all.where((p) => p.phase == ScanPhase.scanning).last.processed, 4);
      expect(all.last.phase, ScanPhase.done);
    });
  });

  group('R-C7 and R-00', () {
    test(
      'unchanged assets are skipped, an edited one is re-evaluated',
      () async {
        await run(scanner.fullScan());
        // Tamper with the stored guess. A skipped row keeps the tampering.
        Future<void> setGuess(String? v) =>
            (db.update(db.mediaItems)..where((m) => m.assetId.equals('inside')))
                .write(MediaItemsCompanion(suggestedClassId: Value(v)));
        await setGuess(otherClass);
        await run(scanner.fullScan());
        expect((await byId())['inside']!.suggestedClassId, otherClass);

        // The gallery reports a new modified time (cropped): re-evaluate.
        gallery.touch('inside', DateTime.utc(2026, 12, 15));
        await run(scanner.fullScan());
        final r = (await byId())['inside']!;
        expect(r.suggestedClassId, bcse305l);
        expect(r.modifiedAt, DateTime.utc(2026, 12, 15));
        // R-A2: still matched by the taken time, not the edit time.
        expect(r.status, MediaStatus.inbox);
      },
    );

    test('a rescan changes nothing and logs no new events', () async {
      await run(scanner.fullScan());
      final before = (await events()).length;
      expect(before, greaterThan(0));
      final snapshot = await rows();
      await run(scanner.fullScan());
      expect((await events()).length, before);
      expect((await rows()).length, snapshot.length);
    });

    test('an edit that changes nothing is not logged either', () async {
      await run(scanner.fullScan());
      final before = (await events()).length;
      gallery.touch('inside', DateTime.utc(2026, 12, 15));
      await run(scanner.fullScan());
      expect((await events()).length, before);
    });

    test('user rows are untouched across rescan and version bump', () async {
      await run(scanner.fullScan());
      await (db.update(
        db.mediaItems,
      )..where((m) => m.assetId.equals('inside'))).write(
        MediaItemsCompanion(
          classId: Value(otherClass),
          suggestedClassId: const Value(null),
          status: const Value(MediaStatus.auto),
          userCorrected: const Value(true),
          lastSeenAt: Value(DateTime.utc(2020)),
        ),
      );
      // A `user`-status row without the flag is protected too.
      await (db.update(db.mediaItems)..where((m) => m.assetId.equals('near')))
          .write(const MediaItemsCompanion(status: Value(MediaStatus.user)));
      await run(scanner.fullScan());
      // Version bump: every row looks like it came from older rules.
      await db
          .update(db.mediaItems)
          .write(const MediaItemsCompanion(pipelineVersion: Value(3)));
      await AppKvStore(db).setString(kvPipelineVersion, '3');
      expect(await scanner.sortingRulesStale(), isTrue);
      await run(scanner.fullScan());

      final m = await byId();
      expect(m['inside']!.classId, otherClass);
      expect(m['inside']!.status, MediaStatus.auto);
      expect(m['inside']!.userCorrected, isTrue);
      expect(m['inside']!.suggestedClassId, isNull);
      // Only lastSeenAt moves.
      expect(m['inside']!.lastSeenAt, isNot(DateTime.utc(2020)));
      expect(m['inside']!.pipelineVersion, 4 - 1);
      expect(m['near']!.status, MediaStatus.user);
      expect(m['near']!.pipelineVersion, 4 - 1);

      // The repository also protects them directly.
      await repo.upsertMedia(
        MediaItemsCompanion.insert(
          assetId: 'inside',
          source: MediaSource.camera,
          classId: const Value(null),
          status: const Value(MediaStatus.inbox),
        ),
      );
      final r2 = (await byId())['inside']!;
      expect((r2.classId, r2.status), (otherClass, MediaStatus.auto));
    });
  });

  group('phase 2 (quality, R-E)', () {
    test('verdicts: tags only (blurry, dark), never ignored by quality', () async {
      final t = istAt(12, 14, 8, 20);
      gallery.assets.addAll([
        camera('flat', t.add(const Duration(seconds: 1))),
        camera('dark', t.add(const Duration(seconds: 2))),
        camera('soft', t.add(const Duration(seconds: 3))),
      ]);
      gallery.thumbs
        ..['flat'] = flatPng(128)
        ..['dark'] = checkerPng(0, 40)
        ..['soft'] = checkerPng(127, 129);
      await run(scanner.fullScan());
      final m = await byId();
      // v12: blurry / dark camera photos are tagged and still read + sorted.
      expect(m['flat']!.tags, contains('blurry'));
      expect(m['dark']!.tags, contains('dark'));
      for (final id in ['flat', 'dark', 'soft']) {
        expect(m[id]!.tags, isNot(contains('R-E1')), reason: id);
        expect(m[id]!.tags, isNot(contains('R-E3')), reason: id);
      }
      // (identical-looking test images may be marked duplicates of each other)
      expect(m['soft']!.status, isNot(MediaStatus.ignored));
      expect(m['soft']!.tags, contains('blurry'));
      expect(m['soft']!.blurScore, inInclusiveRange(40, 100));
      expect(m['inside']!.status, MediaStatus.inbox);
      expect(m['inside']!.tags, isEmpty);
      expect(m['inside']!.blurScore, greaterThan(IngestionConfig.blurSoft));
      expect(m['inside']!.phash, hasLength(16));
      expect(m['flat']!.classId, isNull);
      // Excluded rows are never fetched.
      expect(m['old']!.blurScore, isNull);
      expect(gallery.thumbBatches.expand((b) => b), isNot(contains('old')));

      final ev = (await events('flat')).firstWhere(
        (e) => (jsonDecode(e.signalsJson!) as Map)['stage'] == 'quality',
      );
      expect(ev.source, AssignSource.rule);
      final sig = jsonDecode(ev.signalsJson!) as Map<String, dynamic>;
      expect(sig['blurry'], isTrue);
      expect(sig['pipeline'], IngestionConfig.pipelineVersion);
      expect(sig['blur'], 0.0);
    });

    test(
      'batches of 25, newest first; an unchanged rescan fetches none',
      () async {
        for (var i = 0; i < 60; i++) {
          gallery.assets.add(
            camera('x$i', istAt(12, 14, 8, 10).add(Duration(seconds: i))),
          );
        }
        await run(scanner.fullScan());
        final sizes = gallery.thumbBatches.map((b) => b.length).toList();
        // 60 + inside + near + shot = 63 rows (old is excluded).
        expect(sizes, [25, 25, 13]);
        // Newest first: the first id of the first batch is the newest photo.
        final all = await byId();
        final newestId = all.values
            .where((r) => r.status != MediaStatus.excluded)
            .reduce((a, b) => a.takenAt!.isAfter(b.takenAt!) ? a : b)
            .assetId;
        expect(gallery.thumbBatches.first.first, newestId);
        expect(
          all.values.where((r) => r.status == MediaStatus.excluded).length,
          1,
        );

        gallery.thumbBatches.clear();
        await run(scanner.fullScan());
        expect(gallery.thumbBatches, isEmpty);
      },
    );

    test('is resumable: only rows without a score are processed', () async {
      await run(scanner.fullScan());
      await (db.update(db.mediaItems)..where((m) => m.assetId.equals('shot')))
          .write(const MediaItemsCompanion(blurScore: Value(null)));
      await (db.update(db.mediaItems)..where((m) => m.assetId.equals('inside')))
          .write(const MediaItemsCompanion(blurScore: Value(-1)));
      expect(
        await repo.assetIdsNeedingQuality(IngestionConfig.pipelineVersion),
        ['shot'],
      );
      await run(scanner.fullScan());
      final m = await byId();
      expect(m['shot']!.blurScore, isNotNull);
      expect(m['inside']!.blurScore, -1); // untouched
    });

    test('cancelling mid-pass keeps finished batches', () async {
      for (var i = 0; i < 70; i++) {
        gallery.assets.add(
          camera('x$i', istAt(12, 14, 8, 10).add(Duration(seconds: i))),
        );
      }
      var quality = 0;
      await for (final p in scanner.fullScan()) {
        if (p.phase == ScanPhase.quality && ++quality == 3) break; // cancel
      }
      final left = await repo.assetIdsNeedingQuality(
        IngestionConfig.pipelineVersion,
      );
      expect(left, isNotEmpty);
      expect(left.length, lessThan(70));
      await run(scanner.fullScan());
      expect(
        await repo.assetIdsNeedingQuality(IngestionConfig.pipelineVersion),
        isEmpty,
      );
      // The interrupted run left the duplicate check pending; it is done now.
      expect(await AppKvStore(db).getString(kvDupCheckPending), '0');
    });

    test(
      'blurry flag and quality numbers survive a timetable-driven re-score',
      () async {
        gallery.assets.add(camera('soft', istAt(12, 14, 8, 21)));
        gallery.thumbs['soft'] = checkerPng(127, 129);
        await run(scanner.fullScan());
        // A new pause period changes the context: all rows are re-evaluated.
        final sem = await db.select(db.semesters).getSingle();
        await db
            .into(db.periods)
            .insert(
              PeriodsCompanion.insert(
                semesterId: sem.id,
                kind: PeriodKind.pause,
                name: 'Leave',
                startDate: DateTime(2026, 12, 30),
                endDate: DateTime(2026, 12, 31),
              ),
            );
        gallery.thumbBatches.clear();
        await run(scanner.fullScan());
        final r = (await byId())['soft']!;
        expect(r.tags, contains('blurry'));
        expect(r.blurScore, isNotNull);
        expect(jsonDecode(r.assignDebug!)['quality'], isNotNull);
        expect(gallery.thumbBatches, isEmpty); // pixels unchanged: no refetch
      },
    );
  });

  group('duplicates (R-E4, R-E5)', () {
    test('burst: one primary, the copy points at it', () async {
      final t = istAt(12, 14, 8, 30);
      gallery.assets.addAll([
        camera('a', t),
        camera('b', t.add(const Duration(seconds: 5))),
      ]);
      gallery.thumbs
        ..['a'] = sharpPng(1)
        ..['b'] = sharpPng(1);
      await run(scanner.fullScan());
      final m = await byId();
      final dupes = m.values.where((r) => r.status == MediaStatus.duplicate);
      expect(dupes, hasLength(1));
      final copy = dupes.single;
      final primary = m[copy.duplicateOf]!;
      expect({copy.assetId, primary.assetId}, {'a', 'b'});
      expect(copy.tags, contains('R-E4'));
      expect(primary.status, MediaStatus.inbox); // primary keeps its status
      expect(primary.duplicateOf, isNull);
      // The copy's evidence row says `duplicate` (the primary keeps its own).
      expect((await repo.evidenceOf(copy.assetId))!.bucket, 'duplicate');
      expect(
        (await repo.evidenceOf(primary.assetId))!.bucket,
        isNot('duplicate'),
      );
      final ev = (await events(copy.assetId)).last;
      expect(jsonDecode(ev.signalsJson!)['rules'], ['R-E4']);
    });

    test('the sharper photo is the primary', () async {
      final t = istAt(12, 14, 8, 30);
      gallery.assets.addAll([
        camera('soft', t),
        camera('crisp', t.add(const Duration(seconds: 5))),
      ]);
      // Same picture, different sharpness: hash distance stays small when
      // the checker has the same phase.
      gallery.thumbs
        ..['soft'] = checkerPng(100, 140)
        ..['crisp'] = checkerPng(0, 255);
      await run(scanner.fullScan());
      final m = await byId();
      expect(m['soft']!.status, MediaStatus.duplicate);
      expect(m['soft']!.duplicateOf, 'crisp');
      expect(m['crisp']!.status, MediaStatus.inbox);
    });

    test('far apart in time is not a duplicate', () async {
      gallery.assets.addAll([
        camera('a', istAt(12, 14, 8, 30)),
        camera('b', istAt(12, 14, 9, 30)),
      ]);
      gallery.thumbs
        ..['a'] = sharpPng(1)
        ..['b'] = sharpPng(1);
      await run(scanner.fullScan());
      expect(
        (await rows()).where((r) => r.status == MediaStatus.duplicate),
        isEmpty,
      );
    });

    test('camera original wins over a WhatsApp copy (R-E5)', () async {
      gallery.assets.addAll([
        // The copy arrives later and is sharper on paper; camera still wins.
        asset(
          'wa',
          'Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Images/',
          istAt(12, 15, 20, 0),
        ),
        camera('cam', istAt(12, 14, 8, 30)),
      ]);
      gallery.thumbs
        ..['wa'] = sharpPng(7)
        ..['cam'] = sharpPng(7);
      await run(scanner.fullScan());
      final m = await byId();
      expect(m['wa']!.status, MediaStatus.duplicate);
      expect(m['wa']!.duplicateOf, 'cam');
      expect(m['wa']!.tags, contains('R-E5'));
      expect(m['cam']!.status, MediaStatus.inbox);
    });

    test('a later scan links new photos to existing primaries', () async {
      await run(scanner.fullScan());
      gallery.thumbs['inside'] = sharpPng(5);
      // Re-score "inside" with that picture, then add its twin.
      await (db.update(db.mediaItems)..where((m) => m.assetId.equals('inside')))
          .write(const MediaItemsCompanion(blurScore: Value(null)));
      gallery.assets.add(camera('twin', istAt(12, 14, 8, 22)));
      gallery.thumbs['twin'] = sharpPng(5);
      await run(scanner.fullScan());
      final m = await byId();
      final statuses = {m['inside']!.status, m['twin']!.status};
      expect(statuses, {MediaStatus.inbox, MediaStatus.duplicate});
    });

    test('a user-filed photo is never demoted to a duplicate (R-00)', () async {
      final t = istAt(12, 14, 8, 30);
      gallery.assets.addAll([camera('a', t), camera('b', t)]);
      gallery.thumbs
        ..['a'] = sharpPng(3)
        ..['b'] = sharpPng(3);
      await run(scanner.fullScan());
      // Whichever became the copy, the other is the primary; now the user
      // files the copy's twin and a new scan must keep the user's photo.
      final m = await byId();
      final copyId = m.values
          .firstWhere((r) => r.status == MediaStatus.duplicate)
          .assetId;
      final primaryId = m[copyId]!.duplicateOf!;
      // User takes the *copy* row out of the duplicate state by filing it.
      await (db.update(
        db.mediaItems,
      )..where((x) => x.assetId.equals(copyId))).write(
        MediaItemsCompanion(
          status: const Value(MediaStatus.auto),
          classId: Value(otherClass),
          duplicateOf: const Value(null),
          userCorrected: const Value(true),
        ),
      );
      await db
          .update(db.mediaItems)
          .write(const MediaItemsCompanion(blurScore: Value(null)));
      await run(scanner.fullScan());
      final after = await byId();
      expect(after[copyId]!.status, MediaStatus.auto);
      expect(after[copyId]!.classId, otherClass);
      // The scan-made row is the one that gets demoted.
      expect(after[primaryId]!.status, MediaStatus.duplicate);
      expect(after[primaryId]!.duplicateOf, copyId);
    });

    test('deleting the primary frees its copies for re-evaluation', () async {
      final t = istAt(12, 14, 8, 30);
      gallery.assets.addAll([camera('a', t), camera('b', t)]);
      gallery.thumbs
        ..['a'] = sharpPng(3)
        ..['b'] = sharpPng(3);
      await run(scanner.fullScan());
      final m = await byId();
      final copyId = m.values
          .firstWhere((r) => r.status == MediaStatus.duplicate)
          .assetId;
      final primaryId = m[copyId]!.duplicateOf!;
      gallery.assets.removeWhere((a) => a.id == primaryId);
      expect(await scanner.cleanup(), 1);
      final freed = (await byId())[copyId]!;
      expect(freed.status, MediaStatus.pending);
      expect(freed.duplicateOf, isNull);
      await run(scanner.fullScan());
      expect((await byId())[copyId]!.status, MediaStatus.inbox);
    });
  });

  group('re-runs (section N)', () {
    test('pipeline bump re-scores every non-user row', () async {
      await run(scanner.fullScan());
      final eventsBefore = (await events()).length;
      // Rows from older rules, with a wrong decision and no quality.
      await db
          .update(db.mediaItems)
          .write(
            const MediaItemsCompanion(
              pipelineVersion: Value(3),
              blurScore: Value(null),
            ),
          );
      await (db.update(db.mediaItems)..where((m) => m.assetId.equals('inside')))
          .write(MediaItemsCompanion(suggestedClassId: Value(otherClass)));
      await (db.update(db.mediaItems)..where((m) => m.assetId.equals('old')))
          .write(const MediaItemsCompanion(status: Value(MediaStatus.inbox)));
      await AppKvStore(db).setString(kvPipelineVersion, '3');
      expect(await scanner.sortingRulesStale(), isTrue);
      gallery.thumbBatches.clear();
      await run(scanner.fullScan());
      await scanner.markSortingRulesCurrent();
      expect(await scanner.sortingRulesStale(), isFalse);

      final m = await byId();
      expect(m['inside']!.suggestedClassId, bcse305l);
      expect(m['old']!.status, MediaStatus.excluded);
      for (final r in m.values) {
        expect(
          r.pipelineVersion,
          IngestionConfig.pipelineVersion,
          reason: r.assetId,
        );
      }
      // Quality was recomputed for the surviving rows.
      expect(m['inside']!.blurScore, isNotNull);
      expect(gallery.thumbBatches, isNotEmpty);
      // Two rows changed their decision (inside, old); 'near' is reset to the
      // Inbox by phase 1 and ignored again by phase 4: two more events.
      final fresh = (await events()).length - eventsBefore;
      expect(fresh, 4);
    });

    test('legacy sorting_rules_version=2 counts as stale', () async {
      final kv = AppKvStore(db);
      await kv.setString(kvLegacySortingRulesVersion, '2');
      expect(await scanner.sortingRulesStale(), isTrue);
      await scanner.markSortingRulesCurrent();
      expect(
        await kv.getString(kvPipelineVersion),
        '${IngestionConfig.pipelineVersion}',
      );
      expect(await scanner.sortingRulesStale(), isFalse);
    });

    test(
      'timetable re-import: photos of a removed class go to the Inbox',
      () async {
        await run(scanner.fullScan());
        // Pretend an older scan had filed one by time.
        await (db.update(
          db.mediaItems,
        )..where((m) => m.assetId.equals('inside'))).write(
          MediaItemsCompanion(
            status: const Value(MediaStatus.auto),
            classId: Value(bcse305l),
            suggestedClassId: const Value(null),
          ),
        );
        // The new timetable no longer has that class (sessions cascade away).
        await (db.delete(
          db.classSections,
        )..where((c) => c.classId.equals(bcse305l))).go();
        // Incremental scans notice the changed timetable and re-evaluate.
        final done = await run(scanner.incrementalScan());
        expect(done.phase, ScanPhase.done);

        final m = await byId();
        expect(m['inside']!.status, MediaStatus.inbox);
        expect(m['inside']!.classId, isNull);
        expect(m['inside']!.suggestedClassId, isNull);
        // 'near' was ignored (P(study) < 0.35) before the re-import, so it
        // has nothing to rescue and waits like any content-only photo.
        expect(m['near']!.status, MediaStatus.pending);
        final dbg =
            jsonDecode(m['inside']!.assignDebug!) as Map<String, dynamic>;
        expect(dbg['rules'], contains('N-reimport'));
        final ev = (await events('inside')).last;
        expect(ev.fromClassId, isNull); // the FK already cleared it
        expect(jsonDecode(ev.signalsJson!)['previousStatus'], 'auto');
      },
    );

    test(
      'timetable re-import: a replacement class is suggested again',
      () async {
        await run(scanner.fullScan());
        await (db.update(db.mediaItems)
              ..where((m) => m.assetId.equals('inside')))
            .write(MediaItemsCompanion(suggestedClassId: Value(otherClass)));
        final sem = await db.select(db.semesters).getSingle();
        await db
            .into(db.periods)
            .insert(
              PeriodsCompanion.insert(
                semesterId: sem.id,
                kind: PeriodKind.pause,
                name: 'Leave',
                startDate: DateTime(2026, 12, 30),
                endDate: DateTime(2026, 12, 31),
              ),
            );
        await run(scanner.incrementalScan());
        expect((await byId())['inside']!.suggestedClassId, bcse305l);
      },
    );

    test('incremental without a previous scan does a full scan', () async {
      final done = await run(scanner.incrementalScan());
      expect(done.processed, 4);
      expect((await rows()).length, 4);
    });
  });

  group('events (section Q)', () {
    test(
      'every decision is logged with signals_json and the version',
      () async {
        await run(scanner.fullScan());
        final evs = await events();
        // One metadata event per stored row, plus quality notes (none here).
        expect(evs.map((e) => e.assetId).toSet(), {
          'inside',
          'near',
          'shot',
          'old',
        });
        for (final e in evs) {
          final sig = jsonDecode(e.signalsJson!) as Map<String, dynamic>;
          expect(sig['pipeline'], IngestionConfig.pipelineVersion);
          expect(sig['source'], isNotNull);
          expect(sig['rules'], isNotEmpty);
          // Phase 1 logs 'metadata'; phase 4 logs 'content' when it moves one.
          expect(sig['stage'], anyOf('metadata', 'content'));
        }
        final inside = evs.firstWhere((e) => e.assetId == 'inside');
        expect(inside.source, AssignSource.time);
        expect(inside.toClassId, isNull);
        expect(inside.confidence, IngestionConfig.coreScore);
        expect(jsonDecode(inside.signalsJson!)['time'], isNotEmpty);
        final oldEv = evs.firstWhere((e) => e.assetId == 'old');
        expect(oldEv.source, AssignSource.rule);
        expect(jsonDecode(oldEv.signalsJson!)['rules'], contains('R-C4'));
      },
    );
  });

  group('cursor and cleanup', () {
    test(
      'incremental scans only newer photos and advances lastScanAt',
      () async {
        gallery.assets.removeWhere((a) => a.id == 'old'); // future-dated
        await run(scanner.fullScan());
        final kv = AppKvStore(db);
        // Newest asset seen is the screenshot (15 Dec 22:00 IST).
        expect(await kv.getDateTime(kvLastScanAt), shot.createdAt);

        gallery.resetSeen();
        final newer = camera('newer', istAt(12, 16, 9, 30)); // Tuesday
        gallery.assets.add(newer);
        final done = await run(scanner.incrementalScan());
        expect(gallery.seen, ['newer']);
        expect(done.processed, 1);
        expect(await kv.getDateTime(kvLastScanAt), newer.createdAt);
        expect(await kv.getDateTime(kvLastScanRunAt), isNotNull);

        gallery.resetSeen();
        await run(scanner.incrementalScan());
        expect(gallery.seen, isEmpty);
        expect(await kv.getDateTime(kvLastScanAt), newer.createdAt);
      },
    );

    test('cleanup removes rows for deleted photos', () async {
      await run(scanner.fullScan());
      gallery.assets.removeWhere((a) => a.id == 'near' || a.id == 'shot');
      expect(await scanner.cleanup(), 2);
      expect((await rows()).map((r) => r.assetId).toSet(), {'inside', 'old'});
    });

    test('cleanup does nothing without full access', () async {
      await run(scanner.fullScan());
      gallery.assets.clear();
      gallery.perm = GalleryPermission.limited;
      expect(await scanner.cleanup(), 0);
      expect((await rows()).length, 4);
    });

    test('no active timetable: scan does nothing', () async {
      await db.delete(db.semesters).go();
      final done = await run(scanner.fullScan());
      expect(done.processed, 0);
      expect(await rows(), isEmpty);
    });
  });

  // M3a phase 3 (R-O2, R-G1, R-G3, R-D3).
  group('phase 3 (reading photos, M3a)', () {
    late FakeContentAnalyzer analyzer;
    late Scanner reader;

    setUp(() {
      analyzer = FakeContentAnalyzer();
      reader = Scanner(
        gallery: gallery,
        db: db,
        repo: repo,
        timetable: timetable,
        clock: () => DateTime.utc(2026, 12, 16, 6),
        analyzer: analyzer,
      );
    });

    const board = ContentResult(
      ocrText: 'BCSE 3O1L Unit 2: Deadlock\nOS notes',
      blocks: [
        OcrBlock(
          text: 'BCSE 3O1L Unit 2: Deadlock',
          confidence: 0.9,
          box: BoundingBox(10, 20, 300, 60),
        ),
      ],
      ocrConf: 0.9,
      labels: [
        ImageLabelResult('Whiteboard', 0.8),
        ImageLabelResult('Person', 0.4),
      ],
      faceRatio: 0.02,
      imageWidth: 4000,
      imageHeight: 3000,
    );

    test(
      'stores OCR, blocks, labels, faces, text_norm, visual type, FTS',
      () async {
        analyzer.results['/fake/inside.jpg'] = board;
        final phases = <ScanPhase>[];
        await for (final p in reader.fullScan()) {
          phases.add(p.phase);
        }
        expect(phases, contains(ScanPhase.reading));
        expect(phases.last, ScanPhase.done);

        final r = (await byId())['inside']!;
        expect(r.ocrText, contains('Deadlock'));
        expect(r.ocrConf, 0.9);
        expect(r.faceRatio, 0.02);
        expect(r.textNorm, contains('BCSE301L')); // R-G2.2 repair
        expect(r.visualType, 'board');
        expect(r.visualConf, closeTo(0.8, 1e-9));
        final blocks = jsonDecode(r.ocrBlocks!) as List;
        expect((blocks.single as Map)['t'], contains('Deadlock'));
        final labels = jsonDecode(r.labels!) as List;
        expect(labels.first, {'label': 'Whiteboard', 'conf': 0.8});
        expect(r.pipelineVersion, IngestionConfig.pipelineVersion);
        // Statuses are not decided in M3a.
        expect(r.status, MediaStatus.inbox);

        final hits = await repo.search('deadlo');
        expect(hits.map((h) => h.assetId), ['inside']);
        expect(hits.single.snippet, contains(searchMarkStart));
      },
    );

    test(
      'only inbox/pending rows are read; excluded and old are not',
      () async {
        await run(reader.fullScan());
        final read = analyzer.calls.toSet();
        expect(read, {'/fake/inside.jpg', '/fake/near.jpg', '/fake/shot.jpg'});
        expect(analyzer.calls.length, 3); // each once
        // newest first: shot (Dec 15 22:00) before inside (Dec 14 08:20)
        expect(analyzer.calls.first, '/fake/shot.jpg');
        expect((await byId())['old']!.ocrText, isNull);
      },
    );

    test('rows already read are not read again', () async {
      await run(reader.fullScan());
      analyzer.calls.clear();
      await run(reader.incrementalScan());
      expect(analyzer.calls, isEmpty);
    });

    group('app update and re-checks', () {
      const scene = SceneResult(
        scenes: {},
        academic: 0.9,
        screen: 0,
        personal: 0.1,
        other: 0,
        top: 'slides',
      );
      Map<String, Object?> debugOf(MediaItem m) =>
          (jsonDecode(m.assignDebug!) as Map).cast<String, Object?>();

      setUp(
        () => analyzer.results['/fake/inside.jpg'] = const ContentResult(
          ocrText: 'Unit 2 Deadlock',
          faceRatio: 0,
          scene: scene,
        ),
      );

      test('an app update reads every photo again', () async {
        await run(reader.fullScan());
        final read = analyzer.calls.toSet();
        expect(read, isNotEmpty);
        // The phone as an older version left it.
        const old = IngestionConfig.pipelineVersion - 1;
        for (final m in (await byId()).values) {
          await (db.update(
            db.mediaItems,
          )..where((x) => x.assetId.equals(m.assetId))).write(
            MediaItemsCompanion(
              pipelineVersion: const Value(old),
              assignDebug: Value(
                m.assignDebug?.replaceAll(
                  '"read":${IngestionConfig.pipelineVersion}',
                  '"read":$old',
                ),
              ),
            ),
          );
        }
        analyzer.calls.clear();
        await run(reader.fullScan());
        expect(analyzer.calls.toSet(), read);
        expect(analyzer.calls, hasLength(read.length)); // each once
        final m = (await byId())['inside']!;
        expect(debugOf(m)['read'], IngestionConfig.pipelineVersion);
        expect((debugOf(m)['clip'] as Map)['top'], 'slides');
      });

      test('a full re-check keeps the scene result, reads nothing', () async {
        await run(reader.fullScan());
        analyzer.calls.clear();
        // A new syllabus makes the next scan judge every photo again.
        await saveSyllabus(
          db,
          otherClass,
          'Module:1 Something New 5 hours\nSomething New, Basics\n',
          now: DateTime.utc(2026, 12, 16),
        );
        await run(reader.fullScan());
        expect(analyzer.calls, isEmpty);
        final m = (await byId())['inside']!;
        expect((debugOf(m)['clip'] as Map)['top'], 'slides');
      });
    });

    test('user rows are untouched', () async {
      await run(scanner.fullScan()); // phase 1/2 without reading
      await (db.update(
        db.mediaItems,
      )..where((m) => m.assetId.equals('inside'))).write(
        MediaItemsCompanion(
          classId: Value(otherClass),
          status: const Value(MediaStatus.auto),
          userCorrected: const Value(true),
        ),
      );
      await (db.update(db.mediaItems)..where((m) => m.assetId.equals('near')))
          .write(const MediaItemsCompanion(status: Value(MediaStatus.user)));
      await run(reader.fullScan());
      expect(analyzer.calls, ['/fake/shot.jpg']);
      final m = await byId();
      expect(m['inside']!.ocrText, isNull);
      expect(m['near']!.ocrText, isNull);
      expect(await repo.search('anything'), isEmpty);
    });

    test('a failing photo is skipped, retried, then capped', () async {
      analyzer.failing.add('/fake/inside.jpg');
      await run(reader.fullScan());
      var m = (await byId())['inside']!;
      expect(m.ocrText, isNull);
      expect(m.tags, contains('read_fail_1'));
      // Other photos were still read.
      expect((await byId())['shot']!.ocrText, isNotNull);

      await run(reader.incrementalScan());
      m = (await byId())['inside']!;
      expect(m.tags, contains('read_fail_2'));

      await run(reader.incrementalScan());
      m = (await byId())['inside']!;
      expect(m.tags, contains(readFailedTag));
      final before = analyzer.calls.length;
      await run(reader.incrementalScan());
      expect(analyzer.calls.length, before); // no more attempts
    });

    test('no analyzer = phase 3 skipped', () async {
      final phases = await scanner.fullScan().map((p) => p.phase).toList();
      expect(phases, isNot(contains(ScanPhase.reading)));
    });

    test('progress reports n/m', () async {
      final reading = await reader
          .fullScan()
          .where((p) => p.phase == ScanPhase.reading)
          .toList();
      expect(reading.first.processed, 0);
      expect(reading.last.processed, reading.last.total);
      expect(reading.last.total, 3);
    });

    group('concurrent reading (readConcurrency)', () {
      late FakeGallerySource many;
      late _SlowAnalyzer slow;
      late Scanner pooled;
      const n = 23;

      setUp(() {
        many = FakeGallerySource([
          for (var i = 0; i < n; i++)
            screenshot('s$i', istAt(12, 10, 10, 0, i)),
        ]);
        slow = _SlowAnalyzer();
        pooled = Scanner(
          gallery: many,
          db: db,
          repo: repo,
          timetable: timetable,
          clock: () => DateTime.utc(2026, 12, 16, 6),
          analyzer: slow,
        );
      });

      test(
        'reads each photo once, 3 at a time, saves all, survives a failure',
        () async {
          slow.failing.add('/fake/s7.jpg');
          await run(pooled.fullScan());
          expect(slow.calls.toSet().length, n);
          expect(slow.calls.length, n); // exactly once each
          expect(slow.maxInFlight, IngestionConfig.readConcurrency);
          // every call went through the downscale hook with the config size
          expect(many.analysisCalls.length, n);
          expect(
            many.analysisCalls.every(
              (c) => c.$2 == IngestionConfig.readMaxSide,
            ),
            isTrue,
          );
          expect(many.analysisCalls.map((c) => c.$3).toSet(), {0, 1, 2});
          expect(many.analysisDisposed, isTrue);
          final m = await byId();
          final read = m.values.where((r) => r.ocrText != null).length;
          expect(read, n - 1);
          expect(m['s7']!.tags, contains('read_fail_1'));
          // skipped face detection is stored as null + tag
          expect(m['s0']!.faceRatio, isNull);
          expect(m['s0']!.tags, contains(faceSkippedTag));
        },
      );

      test('cancelling stops after the current batch', () async {
        await for (final p in pooled.fullScan()) {
          if (p.phase == ScanPhase.reading && p.processed > 0) break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(slow.calls.length, IngestionConfig.contentBatchSize);
        expect(slow.inFlight, 0);
      });
    });
  });
}

/// Slow fake analyser that tracks how many reads overlap.
class _SlowAnalyzer extends FakeContentAnalyzer {
  int inFlight = 0, maxInFlight = 0;

  @override
  Future<ContentResult> analyze(String filePath, {bool runBoard = true}) async {
    inFlight++;
    if (inFlight > maxInFlight) maxInFlight = inFlight;
    try {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return await super.analyze(filePath, runBoard: runBoard);
    } finally {
      inFlight--;
    }
  }
}
