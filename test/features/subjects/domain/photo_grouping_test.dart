import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/subjects/domain/photo_grouping.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  final base = DateTime.utc(2026, 12, 14, 3, 0); // 08:30 IST, Monday

  MediaItem photo(
    String id,
    int minute, {
    String? dupOf,
    double? blur,
    bool blurry = false,
  }) => MediaItem(
    assetId: id,
    takenAt: base.add(Duration(minutes: minute)),
    source: MediaSource.camera,
    isScreenshot: false,
    blurScore: blur,
    status: dupOf == null ? MediaStatus.auto : MediaStatus.duplicate,
    duplicateOf: dupOf,
    userCorrected: false,
    pipelineVersion: 0,
    tags: [if (blurry) 'blurry'],
  );

  List<List<String>> clusters(List<MediaItem> items) {
    // groupPhotos wants newest first.
    final sorted = [...items]..sort((a, b) => b.takenAt!.compareTo(a.takenAt!));
    final days = groupPhotos(sorted, const []);
    return [
      for (final c in days.single.sessions.single.clusters)
        [c.best.assetId, ...c.others.map((o) => o.assetId)],
    ];
  }

  test(
    'duplicates fold behind their primary (duplicateOf), sharpest first',
    () {
      final out = clusters([
        photo('a', 0, blur: 300),
        photo('b', 3, dupOf: 'a', blur: 100),
        photo('c', 6, dupOf: 'a', blur: 200),
      ]);
      expect(out, [
        ['a', 'c', 'b'],
      ]);
    },
  );

  test('a copy stays with its primary even when taken in another session', () {
    final days = groupPhotos([
      photo('late', 600, dupOf: 'a'),
      photo('a', 0),
    ], const []);
    final s = days.expand((d) => d.sessions).single;
    expect(s.clusters.single.best.assetId, 'a');
    expect(s.clusters.single.others.map((o) => o.assetId), ['late']);
  });

  test('a copy whose primary is not listed is shown on its own', () {
    final out = clusters([photo('x', 0, dupOf: 'gone'), photo('y', 1)]);
    expect(out.length, 2);
  });

  test('photos without duplicates are singletons', () {
    final out = clusters([photo('a', 0), photo('b', 1), photo("c", 2)]);
    expect(out.length, 3);
  });

  test('blurry-tagged clusters sort after sharp ones', () {
    final blurry = photo('blurry', 30, blurry: true);
    final sharp = photo('sharp', 0);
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
