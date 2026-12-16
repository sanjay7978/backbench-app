import 'app_database.dart';

/// Tiny typed wrapper over the `app_kv` table (consent version, last scan...).
class AppKvStore {
  AppKvStore(this._db);
  final AppDatabase _db;

  Future<String?> getString(String key) async {
    final row = await (_db.select(
      _db.appKv,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setString(String key, String value) => _db
      .into(_db.appKv)
      .insertOnConflictUpdate(AppKvData(key: key, value: value));

  Future<void> remove(String key) =>
      (_db.delete(_db.appKv)..where((t) => t.key.equals(key))).go();

  /// Stored as UTC ISO-8601.
  Future<DateTime?> getDateTime(String key) async {
    final v = await getString(key);
    return v == null ? null : DateTime.tryParse(v);
  }

  Future<void> setDateTime(String key, DateTime value) =>
      setString(key, value.toUtc().toIso8601String());
}
