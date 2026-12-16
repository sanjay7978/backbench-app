import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// R-G3: FTS5 over OCR text + note, joined with class / subject.
void main() {
  late AppDatabase db;
  late IngestionRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = IngestionRepository(db);
    await db
        .into(db.semesters)
        .insert(
          SemestersCompanion.insert(
            name: 'S',
            importedAt: DateTime.utc(2026, 11, 1),
          ),
        );
    await db
        .into(db.courses)
        .insert(
          CoursesCompanion.insert(
            semesterId: 1,
            code: 'BCSE305L',
            title: 'Embedded Systems',
          ),
        );
    await db
        .into(db.classSections)
        .insert(
          ClassSectionsCompanion.insert(
            classId: 'C1',
            semesterId: 1,
            courseCode: 'BCSE305L',
            slots: const ['A1'],
          ),
        );
  });
  tearDown(() => db.close());

  Future<void> add(
    String id, {
    String? ocr,
    String? classId,
    MediaStatus status = MediaStatus.auto,
  }) async {
    await repo.upsertMedia(
      MediaItemsCompanion.insert(
        assetId: id,
        source: MediaSource.camera,
        takenAt: Value(DateTime.utc(2026, 12, 14, 3)),
        status: Value(status),
        classId: Value(classId),
      ),
    );
    if (ocr != null) {
      await repo.saveContent(
        id,
        ocrText: ocr,
        ocrBlocksJson: null,
        ocrConf: null,
        labelsJson: null,
        faceRatio: 0,
        textNorm: ocr.toUpperCase(),
        visualType: null,
        visualConf: null,
        pipelineVersion: 5,
      );
    }
  }

  test('finds by prefix, returns snippet, subject and date', () async {
    await add('a', ocr: 'Interrupt latency and the scheduler', classId: 'C1');
    await add('b', ocr: 'Unrelated canteen menu');
    final hits = await repo.search('sched');
    expect(hits.length, 1);
    final h = hits.single;
    expect(h.assetId, 'a');
    expect(h.snippet, contains('${searchMarkStart}scheduler$searchMarkEnd'));
    expect(h.classId, 'C1');
    expect(h.courseCode, 'BCSE305L');
    expect(h.courseTitle, 'Embedded Systems');
    expect(h.takenAt, isNotNull);
  });

  test('all words must match; operators in the query are harmless', () async {
    await add('a', ocr: 'deadlock avoidance banker algorithm');
    expect((await repo.search('deadlock banker')).length, 1);
    expect(await repo.search('deadlock canteen'), isEmpty);
    expect(await repo.search('"" OR * ) NEAR('), isEmpty);
    expect(await repo.search('   '), isEmpty);
  });

  test('ignored / excluded / duplicate photos are not searchable', () async {
    await add('a', ocr: 'secret words', status: MediaStatus.ignored);
    await add('b', ocr: 'secret words', status: MediaStatus.duplicate);
    await add('c', ocr: 'secret words', status: MediaStatus.inbox);
    expect((await repo.search('secret')).map((h) => h.assetId), ['c']);
  });

  test('notes are indexed and re-indexed on change (R-G3)', () async {
    await add('a', ocr: 'plain board text');
    expect(await repo.search('cat1'), isEmpty);
    await repo.setNote('a', 'sir said important for CAT1');
    expect((await repo.search('cat1')).single.assetId, 'a');
    // OCR text still searchable, old note replaced.
    await repo.setNote('a', 'viva tomorrow');
    expect(await repo.search('cat1'), isEmpty);
    expect((await repo.search('viva')).length, 1);
    expect((await repo.search('board')).length, 1);
    await repo.setNote('a', null);
    expect(await repo.search('viva'), isEmpty);
  });

  test('saving content twice keeps a single FTS row', () async {
    await add('a', ocr: 'first reading');
    await add('a', ocr: 'second reading');
    expect(await repo.search('first'), isEmpty);
    expect((await repo.search('second')).length, 1);
    expect((await db.select(db.mediaFts).get()).length, 1);
  });

  test('deleting a photo removes its FTS row', () async {
    await add('a', ocr: 'vanishing text');
    await repo.deleteByIds(['a']);
    expect(await repo.search('vanishing'), isEmpty);
    expect(await db.select(db.mediaFts).get(), isEmpty);
  });
}
