import 'package:backbench/features/ingestion/rules/duplicate_rules.dart';
import 'package:backbench/features/ingestion/rules/quality_rules.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('R-E1..R-E3 qualityVerdict', () {
    test('R-E1 variance below 40 is ignored', () {
      final v = qualityVerdict(39.9, 128);
      expect(v.outcome, QualityOutcome.ignore);
      expect(v.rule, 'R-E1');
    });
    test('R-E2 variance in [40, 100) is kept and flagged blurry', () {
      expect(qualityVerdict(40, 128).outcome, QualityOutcome.keepBlurry);
      expect(qualityVerdict(99.9, 128).rule, 'R-E2');
      expect(qualityVerdict(100, 128).outcome, QualityOutcome.ok);
    });
    test('R-E3 too dark or too bright is ignored', () {
      expect(qualityVerdict(500, 24.9).rule, 'R-E3');
      expect(qualityVerdict(500, 245.1).rule, 'R-E3');
      expect(qualityVerdict(500, 25).outcome, QualityOutcome.ok);
      expect(qualityVerdict(500, 245).outcome, QualityOutcome.ok);
    });
  });

  group('R-E4 / R-E5 duplicates', () {
    const h0 = '0000000000000000';
    String hBits(int n) =>
        // n low bits set: Hamming distance n from h0.
        ((BigInt.one << n) - BigInt.one).toRadixString(16).padLeft(16, '0');
    final t0 = DateTime.utc(2026, 12, 14, 3);
    DupItem item(
      String id, {
      String hash = h0,
      int sec = 0,
      double? blur = 100,
      IngestSource source = IngestSource.camera,
    }) => DupItem(
      id: id,
      source: source,
      takenAt: t0.add(Duration(seconds: sec)),
      phash: hash,
      blurScore: blur,
    );

    test('R-E4 two identical photos 5 s apart: sharpest is primary', () {
      final g = findDuplicates([
        item('a', blur: 150),
        item('b', sec: 5, blur: 300),
      ]);
      expect(g, hasLength(1));
      expect(g.single.primaryId, 'b');
      expect(g.single.duplicateIds, ['a']);
      expect(g.single.rules, {'R-E4'});
    });
    test('R-E4 Hamming 6 groups, 7 does not', () {
      expect(
        findDuplicates([item('a'), item('b', hash: hBits(6))]),
        hasLength(1),
      );
      expect(findDuplicates([item('a'), item('b', hash: hBits(7))]), isEmpty);
    });
    test('R-E4 within 10 minutes, not 10 min 1 s', () {
      expect(findDuplicates([item('a'), item('b', sec: 600)]), hasLength(1));
      expect(findDuplicates([item('a'), item('b', sec: 601)]), isEmpty);
    });
    test('R-E4 chains link transitively', () {
      final g = findDuplicates([
        item('a'),
        item('b', sec: 500),
        item('c', sec: 1000),
      ]);
      expect(g, hasLength(1));
      expect(g.single.duplicateIds, hasLength(2));
    });
    test(
      'R-E4 needs the same source group; items without a hash never match',
      () {
        expect(
          findDuplicates([
            item('a'),
            item('b', source: IngestSource.screenshot),
          ]),
          isEmpty,
        );
        expect(
          findDuplicates([
            item('a'),
            const DupItem(id: 'n', source: IngestSource.camera),
          ]),
          isEmpty,
        );
      },
    );
    test('R-E5 camera vs WhatsApp: Hamming <= 8 at any gap, camera wins', () {
      final g = findDuplicates([
        item('wa', source: IngestSource.whatsapp, blur: 900, hash: hBits(8)),
        item('cam', sec: 86400 * 3, blur: 120),
      ]);
      expect(g, hasLength(1));
      expect(g.single.primaryId, 'cam');
      expect(g.single.duplicateIds, ['wa']);
      expect(g.single.rules, {'R-E5'});
    });
    test('R-E5 Hamming 9 is not a duplicate', () {
      expect(
        findDuplicates([
          item('wa', source: IngestSource.whatsapp, hash: hBits(9)),
          item('cam'),
        ]),
        isEmpty,
      );
    });
    test('R-E5 two WhatsApp copies of different days are not duplicates', () {
      expect(
        findDuplicates([
          item('a', source: IngestSource.whatsapp),
          item('b', source: IngestSource.whatsapp, sec: 86400),
        ]),
        isEmpty,
      );
    });
  });
}
