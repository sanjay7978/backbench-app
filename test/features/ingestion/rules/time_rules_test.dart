import 'package:backbench/features/ingestion/pipeline_config.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:backbench/features/ingestion/rules/time_rules.dart';
import 'package:backbench/features/timetable/domain/schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'rule_fixtures.dart';

void main() {
  late Fixture f;
  setUpAll(() {
    tzdata.initializeTimeZones();
    f = loadFixture();
  });

  List<TimeCandidate> at(
    int day,
    int h,
    int m, {
    int s = 0,
    IngestSource source = IngestSource.camera,
    List<CancelledSession> cancelled = const [],
    List<SlotOverrideSpec> overrides = const [],
  }) => timeCandidates(
    istTime(day, h, m, s),
    f.slots,
    source: source,
    cancelled: cancelled,
    slotOverrides: overrides,
    now: testNow,
  );

  group('R-D1 windows and scores', () {
    test('R-D1 core window scores 1.0, boundaries inclusive', () {
      final c = at(14, 8, 20);
      expect(c, hasLength(1));
      expect(c.single.classId, f.id('BCSE305L'));
      expect(c.single.score, 1.0);
      expect(c.single.zone, TimeZoneKind.core);
      expect(at(14, 8, 0).single.score, 1.0);
      // 08:50 is also inside F1's early grace (R-D3 overlap): A1 still leads.
      expect(at(14, 8, 50).first.score, 1.0);
      expect(at(14, 8, 50).first.classId, f.id('BCSE305L'));
    });
    test('R-D1 early grace 10 min scores 0.6', () {
      expect(at(14, 7, 50).single.score, 0.6);
      expect(at(14, 7, 50).single.zone, TimeZoneKind.early);
      expect(at(14, 7, 49), isEmpty);
    });
    test('R-D1 late grace 15 min scores 0.7', () {
      // 12:00-12:50 BCSE309L; nothing else near 13:05.
      final c = at(14, 13, 5);
      expect(c.single.score, 0.7);
      expect(c.single.zone, TimeZoneKind.late);
      expect(c.single.classId, f.id('BCSE309L'));
      expect(at(14, 13, 6), isEmpty);
      expect(at(14, 8, 50, s: 30).first.zone, TimeZoneKind.late);
    });
  });

  group('R-D2 merged blocks', () {
    test('R-D2 L37+L38 is one block: the 14:50-14:51 seam is inside', () {
      // Tue 2026-12-15
      final c = at(15, 14, 50, s: 30);
      expect(c.single.classId, f.id('BCSE309P'));
      expect(c.single.zone, TimeZoneKind.core);
    });
    test('R-D2 same class on different days is not merged', () {
      final merged = mergeBlocks(f.slots);
      expect(
        merged.where((s) => s.courseCode == 'BCSE305L').length,
        f.slots.where((s) => s.courseCode == 'BCSE305L').length,
      );
    });
    test('R-D2 mergeBlocks joins raw back-to-back periods itself', () {
      ClassSlot s(int a, int b, String id) => ClassSlot(
        classId: id,
        courseCode: 'X',
        title: 'X',
        kind: 'LO',
        weekday: 1,
        startMin: a,
        endMin: b,
        slotLabel: 'L',
      );
      final m = mergeBlocks([
        s(840, 890, 'a'),
        s(891, 940, 'a'),
        s(960, 1000, 'a'),
      ]);
      expect(m.map((e) => (e.startMin, e.endMin)), [(840, 940), (960, 1000)]);
    });
  });

  group('R-D3 overlap', () {
    test('A3 Mon 08:55 (gap midpoint) -> equal split, late class first', () {
      final c = at(14, 8, 55);
      expect(c.map((e) => e.slot.courseCode), ['BCSE305L', 'BCSE301L']);
      expect(c.every((e) => e.overlap), isTrue);
      expect(c[0].score, closeTo(0.35, 1e-9)); // 0.7 * 5/10
      expect(c[1].score, closeTo(0.30, 1e-9)); // 0.6 * 5/10
    });
    test('A3 2 min after A ends in the 10 min gap -> A 0.56, B 0.12', () {
      final c = at(14, 8, 52);
      expect(c[0].slot.courseCode, 'BCSE305L');
      expect(c[0].score, closeTo(0.56, 1e-9));
      expect(c[1].slot.courseCode, 'BCSE301L');
      expect(c[1].score, closeTo(0.12, 1e-9));
    });
    test('A3 closer edge wins when distances differ', () {
      final near = at(14, 8, 57); // 3 min before 09:00, 7 after 08:50
      expect(near.first.slot.courseCode, 'BCSE301L');
      expect(near.first.score, closeTo(0.42, 1e-9)); // 0.6 * 7/10
      expect(near.last.score, closeTo(0.21, 1e-9)); // 0.7 * 3/10
    });
    test('A3 inside a class window is unchanged (core 1.0 + tie-break)', () {
      final c = at(14, 8, 50);
      expect(c.first.score, 1.0);
      expect(c.first.zone, TimeZoneKind.core);
    });
    test('R-D3 a lone candidate has no overlap flag', () {
      expect(at(14, 8, 20).single.overlap, isFalse);
    });
  });

  test('R-D4 no session at that time -> no candidates', () {
    expect(at(14, 11, 30), isEmpty); // gap on Monday
    expect(at(20, 8, 20), isEmpty); // Sunday
  });

  group('R-D6 clock sanity', () {
    test('R-D6 before 2020 -> zero score, clock_suspect', () {
      final c = timeCandidates(
        DateTime.utc(2019, 12, 30, 2, 50),
        f.slots,
        now: testNow,
      );
      expect(c, isNotEmpty);
      expect(c.every((e) => e.clockSuspect && e.score == 0), isTrue);
    });
    test('R-D6 in the future -> zero score, clock_suspect', () {
      final c = timeCandidates(
        istTime(14, 8, 20),
        f.slots,
        now: DateTime.utc(2026, 12, 1),
      );
      expect(c.every((e) => e.clockSuspect && e.score == 0), isTrue);
    });
    test('R-D6 isClockSuspect helper', () {
      expect(isClockSuspect(istTime(14, 8, 20), now: testNow), isFalse);
      expect(isClockSuspect(DateTime.utc(2019), now: testNow), isTrue);
    });
  });

  group('R-D7 / R-B9 source trust', () {
    test('R-D7 screenshot inside core window is scaled by 0.3', () {
      final c = at(14, 8, 20, source: IngestSource.screenshot);
      expect(c.single.score, closeTo(0.3, 1e-9));
    });
    test('R-D7 screenshot in grace windows gets nothing', () {
      expect(at(14, 7, 55, source: IngestSource.screenshot), isEmpty);
      expect(at(14, 8, 55, source: IngestSource.screenshot), isEmpty);
    });
    test('R-B9 sources without time trust get no candidates', () {
      for (final s in [
        IngestSource.whatsapp,
        IngestSource.otherChat,
        IngestSource.download,
        IngestSource.shared,
        IngestSource.other,
      ]) {
        expect(at(14, 8, 20, source: s), isEmpty, reason: '$s');
      }
      expect(at(14, 8, 20, source: IngestSource.inApp), isNotEmpty);
    });
  });

  group('R-D2.6 cancelled sessions', () {
    test('R-D2.6 a cancelled instance is not a candidate (that date only)', () {
      final x = [CancelledSession(f.id('BCSE305L'), DateTime(2026, 12, 14))];
      expect(at(14, 8, 20, cancelled: x), isEmpty);
      // The same class a week later is unaffected.
      expect(at(21, 8, 20, cancelled: x).single.classId, f.id('BCSE305L'));
    });
    test('R-D2.6 cancelling one class keeps its neighbour in an overlap', () {
      final x = [CancelledSession(f.id('BCSE305L'), DateTime(2026, 12, 14))];
      final c = at(14, 8, 55, cancelled: x);
      expect(c.single.slot.courseCode, 'BCSE301L');
      expect(c.single.overlap, isFalse);
    });
  });

  group('R-M3 slot overrides', () {
    test('R-M3 weekday+start replaces the class', () {
      final o = [SlotOverrideSpec(1, 8 * 60, f.id('BCSE320L'))];
      final c = at(14, 8, 20, overrides: o);
      expect(c.single.classId, f.id('BCSE320L'));
      expect(c.single.slot.courseCode, 'BCSE320L');
      // Wednesday 09:00 is the other BCSE305L block: unaffected.
      expect(at(16, 9, 20, overrides: o).single.classId, f.id('BCSE305L'));
    });
  });

  test('R-D blocks without a classId are ignored', () {
    final noId = [
      for (final s in f.slots)
        ClassSlot(
          courseCode: s.courseCode,
          title: s.title,
          kind: s.kind,
          weekday: s.weekday,
          startMin: s.startMin,
          endMin: s.endMin,
          slotLabel: s.slotLabel,
        ),
    ];
    expect(timeCandidates(istTime(14, 8, 20), noId, now: testNow), isEmpty);
  });

  test('R-A/R-D timezone: UTC instants use the IST weekday', () {
    // 02:50 UTC Monday == 08:20 IST Monday.
    expect(
      timeCandidates(
        DateTime.utc(2026, 12, 14, 2, 50),
        f.slots,
        now: testNow,
      ).single.classId,
      f.id('BCSE305L'),
    );
    // 18:30 UTC Monday == 00:00 IST Tuesday.
    expect(
      timeCandidates(DateTime.utc(2026, 12, 14, 18, 30), f.slots, now: testNow),
      isEmpty,
    );
  });

  group('S2 WhatsApp same-day prior', () {
    // Monday 2026-12-14.
    Set<String> heldOnMonday() => {
      for (final s in f.slots)
        if (s.weekday == 1 && s.classId != null) s.classId!,
    };

    test('tau / n_day for each class held that weekday, none for the rest', () {
      final held = heldOnMonday();
      expect(held.length, greaterThan(1));
      final p = whatsappDayPrior(istTime(14, 21, 30), f.slots, now: testNow);
      expect(p.keys.toSet(), held);
      for (final v in p.values) {
        expect(v, closeTo(PipelineConfig.whatsappDayTau / held.length, 1e-12));
      }
      expect(PipelineConfig.whatsappDayTau, 0.25);
    });
    test('a cancelled class gets none and the share is re-split', () {
      final held = heldOnMonday().toList();
      final p = whatsappDayPrior(
        istTime(14, 21, 30),
        f.slots,
        cancelled: [CancelledSession(held.first, DateTime(2026, 12, 14))],
        now: testNow,
      );
      expect(p.containsKey(held.first), isFalse);
      expect(p.length, held.length - 1);
      expect(p.values.first, closeTo(0.25 / (held.length - 1), 1e-12));
    });
    test('a day without classes has no prior', () {
      expect(
        whatsappDayPrior(istTime(20, 12, 0), f.slots, now: testNow),
        isEmpty,
      );
    });
  });
}
