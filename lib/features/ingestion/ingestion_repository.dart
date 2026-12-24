import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';
import '../subjects/syllabus/course_profile_store.dart';
import 'decide/keyword_profile.dart';
import 'ingestion_config.dart';
import 'rules/learning_rules.dart';
import 'rules/time_rules.dart' show SlotOverrideSpec;

/// Database access for scanned media and the assignment log.
class IngestionRepository {
  IngestionRepository(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;
  final AppDatabase _db;
  final DateTime Function() _now;

  /// Runs [action] as one all-or-nothing database transaction.
  Future<T> inTransaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  /// Existing rows for [ids] (keyed by asset id). Chunked because SQLite
  /// limits how many `?` parameters one query may have.
  Future<Map<String, MediaItem>> mediaByIds(Iterable<String> ids) async {
    final out = <String, MediaItem>{};
    final all = ids.toList();
    for (var i = 0; i < all.length; i += 500) {
      final chunk = all.sublist(i, i + 500 > all.length ? all.length : i + 500);
      final rows = await (_db.select(
        _db.mediaItems,
      )..where((m) => m.assetId.isIn(chunk))).get();
      for (final r in rows) {
        out[r.assetId] = r;
      }
    }
    return out;
  }

  /// Inserts a new row, or updates an existing one. For rows the user has
  /// corrected, only harmless metadata is refreshed: class, status,
  /// suggestion, confidence and source are never touched.
  Future<void> upsertMedia(MediaItemsCompanion item) async {
    final id = item.assetId.value;
    final existing = await (_db.select(
      _db.mediaItems,
    )..where((m) => m.assetId.equals(id))).getSingleOrNull();
    if (existing == null) {
      await _db.into(_db.mediaItems).insert(item);
      return;
    }
    final update = existing.userCorrected
        ? item.copyWith(
            classId: const Value.absent(),
            suggestedClassId: const Value.absent(),
            assignConfidence: const Value.absent(),
            assignSource: const Value.absent(),
            status: const Value.absent(),
            userCorrected: const Value.absent(),
          )
        : item;
    await (_db.update(
      _db.mediaItems,
    )..where((m) => m.assetId.equals(id))).write(update);
  }

  Future<int> logEvent({
    required String assetId,
    String? fromClassId,
    String? toClassId,
    required AssignSource source,
    double? confidence,
    required DateTime at,
    String? signalsJson,
  }) => _db
      .into(_db.assignmentEvents)
      .insert(
        AssignmentEventsCompanion.insert(
          assetId: assetId,
          fromClassId: Value(fromClassId),
          toClassId: Value(toClassId),
          source: source,
          confidence: Value(confidence),
          at: at,
          signalsJson: Value(signalsJson),
        ),
      );

  Future<void> deleteByIds(Iterable<String> ids) async {
    final all = ids.toList();
    for (var i = 0; i < all.length; i += 500) {
      final chunk = all.sublist(i, i + 500 > all.length ? all.length : i + 500);
      await (_db.delete(
        _db.mediaItems,
      )..where((m) => m.assetId.isIn(chunk))).go();
      // The FTS table has no foreign key; clean it by hand (R-G3).
      await (_db.delete(
        _db.mediaFts,
      )..where((f) => f.assetId.isIn(chunk))).go();
    }
    // The foreign key already cleared duplicate_of of the copies. A copy
    // without its primary would stay hidden forever, so send it back through
    // the scan (pipeline_version 0 = "re-evaluate me", status pending).
    await (_db.update(_db.mediaItems)..where(
          (m) =>
              m.status.equals(MediaStatus.duplicate.name) &
              m.duplicateOf.isNull(),
        ))
        .write(
          const MediaItemsCompanion(
            status: Value(MediaStatus.pending),
            pipelineVersion: Value(0),
          ),
        );
  }

  /// Marks rows as seen by a scan without changing anything else (R-C7 skips
  /// and R-00 user rows).
  Future<void> touchSeen(Iterable<String> ids, DateTime at) async {
    final all = ids.toList();
    for (var i = 0; i < all.length; i += 500) {
      final chunk = all.sublist(i, i + 500 > all.length ? all.length : i + 500);
      await (_db.update(_db.mediaItems)..where((m) => m.assetId.isIn(chunk)))
          .write(MediaItemsCompanion(lastSeenAt: Value(at)));
    }
  }

  /// Partial update of one row (only the fields given in [c] change).
  Future<void> updateRow(String assetId, MediaItemsCompanion c) =>
      _updateRow(assetId, c);

  /// Asset ids that still need the R-E quality pass, newest first: rows the
  /// scan may sort (not excluded, ignored, duplicate or user-owned) that
  /// have no blur score yet, or were made by older rules. This is what makes
  /// the pass resumable.
  Future<List<String>> assetIdsNeedingQuality(int pipelineVersion) async {
    final m = _db.mediaItems;
    final rows =
        await (_db.selectOnly(m)
              ..addColumns([m.assetId])
              ..where(
                m.userCorrected.equals(false) &
                    (m.blurScore.isNull() |
                        m.pipelineVersion.isSmallerThanValue(pipelineVersion)) &
                    m.status.isIn([
                      MediaStatus.auto.name,
                      MediaStatus.inbox.name,
                      MediaStatus.pending.name,
                      MediaStatus.general.name,
                    ]),
              )
              ..orderBy([OrderingTerm.desc(m.takenAt)]))
            .get();
    return [for (final r in rows) r.read(m.assetId)!];
  }

  /// Rows that can take part in duplicate detection (they have a hash and
  /// are still in play), oldest first.
  Future<List<MediaItem>> rowsForDuplicates() =>
      (_db.select(_db.mediaItems)
            ..where(
              (m) =>
                  m.phash.isNotNull() &
                  m.status.isIn([
                    MediaStatus.auto.name,
                    MediaStatus.inbox.name,
                    MediaStatus.pending.name,
                    MediaStatus.general.name,
                    MediaStatus.user.name,
                  ]),
            )
            ..orderBy([(m) => OrderingTerm.asc(m.takenAt)]))
          .get();

  /// Re-points copies of [oldPrimaries] to [newPrimaryOf] (a chain: A was the
  /// primary, now B is, so A's own copies follow).
  Future<void> repointDuplicates(Map<String, String> newPrimaryOf) async {
    for (final e in newPrimaryOf.entries) {
      await (_db.update(_db.mediaItems)
            ..where((m) => m.duplicateOf.equals(e.key)))
          .write(MediaItemsCompanion(duplicateOf: Value(e.value)));
    }
  }

  Future<List<String>> allAssetIds() async {
    final rows = await (_db.selectOnly(
      _db.mediaItems,
    )..addColumns([_db.mediaItems.assetId])).get();
    return [for (final r in rows) r.read(_db.mediaItems.assetId)!];
  }

  Future<Map<MediaStatus, int>> countsByStatus() =>
      _countsByStatus().get().then(Map.fromEntries);

  /// The same, live (scanning screen).
  Stream<Map<MediaStatus, int>> watchCountsByStatus() =>
      _countsByStatus().watch().map(Map.fromEntries);

  Selectable<MapEntry<MediaStatus, int>> _countsByStatus() {
    final count = _db.mediaItems.assetId.count();
    final q = _db.selectOnly(_db.mediaItems)
      ..addColumns([_db.mediaItems.status, count])
      ..groupBy([_db.mediaItems.status]);
    return q.map(
      // Column type is a textEnum, so read it as the converted enum.
      (r) =>
          MapEntry(r.readWithConverter(_db.mediaItems.status)!, r.read(count)!),
    );
  }

  /// Statuses that mean "filed under a class". `auto` + `userCorrected`
  /// rows from before schema v3 are also filed (they are `auto`).
  static final _filedStatuses = [MediaStatus.auto.name, MediaStatus.user.name];

  /// Auto-filed photos of one class, newest first (live). Includes the
  /// duplicates of those photos (they carry `duplicateOf`).
  Stream<List<MediaItem>> watchMediaForClass(String classId) =>
      watchMediaForClasses([classId]);

  /// Auto-filed photos of several classes (e.g. theory + lab of one course),
  /// newest first (live), plus their `duplicate` copies so the subject page
  /// can fold them behind the primary ("+N").
  Stream<List<MediaItem>> watchMediaForClasses(Iterable<String> classIds) {
    final ids = classIds.toList();
    final primaries = _db.selectOnly(_db.mediaItems)
      ..addColumns([_db.mediaItems.assetId])
      ..where(
        _db.mediaItems.classId.isIn(ids) &
            _db.mediaItems.status.isIn(_filedStatuses),
      );
    return (_db.select(_db.mediaItems)
          ..where(
            (m) =>
                (m.classId.isIn(ids) & m.status.isIn(_filedStatuses)) |
                (m.status.equals(MediaStatus.duplicate.name) &
                    m.duplicateOf.isInQuery(primaries)),
          )
          ..orderBy([(m) => OrderingTerm.desc(m.takenAt)]))
        .watch();
  }

  /// R-I2: General items with the classes each is linked to, newest first
  /// (live). An item without links is still listed (empty `classIds`).
  Stream<List<GeneralItem>> watchGeneral() {
    final q =
        _db.select(_db.mediaItems).join([
            leftOuterJoin(
              _db.mediaLinks,
              _db.mediaLinks.assetId.equalsExp(_db.mediaItems.assetId),
            ),
          ])
          ..where(_db.mediaItems.status.equals(MediaStatus.general.name))
          ..orderBy([OrderingTerm.desc(_db.mediaItems.takenAt)]);
    return q.watch().map((rows) {
      final items = <String, MediaItem>{}; // keeps the query order
      final links = <String, Set<String>>{};
      for (final r in rows) {
        final m = r.readTable(_db.mediaItems);
        items[m.assetId] = m;
        final l = r.readTableOrNull(_db.mediaLinks);
        (links[m.assetId] ??= {}).addAll([?l?.classId]);
      }
      return [
        for (final e in items.entries) GeneralItem(e.value, links[e.key]!),
      ];
    });
  }

  /// Inbox items, newest first (live).
  Stream<List<MediaItem>> watchInbox() =>
      (_db.select(_db.mediaItems)
            ..where((m) => m.status.equals(MediaStatus.inbox.name))
            ..orderBy([(m) => OrderingTerm.desc(m.takenAt)]))
          .watch();

  /// One row (live); null once it is deleted.
  Stream<MediaItem?> watchMedia(String assetId) => (_db.select(
    _db.mediaItems,
  )..where((m) => m.assetId.equals(assetId))).watchSingleOrNull();

  /// Auto-filed photo count per class id (live).
  Stream<Map<String, int>> watchAutoCountsByClass() {
    final count = _db.mediaItems.assetId.count();
    final q = _db.selectOnly(_db.mediaItems)
      ..addColumns([_db.mediaItems.classId, count])
      ..where(
        _db.mediaItems.status.isIn(_filedStatuses) &
            _db.mediaItems.classId.isNotNull(),
      )
      ..groupBy([_db.mediaItems.classId]);
    return q.watch().map(
      (rows) => {
        for (final r in rows) r.read(_db.mediaItems.classId)!: r.read(count)!,
      },
    );
  }

  /// Class, time and doc type of every filed photo (live). Light query for
  /// the Home exam banner, which only needs to count subjects per portion.
  Stream<List<({String classId, DateTime? takenAt, DocType? docType})>>
  watchFiledMeta() {
    final m = _db.mediaItems;
    final q = _db.selectOnly(m)
      ..addColumns([m.classId, m.takenAt, m.docType])
      ..where(m.status.isIn(_filedStatuses) & m.classId.isNotNull());
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          (
            classId: r.read(m.classId)!,
            takenAt: r.read(m.takenAt),
            docType: r.readWithConverter<DocType?, String>(m.docType),
          ),
      ],
    );
  }

  /// User action: file [ids] under [classId]. Also suggests [classId] for
  /// other inbox items taken within [suggestionWindow] of any of them.
  /// Returns a snapshot for [undo].
  Future<UndoSnapshot> assignToClass(Iterable<String> ids, String classId) =>
      _db.transaction(() async {
        final rows = (await mediaByIds(ids)).values.toList();
        final at = _now().toUtc();
        final snapshot = <MediaItem>[...rows];
        final events = <int>[];

        for (final r in rows) {
          await _updateRow(
            r.assetId,
            MediaItemsCompanion(
              classId: Value(classId),
              suggestedClassId: const Value(null),
              status: const Value(MediaStatus.user), // R-M1
              userCorrected: const Value(true),
              duplicateOf: const Value(null),
              assignSource: const Value(AssignSource.user),
              assignConfidence: const Value(1.0),
            ),
          );
          events.add(
            await logEvent(
              assetId: r.assetId,
              fromClassId: r.classId ?? r.suggestedClassId,
              toClassId: classId,
              source: AssignSource.user,
              at: at,
              signalsJson: correctionSignals(
                r,
                r.classId ?? r.suggestedClassId,
                classId,
              ),
            ),
          );
        }

        // Suggestion propagation: photos taken around the same time probably
        // belong to the same class. Status stays inbox: the user still decides.
        final times = [for (final r in rows) ?r.takenAt];
        if (times.isNotEmpty) {
          final lo = times.reduce((a, b) => a.isBefore(b) ? a : b);
          final hi = times.reduce((a, b) => a.isAfter(b) ? a : b);
          final taken = {for (final r in rows) r.assetId};
          final candidates =
              await (_db.select(_db.mediaItems)..where(
                    (m) =>
                        m.status.equals(MediaStatus.inbox.name) &
                        m.takenAt.isBetweenValues(
                          lo.subtract(suggestionWindow),
                          hi.add(suggestionWindow),
                        ),
                  ))
                  .get();
          for (final c in candidates) {
            final t = c.takenAt;
            if (t == null || taken.contains(c.assetId)) continue;
            if (c.suggestedClassId == classId) continue;
            final near = times.any(
              (x) => x.difference(t).abs() <= suggestionWindow,
            );
            if (!near) continue;
            snapshot.add(c);
            await _updateRow(
              c.assetId,
              MediaItemsCompanion(suggestedClassId: Value(classId)),
            );
          }
        }
        await _afterUserMove(rows, toClassId: classId);
        return UndoSnapshot(snapshot, events);
      });

  /// User action: file each of [ids] (inbox items) under its own
  /// [MediaItem.suggestedClassId]. Items without a suggestion are skipped.
  /// One transaction, one snapshot for [undo]. Unlike [assignToClass] it does
  /// not spread suggestions to neighbours: every suggestion is already set.
  Future<UndoSnapshot> acceptSuggestions(Iterable<String> ids) =>
      _db.transaction(() async {
        final rows = (await mediaByIds(ids)).values
            .where((r) => r.suggestedClassId != null)
            .toList();
        final at = _now().toUtc();
        final events = <int>[];
        for (final r in rows) {
          final to = r.suggestedClassId!;
          await _updateRow(
            r.assetId,
            MediaItemsCompanion(
              classId: Value(to),
              suggestedClassId: const Value(null),
              status: const Value(MediaStatus.user), // R-M1
              userCorrected: const Value(true),
              duplicateOf: const Value(null),
              assignSource: const Value(AssignSource.user),
              assignConfidence: const Value(1.0),
            ),
          );
          events.add(
            await logEvent(
              assetId: r.assetId,
              fromClassId: r.classId ?? r.suggestedClassId,
              toClassId: to,
              source: AssignSource.user,
              at: at,
              signalsJson: correctionSignals(
                r,
                r.classId ?? r.suggestedClassId,
                to,
              ),
            ),
          );
        }
        await _afterUserMove(rows);
        return UndoSnapshot(rows, events);
      });

  /// User action: hide [ids] from the app (the gallery photo is untouched).
  Future<UndoSnapshot> ignore(Iterable<String> ids) =>
      _db.transaction(() async {
        final rows = (await mediaByIds(ids)).values.toList();
        final at = _now().toUtc();
        final events = <int>[];
        for (final r in rows) {
          await _updateRow(
            r.assetId,
            const MediaItemsCompanion(
              classId: Value(null),
              suggestedClassId: Value(null),
              status: Value(MediaStatus.ignored),
              userCorrected: Value(true),
              assignSource: Value(AssignSource.user),
            ),
          );
          events.add(
            await logEvent(
              assetId: r.assetId,
              fromClassId: r.classId ?? r.suggestedClassId,
              source: AssignSource.user,
              at: at,
            ),
          );
        }
        await _afterUserMove(rows);
        return UndoSnapshot(rows, events);
      });

  /// Reverts a user action: restores the rows and drops its log events.
  Future<void> undo(UndoSnapshot s) => _db.transaction(() async {
    final before = await mediaByIds(s.rows.map((r) => r.assetId));
    for (final r in s.rows) {
      await _updateRow(
        r.assetId,
        MediaItemsCompanion(
          classId: Value(r.classId),
          suggestedClassId: Value(r.suggestedClassId),
          status: Value(r.status),
          userCorrected: Value(r.userCorrected),
          assignSource: Value(r.assignSource),
          assignConfidence: Value(r.assignConfidence),
          duplicateOf: Value(r.duplicateOf),
        ),
      );
    }
    await (_db.delete(
      _db.assignmentEvents,
    )..where((e) => e.id.isIn(s.eventIds))).go();
    await refreshKeywordProfiles(
      {
        for (final r in s.rows) ...[r.classId, before[r.assetId]?.classId],
      }.whereType<String>(),
    );
  });

  /// R-I7: the user rescues ignored/duplicate rows into the Inbox. Marked
  /// user-corrected so the scanner never ignores them again (R-00).
  Future<UndoSnapshot> rescueToInbox(Iterable<String> ids) =>
      _db.transaction(() async {
        final rows = (await mediaByIds(ids)).values.toList();
        final at = _now().toUtc();
        final events = <int>[];
        for (final r in rows) {
          await _updateRow(
            r.assetId,
            const MediaItemsCompanion(
              status: Value(MediaStatus.inbox),
              userCorrected: Value(true),
              assignSource: Value(AssignSource.user),
              duplicateOf: Value(null),
            ),
          );
          events.add(
            await logEvent(
              assetId: r.assetId,
              fromClassId: r.classId,
              source: AssignSource.user,
              at: at,
              signalsJson: correctionSignals(r, r.classId, null),
            ),
          );
        }
        await _afterUserMove(rows);
        return UndoSnapshot(rows, events);
      });

  /// Ignored and duplicate rows, newest first (live), for R-I7.
  Stream<List<MediaItem>> watchIgnored() =>
      (_db.select(_db.mediaItems)
            ..where(
              (m) => m.status.isIn([
                MediaStatus.ignored.name,
                MediaStatus.duplicate.name,
              ]),
            )
            ..orderBy([(m) => OrderingTerm.desc(m.takenAt)]))
          .watch();

  /// R-M4: other photos of the same lecture as [moved], now moved to
  /// [toClassId].
  Future<List<MediaItem>> lectureNeighbourRows(
    MediaItem moved,
    String toClassId,
  ) async {
    final t = moved.takenAt;
    if (t == null) return const [];
    final rows =
        await (_db.select(_db.mediaItems)..where(
              (m) =>
                  m.status.isIn([
                    MediaStatus.inbox.name,
                    MediaStatus.auto.name,
                    MediaStatus.pending.name,
                  ]) &
                  m.takenAt.isBetweenValues(
                    t.subtract(lectureNeighbourWindow),
                    t.add(lectureNeighbourWindow),
                  ),
            ))
            .get();
    final keep = lectureNeighbours(
      movedId: moved.assetId,
      movedAt: t,
      movedSource: moved.source,
      toClassId: toClassId,
      candidates: [
        for (final r in rows)
          NeighbourCandidate(
            assetId: r.assetId,
            takenAt: r.takenAt,
            source: r.source,
            status: r.status,
            userCorrected: r.userCorrected,
            classId: r.classId,
          ),
      ],
    ).toSet();
    return [
      for (final r in rows)
        if (keep.contains(r.assetId)) r,
    ];
  }

  /// R-M3: the user's latest move per camera photo (current semester's
  /// classes only), from the event log. A move that was undone has no event.
  Future<List<UserMove>> userCameraMoves(Set<String> classIds) async {
    final e = _db.assignmentEvents;
    final events =
        await (_db.select(e)
              ..where(
                (x) =>
                    x.source.equals(AssignSource.user.name) &
                    x.toClassId.isIn(classIds),
              )
              ..orderBy([(x) => OrderingTerm.asc(x.id)]))
            .get();
    final latest = <String, AssignmentEvent>{};
    for (final ev in events) {
      latest[ev.assetId] = ev; // later events win
    }
    final rows = await mediaByIds(latest.keys);
    return [
      for (final ev in latest.values)
        if (rows[ev.assetId] case final r?
            when r.takenAt != null &&
                r.userCorrected &&
                (r.source == MediaSource.camera ||
                    r.source == MediaSource.inApp) &&
                r.classId == ev.toClassId)
          UserMove(r.assetId, r.takenAt!, ev.toClassId!),
    ];
  }

  /// Current R-M3 overrides of [semesterId].
  Future<List<SlotOverrideSpec>> slotOverrideSpecs(int semesterId) async => [
    for (final o in await (_db.select(
      _db.slotOverrides,
    )..where((o) => o.semesterId.equals(semesterId))).get())
      SlotOverrideSpec(o.weekday, o.startMin, o.classId),
  ];

  /// R-M3: stores the learned overrides; returns the rows they replaced so
  /// [revertSlotOverrides] can restore them.
  Future<List<SlotOverride>> saveSlotOverrides(
    int semesterId,
    List<SlotOverrideSpec> specs,
  ) => _db.transaction(() async {
    final previous = <SlotOverride>[];
    for (final s in specs) {
      final old =
          await (_db.select(_db.slotOverrides)..where(
                (o) =>
                    o.semesterId.equals(semesterId) &
                    o.weekday.equals(s.weekday) &
                    o.startMin.equals(s.startMin),
              ))
              .getSingleOrNull();
      if (old != null) previous.add(old);
      await _db
          .into(_db.slotOverrides)
          .insertOnConflictUpdate(
            SlotOverride(
              semesterId: semesterId,
              weekday: s.weekday,
              startMin: s.startMin,
              classId: s.classId,
            ),
          );
    }
    return previous;
  });

  /// Undo of [saveSlotOverrides].
  Future<void> revertSlotOverrides(
    int semesterId,
    List<SlotOverrideSpec> specs,
    List<SlotOverride> previous,
  ) => _db.transaction(() async {
    for (final s in specs) {
      await (_db.delete(_db.slotOverrides)..where(
            (o) =>
                o.semesterId.equals(semesterId) &
                o.weekday.equals(s.weekday) &
                o.startMin.equals(s.startMin),
          ))
          .go();
    }
    for (final p in previous) {
      await _db.into(_db.slotOverrides).insertOnConflictUpdate(p);
    }
  });

  // ---- M3b: sorting decisions (F, D2, H, I, J), keyword profiles ----------

  /// Section N after a user correction: the photos taken within
  /// [IngestionConfig.neighborFarMin] of [moved] that are still `auto` or
  /// `inbox` are marked as needing a new decision (the user's move is a
  /// signal for them, R-H8/R-H10), and R-M2 keeps the keyword profiles of
  /// the source and target classes current.
  Future<void> _afterUserMove(
    Iterable<MediaItem> moved, {
    String? toClassId,
  }) async {
    await refreshKeywordProfiles(
      {
        toClassId,
        for (final r in moved) ...[r.classId, r.suggestedClassId],
      }.whereType<String>(),
    );
    await invalidateSortingAround([for (final r in moved) ?r.takenAt]);
  }

  /// Marks `auto`/`inbox` rows near [times] as unsorted (phase 4 redoes them).
  Future<void> invalidateSortingAround(Iterable<DateTime> times) async {
    final win = Duration(minutes: IngestionConfig.neighborFarMin);
    for (final t in times) {
      final rows =
          await (_db.select(_db.mediaItems)..where(
                (m) =>
                    m.userCorrected.equals(false) &
                    m.status.isIn([
                      MediaStatus.auto.name,
                      MediaStatus.inbox.name,
                    ]) &
                    m.takenAt.isBetweenValues(t.subtract(win), t.add(win)),
              ))
              .get();
      for (final r in rows) {
        final dbg = r.assignDebug;
        if (dbg == null || !dbg.contains('"sorted"')) continue;
        try {
          final m = (jsonDecode(dbg) as Map).cast<String, Object?>()
            ..remove('sorted');
          await _updateRow(
            r.assetId,
            MediaItemsCompanion(assignDebug: Value(jsonEncode(m))),
          );
        } catch (_) {}
      }
    }
  }

  /// Rows phase 4 has to decide: not user-owned, not excluded/duplicate, without a `sorted` marker of the current
  /// pipeline version in `assign_debug`.
  Future<List<MediaItem>> rowsNeedingSorting(int pipelineVersion) async {
    final m = _db.mediaItems;
    final rows =
        await (_db.select(m)..where(
              (r) =>
                  r.userCorrected.equals(false) &
                  r.source.isNotIn([
                    MediaSource.shared.name,
                    MediaSource.inApp.name,
                  ]) &
                  r.status.isIn([
                    MediaStatus.pending.name,
                    MediaStatus.inbox.name,
                    MediaStatus.auto.name,
                    MediaStatus.general.name,
                    MediaStatus.ignored.name,
                  ]) &
                  (r.assignDebug.isNull() |
                      (r.assignDebug.like('%"sorted":$pipelineVersion,%') |
                              r.assignDebug.like(
                                '%"sorted":$pipelineVersion}%',
                              ))
                          .not()),
            ))
            .get();
    return rows;
  }

  /// All sortable rows taken in [fromUtc, toUtc): the day's context for
  /// phase 4 (user rows included, they are neighbours and day statistics).
  Future<List<MediaItem>> rowsInRange(DateTime fromUtc, DateTime toUtc) async {
    final rows =
        await (_db.select(_db.mediaItems)..where(
              (m) =>
                  m.takenAt.isBiggerOrEqualValue(fromUtc) &
                  m.takenAt.isSmallerThanValue(toUtc) &
                  m.status.isIn([
                    MediaStatus.pending.name,
                    MediaStatus.inbox.name,
                    MediaStatus.auto.name,
                    MediaStatus.general.name,
                    MediaStatus.ignored.name,
                    MediaStatus.user.name,
                  ]),
            ))
            .get();
    return rows;
  }

  /// Stores one phase 4 decision (and its R-I2 links). R-00: a row the user
  /// has touched meanwhile is left alone. Returns false then.
  Future<bool> saveSorting(
    String assetId, {
    required MediaStatus status,
    required String? classId,
    required String? suggestedClassId,
    required String? secondSuggestedClassId,
    required double? confidence,
    required AssignSource assignSource,
    required DocType? docType,
    required String? visualType,
    required List<String> tags,
    required String assignDebugJson,
    required List<String> links,
    PhotoEvidenceCompanion? evidence,
  }) => _db.transaction(() async {
    final row = await (_db.select(
      _db.mediaItems,
    )..where((m) => m.assetId.equals(assetId))).getSingleOrNull();
    if (row == null || row.userCorrected || row.status == MediaStatus.user) {
      return false;
    }
    await _updateRow(
      assetId,
      MediaItemsCompanion(
        status: Value(status),
        classId: Value(classId),
        suggestedClassId: Value(suggestedClassId),
        secondSuggestedClassId: Value(secondSuggestedClassId),
        assignConfidence: Value(confidence),
        assignSource: Value(assignSource),
        docType: Value(docType),
        visualType: Value(visualType),
        tags: Value(tags),
        assignDebug: Value(assignDebugJson),
      ),
    );
    await (_db.delete(
      _db.mediaLinks,
    )..where((l) => l.assetId.equals(assetId))).go();
    for (final c in links) {
      await _db
          .into(_db.mediaLinks)
          .insert(
            MediaLinksCompanion.insert(assetId: assetId, classId: c),
            mode: InsertMode.insertOrIgnore,
          );
    }
    if (evidence != null) await replaceEvidence(evidence);
    return true;
  });

  /// Writes the evidence row of a photo, replacing any earlier one so no
  /// stale value survives. The asset must exist (foreign key).
  Future<void> replaceEvidence(PhotoEvidenceCompanion row) =>
      _db.transaction(() async {
        await (_db.delete(
          _db.photoEvidence,
        )..where((e) => e.assetId.equals(row.assetId.value))).go();
        await _db.into(_db.photoEvidence).insert(row);
      });

  /// Marks the evidence row of a duplicate (keeps the scores it already has).
  /// Inserts [fallback] when the photo has no evidence row yet.
  Future<void> markEvidenceDuplicate(
    String assetId,
    PhotoEvidenceCompanion fallback,
  ) => _db.transaction(() async {
    final updated =
        await (_db.update(
          _db.photoEvidence,
        )..where((e) => e.assetId.equals(assetId))).write(
          PhotoEvidenceCompanion(
            bucket: const Value('duplicate'),
            updatedAt: fallback.updatedAt,
          ),
        );
    if (updated == 0) await _db.into(_db.photoEvidence).insert(fallback);
  });

  Future<PhotoEvidenceRow?> evidenceOf(String assetId) => (_db.select(
    _db.photoEvidence,
  )..where((e) => e.assetId.equals(assetId))).getSingleOrNull();

  /// Evidence rows of [assetIds] (those that have one), by asset id.
  Future<Map<String, PhotoEvidenceRow>> evidenceByIds(
    Iterable<String> assetIds,
  ) async {
    final ids = assetIds.toList();
    final out = <String, PhotoEvidenceRow>{};
    for (var i = 0; i < ids.length; i += 500) {
      final rows = await (_db.select(
        _db.photoEvidence,
      )..where((e) => e.assetId.isIn(ids.skip(i).take(500)))).get();
      for (final r in rows) {
        out[r.assetId] = r;
      }
    }
    return out;
  }

  /// R-I2: the classes a General item is linked to.
  Future<List<String>> linksOf(String assetId) async => [
    for (final l in await (_db.select(
      _db.mediaLinks,
    )..where((l) => l.assetId.equals(assetId))).get())
      l.classId,
  ];

  /// R-H7: the stored keyword profiles of every class.
  Future<Map<String, KeywordProfile>> loadKeywordProfiles() async {
    final terms = <String, Map<String, double>>{};
    final counts = <String, int>{};
    for (final k in await _db.select(_db.classKeywords).get()) {
      (terms[k.classId] ??= {})[k.term] = k.weight;
      counts[k.classId] = k.nItems;
    }
    return {
      for (final e in terms.entries)
        e.key: KeywordProfile(e.value, counts[e.key] ?? 0),
    };
  }

  /// R-M2 / R-H7: rebuilds the keyword profile of each class from the OCR
  /// text of its user-filed items and its confident (>= 0.8) auto items.
  /// Called after a user move (the item is added to the target and dropped
  /// from the source) and after sorting.
  Future<void> refreshKeywordProfiles(Iterable<String> classIds) async {
    for (final id in classIds.toSet()) {
      final rows =
          await (_db.select(_db.mediaItems)..where(
                (m) =>
                    m.classId.equals(id) &
                    m.textNorm.isNotNull() &
                    (m.status.equals(MediaStatus.user.name) |
                        (m.status.equals(MediaStatus.auto.name) &
                            m.assignConfidence.isBiggerOrEqualValue(
                              IngestionConfig.profileMinConfidence,
                            ))),
              ))
              .get();
      final p = buildProfile([for (final r in rows) r.textNorm!]);
      // The sorter reads the learned words from the class's course profile.
      await writeLearnedTerms(_db, id, p, now: _now());
      await (_db.delete(
        _db.classKeywords,
      )..where((k) => k.classId.equals(id))).go();
      for (final e in p.terms.entries) {
        await _db
            .into(_db.classKeywords)
            .insert(
              ClassKeywordsCompanion.insert(
                classId: id,
                term: e.key,
                weight: e.value,
                nItems: p.n,
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
    }
  }

  // ---- M3a: content reading (R-G, R-D3) and full-text search (R-G3) -------

  /// Asset ids phase 3 still has to read, newest first (R-O2): rows the scan
  /// may sort (not excluded, ignored, duplicate or user-owned) that have no
  /// OCR text yet or were last read by another pipeline version, minus photos that failed
  /// [IngestionConfig.contentMaxAttempts] times.
  Future<List<String>> assetIdsNeedingContent(int pipelineVersion) async {
    final m = _db.mediaItems;
    final rows =
        await (_db.select(m)
              ..where(
                (r) =>
                    r.userCorrected.equals(false) &
                    (r.ocrText.isNull() |
                        r.assignDebug.isNull() |
                        (r.assignDebug.like('%"read":$pipelineVersion,%') |
                                r.assignDebug.like(
                                  '%"read":$pipelineVersion}%',
                                ))
                            .not()) &
                    r.status.isIn([
                      MediaStatus.auto.name,
                      MediaStatus.inbox.name,
                      MediaStatus.pending.name,
                      MediaStatus.general.name,
                    ]),
              )
              ..orderBy([(r) => OrderingTerm.desc(r.takenAt)]))
            .get();
    return [
      for (final r in rows)
        if (!r.tags.contains(readFailedTag)) r.assetId,
    ];
  }

  /// Stores what phase 3 read from one photo and refreshes its FTS row.
  /// Status, class and tags are left alone (the decision is M3b).
  Future<void> saveContent(
    String assetId, {
    required String ocrText,
    required String? ocrBlocksJson,
    required double? ocrConf,
    required String? labelsJson,
    required double? faceRatio,
    required String textNorm,
    required String? visualType,
    required double? visualConf,
    required int pipelineVersion,
    String? clipJson,
    String? boardJson,
    int? width,
    int? height,
  }) => _db.transaction(() async {
    final row = await (_db.select(
      _db.mediaItems,
    )..where((m) => m.assetId.equals(assetId))).getSingleOrNull();
    if (row == null) return; // deleted while we were reading
    await _updateRow(
      assetId,
      MediaItemsCompanion(
        ocrText: Value(ocrText),
        ocrBlocks: Value(ocrBlocksJson),
        ocrConf: Value(ocrConf),
        labels: Value(labelsJson),
        faceRatio: Value(faceRatio),
        textNorm: Value(textNorm),
        visualType: Value(visualType),
        visualConf: Value(visualConf),
        pipelineVersion: Value(pipelineVersion),
        width: width != null && row.width == null
            ? Value(width)
            : const Value.absent(),
        height: height != null && row.height == null
            ? Value(height)
            : const Value.absent(),
        // New content: the decision (phase 4) must be taken again.
        assignDebug: Value(
          _withReading(row.assignDebug, clipJson, boardJson, pipelineVersion),
        ),
        // A success clears earlier failure counts.
        tags: Value([
          for (final t in row.tags)
            if (!t.startsWith(readFailTagPrefix) &&
                t != readFailedTag &&
                t != faceSkippedTag)
              t,
          // null faceRatio = face detection skipped as not needed (R-F1).
          if (faceRatio == null) faceSkippedTag,
        ]),
      ),
    );
    await _ftsReplace(assetId, ocrText, row.note);
  });

  /// Counts one failed reading attempt in the row's tags (`read_fail_N`,
  /// finally `read_failed`, which phase 3 skips).
  Future<void> recordReadFailure(String assetId, int maxAttempts) async {
    final row = await (_db.select(
      _db.mediaItems,
    )..where((m) => m.assetId.equals(assetId))).getSingleOrNull();
    if (row == null) return;
    var n = 0;
    for (final t in row.tags) {
      if (t.startsWith(readFailTagPrefix)) {
        n = int.tryParse(t.substring(readFailTagPrefix.length)) ?? n;
      }
    }
    n++;
    final tags = [
      for (final t in row.tags)
        if (!t.startsWith(readFailTagPrefix) && t != readFailedTag) t,
      n >= maxAttempts ? readFailedTag : '$readFailTagPrefix$n',
    ];
    await _updateRow(assetId, MediaItemsCompanion(tags: Value(tags)));
  }

  /// R-G3: the user's note is indexed with the OCR text.
  Future<void> setNote(String assetId, String? note) => _db.transaction(
    () async {
      final clean = (note == null || note.trim().isEmpty) ? null : note.trim();
      await _updateRow(assetId, MediaItemsCompanion(note: Value(clean)));
      final row = await (_db.select(
        _db.mediaItems,
      )..where((m) => m.assetId.equals(assetId))).getSingleOrNull();
      if (row != null) await _ftsReplace(assetId, row.ocrText, clean);
    },
  );

  /// New reading: drop the `sorted` marker and replace the stored phase 3
  /// results in assign_debug: the TinyCLIP result (`clip`) and the board
  /// stage (`board`); null = that stage did not run. `read` is the pipeline
  /// version that read the photo. (The row's own pipelineVersion cannot tell:
  /// phase 1 raises it before phase 3 runs.)
  static String? _withReading(
    String? json,
    String? clipJson,
    String? boardJson,
    int version,
  ) {
    final base = _withoutSortedMarker(json);
    try {
      final m = base == null
          ? <String, Object?>{}
          : (jsonDecode(base) as Map).cast<String, Object?>();
      for (final (key, value) in [('clip', clipJson), ('board', boardJson)]) {
        if (value == null) {
          m.remove(key);
        } else {
          m[key] = jsonDecode(value);
        }
      }
      m['read'] = version;
      return jsonEncode(m);
    } catch (_) {
      return base;
    }
  }

  static String? _withoutSortedMarker(String? json) {
    if (json == null || !json.contains('"sorted"')) return json;
    try {
      final m = (jsonDecode(json) as Map).cast<String, Object?>()
        ..remove('sorted');
      return jsonEncode(m);
    } catch (_) {
      return json;
    }
  }

  Future<void> _ftsReplace(String assetId, String? ocr, String? note) async {
    await (_db.delete(
      _db.mediaFts,
    )..where((f) => f.assetId.equals(assetId))).go();
    if ((ocr ?? '').isEmpty && (note ?? '').isEmpty) return;
    await _db
        .into(_db.mediaFts)
        .insert(
          MediaFtsCompanion.insert(
            assetId: assetId,
            ocrText: ocr ?? '',
            note: note ?? '',
          ),
        );
  }

  /// Full-text search over OCR text + notes (R-G3). Words are prefix-matched
  /// and ANDed; hits come best first, with a short snippet where the match
  /// is wrapped in [searchMarkStart]/[searchMarkEnd]. Ignored, excluded and
  /// duplicate photos are not searchable.
  Future<List<SearchHit>> search(String query, {int limit = 50}) async {
    final terms = RegExp(
      r'[\p{L}\p{N}]+',
      unicode: true,
    ).allMatches(query).map((m) => m.group(0)!).toList();
    if (terms.isEmpty) return const [];
    // Quote every word (no FTS operators from user input); prefix on all.
    final match = terms.map((t) => '"$t"*').join(' ');
    final rows = await _db
        .customSelect(
          '''
SELECT f.asset_id AS asset_id,
       snippet(media_fts, -1, ?, ?, '…', 12) AS snip,
       m.class_id AS class_id, m.taken_at AS taken_at, m.status AS status,
       cs.course_code AS course_code, c.title AS course_title
FROM media_fts f
JOIN media_items m ON m.asset_id = f.asset_id
LEFT JOIN class_sections cs ON cs.class_id = m.class_id
LEFT JOIN courses c ON c.semester_id = cs.semester_id AND c.code = cs.course_code
WHERE media_fts MATCH ?
  AND m.status NOT IN ('ignored', 'excluded', 'duplicate')
ORDER BY f.rank
LIMIT ?
''',
          variables: [
            Variable.withString(searchMarkStart),
            Variable.withString(searchMarkEnd),
            Variable.withString(match),
            Variable.withInt(limit),
          ],
          readsFrom: {
            _db.mediaFts,
            _db.mediaItems,
            _db.classSections,
            _db.courses,
          },
        )
        .get();
    return [
      for (final r in rows)
        SearchHit(
          assetId: r.read<String>('asset_id'),
          snippet: r.read<String>('snip'),
          classId: r.readNullable<String>('class_id'),
          courseCode: r.readNullable<String>('course_code'),
          courseTitle: r.readNullable<String>('course_title'),
          takenAt: _parseTaken(r.readNullable<String>('taken_at')),
          status: MediaStatus.values.byName(r.read<String>('status')),
        ),
    ];
  }

  static DateTime? _parseTaken(String? s) =>
      s == null ? null : DateTime.tryParse(s);

  Future<void> _updateRow(String assetId, MediaItemsCompanion c) => (_db.update(
    _db.mediaItems,
  )..where((m) => m.assetId.equals(assetId))).write(c);
}

/// Tags phase 3 puts on a photo it could not read.
const readFailTagPrefix = 'read_fail_';
const readFailedTag = 'read_failed';

/// Phase 3 skipped face detection (R-F1 gate); faceRatio is null.
const faceSkippedTag = 'face_skipped';

/// Markers around the matched words in [SearchHit.snippet] (the UI turns
/// them into bold). Private-use characters never occur in OCR text.
const searchMarkStart = '\uE000';
const searchMarkEnd = '\uE001';

/// A General item (R-I2) and the classes it is linked to.
class GeneralItem {
  const GeneralItem(this.item, this.classIds);
  final MediaItem item;
  final Set<String> classIds;
}

class SearchHit {
  const SearchHit({
    required this.assetId,
    required this.snippet,
    required this.status,
    this.classId,
    this.courseCode,
    this.courseTitle,
    this.takenAt,
  });

  final String assetId;
  final String snippet;
  final MediaStatus status;
  final String? classId;
  final String? courseCode;
  final String? courseTitle;
  final DateTime? takenAt;
}

/// Inbox items this close in time to an assigned photo get its class as a
/// suggestion.
const suggestionWindow = Duration(minutes: 30);

/// What a user action changed, so it can be undone.
class UndoSnapshot {
  const UndoSnapshot(this.rows, this.eventIds);

  /// Rows as they were before the action.
  final List<MediaItem> rows;
  final List<int> eventIds;
}

/// R-M1: JSON for `assignment_events.signals_json`: what the pipeline
/// believed (the row's `assign_debug`) plus where the user moved it.
String correctionSignals(MediaItem r, String? from, String? to) {
  Object? debug;
  final raw = r.assignDebug;
  if (raw != null) {
    try {
      debug = jsonDecode(raw);
    } catch (_) {
      debug = raw;
    }
  }
  return jsonEncode({
    if (debug is Map) ...debug else 'assign_debug': ?debug,
    'from': from,
    'to': to,
  });
}
