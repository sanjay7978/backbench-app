import 'package:backbench/features/ingestion/rules/duplicate_rules.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:flutter_test/flutter_test.dart';

// S9: candidate pairs (R-E4 / R-E5) are copies only when the text agrees.
void main() {
  const h0 = '0000000000000000';
  String hBits(int n) =>
      ((BigInt.one << n) - BigInt.one).toRadixString(16).padLeft(16, '0');
  final t0 = DateTime.utc(2026, 12, 14, 3);
  const slideA =
      'Software Engineering module 3 agile process models and SDLC phases';
  const slideB =
      'Software Engineering module 4 requirement elicitation and use cases';

  DupItem item(
    String id, {
    String? text = slideA,
    String hash = h0,
    int sec = 0,
    double? blur = 100,
    int? w,
    int? h,
    IngestSource source = IngestSource.camera,
  }) => DupItem(
    id: id,
    source: source,
    takenAt: t0.add(Duration(seconds: sec)),
    phash: hash,
    blurScore: blur,
    width: w,
    height: h,
    text: text,
  );

  test('B13 burst of the same slide: one kept, the rest copies', () {
    final g = findDuplicates([
      item('a', blur: 120),
      item('b', sec: 4, blur: 300, hash: hBits(2)),
      item('c', sec: 9, blur: 150, hash: hBits(1)),
    ]);
    expect(g, hasLength(1));
    expect(g.single.primaryId, 'b');
    expect(g.single.duplicateIds, unorderedEquals(['a', 'c']));
  });

  test('B14 consecutive slides: close hashes, different text, all kept', () {
    expect(
      findDuplicates([
        item('a'),
        item('b', text: slideB, sec: 20, hash: hBits(5)),
      ]),
      isEmpty,
    );
  });

  test('a little OCR noise still counts (Jaccard >= 0.8)', () {
    final noisy = '$slideA extra';
    expect(
      findDuplicates([item('a'), item('b', text: noisy, sec: 5)]),
      hasLength(1),
    );
  });

  test('both texts short: image-only, Hamming <= 3', () {
    expect(
      findDuplicates([
        item('a', text: ''),
        item('b', text: 'ok', hash: hBits(3), sec: 3),
      ]),
      hasLength(1),
    );
    expect(
      findDuplicates([
        item('a', text: ''),
        item('b', text: '', hash: hBits(4), sec: 3),
      ]),
      isEmpty,
    );
  });

  test('exactly one text short: not a duplicate', () {
    expect(findDuplicates([item('a'), item('b', text: '', sec: 3)]), isEmpty);
  });

  test('unread photos (no text) are never candidates', () {
    expect(findDuplicates([item('a'), item('b', text: null, sec: 3)]), isEmpty);
  });

  test('R-E5 also needs the same text', () {
    expect(
      findDuplicates([
        item('cam'),
        item('wa', source: IngestSource.whatsapp, text: slideB, sec: 9999),
      ]),
      isEmpty,
    );
    expect(
      findDuplicates([
        item('cam'),
        item('wa', source: IngestSource.whatsapp, sec: 9999),
      ]).single.primaryId,
      'cam',
    );
  });

  group('keep order', () {
    test('camera original beats a larger WhatsApp copy', () {
      final g = findDuplicates([
        item('wa', source: IngestSource.whatsapp, w: 4000, h: 3000),
        item('cam', w: 100, h: 100),
      ]);
      expect(g.single.primaryId, 'cam');
    });
    test('then the larger image', () {
      final g = findDuplicates([
        item('small', w: 100, h: 100, blur: 900),
        item('big', w: 200, h: 100, blur: 10, sec: 5),
      ]);
      expect(g.single.primaryId, 'big');
    });
    test('then the sharpest', () {
      final g = findDuplicates([
        item('soft', w: 100, h: 100, blur: 10),
        item('crisp', w: 100, h: 100, blur: 90, sec: 5),
      ]);
      expect(g.single.primaryId, 'crisp');
    });
    test('then the earliest', () {
      final g = findDuplicates([item('late', sec: 8), item('early')]);
      expect(g.single.primaryId, 'early');
    });
  });

  test('tokenJaccard ignores case, punctuation and 1-char tokens', () {
    expect(tokenJaccard('Agile, models! a', 'AGILE models'), 1);
    expect(tokenJaccard('one two', 'three four'), 0);
  });
}
