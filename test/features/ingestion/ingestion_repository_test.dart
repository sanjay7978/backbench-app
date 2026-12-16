import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late IngestionRepository repo;
  final base = DateTime.utc(2026, 12, 14, 3, 0);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = IngestionRepository(db, clock: () => DateTime.utc(2026, 12, 16));
    await db
        .into(db.semesters)
        .insert(
          SemestersCompanion.insert(
            name: 'S',
            importedAt: base,
            isActive: const Value(true),
          ),
        );
    for (final id in ['A', 'B']) {
      await db
          .into(db.classSections)
          .insert(
            ClassSectionsCompanion.insert(
              classId: id,
              semesterId: 1,
              courseCode: 'X$id',
              slots: const ['S1'],
            ),
          );
    }
  });
  tearDown(() => db.close());

  Future<void> inbox(String id, DateTime t, {String? suggested}) =>
      repo.upsertMedia(
        MediaItemsCompanion.insert(
          assetId: id,
          source: MediaSource.camera,
          takenAt: Value(t),
          status: Value(MediaStatus.inbox),
          suggestedClassId: Value(suggested),
        ),
      );

  Future<MediaItem> row(String id) async => (await repo.mediaByIds([id]))[id]!;

  test('assign batch sets fields and logs one event per item', () async {
    await inbox('p1', base, suggested: 'B');
    await inbox('p2', base.add(const Duration(minutes: 1)));
    await repo.assignToClass(['p1', 'p2'], 'A');

    final r = await row('p1');
    expect(r.classId, 'A');
    expect(r.status, MediaStatus.auto);
    expect(r.userCorrected, isTrue);
    expect(r.suggestedClassId, isNull);
    expect(r.assignSource, AssignSource.user);

    final events = await db.select(db.assignmentEvents).get();
    expect(events.length, 2);
    final e1 = events.firstWhere((e) => e.assetId == 'p1');
    expect(
      (e1.fromClassId, e1.toClassId, e1.source),
      ('B', 'A', AssignSource.user),
    );
    expect(events.firstWhere((e) => e.assetId == 'p2').fromClassId, isNull);
  });

  test('suggestion propagates only within 30 minutes', () async {
    await inbox('p1', base);
    await inbox('near', base.add(const Duration(minutes: 29)));
    await inbox(
      'nearOther',
      base.subtract(const Duration(minutes: 20)),
      suggested: 'B',
    );
    await inbox('far', base.add(const Duration(minutes: 31)));
    await repo.assignToClass(['p1'], 'A');

    expect((await row('near')).suggestedClassId, 'A');
    expect((await row('nearOther')).suggestedClassId, 'A');
    expect((await row('far')).suggestedClassId, isNull);
    // Status is not changed by a suggestion.
    expect((await row('near')).status, MediaStatus.inbox);
  });

  test('ignore hides the item and logs an event with no target', () async {
    await inbox('p1', base, suggested: 'A');
    await repo.ignore(['p1']);
    final r = await row('p1');
    expect(r.status, MediaStatus.ignored);
    expect(r.userCorrected, isTrue);
    final e = (await db.select(db.assignmentEvents).get()).single;
    expect((e.fromClassId, e.toClassId), ('A', null));
  });

  test(
    'undo restores rows, propagated suggestions and removes events',
    () async {
      await inbox('p1', base, suggested: 'B');
      await inbox('near', base.add(const Duration(minutes: 5)));
      final snap = await repo.assignToClass(['p1'], 'A');
      expect((await row('near')).suggestedClassId, 'A');

      await repo.undo(snap);
      final p1 = await row('p1');
      expect(p1.status, MediaStatus.inbox);
      expect(p1.classId, isNull);
      expect(p1.suggestedClassId, 'B');
      expect(p1.userCorrected, isFalse);
      expect(p1.assignSource, isNull);
      expect((await row('near')).suggestedClassId, isNull);
      expect(await db.select(db.assignmentEvents).get(), isEmpty);
    },
  );

  test('auto counts per class and inbox stream', () async {
    await inbox('p1', base);
    await inbox('p2', base.add(const Duration(hours: 5)));
    await repo.assignToClass(['p1'], 'A');
    expect(await repo.watchAutoCountsByClass().first, {'A': 1});
    expect((await repo.watchInbox().first).map((m) => m.assetId), ['p2']);
  });

  test(
    'acceptSuggestions files each item to its own suggestion; undo restores',
    () async {
      await inbox('p1', base, suggested: 'A');
      await inbox('p2', base.add(const Duration(minutes: 1)), suggested: 'B');
      await inbox('p3', base.add(const Duration(minutes: 2))); // no suggestion
      final snap = await repo.acceptSuggestions(['p1', 'p2', 'p3']);

      final p1 = await row('p1'), p2 = await row('p2'), p3 = await row('p3');
      expect(
        (p1.classId, p1.status, p1.userCorrected),
        ('A', MediaStatus.auto, true),
      );
      expect((p2.classId, p2.status), ('B', MediaStatus.auto));
      expect((p3.classId, p3.status), (null, MediaStatus.inbox));
      final ev = await db.select(db.assignmentEvents).get();
      expect(ev, hasLength(2));
      expect(ev.every((e) => e.source == AssignSource.user), isTrue);

      await repo.undo(snap);
      final u1 = await row('p1'), u2 = await row('p2');
      expect(
        (u1.classId, u1.status, u1.suggestedClassId, u1.userCorrected),
        (null, MediaStatus.inbox, 'A', false),
      );
      expect((u2.status, u2.suggestedClassId), (MediaStatus.inbox, 'B'));
      expect(await db.select(db.assignmentEvents).get(), isEmpty);
    },
  );
}
