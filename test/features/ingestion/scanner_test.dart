import 'dart:io';
import 'dart:typed_data';

import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/app_kv.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/gallery/gallery_source.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:backbench/features/ingestion/model/gallery_asset.dart';
import 'package:backbench/features/ingestion/ingestion_config.dart';
import 'package:backbench/features/ingestion/scanner.dart';
import 'package:image/image.dart' as img;
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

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
  DateTime istAt(int month, int day, int h, int m) =>
      DateTime.fromMillisecondsSinceEpoch(
        tz.TZDateTime(
          tz.getLocation('Asia/Kolkata'),
          2026,
          month,
          day,
          h,
          m,
        ).millisecondsSinceEpoch,
        isUtc: true,
      );

  GalleryAsset camera(String id, DateTime t) => GalleryAsset(
    id: id,
    createdAt: t,
    width: 3000,
    height: 4000,
    relativePath: 'DCIM/Camera/',
    title: '$id.jpg',
  );

  late GalleryAsset inside, near, shot, old;

  setUp(() async {
    final raw = File('test/fixtures/timetables/vtop_sample.txt')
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
    shot = GalleryAsset(
      id: 'shot',
      createdAt: istAt(12, 15, 22, 0),
      width: 1080,
      height: 2400,
      relativePath: 'Pictures/Screenshots/',
      title: 'Screenshot.png',
    );
    old = camera('old', istAt(10, 20, 8, 20)); // before semester start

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

  test(
    'full scan suggests (never auto-files), parks screenshots, skips old',
    () async {
      final done = await run(scanner.fullScan());
      expect(done.phase, ScanPhase.done);
      expect((done.autoFiled, done.inbox, done.pending), (0, 2, 1));

      final byId = {for (final r in await rows()) r.assetId: r};
      expect(byId.keys.toSet(), {'inside', 'near', 'shot'});
      // Time alone never files: class-time photos wait in the Inbox.
      expect(byId['inside']!.status, MediaStatus.inbox);
      expect(byId['inside']!.classId, isNull);
      expect(byId['inside']!.suggestedClassId, bcse305l);
      expect(byId['inside']!.assignConfidence, IngestionConfig.coreScore);
      expect(byId['inside']!.assignSource, AssignSource.time);
      expect(byId['near']!.assignConfidence, IngestionConfig.earlyScore);
      expect(byId['near']!.status, MediaStatus.inbox);
      expect(byId['near']!.classId, isNull);
      expect(byId['near']!.suggestedClassId, bcse305l);
      expect(byId['shot']!.status, MediaStatus.pending);
      expect(byId['shot']!.isScreenshot, isTrue);

      final events = await db.select(db.assignmentEvents).get();
      expect(events.map((e) => e.assetId).toSet(), {'inside', 'near'});
      expect(events.every((e) => e.source == AssignSource.time), isTrue);
      expect(events.firstWhere((e) => e.assetId == 'inside').toClassId, isNull);
    },
  );

  group('quality pass', () {
    Uint8List png(int seed) {
      final im = img.Image(width: 64, height: 64);
      for (final p in im) {
        final c = ((p.x ~/ 4 + p.y ~/ 4 + seed) % 2 == 0) ? 10 : 240;
        p.setRgb(c, c, c);
      }
      return Uint8List.fromList(img.encodePng(im));
    }

    test('fills score + hash for auto, inbox and pending rows', () async {
      gallery.thumbs
        ..['inside'] = png(0)
        ..['near'] = png(1)
        ..['shot'] = png(0);
      final all = await scanner.fullScan().toList();
      expect(all.map((p) => p.phase), contains(ScanPhase.quality));
      expect(all.last.phase, ScanPhase.done);
      expect(all.last.total, 3); // scan counts, not quality counts
      final byId = {for (final r in await rows()) r.assetId: r};
      for (final r in byId.values) {
        expect(r.blurScore, isNotNull, reason: r.assetId);
        expect(r.phash, hasLength(16));
      }
      expect(byId['inside']!.blurScore, greaterThan(IngestionConfig.blurSoft));
    });

    test('is resumable: only rows without a score are processed', () async {
      gallery.thumbs['inside'] = png(0);
      await run(scanner.fullScan());
      // Pretend an interrupted pass left one row unscored.
      await (db.update(db.mediaItems)..where((m) => m.assetId.equals('near')))
          .write(const MediaItemsCompanion(blurScore: Value(null)));
      await (db.update(db.mediaItems)..where((m) => m.assetId.equals('inside')))
          .write(const MediaItemsCompanion(blurScore: Value(-1)));
      expect(await repo.assetIdsNeedingQuality(), ['near']);
      await run(scanner.fullScan());
      final byId = {for (final r in await rows()) r.assetId: r};
      expect(byId['near']!.blurScore, isNotNull);
      expect(byId['inside']!.blurScore, -1); // untouched
    });

    test('cancelling mid-pass keeps finished batches', () async {
      // 70 photos in class time -> 3 batches of 32.
      for (var i = 0; i < 70; i++) {
        gallery.assets.add(
          camera('x$i', istAt(12, 14, 8, 10).add(Duration(seconds: i))),
        );
      }
      var quality = 0;
      await for (final p in scanner.fullScan()) {
        if (p.phase == ScanPhase.quality && ++quality == 3) break; // cancel
      }
      final left = await repo.assetIdsNeedingQuality();
      expect(left, isNotEmpty);
      expect(left.length, lessThan(70));
      await run(scanner.fullScan());
      expect(await repo.assetIdsNeedingQuality(), isEmpty);
    });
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
    expect(all.where((p) => p.phase == ScanPhase.scanning).last.processed, 3);
    expect(all.last.phase, ScanPhase.done);
    expect(all.last.total, 3);
  });

  test('re-running creates no duplicates and no new events', () async {
    await run(scanner.fullScan());
    final events = (await db.select(db.assignmentEvents).get()).length;
    await run(scanner.fullScan());
    expect((await rows()).length, 3);
    expect((await db.select(db.assignmentEvents).get()).length, events);
  });

  test('userCorrected rows survive a rescan untouched', () async {
    await run(scanner.fullScan());
    await (db.update(
      db.mediaItems,
    )..where((m) => m.assetId.equals('inside'))).write(
      MediaItemsCompanion(
        classId: Value(otherClass),
        status: const Value(MediaStatus.auto),
        userCorrected: const Value(true),
      ),
    );
    await run(scanner.fullScan());
    final r = (await rows()).firstWhere((m) => m.assetId == 'inside');
    expect(r.classId, otherClass);
    expect(r.userCorrected, isTrue);

    // The repository also protects them directly.
    await repo.upsertMedia(
      MediaItemsCompanion.insert(
        assetId: 'inside',
        source: MediaSource.camera,
        classId: const Value(null),
        status: const Value(MediaStatus.inbox),
      ),
    );
    final r2 = (await rows()).firstWhere((m) => m.assetId == 'inside');
    expect((r2.classId, r2.status), (otherClass, MediaStatus.auto));
  });

  test('timetable change re-suggests inbox rows and logs it', () async {
    await run(scanner.fullScan());
    // Pretend the scan had suggested the wrong class.
    await (db.update(db.mediaItems)..where((m) => m.assetId.equals('inside')))
        .write(MediaItemsCompanion(suggestedClassId: Value(otherClass)));
    await run(scanner.fullScan());
    final r = (await rows()).firstWhere((m) => m.assetId == 'inside');
    expect(r.suggestedClassId, bcse305l);
    final ev = await (db.select(
      db.assignmentEvents,
    )..where((e) => e.assetId.equals('inside'))).get();
    expect(ev.length, 2);
    expect(ev.last.source, AssignSource.time);
  });

  test('autoFileByTimeOnly stays off until the R-I4 gate (M3)', () {
    expect(IngestionConfig.autoFileByTimeOnly, isFalse);
  });

  test(
    'pipeline version: legacy sorting_rules_version=2 counts as stale',
    () async {
      final kv = AppKvStore(db);
      await kv.setString(kvLegacySortingRulesVersion, '2');
      expect(await scanner.sortingRulesStale(), isTrue);
      await scanner.markSortingRulesCurrent();
      expect(
        await kv.getString(kvPipelineVersion),
        '${IngestionConfig.pipelineVersion}',
      );
      expect(await scanner.sortingRulesStale(), isFalse);
    },
  );

  group('sorting rules version bump', () {
    GalleryAsset at(
      String id,
      String path,
      DateTime t, {
      int w = 1080,
      h = 2400,
    }) => GalleryAsset(
      id: id,
      createdAt: t,
      width: w,
      height: h,
      relativePath: path,
      title: '$id.jpg',
    );

    Future<void> seed(
      String id,
      MediaSource src,
      MediaStatus st, {
      String? classId,
      String? suggested,
      bool corrected = false,
      String? path,
    }) => db
        .into(db.mediaItems)
        .insert(
          MediaItemsCompanion.insert(
            assetId: id,
            source: src,
            relativePath: Value(path),
            takenAt: Value(istAt(12, 14, 8, 20)),
            classId: Value(classId),
            suggestedClassId: Value(suggested),
            status: Value(st),
            userCorrected: Value(corrected),
          ),
        );

    test('re-sorts old rows once, then marks the version', () async {
      final t = istAt(12, 14, 8, 20); // inside class
      gallery.assets
        ..clear()
        ..addAll([
          at('snap', 'DCIM/Snapchat/', t),
          at('gpt', 'Pictures/ChatGPT/', t, w: 3000, h: 4000),
          at('cam', 'DCIM/Camera/', t, w: 3000, h: 4000),
          at('mine', 'Pictures/ChatGPT/', t, w: 3000, h: 4000),
        ]);
      await seed('snap', MediaSource.screenshot, MediaStatus.pending);
      await seed(
        'gpt',
        MediaSource.camera,
        MediaStatus.auto,
        classId: bcse305l,
      );
      await seed(
        'cam',
        MediaSource.camera,
        MediaStatus.auto,
        classId: bcse305l,
      );
      await seed(
        'mine',
        MediaSource.camera,
        MediaStatus.auto,
        classId: otherClass,
        corrected: true,
      );

      expect(await scanner.sortingRulesStale(), isTrue);
      await run(scanner.fullScan());
      await scanner.markSortingRulesCurrent();
      expect(await scanner.sortingRulesStale(), isFalse);

      final byId = {for (final r in await rows()) r.assetId: r};
      expect(byId.keys.toSet(), {'cam', 'mine'});
      expect(byId['cam']!.status, MediaStatus.inbox);
      expect(byId['cam']!.classId, isNull);
      expect(byId['cam']!.suggestedClassId, bcse305l);
      expect(byId['mine']!.classId, otherClass);
      expect(byId['mine']!.status, MediaStatus.auto);

      final ev = await db.select(db.assignmentEvents).get();
      final gptEv = ev.where((e) => e.assetId == 'gpt');
      expect(gptEv, hasLength(1));
      expect(gptEv.single.fromClassId, bcse305l);
      expect(gptEv.single.toClassId, isNull);
      expect(ev.where((e) => e.assetId == 'cam'), hasLength(1));
      expect(ev.where((e) => e.assetId == 'mine'), isEmpty);
    });
  });

  test('incremental scans only newer photos and advances lastScanAt', () async {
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
  });

  test('incremental without a previous scan does a full scan', () async {
    final done = await run(scanner.incrementalScan());
    expect(done.processed, 3);
    expect((await rows()).length, 3);
  });

  test('cleanup removes rows for deleted photos', () async {
    await run(scanner.fullScan());
    gallery.assets.removeWhere((a) => a.id == 'near' || a.id == 'shot');
    expect(await scanner.cleanup(), 2);
    expect((await rows()).map((r) => r.assetId), ['inside']);
  });

  test('cleanup does nothing without full access', () async {
    await run(scanner.fullScan());
    gallery.assets.clear();
    gallery.perm = GalleryPermission.limited;
    expect(await scanner.cleanup(), 0);
    expect((await rows()).length, 3);
  });

  test('pause periods skip photos', () async {
    final sem = await db.select(db.semesters).getSingle();
    await db
        .into(db.periods)
        .insert(
          PeriodsCompanion.insert(
            semesterId: sem.id,
            kind: PeriodKind.pause,
            name: 'Holiday',
            startDate: DateTime(2026, 12, 14),
            endDate: DateTime(2026, 12, 14),
          ),
        );
    await run(scanner.fullScan());
    expect((await rows()).map((r) => r.assetId), ['shot']);
  });

  test('no active timetable: scan does nothing', () async {
    await db.delete(db.semesters).go();
    final done = await run(scanner.fullScan());
    expect(done.processed, 0);
    expect(await rows(), isEmpty);
  });
}
