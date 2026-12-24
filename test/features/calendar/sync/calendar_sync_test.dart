import 'dart:convert';
import 'dart:io';

import 'package:backbench/app/app.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/app_kv.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/features/calendar/data/academic_calendar_repository.dart';
import 'package:backbench/features/calendar/domain/published_calendar.dart';
import 'package:backbench/features/calendar/sync/calendar_feed.dart';
import 'package:backbench/features/calendar/sync/calendar_sync_providers.dart';
import 'package:backbench/features/calendar/sync/calendar_sync_service.dart';
import 'package:backbench/features/calendar/sync/choose_published.dart';
import 'package:backbench/features/calendar/ui/calendar_updates_screen.dart';
import 'package:backbench/features/ingestion/gallery/photo_manager_source.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:backbench/features/timetable/ui/timetable_view_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../ingestion/fake_gallery_source.dart';

PublishedCalendar cal(String sem, int v, DateTime start, DateTime end) =>
    PublishedCalendar(
      campus: 'vellore',
      semester: sem,
      version: v,
      source: 'VIT circular X',
      start: start,
      end: end,
      events: const [],
    );

class FakeFeed implements CalendarFeed {
  FakeFeed(this.list);
  List<PublishedCalendar> list;
  Object? error;
  int calls = 0;
  @override
  Future<List<PublishedCalendar>> fetch() async {
    calls++;
    if (error != null) throw error!;
    return list;
  }
}

