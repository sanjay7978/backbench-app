import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/deadlines/data/deadlines_repository.dart';
import 'package:backbench/features/deadlines/domain/reminder_plan.dart';
import 'package:backbench/features/deadlines/reminders/reminder_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_reminder_scheduler.dart';

void main() {
  late AppDatabase db;
  late DeadlinesRepository repo;
  late FakeReminderScheduler fake;
  late ReminderService service;
  var settings = const ReminderSettings();
  final now = DateTime(2026, 12, 16, 10);

  Future<Deadline> addQuiz({
    DateTime? due,
    bool allDay = true,
    List<int> reminders = const [240, -480],
  }) async {
    final id = await repo.add(
      DeadlineDraft(
        kind: DeadlineKind.quiz,
        title: 'Quiz 2',
        dueAt: due ?? DateTime(2026, 12, 18),
        allDay: allDay,
        reminders: reminders,
      ),
    );
    return (await repo.getById(id))!;
  }

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DeadlinesRepository(db);
    fake = FakeReminderScheduler();
    settings = const ReminderSettings();
    service = ReminderService(
      repo: repo,
      scheduler: fake,
      loadSettings: () async => settings,
      courseTitleFor: (_) async => 'Data Privacy',
    );
  });
  tearDown(() => db.close());

  test('schedules ids and times, stores notificationIds', () async {
    final d = await addQuiz();
    await service.syncDeadline(d, now: now);

    final ids = [d.id * 10, d.id * 10 + 1];
    expect(fake.scheduled.keys.toList()..sort(), ids);
    expect(fake.scheduled[ids[0]]!.at, DateTime(2026, 12, 17, 20));
    expect(fake.scheduled[ids[0]]!.title, 'Quiz tomorrow · Data Privacy');
    expect(fake.scheduled[ids[1]]!.at, DateTime(2026, 12, 18, 8));
    expect(fake.scheduled[ids[1]]!.title, 'Quiz today · Data Privacy');
    expect(fake.scheduled[ids[1]]!.body, 'Quiz 2');
    expect(fake.scheduled[ids[1]]!.payload, 'deadline:${d.id}');
    expect((await repo.getById(d.id))!.notificationIds, ids);
  });

  test('timed deadline body includes the time', () async {
    final d = await addQuiz(due: DateTime(2026, 12, 18, 9), allDay: false);
    await service.syncDeadline(d, now: now);
    expect(fake.scheduled[d.id * 10 + 1]!.body, 'Quiz 2 · 09:00');
  });

  test('disabled: nothing scheduled and old ids cancelled', () async {
    final d = await addQuiz();
    await service.syncDeadline(d, now: now);
    settings = settings.copyWith(enabled: false);
    final fresh = (await repo.getById(d.id))!;
    await service.syncDeadline(fresh, now: now);
    expect(fake.scheduled, isEmpty);
    expect(fake.cancelled, containsAll([d.id * 10, d.id * 10 + 1]));
    expect((await repo.getById(d.id))!.notificationIds, isEmpty);
  });

  test('done cancels; empty reminders schedule nothing', () async {
    final d = await addQuiz();
    await service.syncDeadline(d, now: now);
    await repo.setDone(d.id, true);
    await service.syncDeadline((await repo.getById(d.id))!, now: now);
    expect(fake.scheduled, isEmpty);

    final none = await addQuiz(reminders: const []);
    await service.syncDeadline(none, now: now);
    expect(fake.scheduled, isEmpty);
  });

  test('cancelFor cancels and clears stored ids', () async {
    final d = await addQuiz();
    await service.syncDeadline(d, now: now);
    await service.cancelFor((await repo.getById(d.id))!);
    expect(fake.scheduled, isEmpty);
    expect((await repo.getById(d.id))!.notificationIds, isEmpty);
  });

  test('rescheduleAll moves the times after a settings change', () async {
    final d = await addQuiz();
    await service.syncDeadline(d, now: now);
    settings = const ReminderSettings(eveningMin: 21 * 60, morningMin: 7 * 60);
    await service.rescheduleAll(now: now);
    expect(fake.scheduled[d.id * 10]!.at, DateTime(2026, 12, 17, 21));
    expect(fake.scheduled[d.id * 10 + 1]!.at, DateTime(2026, 12, 18, 7));
    expect((await repo.getById(d.id))!.reminders, [180, -420]);
  });

  test('rescheduleAll skips deadlines without reminders', () async {
    await addQuiz(reminders: const []);
    await service.rescheduleAll(now: now);
    expect(fake.scheduled, isEmpty);
  });
}
