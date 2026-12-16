import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';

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

  Future<Map<MediaStatus, int>> countsByStatus() async {
    final count = _db.mediaItems.assetId.count();
    final rows =
        await (_db.selectOnly(_db.mediaItems)
              ..addColumns([_db.mediaItems.status, count])
              ..groupBy([_db.mediaItems.status]))
            .get();
    return {
      for (final r in rows)
        // Column type is a textEnum, so read it as the converted enum.
        r.readWithConverter(_db.mediaItems.status)!: r.read(count)!,
    };
  }

  /// Number of items waiting in the Inbox (live).
  Stream<int> watchInboxCount() {
    final count = _db.mediaItems.assetId.count();
    final q = _db.selectOnly(_db.mediaItems)
      ..addColumns([count])
      ..where(_db.mediaItems.status.equals(MediaStatus.inbox.name));
    return q.map((r) => r.read(count)!).watchSingle();
  }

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
            _db.mediaItems.status.equals(MediaStatus.auto.name),
      );
    return (_db.select(_db.mediaItems)
          ..where(
            (m) =>
                (m.classId.isIn(ids) & m.status.equals(MediaStatus.auto.name)) |
                (m.status.equals(MediaStatus.duplicate.name) &
                    m.duplicateOf.isInQuery(primaries)),
          )
          ..orderBy([(m) => OrderingTerm.desc(m.takenAt)]))
        .watch();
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
        _db.mediaItems.status.equals(MediaStatus.auto.name) &
            _db.mediaItems.classId.isNotNull(),
      )
      ..groupBy([_db.mediaItems.classId]);
    return q.watch().map(
      (rows) => {
        for (final r in rows) r.read(_db.mediaItems.classId)!: r.read(count)!,
      },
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
              status: const Value(MediaStatus.auto),
              userCorrected: const Value(true),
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
              status: const Value(MediaStatus.auto),
              userCorrected: const Value(true),
              assignSource: const Value(AssignSource.user),
              assignConfidence: const Value(1.0),
            ),
          );
          events.add(
            await logEvent(
              assetId: r.assetId,
              fromClassId: r.classId,
              toClassId: to,
              source: AssignSource.user,
              at: at,
            ),
          );
        }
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
        return UndoSnapshot(rows, events);
      });

  /// Reverts a user action: restores the rows and drops its log events.
  Future<void> undo(UndoSnapshot s) => _db.transaction(() async {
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
        ),
      );
    }
    await (_db.delete(
      _db.assignmentEvents,
    )..where((e) => e.id.isIn(s.eventIds))).go();
  });

  Future<void> _updateRow(String assetId, MediaItemsCompanion c) => (_db.update(
    _db.mediaItems,
  )..where((m) => m.assetId.equals(assetId))).write(c);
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
