import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/ingestion_config.dart';
import 'package:backbench/features/subjects/domain/photo_grouping.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  final base = DateTime.utc(2026, 12, 14, 3, 0); // 08:30 IST, Monday

  MediaItem photo(String id, int minute, {String? hash, double? blur}) =>
      MediaItem(
        assetId: id,
        takenAt: base.add(Duration(minutes: minute)),
        source: MediaSource.camera,
        isScreenshot: false,
        phash: hash,
        blurScore: blur,
        status: MediaStatus.auto,
        userCorrected: false,
        pipelineVersion: 0,
        tags: const [],
      );

  const h0 = '0000000000000000';
  const h8 = '000000000000001f'; // 5 bits from h0 (R-E4 limit is 6)
  const h16 = '00000000000003ff'; // 10 from h0, 5 from h8

  List<List<String>> clusters(List<MediaItem> items) {
    // groupPhotos wants newest first.
    final sorted = [...items]..sort((a, b) => b.takenAt!.compareTo(a.takenAt!));
    final days = groupPhotos(sorted, const []);
    return [
      for (final c in days.single.sessions.single.clusters)
        [c.best.assetId, ...c.others.map((o) => o.assetId)],
    ];
  }

  test('similar hashes within 10 minutes cluster; sharpest is the tile', () {
    final out = clusters([
      photo('a', 0, hash: h0, blur: 100),
      photo('b', 3, hash: h8, blur: 300),
      photo('c', 6, hash: h0, blur: 200),
    ]);
    expect(out.length, 1);
    expect(out.single.first, 'b');
    expect(out.single.toSet(), {'a', 'b', 'c'});
  });

  test('R-E4: hash distance above 6 splits clusters', () {
    final out = clusters([
      photo('a', 0, hash: h0, blur: 100),
      photo('b', 1, hash: h16, blur: 100),
    ]);
    expect(out.length, 2);
  });

  test('time gap above 10 minutes splits clusters', () {
    final out = clusters([
      photo('a', 0, hash: h0, blur: 100),
      photo('b', 11, hash: h0, blur: 100),
    ]);
    expect(out.length, 2);
  });

  test('single-link: chain A~B~C clusters although A and C are far', () {
    final out = clusters([
      photo('a', 0, hash: h0, blur: 100),
      photo('b', 5, hash: h8, blur: 100),
      photo('c', 10, hash: h16, blur: 100),
    ]);
    expect(out.length, 1);
    expect(out.single.length, 3);
  });

  test('photos without a hash are singletons', () {
    final out = clusters([photo('a', 0), photo('b', 1), photo('c', 2)]);
    expect(out.length, 3);
  });

  test('blurry clusters sort after sharp ones; unknown score is sharp', () {
    final blurry = photo(
      'blurry',
      30,
      hash: h0,
      blur: IngestionConfig.blurSoft - 1,
    );
    final sharp = photo('sharp', 0, hash: h16, blur: 500);
    final unknown = photo('unknown', 1);
    expect(isBlurry(blurry), isTrue);
    expect(isBlurry(unknown), isFalse);
    final days = groupPhotos([blurry, unknown, sharp], const []);
    final s = days.single.sessions.single;
    expect(s.clusters.map((c) => c.best.assetId), [
      'unknown',
      'sharp',
      'blurry',
    ]);
    // Viewer list contains everything, in display order.
    expect(s.items.map((m) => m.assetId), ['unknown', 'sharp', 'blurry']);
  });
}
