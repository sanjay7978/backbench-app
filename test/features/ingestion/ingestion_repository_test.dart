import 'dart:convert';

import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:backbench/features/ingestion/rules/time_rules.dart';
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
    expect(r.status, MediaStatus.user);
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
        ('A', MediaStatus.user, true),
      );
      expect((p2.classId, p2.status), ('B', MediaStatus.user));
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

  // R-M1
  test('assign sets status user and logs assign_debug + from/to', () async {
    await inbox('p1', base, suggested: 'B');
    await repo.updateRow(
      'p1',
      const MediaItemsCompanion(
        assignDebug: Value('{"stage":"time","score":0.6}'),
      ),
    );
    final snap = await repo.assignToClass(['p1'], 'A');
    final r = await row('p1');
    expect(
      (r.status, r.userCorrected, r.assignSource),
      (MediaStatus.user, true, AssignSource.user),
    );
    final ev = (await db.select(db.assignmentEvents).get()).single;
    final sig = jsonDecode(ev.signalsJson!) as Map<String, dynamic>;
    expect((sig['stage'], sig['score']), ('time', 0.6));
    expect((sig['from'], sig['to']), ('B', 'A'));

    // Subject queries include user rows.
    expect((await repo.watchMediaForClass('A').first).map((m) => m.assetId), [
      'p1',
    ]);
    expect((await repo.watchAutoCountsByClass().first)['A'], 1);

    // Undo restores the previous status.
    await repo.undo(snap);
    expect((await row('p1')).status, MediaStatus.inbox);
  });

  // R-I7
  test('rescueToInbox marks the row user-corrected; undo restores', () async {
    await repo.upsertMedia(
      MediaItemsCompanion.insert(
        assetId: 'ig',
        source: MediaSource.camera,
        takenAt: Value(base),
        status: Value(MediaStatus.ignored),
        tags: const Value(['R-E1']),
      ),
    );
    expect((await repo.watchIgnored().first).map((m) => m.assetId), ['ig']);
    final snap = await repo.rescueToInbox(['ig']);
    final r = await row('ig');
    expect((r.status, r.userCorrected), (MediaStatus.inbox, true));
    expect(await repo.watchIgnored().first, isEmpty);
    await repo.undo(snap);
    expect((await row('ig')).status, MediaStatus.ignored);
  });

  // R-M4
  test('lectureNeighbourRows: +-20 min, same source, not user rows', () async {
    await inbox('a', base);
    await inbox('near', base.add(const Duration(minutes: 15)));
    await inbox('far', base.add(const Duration(minutes: 25)));
    await inbox('mine', base.add(const Duration(minutes: 5)));
    await repo.assignToClass(['mine'], 'B'); // user-owned
    final moved = await row('a');
    final n = await repo.lectureNeighbourRows(moved, 'A');
    expect(n.map((m) => m.assetId), ['near']);
  });

  // R-M3
  test('userCameraMoves + slot override save/revert', () async {
    await inbox('a', base);
    await inbox('b', base.add(const Duration(minutes: 1)));
    await repo.assignToClass(['a', 'b'], 'A');
    final moves = await repo.userCameraMoves({'A', 'B'});
    expect(moves.map((m) => m.assetId).toSet(), {'a', 'b'});
    final specs = [const SlotOverrideSpec(1, 480, 'A')];
    final prev = await repo.saveSlotOverrides(1, specs);
    expect(prev, isEmpty);
    expect((await repo.slotOverrideSpecs(1)).single.classId, 'A');
    await repo.revertSlotOverrides(1, specs, prev);
    expect(await repo.slotOverrideSpecs(1), isEmpty);
  });

  group('photo_evidence', () {
    PhotoEvidenceCompanion row(
      String id, {
      String bucket = 'auto',
      double? p,
    }) => PhotoEvidenceCompanion(
      assetId: Value(id),
      pipelineVersion: const Value(12),
      bucket: Value(bucket),
      pStudy: Value(p),
      features: const Value('{"tau":1.0}'),
    );

    test('replaceEvidence writes, then replaces the whole row', () async {
      await inbox('e1', base);
      await repo.replaceEvidence(row('e1', p: 0.9));
      var e = (await repo.evidenceOf('e1'))!;
      expect((e.bucket, e.pStudy), ('auto', 0.9));
      // A later row without scores leaves no stale value behind.
      await repo.replaceEvidence(row('e1', bucket: 'excluded'));
      e = (await repo.evidenceOf('e1'))!;
      expect((e.bucket, e.pStudy), ('excluded', null));
      expect(await repo.evidenceOf('missing'), isNull);
    });

    test(
      'markEvidenceDuplicate keeps the scores, or inserts a fallback',
      () async {
        await inbox('d1', base);
        await inbox('d2', base);
        await repo.replaceEvidence(row('d1', p: 0.7));
        await repo.markEvidenceDuplicate('d1', row('d1', bucket: 'duplicate'));
        await repo.markEvidenceDuplicate('d2', row('d2', bucket: 'duplicate'));
        final m = await repo.evidenceByIds(['d1', 'd2', 'zzz']);
        expect(m.keys.toSet(), {'d1', 'd2'});
        expect((m['d1']!.bucket, m['d1']!.pStudy), ('duplicate', 0.7));
        expect(m['d2']!.bucket, 'duplicate');
      },
    );

    test('deleting the photo deletes its evidence row', () async {
      await inbox('x1', base);
      await repo.replaceEvidence(row('x1'));
      await repo.deleteByIds(['x1']);
      expect(await repo.evidenceOf('x1'), isNull);
    });
  });
}
