import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_provider.dart';
import '../ingestion/ingestion_providers.dart' show appKvProvider;
import '../ingestion/ingestion_providers.dart' show ingestionRepositoryProvider;
import '../settings/data/settings_providers.dart' show examDatesProvider;
import '../subjects/subjects_providers.dart'
    show classSlotsProvider, subjectGroupsProvider;
import '../timetable/ui/timetable_view_providers.dart'
    show clockProvider, nowProvider;
import 'calendar/calendar_service.dart';
import 'data/deadlines_repository.dart';
import 'data/suggestion_service.dart';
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
/// the app). ReminderBootstrap listens and opens `/deadline/<id>`.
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

  /// R-L7: like [save] but links the photo to an existing deadline of the
  /// same class + kind + day instead of adding a second one.
  Future<AddResult> addOrLink(DeadlineDraft draft) async {
    final r = await _repo.addOrLink(draft);
    if (!r.linked) await _sync(r.id);
    return r;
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
  /// The UI shows "Update the event in your calendar too" when a deadline
  /// with calendarEventId == 'intent' is edited.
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

// --- Read-side providers used by the deadline screens ---------------------

/// One deadline, live (null once deleted).
final deadlineProvider = StreamProvider.family<Deadline?, int>(
  (ref, id) => ref.watch(deadlinesRepositoryProvider).watchById(id),
);

/// Source photo first, then linked ones.
final deadlineMediaProvider = StreamProvider.family<List<String>, int>(
  (ref, id) => ref.watch(deadlinesRepositoryProvider).watchMedia(id),
);

/// Today's date (midnight, IST wall clock). A plain Provider only notifies
/// when the value changes, so widgets watching it rebuild once a day, not
/// every minute.
final todayProvider = Provider<DateTime?>((ref) {
  final now = ref.watch(nowProvider).value;
  return now == null ? null : DateTime(now.year, now.month, now.day);
});

/// "Now" rounded down to 15 minutes: enough for countdown labels, and
/// widgets watching it rebuild 4 times an hour instead of every minute.
final coarseNowProvider = Provider<DateTime?>((ref) {
  final now = ref.watch(nowProvider).value;
  if (now == null) return null;
  return DateTime(
    now.year,
    now.month,
    now.day,
    now.hour,
    now.minute ~/ 15 * 15,
  );
});

/// Next upcoming deadlines across subjects (null limit = all upcoming).
final upcomingDeadlinesProvider = StreamProvider.family<List<Deadline>, int?>((
  ref,
  limit,
) {
  final today = ref.watch(todayProvider);
  if (today == null) return const Stream.empty();
  return ref
      .watch(deadlinesRepositoryProvider)
      // Noon, not midnight: the repository converts to IST, and noon stays on
      // the same calendar day whatever the device time zone.
      .watchUpcoming(
        now: DateTime(today.year, today.month, today.day, 12),
        limit: limit,
      );
});

/// Every deadline (done and past included).
final allDeadlinesProvider = StreamProvider<List<Deadline>>(
  (ref) => ref.watch(deadlinesRepositoryProvider).watchAll(),
);

/// All deadlines of one subject (theory + lab classes), by course key.
final courseDeadlinesProvider = StreamProvider.family<List<Deadline>, String>((
  ref,
  courseKey,
) {
  final group = ref
      .watch(subjectGroupsProvider)
      .where((g) => g.key == courseKey)
      .firstOrNull;
  if (group == null) return Stream.value(const []);
  return ref
      .watch(deadlinesRepositoryProvider)
      .watchForClasses(group.classIds.toSet());
});

final suggestionServiceProvider = Provider<SuggestionService>(
  (ref) => SuggestionService(
    ref.watch(dbProvider),
    ref.watch(deadlinesRepositoryProvider),
    // Read lazily: the timetable may load after this provider is created.
    classSlots: () => ref.read(classSlotsProvider),
    examDates: () => ref.read(examDatesProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Suggestions for one photo (photo viewer). Invalidate after Add / Dismiss.
final mediaSuggestionsProvider = FutureProvider.autoDispose
    .family<List<MediaSuggestion>, String>((ref, assetId) async {
      final item = await ref
          .watch(ingestionRepositoryProvider)
          .watchMedia(assetId)
          .first;
      if (item == null) return const [];
      return ref.watch(suggestionServiceProvider).forMedia(item);
    });

/// Suggestions from the screenshots of one subject (Dates tab).
final courseSuggestionsProvider = FutureProvider.autoDispose
    .family<List<MediaSuggestion>, String>((ref, courseKey) {
      final group = ref
          .watch(subjectGroupsProvider)
          .where((g) => g.key == courseKey)
          .firstOrNull;
      if (group == null) return const [];
      return ref
          .watch(suggestionServiceProvider)
          .forClasses(group.classIds.toSet());
    });

final deadlineActionsProvider = Provider<DeadlineActions>(
  (ref) => DeadlineActions(
    ref.watch(deadlinesRepositoryProvider),
    ref.watch(reminderServiceProvider),
    ref.watch(calendarServiceProvider),
    ref.watch(dbProvider),
  ),
);
