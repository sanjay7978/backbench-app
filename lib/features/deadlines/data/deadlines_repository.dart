import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../../core/time/ist.dart';

/// What the UI hands over when saving a deadline.
class DeadlineDraft {
  const DeadlineDraft({
    this.classId,
    required this.kind,
    required this.title,
    this.note,
    required this.dueAt,
    this.allDay = true,
    this.source = DeadlineSource.manual,
    this.sourceMediaId,
    this.reminders = const [],
  });

  final String? classId;
  final DeadlineKind kind;
  final String title;
  final String? note;

  /// For an all-day deadline this is midnight of the day.
  final DateTime dueAt;
  final bool allDay;
  final DeadlineSource source;
  final String? sourceMediaId;

  /// Minutes before [dueAt] at which to remind (may be negative).
  final List<int> reminders;

  /// Prefill for editing an existing deadline.
  factory DeadlineDraft.fromRow(Deadline d) => DeadlineDraft(
    classId: d.classId,
    kind: d.kind,
    title: d.title,
    note: d.note,
    dueAt: d.dueAt,
    allDay: d.allDay,
    source: d.source,
    sourceMediaId: d.sourceMediaId,
    reminders: d.reminders,
  );
}

/// A deleted deadline, kept so the UI can offer Undo.
class DeletedDeadline {
  const DeletedDeadline(this.row, this.mediaAssetIds);
  final Deadline row;
  final List<String> mediaAssetIds;
}

class AddResult {
  const AddResult(this.id, {required this.linked});
  final int id;

  /// True when an existing duplicate was found and the media was linked to it
  /// instead of creating a new deadline (R-L7).
  final bool linked;
}

/// 'YYYY-MM-DD' of a calendar day; used in dismissal keys.
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// CRUD, queries, duplicate handling (R-L7) and dismissals (R-L6) for
/// deadlines. Pure drift: no Flutter imports.
///
/// Day handling: dates are plain local [DateTime]s (the device runs in IST),
/// stored the same way as `Periods` / `SessionExceptions`. "Today" is always
/// computed from an IST wall clock.
class DeadlinesRepository {
  DeadlinesRepository(this._db);
  final AppDatabase _db;

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Midnight of the IST calendar day containing [now].
  /// Midnight of the IST calendar day containing [now] (needs tz init).
  static DateTime startOfTodayIst(DateTime now) {
    final t = nowIst(clock: () => now);
    return DateTime(t.year, t.month, t.day);
  }

  DeadlinesCompanion _companion(DeadlineDraft d) => DeadlinesCompanion(
    classId: Value(d.classId),
    kind: Value(d.kind),
    title: Value(d.title),
    note: Value(d.note),
    dueAt: Value(d.dueAt),
    allDay: Value(d.allDay),
    source: Value(d.source),
    sourceMediaId: Value(d.sourceMediaId),
    reminders: Value(d.reminders),
  );

  Future<int> add(DeadlineDraft d, {DateTime? now}) => _db
      .into(_db.deadlines)
      .insert(_companion(d).copyWith(createdAt: Value(now ?? DateTime.now())));

  Future<void> update(int id, DeadlineDraft d, {DateTime? now}) =>
      (_db.update(_db.deadlines)..where((t) => t.id.equals(id))).write(
        _companion(d).copyWith(updatedAt: Value(now ?? DateTime.now())),
      );

