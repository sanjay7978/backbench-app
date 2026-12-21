import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../../core/db/app_kv.dart';
import '../data/deadlines_repository.dart';
import '../domain/reminder_plan.dart';
import 'reminder_scheduler.dart';

/// AppKv keys for the reminder settings.
const kRemindersEnabledKey = 'reminders_enabled';
const kReminderEveningKey = 'reminder_evening_min';
const kReminderMorningKey = 'reminder_morning_min';

Future<ReminderSettings> loadReminderSettings(AppKvStore kv) async {
  const d = ReminderSettings();
  return ReminderSettings(
    enabled: (await kv.getString(kRemindersEnabledKey)) != 'false',
    eveningMin:
        int.tryParse(await kv.getString(kReminderEveningKey) ?? '') ??
        d.eveningMin,
    morningMin:
        int.tryParse(await kv.getString(kReminderMorningKey) ?? '') ??
        d.morningMin,
  );
}

/// Reminder offsets a new deadline gets by default: the two standard ones
/// when reminders are enabled in Settings, else none.
Future<List<int>> defaultRemindersFor(
  AppKvStore kv,
  DateTime dueAt,
  bool allDay,
) async {
  final s = await loadReminderSettings(kv);
  return s.enabled ? defaultReminderOffsets(dueAt, allDay, s) : const [];
}

Future<void> saveReminderSettings(AppKvStore kv, ReminderSettings s) async {
  await kv.setString(kRemindersEnabledKey, s.enabled.toString());
  await kv.setString(kReminderEveningKey, s.eveningMin.toString());
  await kv.setString(kReminderMorningKey, s.morningMin.toString());
}

/// Keeps the scheduled notifications in step with the deadlines.
class ReminderService {
  ReminderService({
    required this.repo,
    required this.scheduler,
    required this.loadSettings,
    this.courseTitleFor,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Injected so tests (and the app's clockProvider) control "now".
  final DateTime Function() _clock;

  final DeadlinesRepository repo;
  final ReminderScheduler scheduler;
  final Future<ReminderSettings> Function() loadSettings;

  /// classId -> course title (via ClassSections -> Courses); optional.
  final Future<String?> Function(String? classId)? courseTitleFor;

  static String _kindLabel(DeadlineKind k) => switch (k) {
    DeadlineKind.quiz => 'Quiz',
    DeadlineKind.da => 'DA',
    DeadlineKind.presentation => 'Presentation',
    DeadlineKind.lab => 'Lab',
    DeadlineKind.exam => 'Exam',
    DeadlineKind.review => 'Review',
    DeadlineKind.other => 'Deadline',
  };

  static String payloadFor(int id) => 'deadline:$id';

  /// Cancels the old notifications and schedules new ones if allowed.
  Future<void> syncDeadline(Deadline d, {DateTime? now}) async {
    now ??= _clock();
    await _cancelIds(d.notificationIds);
    final settings = await loadSettings();
    if (!settings.enabled || d.isDone || d.reminders.isEmpty) {
      await repo.setNotificationIds(d.id, const []);
      return;
    }
    final course = await courseTitleFor?.call(d.classId);
    final ids = <int>[];
    for (final slot in reminderSlots(d.dueAt, d.reminders, now)) {
      final sameDay =
          slot.at.year == d.dueAt.year &&
          slot.at.month == d.dueAt.month &&
          slot.at.day == d.dueAt.day;
      final title =
          '${_kindLabel(d.kind)} ${sameDay ? 'today' : 'tomorrow'}'
          '${course == null ? '' : ' · $course'}';
      final time = d.allDay
          ? ''
          : ' · ${d.dueAt.hour.toString().padLeft(2, '0')}:'
                '${d.dueAt.minute.toString().padLeft(2, '0')}';
      final id = notificationId(d.id, slot.index);
      await scheduler.schedule(
        id: id,
        at: slot.at,
        title: title,
        body: '${d.title}$time',
        payload: payloadFor(d.id),
      );
      ids.add(id);
    }
    await repo.setNotificationIds(d.id, ids);
  }

  Future<void> cancelFor(Deadline d) async {
    await _cancelIds(d.notificationIds);
    await repo.setNotificationIds(d.id, const []);
  }

  Future<void> _cancelIds(List<int> ids) async {
    for (final id in ids) {
      await scheduler.cancel(id);
    }
  }

  /// App start / settings change: recompute offsets from the current settings
  /// for active deadlines that have reminders, then sync each.
  Future<void> rescheduleAll({DateTime? now}) async {
    now ??= _clock();
    final settings = await loadSettings();
    for (final d in await repo.activeFuture(now)) {
      if (d.reminders.isEmpty) continue;
      final offsets = defaultReminderOffsets(d.dueAt, d.allDay, settings);
      await repo.setReminders(d.id, offsets);
      final fresh = await repo.getById(d.id);
      if (fresh != null) await syncDeadline(fresh, now: now);
    }
  }
}
