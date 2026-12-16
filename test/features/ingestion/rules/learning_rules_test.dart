import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/rules/learning_rules.dart';
import 'package:backbench/features/timetable/domain/schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  // Mondays in Dec 2026: 7, 14, 21, 28.
  DateTime mon(int day, int h, int m) => tz.TZDateTime(
    tz.getLocation('Asia/Kolkata'),
    2026,
    12,
    day,
    h,
    m,
  ).toUtc();

  ClassSlot slot(String id, int wd, int start, int end) => ClassSlot(
    classId: id,
    courseCode: id,
    title: id,
    kind: 'TH',
    weekday: wd,
    startMin: start,
    endMin: end,
    slotLabel: 'A1',
  );

  final slots = [slot('Y', 1, 480, 530), slot('Z', 1, 540, 590)];

  group('R-M3 detectSlotOverrides', () {
    UserMove mv(String id, DateTime t, String to) => UserMove(id, t, to);

    test('3 moves of the same block to X -> override', () {
      final moves = [
        mv('a', mon(7, 8, 20), 'X'),
        mv('b', mon(14, 8, 25), 'X'),
        mv('c', mon(21, 8, 15), 'X'),
      ];
      final out = detectSlotOverrides(
        moves: moves,
        latest: moves.last,
        slots: slots,
      );
      expect(out, hasLength(1));
      expect(
        (out.single.weekday, out.single.startMin, out.single.classId),
        (1, 480, 'X'),
      );
    });

    test('only 2 moves -> nothing', () {
      final moves = [mv('a', mon(7, 8, 20), 'X'), mv('b', mon(14, 8, 25), 'X')];
      expect(
        detectSlotOverrides(moves: moves, latest: moves.last, slots: slots),
        isEmpty,
      );
    });

    test('moves to different classes or other blocks do not add up', () {
      final moves = [
        mv('a', mon(7, 8, 20), 'X'),
        mv('b', mon(14, 8, 25), 'W'),
        mv('c', mon(21, 9, 20), 'X'), // other block (09:00)
      ];
      expect(
        detectSlotOverrides(moves: moves, latest: moves.last, slots: slots),
        isEmpty,
      );
    });

    test('moving to the block\'s own class is not an override', () {
      final moves = [
        mv('a', mon(7, 8, 20), 'Y'),
        mv('b', mon(14, 8, 25), 'Y'),
        mv('c', mon(21, 8, 15), 'Y'),
      ];
      expect(
        detectSlotOverrides(moves: moves, latest: moves.last, slots: slots),
        isEmpty,
      );
    });

    test('a two-period block gets an override for each period', () {
      final two = [slot('Y', 1, 480, 530), slot('Y', 1, 540, 590)];
      final moves = [
        mv('a', mon(7, 8, 20), 'X'),
        mv('b', mon(14, 9, 20), 'X'),
        mv('c', mon(21, 8, 15), 'X'),
      ];
      final out = detectSlotOverrides(
        moves: moves,
        latest: moves.last,
        slots: two,
      );
      expect(out.map((o) => o.startMin), [480, 540]);
    });
  });

  group('R-M4 lectureNeighbours', () {
    final t = DateTime.utc(2026, 12, 14, 3);
    NeighbourCandidate c(
      String id,
      int min, {
      MediaSource src = MediaSource.camera,
      MediaStatus st = MediaStatus.inbox,
      bool user = false,
      String? cls,
    }) => NeighbourCandidate(
      assetId: id,
      takenAt: t.add(Duration(minutes: min)),
      source: src,
      status: st,
      userCorrected: user,
      classId: cls,
    );

    test('filters by window, source group, status and ownership', () {
      final out = lectureNeighbours(
        movedId: 'm',
        movedAt: t,
        movedSource: MediaSource.camera,
        toClassId: 'X',
        candidates: [
          c('ok1', 10),
          c('ok2', -20, st: MediaStatus.pending),
          c('late', 21),
          c('wa', 5, src: MediaSource.whatsapp),
          c('mine', 5, st: MediaStatus.user),
          c('corrected', 5, st: MediaStatus.auto, user: true),
          c('already', 5, st: MediaStatus.auto, cls: 'X'),
          c('autoElsewhere', 5, st: MediaStatus.auto, cls: 'Y'),
          c('ignored', 5, st: MediaStatus.ignored),
          c('m', 0),
        ],
      );
      expect(out, ['ok1', 'ok2', 'autoElsewhere']);
    });
  });

  group('R-M5 inboxBadgeCount', () {
    final now = DateTime.utc(2026, 12, 16);
    test('excludes items older than 30 days, keeps them otherwise', () {
      expect(
        inboxBadgeCount([
          now.subtract(const Duration(days: 2)),
          now.subtract(const Duration(days: 29)),
          now.subtract(const Duration(days: 31)),
          now.subtract(const Duration(days: 90)),
          null,
        ], now),
        3,
      );
    });
  });

  test('R-I7 ignoredReason', () {
    String r(MediaStatus s, List<String> t, [bool u = false]) =>
        ignoredReason(status: s, tags: t, userCorrected: u);
    expect(r(MediaStatus.ignored, ['R-E1']), contains('Blurry'));
    expect(r(MediaStatus.ignored, ['R-E3']), contains('R-E3'));
    expect(r(MediaStatus.duplicate, []), contains('Duplicate'));
    expect(r(MediaStatus.ignored, [], true), 'Removed by you');
  });
}