  Future<Deadline?> getById(int id) => (_db.select(
    _db.deadlines,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<Deadline?> watchById(int id) => (_db.select(
    _db.deadlines,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// Stores the notification ids we scheduled (used by the reminder service).
  Future<void> setNotificationIds(int id, List<int> ids) =>
      (_db.update(_db.deadlines)..where((t) => t.id.equals(id))).write(
        DeadlinesCompanion(notificationIds: Value(ids)),
      );

  Future<void> setReminders(int id, List<int> offsets) =>
      (_db.update(_db.deadlines)..where((t) => t.id.equals(id))).write(
        DeadlinesCompanion(reminders: Value(offsets)),
      );

  Future<void> setCalendarEventId(int id, String? value) =>
      (_db.update(_db.deadlines)..where((t) => t.id.equals(id))).write(
        DeadlinesCompanion(calendarEventId: Value(value)),
      );

  Future<void> setDone(int id, bool done) =>
      (_db.update(_db.deadlines)..where((t) => t.id.equals(id))).write(
        DeadlinesCompanion(isDone: Value(done)),
      );

  /// Deletes and returns a snapshot for Undo, or null if it did not exist.
  Future<DeletedDeadline?> delete(int id) async {
    final row = await getById(id);
    if (row == null) return null;
    final links = await (_db.select(
      _db.deadlineMedia,
    )..where((t) => t.deadlineId.equals(id))).get();
    // Link rows go away by ON DELETE CASCADE.
    await (_db.delete(_db.deadlines)..where((t) => t.id.equals(id))).go();
    return DeletedDeadline(row, [for (final l in links) l.assetId]);
  }

  /// Re-inserts the row with its old id and links. Links to photos that were
  /// removed in the meantime are skipped (foreign key would fail).
  Future<void> restore(DeletedDeadline s) async {
    await _db.into(_db.deadlines).insert(s.row);
    for (final a in s.mediaAssetIds) {
      final exists = await (_db.select(
        _db.mediaItems,
      )..where((m) => m.assetId.equals(a))).getSingleOrNull();
      if (exists != null) await linkMedia(s.row.id, a);
    }
  }

  /// Not done, due today (IST) or later, soonest first. [classIds] limits to
  /// those classes (pass a course's theory + lab ids together).
  Stream<List<Deadline>> watchUpcoming({
    required DateTime now,
    Set<String>? classIds,
    int? limit,
  }) {
    final today = startOfTodayIst(now);
    final q = _db.select(_db.deadlines)
      ..where((t) {
        var e = t.isDone.equals(false) & t.dueAt.isBiggerOrEqualValue(today);
        if (classIds != null) e = e & t.classId.isIn(classIds);
        return e;
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.dueAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    if (limit != null) q.limit(limit);
    return q.watch();
  }

  /// Every deadline (done and past too), soonest first.
  Stream<List<Deadline>> watchAll() =>
      (_db.select(_db.deadlines)..orderBy([
            (t) => OrderingTerm.asc(t.dueAt),
            (t) => OrderingTerm.asc(t.id),
          ]))
          .watch();

  /// Everything of these classes, including done and past ones.
  Stream<List<Deadline>> watchForClasses(Set<String> classIds) =>
      (_db.select(_db.deadlines)
            ..where((t) => t.classId.isIn(classIds))
            ..orderBy([
              (t) => OrderingTerm.asc(t.dueAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch();

  /// Not done and due no earlier than a day ago: the set whose reminders must
  /// be (re)scheduled.
  Future<List<Deadline>> activeFuture(DateTime now) =>
      (_db.select(_db.deadlines)..where(
            (t) =>
                t.isDone.equals(false) &
                t.dueAt.isBiggerOrEqualValue(
                  now.subtract(const Duration(days: 1)),
                ),
          ))
          .get();

  // --- R-L7 duplicates -----------------------------------------------------

  /// A deadline of the same class, kind and calendar day, if any.
  Future<Deadline?> findDuplicate(
    String? classId,
    DeadlineKind kind,
    DateTime day,
  ) {
    final start = _dayOnly(day);
    final end = DateTime(start.year, start.month, start.day + 1);
    final q = _db.select(_db.deadlines)
      ..where((t) {
        final sameClass = classId == null
            ? t.classId.isNull()
            : t.classId.equals(classId);
        return sameClass &
            t.kind.equals(kind.name) &
            t.dueAt.isBiggerOrEqualValue(start) &
            t.dueAt.isSmallerThanValue(end);
      })
      ..limit(1);
    return q.getSingleOrNull();
  }

  /// R-L7: if the same class + kind + date already exists, link the draft's
  /// photo to it instead of adding a second deadline.
  Future<AddResult> addOrLink(DeadlineDraft d, {DateTime? now}) async {
    final dup = await findDuplicate(d.classId, d.kind, d.dueAt);
    if (dup != null) {
      final m = d.sourceMediaId;
      if (m != null && m != dup.sourceMediaId) await linkMedia(dup.id, m);
      return AddResult(dup.id, linked: true);
    }
    return AddResult(await add(d, now: now), linked: false);
  }

  /// Idempotent.
  Future<void> linkMedia(int deadlineId, String assetId) => _db
      .into(_db.deadlineMedia)
      .insert(
        DeadlineMediaCompanion.insert(deadlineId: deadlineId, assetId: assetId),
        mode: InsertMode.insertOrIgnore,
      );

  /// The deadline's source photo first, then linked ones.
  Stream<List<String>> watchMedia(int deadlineId) {
    final links = _db.select(_db.deadlineMedia)
      ..where((t) => t.deadlineId.equals(deadlineId));
    return links.watch().asyncMap((rows) async {
      final d = await getById(deadlineId);
      final first = d?.sourceMediaId;
      return [
        ?first,
        for (final r in rows)
          if (r.assetId != first) r.assetId,
      ];
    });
  }

  // --- R-L6 dismissed suggestions -----------------------------------------

  Future<void> dismissSuggestion(
    String assetId,
    DateTime day,
    DeadlineKind kind,
  ) => _db
      .into(_db.dismissedSuggestions)
      .insert(
        DismissedSuggestionsCompanion.insert(
          assetId: assetId,
          date: dayKey(day),
          kind: kind.name,
        ),
        mode: InsertMode.insertOrIgnore,
      );

  Future<bool> isDismissed(
    String assetId,
    DateTime day,
    DeadlineKind kind,
  ) async {
    final row =
        await (_db.select(_db.dismissedSuggestions)..where(
              (t) =>
                  t.assetId.equals(assetId) &
                  t.date.equals(dayKey(day)) &
                  t.kind.equals(kind.name),
            ))
            .getSingleOrNull();
    return row != null;
  }

  /// Keys like '2026-11-18|quiz' for every dismissal of [assetId].
  Future<Set<String>> dismissedKeysFor(String assetId) async {
    final rows = await (_db.select(
      _db.dismissedSuggestions,
    )..where((t) => t.assetId.equals(assetId))).get();
    return {for (final r in rows) '${r.date}|${r.kind}'};
  }
}