void main() {
  setUpAll(tzdata.initializeTimeZones);
  final winter = cal(
    'Winter Semester 2026-27',
    1,
    DateTime(2026, 12, 2),
    DateTime(2027, 4, 16),
  );
  final fall = cal(
    'Fall Semester 2026-27',
    1,
    DateTime(2026, 7, 1),
    DateTime(2026, 11, 20),
  );

  group('choosePublished', () {
    test('exact name wins, ignoring case, spaces and dash style', () {
      final r = choosePublished(
        [fall, winter],
        activeSemesterName: 'winter  semester 2026–27',
        today: DateTime(2026, 8, 1),
      );
      expect(r, winter);
    });
    test('falls back to the calendar running today', () {
      expect(
        choosePublished(
          [fall, winter],
          activeSemesterName: 'Other',
          today: DateTime(2026, 10, 1),
        ),
        fall,
      );
      // 60 days before the start counts.
      expect(choosePublished([winter], today: DateTime(2026, 10, 5)), winter);
    });
    test('null when nothing fits', () {
      expect(choosePublished([winter], today: DateTime(2026, 1, 1)), isNull);
      expect(choosePublished([winter], today: DateTime(2027, 6, 1)), isNull);
    });
  });

  group('syncIfDue', () {
    late AppDatabase db;
    late AppKvStore kv;
    late FakeFeed feed;
    late DateTime clock;
    late int rescans;
    late int? semesterId;

    CalendarSyncService service({bool enabled = true}) => CalendarSyncService(
      feed: enabled ? feed : null,
      repository: AcademicCalendarRepository(db),
      kv: kv,
      activeSemester: () async {
        final id = semesterId;
        return id == null ? null : (id: id, name: winter.semester);
      },
      rescan: () async => rescans++,
      now: () => clock,
    );

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      kv = AppKvStore(db);
      feed = FakeFeed([winter]);
      clock = DateTime(2026, 12, 10, 9);
      rescans = 0;
      semesterId = 1;
      // The repository updates the semester row, so one must exist.
      await db
          .into(db.semesters)
          .insert(
            SemestersCompanion.insert(
              name: winter.semester,
              importedAt: DateTime(2026, 12, 1),
            ),
          );
    });
    tearDown(() => db.close());

    test('applies once, then reports upToDate', () async {
      final s = service();
      expect(await s.syncIfDue(), SyncResult.updated);
      expect(rescans, 1);
      expect(await kv.getString(kvApplied), '${winter.semester}@1');
      expect(await kv.getString(kvSource), 'published');
      expect(await db.select(db.academicDays).get(), isNotEmpty);
      // Within 24 h: no network call at all.
      expect(await s.syncIfDue(), SyncResult.upToDate);
      expect(feed.calls, 1);
      // Forced: checks, but nothing is newer.
      expect(await s.syncIfDue(force: true), SyncResult.upToDate);
      expect(feed.calls, 2);
      expect(rescans, 1);
    });

    test('opened before any timetable: the import still gets it', () async {
      semesterId = null;
      expect(await service().syncIfDue(), SyncResult.noneAvailable);
      expect(feed.calls, 0);
      semesterId = 1;
      expect(await service().syncIfDue(), SyncResult.updated);
    });

    test('a phone stuck by the old check gets it after the update', () async {
      // What 0.9.6 stored when it checked without a timetable.
      await kv.setDateTime(kvSyncLast, clock);
      expect(await service().syncIfDue(), SyncResult.updated);
    });

    test('another semester row gets the same calendar again', () async {
      await service().syncIfDue();
      semesterId = await db
          .into(db.semesters)
          .insert(
            SemestersCompanion.insert(
              name: 'Current semester',
              importedAt: DateTime(2026, 12, 9),
            ),
          );
      expect(await service().syncIfDue(), SyncResult.updated);
      expect(await AcademicCalendarRepository(db).hasDays(semesterId!), isTrue);
      expect(await service().syncIfDue(), SyncResult.upToDate);
    });

    test('a newer version re-applies', () async {
      final s = service();
      await s.syncIfDue();
      feed.list = [winter.copyWith(version: 2)];
      clock = clock.add(const Duration(days: 2));
      expect(await s.syncIfDue(), SyncResult.updated);
      expect(await kv.getString(kvApplied), '${winter.semester}@2');
      expect(rescans, 2);
    });

    test('a manual edit is not overwritten', () async {
      await kv.setString(kvSource, 'manual');
      expect(await service().syncIfDue(), SyncResult.upToDate);
      expect(await db.select(db.academicDays).get(), isEmpty);
    });

    test('disabled config makes no calls', () async {
      expect(
        await service(enabled: false).syncIfDue(force: true),
        SyncResult.disabled,
      );
      expect(feed.calls, 0);
    });

    test('errors keep the old data', () async {
      final s = service();
      await s.syncIfDue();
      final before = (await db.select(db.academicDays).get()).length;
      feed.error = const SocketException('no network');
      expect(await s.syncIfDue(force: true), SyncResult.offline);
      feed.error = StateError('boom');
      expect(await s.syncIfDue(force: true), SyncResult.error);
      expect((await db.select(db.academicDays).get()).length, before);
      expect(await kv.getString(kvApplied), '${winter.semester}@1');
    });

    test('nothing published for this semester', () async {
      feed.list = [fall];
      clock = DateTime(2027, 6, 1);
      expect(await service().syncIfDue(), SyncResult.noneAvailable);
    });
  });

  test('parseFeedRows skips schema > 1', () {
    final ok = winter.toJson();
    final future = {...winter.toJson(), 'schema': 2};
    String row(Map m) => '{"version":3,"data":${_json(m)}}';
    final out = parseFeedRows('[${row(ok)},${row(future)}]');
    expect(out, hasLength(1));
    expect(out.single.version, 3);
  });

  testWidgets('first start: importing a timetable brings the calendar', (
    t,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final feed = FakeFeed([winter]);
    Future<void> settle() async {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
    }

    await t.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          gallerySourceProvider.overrideWithValue(FakeGallerySource(const [])),
          calendarFeedProvider.overrideWithValue(feed),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 23, 9)),
        ],
        child: const App(),
      ),
    );
    await settle();
    expect(feed.calls, 0);
    await t.runAsync(() async {
      final paste = File('test/fixtures/timetables/vtop_sample_anon.txt')
          .readAsStringSync();
      await TimetableRepository(db).saveSemester(
        TimetableDraft.fromParseResult(parseVtopTimetable(paste)),
        rawPaste: paste,
      );
    });
    await settle();
    await settle();
    expect(feed.calls, 1);
    final days = await t.runAsync(() => db.select(db.academicDays).get());
    expect(days, isNotEmpty);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });

  group('settings screen', () {
    Future<void> open(WidgetTester t, CalendarFeed? feed) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() => t.runAsync(db.close));
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            dbProvider.overrideWithValue(db),
            calendarFeedProvider.overrideWithValue(feed),
          ],
          child: const MaterialApp(home: CalendarUpdatesScreen()),
        ),
      );
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }

    testWidgets('disabled', (t) async {
      await open(t, null);
      expect(
        find.text('Calendar updates are not set up in this build'),
        findsOneWidget,
      );
      expect(find.text('Check for updates'), findsNothing);
    });

    testWidgets('enabled shows state and button', (t) async {
      await open(t, FakeFeed([]));
      expect(find.text('No calendar yet'), findsOneWidget);
      expect(find.text('Last checked: never'), findsOneWidget);
      expect(find.text('Check for updates'), findsOneWidget);
    });
  });
}

String _json(Map m) => jsonEncode(m);
