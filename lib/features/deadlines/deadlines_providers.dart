import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_provider.dart';
import '../ingestion/ingestion_providers.dart' show appKvProvider;
import 'calendar/calendar_service.dart';
import 'data/deadlines_repository.dart';
import 'reminders/local_notifications_scheduler.dart';
import 'reminders/reminder_scheduler.dart';
import 'reminders/reminder_service.dart';

final deadlinesRepositoryProvider = Provider<DeadlinesRepository>(
  (ref) => DeadlinesRepository(ref.watch(dbProvider)),
);

/// Overridden with a fake in tests.
final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => LocalNotificationsScheduler(),
);

final calendarServiceProvider = Provider<CalendarService>(
  (ref) => IntentCalendarService(),
);

final reminderServiceProvider = Provider<ReminderService>((ref) {
  final db = ref.watch(dbProvider);
  final kv = ref.watch(appKvProvider);
  return ReminderService(
    repo: ref.watch(deadlinesRepositoryProvider),
    scheduler: ref.watch(reminderSchedulerProvider),
    loadSettings: () => loadReminderSettings(kv),
    courseTitleFor: (classId) => courseTitleOf(db, classId),
  );
});

/// classId -> ClassSections.courseCode -> Courses.title.
Future<String?> courseTitleOf(AppDatabase db, String? classId) async {
  if (classId == null) return null;
  final q = db.select(db.courses).join([
    innerJoin(
      db.classSections,
      db.classSections.courseCode.equalsExp(db.courses.code) &
          db.classSections.semesterId.equalsExp(db.courses.semesterId),
    ),
  ])..where(db.classSections.classId.equals(classId));
  final row = await q.getSingleOrNull();
  return row?.readTable(db.courses).title;
}

/// Ids of deadlines whose notification was tapped (also the one that started
/// the app).
// M4c: attach the route here, e.g. ref.listen(deadlineTapProvider, (_, id) =>
// router.push('/deadlines/$id')) once the deadline detail screen exists.
final deadlineTapProvider = StreamProvider<int>((ref) {
  return ref
      .watch(reminderSchedulerProvider)
      .taps
      .map(
        (p) => p.startsWith('deadline:') ? int.tryParse(p.substring(9)) : null,
      )
      .where((id) => id != null)
      .cast<int>();
});

/// The only thing M4c UI should call: writes via the repository, then keeps
/// reminders (and the calendar flag) in step.
class DeadlineActions {
  DeadlineActions(this._repo, this._reminders, this._calendar, this._db);
  final DeadlinesRepository _repo;
  final ReminderService _reminders;
  final CalendarService _calendar;
  final AppDatabase _db;

  Future<int> save(DeadlineDraft draft) async {
    final id = await _repo.add(draft);
    await _sync(id);
    return id;
  }

  Future<void> update(int id, DeadlineDraft draft) async {
    await _repo.update(id, draft);
    await _sync(id);
  }

  /// Returns a snapshot for [undoDelete].
  Future<DeletedDeadline?> delete(int id) async {
    final row = await _repo.getById(id);
    if (row != null) await _reminders.cancelFor(row);
    return _repo.delete(id);
  }

  Future<void> undoDelete(DeletedDeadline s) async {
    await _repo.restore(s);
    await _sync(s.row.id);
  }

  Future<void> setDone(int id, bool done) async {
    await _repo.setDone(id, done);
    final row = await _repo.getById(id);
    if (row == null) return;
    // Done cancels; un-done syncs again (syncDeadline skips done rows).
    done ? await _reminders.cancelFor(row) : await _reminders.syncDeadline(row);
  }

  /// Opens the calendar app with the event pre-filled; the user confirms
  /// there. We cannot read or update that event later, so we only store the
  /// marker 'intent' ("sent to the calendar app").
  /// M4c: when a deadline with calendarEventId == 'intent' is edited, show
  /// "Remember to update your calendar event".
  Future<bool> addToCalendar(Deadline d) async {
    final title = await courseTitleOf(_db, d.classId);
    final ok = await _calendar.addEvent(
      CalendarEventDraft.fromDeadline(d, title),
    );
    if (ok) await _repo.setCalendarEventId(d.id, 'intent');
    return ok;
  }

  Future<void> _sync(int id) async {
    final row = await _repo.getById(id);
    if (row != null) await _reminders.syncDeadline(row);
  }
}

final deadlineActionsProvider = Provider<DeadlineActions>(
  (ref) => DeadlineActions(
    ref.watch(deadlinesRepositoryProvider),
    ref.watch(reminderServiceProvider),
    ref.watch(calendarServiceProvider),
    ref.watch(dbProvider),
  ),
);
