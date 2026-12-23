// Phase 4 (M3b): the decision pipeline wired into the scanner, on a real
// in-memory database. Pure rule tests are in decide/.

import 'dart:convert';
import 'dart:io';

import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/content/content_analyzer.dart';
import 'package:backbench/features/ingestion/ingestion_config.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:backbench/features/ingestion/model/gallery_asset.dart';
import 'package:backbench/features/ingestion/scanner.dart';
import 'package:backbench/features/subjects/syllabus/course_profile_store.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'fake_content_analyzer.dart';
import 'fake_gallery_source.dart';
import 'rules/exif_fixture.dart';

void main() {
  late AppDatabase db;
  late IngestionRepository repo;
  late FakeGallerySource gallery;
  late FakeContentAnalyzer analyzer;
  late Scanner scanner;
  late Map<String, String> idOf;

  setUpAll(tzdata.initializeTimeZones);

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

  GalleryAsset asset(
    String id,
    String path,
    DateTime t, {
    int w = 3000,
    int h = 4000,
  }) => GalleryAsset(
    id: id,
    createdAt: t,
    width: w,
    height: h,
    relativePath: path,
    title: '$id.jpg',
    modifiedAt: DateTime.utc(2026, 12, 1),
  );
  GalleryAsset camera(String id, DateTime t) => asset(id, 'DCIM/Camera/', t);
  GalleryAsset screenshot(String id, DateTime t) =>
      asset(id, 'Pictures/Screenshots/', t, w: 1080, h: 2400);

  ContentResult content(
    String text, {
    List<ImageLabelResult> labels = const [],
    double face = 0,
    double conf = 0.9,
  }) => ContentResult(
    ocrText: text,
    ocrConf: conf,
    labels: labels,
    faceRatio: face,
    imageWidth: 3000,
    imageHeight: 4000,
  );

  void read(String id, ContentResult c) =>
      analyzer.results['/fake/$id.jpg'] = c;

  setUp(() async {
    final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    db = AppDatabase(NativeDatabase.memory());
    final timetable = TimetableRepository(db);
    await timetable.saveSemester(
      TimetableDraft.fromParseResult(parseVtopTimetable(raw)),
      rawPaste: raw,
    );
    idOf = {
      for (final c in await db.select(db.classSections).get())
        c.courseCode: c.classId,
    };
    gallery = FakeGallerySource([]);
    repo = IngestionRepository(db);
    analyzer = FakeContentAnalyzer();
    scanner = Scanner(
      gallery: gallery,
      db: db,
      repo: repo,
      timetable: timetable,
      clock: () => DateTime.utc(2026, 12, 16, 6),
      analyzer: analyzer,
    );
  });
  tearDown(() => db.close());

  Future<void> scan() => scanner.fullScan().last;
  Future<Map<String, MediaItem>> byId() async => {
    for (final r in await db.select(db.mediaItems).get()) r.assetId: r,
  };
  Future<List<AssignmentEvent>> events(String id) async =>
      (await db.select(db.assignmentEvents).get())
          .where((e) => e.assetId == id)
          .toList();

  test('P1 a board photo in class time is auto-filed (bucket auto) and gets an evidence row', () async {
    gallery.assets.add(camera('board', istAt(12, 14, 8, 20)));
    read(
      'board',
      content(
        '',
        labels: [const ImageLabelResult('Whiteboard', 0.9)],
        conf: 0.4,
      ),
    );
    await scan();
    final r = (await byId())['board']!;
    expect(r.status, MediaStatus.auto);
    expect(r.classId, idOf['BCSE305L']);
    expect(r.suggestedClassId, isNull);
    expect(r.docType, DocType.board);
    expect(r.assignSource, AssignSource.time);
    expect(r.assignConfidence, isNotNull);
    final dbg = jsonDecode(r.assignDebug!) as Map<String, dynamic>;
    expect(dbg['sorted'], IngestionConfig.pipelineVersion);
    expect(dbg['rules'], containsAll(['R-B2', 'R-D1', 'auto']));
    expect(dbg['bucket'], 'auto');
    // The evidence row is written with the media_items update.
    final e = (await repo.evidenceOf('board'))!;
    expect(e.bucket, 'auto');
    expect(e.pipelineVersion, IngestionConfig.pipelineVersion);
    expect(e.source, 'camera');
    expect(e.tau, 1.0);
    expect(e.inSlot, 1.0);
    expect(e.slotClassId, idOf['BCSE305L']);
    expect(e.sceneAcademic, closeTo(0.9, 0.2));
    expect(e.topClassId, idOf['BCSE305L']);
    expect(e.topP, greaterThanOrEqualTo(0.8));
    expect(e.pStudy, greaterThanOrEqualTo(0.85));
    expect(e.blur, isNotNull);
    expect(jsonDecode(e.courseProbs!), isNotEmpty);
    expect(jsonDecode(e.features!)['tau'], 1.0);
    expect(e.sessionKey, isNotNull);
    // Section Q: the change is logged with the signal vector.
    final ev = (await events('board')).last;
    expect(ev.toClassId, idOf['BCSE305L']);
    final sig = jsonDecode(ev.signalsJson!) as Map<String, dynamic>;
    expect(sig['stage'], 'content');
    expect(sig['scores'], isNotEmpty);
    expect(sig['pipeline'], IngestionConfig.pipelineVersion);
  });

  test(
    'with no study signal the same photo is ignored (v13 slot guard)',
    () async {
      gallery.assets.add(camera('blank', istAt(12, 14, 8, 20)));
      read('blank', content(''));
      await scan();
      final r = (await byId())['blank']!;
      expect(r.status, MediaStatus.ignored);
    },
  );

  test('selfie, food and a meme are ignored (rescuable), a code screenshot is filed', () async {
    gallery.assets.addAll([
      camera('selfie', istAt(12, 17, 10, 5)),
      camera('food', istAt(12, 14, 8, 21)),
      screenshot('meme', istAt(12, 20, 21, 0)),
      screenshot('quiz', istAt(12, 20, 22, 10)),
    ]);
    read('selfie', content('', face: 0.3));
    read('food', content('', labels: [const ImageLabelResult('Food', 0.9)]));
    read('meme', content('POV: CAT tomorrow'));
    read(
      'quiz',
      content('BCSE318L Data Privacy – Quiz 2 on 18 Nov, Module 3–4'),
    );
    await scan();
    final m = await byId();
    expect(m['selfie']!.status, MediaStatus.ignored);
    expect(m['food']!.status, MediaStatus.ignored);
    expect(m['meme']!.status, MediaStatus.ignored);
    expect(m['quiz']!.status, MediaStatus.auto);
    expect(m['quiz']!.classId, idOf['BCSE318L']);
    expect(m['quiz']!.docType, DocType.schedule);
    expect(m['quiz']!.tags, contains('has_date'));
    expect(m['quiz']!.visualType, 'screenshot_text');
  });

  test('R-I2 a CAT timetable is General with a link per class', () async {
    gallery.assets.add(screenshot('cat', istAt(12, 17, 20, 0)));
    read(
      'cat',
      content(
        'CAT-1 timetable 14 Dec BCSE301L 15 Dec BCSE305L 16 Dec BCSE309L 17 Dec BCSE317L',
      ),
    );
    await scan();
    final r = (await byId())['cat']!;
    expect(r.status, MediaStatus.general);
    expect(r.docType, DocType.schedule);
    final links = await (db.select(
      db.mediaLinks,
    )..where((l) => l.assetId.equals('cat'))).get();
    expect(links.map((l) => l.classId).toSet(), {
      idOf['BCSE301L'],
      idOf['BCSE305L'],
      idOf['BCSE309L'],
      idOf['BCSE317L'],
    });
    expect(r.classId, isNull);
  });

  test('without an analyser a screenshot stays pending; a read-less camera photo is decided by time', () async {
    final noReader = Scanner(
      gallery: gallery,
      db: db,
      repo: repo,
      timetable: TimetableRepository(db),
      clock: () => DateTime.utc(2026, 12, 16, 6),
    );
    gallery.assets.addAll([
      screenshot('s', istAt(12, 20, 22, 10)),
      camera('c', istAt(12, 14, 8, 20)),
    ]);
    await noReader.fullScan().last;
    final m = await byId();
    expect(m['s']!.status, MediaStatus.pending);
    expect(m['c']!.status, MediaStatus.inbox);
    expect(m['c']!.suggestedClassId, idOf['BCSE305L']);
  });

  test('a rescan is quiet: no new events, decisions stay', () async {
    gallery.assets.addAll([
      camera('board', istAt(12, 14, 8, 20)),
      screenshot('quiz', istAt(12, 20, 22, 10)),
    ]);
    read(
      'board',
      content('', labels: [const ImageLabelResult('Whiteboard', 0.9)]),
    );
    read(
      'quiz',
      content('BCSE318L Data Privacy – Quiz 2 on 18 Nov, Module 3–4'),
    );
    await scan();
    final before = (await db.select(db.assignmentEvents).get()).length;
    final snap = await byId();
    await scan();
    expect((await db.select(db.assignmentEvents).get()).length, before);
    final again = await byId();
    for (final id in snap.keys) {
      expect(again[id]!.status, snap[id]!.status);
      expect(again[id]!.classId, snap[id]!.classId);
    }
  });

  test('P14 a user move is final; the keyword profile is updated; rescans never move it back', () async {
    gallery.assets.add(screenshot('wa', istAt(12, 16, 23, 0)));
    read(
      'wa',
      content(
        'Penetration testing phases – reconnaissance, scanning and exploitation',
      ),
    );
    await scan();
    var r = (await byId())['wa']!;
    expect(r.status, MediaStatus.inbox);

    final target = idOf['BCSE320L']!;
    await repo.assignToClass(['wa'], target);
    r = (await byId())['wa']!;
    expect(
      (r.status, r.classId, r.userCorrected),
      (MediaStatus.user, target, true),
    );

    // R-M2: the item's words are in the target class profile.
    var kw = await (db.select(
      db.classKeywords,
    )..where((k) => k.classId.equals(target))).get();
    expect(
      kw.map((k) => k.term),
      containsAll(['PENETRATION', 'RECONNAISSANCE']),
    );
    expect(kw.first.nItems, 1);

    // A new pipeline version and a new scan: still the user's.
    await db
        .update(db.mediaItems)
        .write(const MediaItemsCompanion(pipelineVersion: Value(3)));
    await scan();
    r = (await byId())['wa']!;
    expect((r.status, r.classId), (MediaStatus.user, target));
    kw = await (db.select(
      db.classKeywords,
    )..where((k) => k.classId.equals(target))).get();
    expect(kw, isNotEmpty);

    // Moving it again drops it from the old class and adds it to the new one.
    final other = idOf['BCSE319L']!;
    await repo.assignToClass(['wa'], other);
    expect(
      await (db.select(
        db.classKeywords,
      )..where((k) => k.classId.equals(target))).get(),
      isEmpty,
    );
    expect(
      (await (db.select(
        db.classKeywords,
      )..where((k) => k.classId.equals(other))).get()),
      isNotEmpty,
    );
    // The user's ignore removes it from the profile as well.
    await repo.ignore(['wa']);
    expect(
      await (db.select(
        db.classKeywords,
      )..where((k) => k.classId.equals(other))).get(),
      isEmpty,
    );
  });

  test('section N: after a user move, neighbours within 60 min are decided again with it as a signal', () async {
    gallery.assets.addAll([
      camera('a', istAt(12, 19, 10, 0)), // Saturday: no class
      camera('b', istAt(12, 19, 10, 20)),
    ]);
    read(
      'a',
      content(
        'textbook and reference books, mode of evaluation: words about a derivation of timers in the lecture hall',
      ),
    );
    read(
      'b',
      content(
        'textbook and reference books, mode of evaluation: more words about the same topic in the lecture hall',
      ),
    );
    await scan();
    var m = await byId();
    expect(m['b']!.status, MediaStatus.inbox);
    expect(m['b']!.suggestedClassId, isNull);

    await repo.assignToClass(['a'], idOf['BCSE305L']!);
    // The marker is gone (so the next scan decides b again) ...
    m = await byId();
    expect(m['b']!.assignDebug, isNot(contains('"sorted"')));
    await scan();
    m = await byId();
    // ... and the neighbour/recent-user signals now point at BCSE305L.
    expect(m['b']!.suggestedClassId, idOf['BCSE305L']);
    expect(m['a']!.status, MediaStatus.user);
  });

  test('R-F4 + R-I7: a short camera photo outside class time is ignored (rescuable in Settings)', () async {
    gallery.assets.add(camera('c', istAt(12, 19, 10, 0)));
    read('c', content('blah'));
    await scan();
    expect((await byId())['c']!.status, MediaStatus.ignored); // R-F4
  });

  test('P3 saving a syllabus re-sorts old photos on the next scan', () async {
    gallery.assets.add(screenshot('notes', istAt(12, 15, 21, 0)));
    read(
      'notes',
      content(
        'Flange sizing, washer selection, gasket types, bolt torque and '
        'tolerance limits, pressure valves, flow valves and ball valve '
        'actuation for the exam',
      ),
    );
    await scan();
    expect((await byId())['notes']!.status, MediaStatus.ignored);

    final text = File('test/fixtures/syllabus_synthetic/sample_theory.txt')
        .readAsStringSync();
    await saveSyllabus(
      db,
      idOf['BCSE305L']!,
      text,
      now: DateTime.utc(2026, 12, 16, 7),
    );
    await scanner.incrementalScan().last;
    final r = (await byId())['notes']!;
    // Study material now (it was ignored), and the class is the suggestion;
    // syllabus words alone keep P(study) just under the auto bar.
    expect(r.status, MediaStatus.inbox);
    expect(r.suggestedClassId, idOf['BCSE305L']);
    final e = (await repo.evidenceOf('notes'))!;
    expect(jsonDecode(e.features!)['phrase_hits'], greaterThanOrEqualTo(2));
    expect(e.topP, greaterThan(0.8));
    final probs = jsonDecode(e.courseProbs!) as List;
    expect((probs.first as Map)['text']['bm25_abs'], greaterThan(0.5));
  });

  group('photos taken inside another app', () {
    const slide = 'Two pointer approach Java code public static void main';
    final whiteboard = [const ImageLabelResult('Whiteboard', 0.9)];
    // Thursday 11:00-11:50 is BSTS302P.
    DateTime at() => istAt(12, 10, 11, 30);

    test('camera EXIF makes the class time count', () async {
      gallery.assets.add(asset('p', 'Pictures/ChatGPT/', at()));
      gallery.heads['p'] = jpegWithExif(taken: '2026:12:10 11:30:00');
      read('p', content(slide, labels: whiteboard));
      await scan();
      final p = (await byId())['p']!;
      expect(p.source, MediaSource.camera);
      expect(p.status, MediaStatus.auto);
      expect(p.classId, idOf['BSTS302P']);
    });

    test('without it the photo is asked about, not filed by time', () async {
      gallery.assets.add(asset('p', 'Pictures/ChatGPT/', at()));
      gallery.heads['p'] = jpegWithExif(make: null, taken: null);
      read('p', content(slide, labels: whiteboard));
      await scan();
      final p = (await byId())['p']!;
      expect(p.source, MediaSource.other);
      expect(p.status, MediaStatus.inbox);
    });
  });

  test('a forwarded slide with the lecturer\'s email is filed, whatever class was on when it arrived', () async {
    // Wednesday 09:37 is BCSE305L; the lecturer teaches BCSE317L.
    gallery.assets.add(
      asset(
        'w',
        'Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Images/',
        istAt(12, 2, 9, 37),
      ),
    );
    read(
      'w',
      content(
        'Contact Information\nCabin: SJT 411\nEmail: rajkumar.k@vit ac.in\n'
        'Open Hours:\nWednesday: 11:00 am to 1:00 pm',
        labels: [const ImageLabelResult('Whiteboard', 0.9)],
      ),
    );
    await scan();
    final w = (await byId())['w']!;
    expect(w.status, MediaStatus.auto);
    expect(w.classId, idOf['BCSE317L']);
  });
}
