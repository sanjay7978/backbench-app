import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';

/// Database access for scanned media and the assignment log.
class IngestionRepository {
  IngestionRepository(this._db);
  final AppDatabase _db;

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

  Future<void> logEvent({
    required String assetId,
    String? fromClassId,
    String? toClassId,
    required AssignSource source,
    double? confidence,
    required DateTime at,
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

  /// Auto-filed photos of one class, newest first (live).
  Stream<List<MediaItem>> watchMediaForClass(String classId) =>
      (_db.select(_db.mediaItems)
            ..where(
              (m) =>
                  m.classId.equals(classId) &
                  m.status.equals(MediaStatus.auto.name),
            )
            ..orderBy([(m) => OrderingTerm.desc(m.takenAt)]))
          .watch();
}
