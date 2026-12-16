import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/deadlines/data/deadlines_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  late AppDatabase db;
  late DeadlinesRepository repo;
  // "Now": 16 Dec 2026, 10:00 IST (04:30 UTC).
  final now = DateTime.utc(2026, 12, 16, 4, 30);

  DeadlineDraft draft({
    String? classId = 'A',
    DeadlineKind kind = DeadlineKind.quiz,
    String title = 'Quiz 1',
    DateTime? dueAt,
    String? media,
    List<int> reminders = const [],
  }) => DeadlineDraft(
    classId: classId,
    kind: kind,
    title: title,
    dueAt: dueAt ?? DateTime(2026, 12, 18),
    sourceMediaId: media,
    reminders: reminders,
  );

  Future<void> addMedia(String id) => db
      .into(db.mediaItems)
      .insert(
        MediaItemsCompanion.insert(
          assetId: id,
          source: MediaSource.screenshot,
          status: Value(MediaStatus.auto),
        ),
      );

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = DeadlinesRepository(db);
    await db
        .into(db.semesters)
        .insert(
          SemestersCompanion.insert(
            name: 'S',
            importedAt: now,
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

  test('add sets createdAt and no updatedAt; update sets updatedAt', () async {
    final id = await repo.add(draft(), now: now);
    var d = (await repo.getById(id))!;
    expect(d.allDay, isTrue);
    expect(d.updatedAt, isNull);
    expect(d.createdAt.toUtc(), now);

    await repo.update(id, draft(title: 'Quiz 2'), now: now);
    d = (await repo.getById(id))!;
    expect(d.title, 'Quiz 2');
    expect(d.updatedAt, isNotNull);
  });

  test(
    'delete returns a snapshot and restore brings back id and links',
    () async {
      await addMedia('m1');
      await addMedia('m2');
      final id = await repo.add(draft(media: 'm1'));
      await repo.linkMedia(id, 'm2');

      final snap = (await repo.delete(id))!;
      expect(await repo.getById(id), isNull);
      expect(snap.mediaAssetIds, ['m2']);

      await repo.restore(snap);
      expect((await repo.getById(id))!.title, 'Quiz 1');
      expect(await repo.watchMedia(id).first, ['m1', 'm2']);
    },
  );

  test('setDone', () async {
    final id = await repo.add(draft());
    await repo.setDone(id, true);
    expect((await repo.getById(id))!.isDone, isTrue);
  });

  group('watchUpcoming', () {
    test(
      'today all-day included, yesterday and done excluded, soonest first',
      () async {
        await repo.add(draft(title: 'later', dueAt: DateTime(2026, 12, 20)));
        await repo.add(draft(title: 'today', dueAt: DateTime(2026, 12, 16)));
        await repo.add(
          draft(title: 'yesterday', dueAt: DateTime(2026, 12, 15)),
        );
        final done = await repo.add(
          draft(title: 'done', dueAt: DateTime(2026, 12, 17)),
        );
        await repo.setDone(done, true);

        final rows = await repo.watchUpcoming(now: now).first;
        expect([for (final r in rows) r.title], ['today', 'later']);
      },
    );

    test('classIds filter and limit', () async {
      await repo.add(
        draft(classId: 'A', title: 'a1', dueAt: DateTime(2026, 12, 17)),
      );
      await repo.add(
        draft(classId: 'A', title: 'a2', dueAt: DateTime(2026, 12, 19)),
      );
      await repo.add(
        draft(classId: 'B', title: 'b1', dueAt: DateTime(2026, 12, 18)),
      );

      final onlyA = await repo.watchUpcoming(now: now, classIds: {'A'}).first;
      expect([for (final r in onlyA) r.title], ['a1', 'a2']);
      final both = await repo
          .watchUpcoming(now: now, classIds: {'A', 'B'})
          .first;
      expect(both.length, 3);
      final limited = await repo.watchUpcoming(now: now, limit: 2).first;
      expect([for (final r in limited) r.title], ['a1', 'b1']);
    });
  });

  test('watchForClasses includes done and past rows', () async {
    final a = await repo.add(
      draft(title: 'past', dueAt: DateTime(2026, 12, 1)),
    );
    await repo.setDone(a, true);
    await repo.add(draft(classId: 'B'));
    final rows = await repo.watchForClasses({'A'}).first;
    expect([for (final r in rows) r.title], ['past']);
  });

  test('activeFuture: not done and due within the last day or later', () async {
    await repo.add(draft(title: 'old', dueAt: DateTime(2026, 12, 10)));
    await repo.add(draft(title: 'new', dueAt: DateTime(2026, 12, 20)));
    final d = await repo.add(
      draft(title: 'done', dueAt: DateTime(2026, 12, 20)),
    );
    await repo.setDone(d, true);
    final rows = await repo.activeFuture(now);
    expect([for (final r in rows) r.title], ['new']);
  });

  group('R-L7 duplicates', () {
    test('findDuplicate matches class, kind and day only', () async {
      await repo.add(draft());
      expect(
        await repo.findDuplicate(
          'A',
          DeadlineKind.quiz,
          DateTime(2026, 12, 18, 15),
        ),
        isNotNull,
      );
      expect(
        await repo.findDuplicate(
          'B',
          DeadlineKind.quiz,
          DateTime(2026, 12, 18),
        ),
        isNull,
      );
      expect(
        await repo.findDuplicate('A', DeadlineKind.da, DateTime(2026, 12, 18)),
        isNull,
      );
      expect(
        await repo.findDuplicate(
          'A',
          DeadlineKind.quiz,
          DateTime(2026, 12, 19),
        ),
        isNull,
      );
    });

    test('addOrLink links the media to the existing deadline', () async {
      await addMedia('m1');
      await addMedia('m2');
      final first = await repo.addOrLink(draft(media: 'm1'));
      expect(first.linked, isFalse);

      final second = await repo.addOrLink(draft(media: 'm2'));
      expect(second.linked, isTrue);
      expect(second.id, first.id);
      // Same photo again: not linked twice, and its own source is not linked.
      await repo.addOrLink(draft(media: 'm2'));
      await repo.addOrLink(draft(media: 'm1'));
      expect(await repo.watchMedia(first.id).first, ['m1', 'm2']);
      expect((await repo.watchForClasses({'A'}).first).length, 1);
    });
  });

  test(
    'R-L6 dismissed suggestions are idempotent and per photo/date/kind',
    () async {
      await addMedia('m1');
      final day = DateTime(2026, 11, 18);
      await repo.dismissSuggestion('m1', day, DeadlineKind.quiz);
      await repo.dismissSuggestion('m1', day, DeadlineKind.quiz);
      expect(await repo.isDismissed('m1', day, DeadlineKind.quiz), isTrue);
      expect(await repo.isDismissed('m1', day, DeadlineKind.da), isFalse);
      expect(
        await repo.isDismissed('m1', DateTime(2026, 11, 19), DeadlineKind.quiz),
        isFalse,
      );
      expect(await repo.dismissedKeysFor('m1'), {'2026-11-18|quiz'});
    },
  );

  test('deleting a media row removes its links and dismissals', () async {
    await addMedia('m1');
    await addMedia('m2');
    final id = await repo.add(draft(media: 'm1'));
    await repo.linkMedia(id, 'm2');
    await repo.dismissSuggestion(
      'm2',
      DateTime(2026, 11, 18),
      DeadlineKind.quiz,
    );

    await (db.delete(db.mediaItems)..where((m) => m.assetId.equals('m2'))).go();
    expect(await db.select(db.deadlineMedia).get(), isEmpty);
    expect(await db.select(db.dismissedSuggestions).get(), isEmpty);

    // Removing the source photo only clears sourceMediaId.
    await (db.delete(db.mediaItems)..where((m) => m.assetId.equals('m1'))).go();
    expect((await repo.getById(id))!.sourceMediaId, isNull);
  });
}
