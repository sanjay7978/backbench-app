import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/model/gallery_asset.dart';
import 'package:backbench/features/ingestion/rules/exclude_rules.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'rule_fixtures.dart';

ExcludeDecision ex(
  GalleryAsset asset0, {
  IngestSource source = IngestSource.camera,
  DateTime? start,
  DateTime? end,
  List<PeriodSpan> periods = const [],
  List<String>? never,
}) => evaluateExcludes(
  asset0,
  source,
  semesterStart: start,
  semesterEnd: end,
  periods: periods,
  neverScanFolders:
      never ?? const ['instagram', 'snapchat', 'pinterest', 'memes', '.*'],
);

void main() {
  setUpAll(tzdata.initializeTimeZones);

  test('R-C1 video and audio', () {
    expect(ex(asset(video: true)).rule, 'R-C1');
    expect(ex(asset(mime: 'video/mp4')).rule, 'R-C1');
    expect(ex(asset(mime: 'audio/mpeg')).rule, 'R-C1');
    expect(ex(asset()).excluded, isFalse);
  });

  test('R-C2 gif and WhatsApp stickers', () {
    expect(ex(asset(mime: 'image/gif')).rule, 'R-C2');
    expect(ex(asset(title: 'a.gif')).rule, 'R-C2');
    expect(
      ex(
        asset(path: 'WhatsApp/Media/WhatsApp Stickers/', mime: 'image/webp'),
        source: IngestSource.whatsapp,
      ).rule,
      'R-C2',
    );
    expect(
      ex(
        asset(path: 'WhatsApp/Media/WhatsApp Animated Gifs/'),
        source: IngestSource.whatsapp,
      ).rule,
      'R-C2',
    );
    // A WebP outside a sticker folder is a normal image.
    expect(ex(asset(path: 'Pictures/', mime: 'image/webp')).excluded, isFalse);
  });

  test('R-C3 shortest side under 300 px', () {
    expect(ex(asset(w: 250, h: 4000)).rule, 'R-C3');
    expect(ex(asset(w: 299, h: 299)).rule, 'R-C3');
    expect(ex(asset(w: 300, h: 300)).excluded, isFalse);
  });

  group('R-C4 semester window', () {
    final start = DateTime(2026, 11, 2);
    final end = DateTime(2027, 3, 1);
    test('R-C4 margins: start - 7 d, end + 30 d (boundaries)', () {
      final keepFrom = istTime(26, 10, 0, 0, 10); // 2 Nov - 7 d
      final dropBefore = istTime(25, 10, 0, 0, 10);
      expect(
        ex(
          asset(at: keepFrom),
          start: start,
          end: end,
        ).excluded,
        isFalse,
      );
      expect(
        ex(
          asset(at: dropBefore),
          start: start,
          end: end,
        ).rule,
        'R-C4',
      );
      final keepTo = DateTime.utc(2027, 3, 31, 5); // 1 Mar + 30 d = 31 Mar
      final dropAfter = DateTime.utc(2027, 4, 1, 5);
      expect(
        ex(
          asset(at: keepTo),
          start: start,
          end: end,
        ).excluded,
        isFalse,
      );
      expect(
        ex(
          asset(at: dropAfter),
          start: start,
          end: end,
        ).rule,
        'R-C4',
      );
    });
    test('R-C4 unknown end falls back to start + 6 months', () {
      // start + 6 months = 2 May 2027, + 30 d = 1 Jun 2027
      final ok = DateTime.utc(2027, 5, 30, 5);
      final late = DateTime.utc(2027, 6, 5, 5);
      expect(ex(asset(at: ok), start: start).excluded, isFalse);
      expect(ex(asset(at: late), start: start).rule, 'R-C4');
    });
    test('R-C4 skipped when the semester start is unknown', () {
      expect(ex(asset(at: DateTime.utc(2019, 1, 1, 5))).excluded, isFalse);
    });
  });

  group('R-C5 pause / holiday / leave (camera only)', () {
    final week = DateRange(DateTime(2026, 12, 14), DateTime(2026, 12, 20));
    final pause = [PeriodSpan(week)];
    test('R-C5 camera photo inside a pause is excluded', () {
      expect(ex(asset(), periods: pause).rule, 'R-C5');
    });
    test('R-C5 screenshots inside a pause are still processed', () {
      expect(
        ex(
          asset(path: 'Pictures/Screenshots/'),
          source: IngestSource.screenshot,
          periods: pause,
        ).excluded,
        isFalse,
      );
    });
    test('R-C5 outside the range is kept; end day is inclusive', () {
      expect(
        ex(asset(at: istTime(21, 8, 20)), periods: pause).excluded,
        isFalse,
      );
      expect(ex(asset(at: istTime(20, 23, 30)), periods: pause).rule, 'R-C5');
    });
    test('R-K8 camera photos inside an exam period are excluded', () {
      expect(
        ex(asset(), periods: [PeriodSpan(week, kind: PeriodKind.exam)]).rule,
        'R-K8',
      );
    });
    test('R-K8 screenshots inside an exam period are still processed', () {
      expect(
        ex(
          asset(path: 'Pictures/Screenshots/'),
          source: IngestSource.screenshot,
          periods: [PeriodSpan(week, kind: PeriodKind.exam)],
        ).excluded,
        isFalse,
      );
    });
    test('R-K8 outside the exam period the photo is kept', () {
      expect(
        ex(
          asset(at: istTime(21, 8, 20)),
          periods: [PeriodSpan(week, kind: PeriodKind.exam)],
        ).excluded,
        isFalse,
      );
    });
    test('an academic-calendar holiday no longer excludes camera photos', () {
      expect(
        ex(
          asset(),
          periods: [PeriodSpan(week, kind: PeriodKind.holiday)],
        ).excluded,
        isFalse,
      );
    });
    test('R-D2.3 a personal holiday still excludes camera photos', () {
      expect(
        ex(
          asset(),
          periods: [
            PeriodSpan(
              week,
              kind: PeriodKind.holiday,
              scope: PeriodScope.personal,
            ),
          ],
        ).rule,
        'R-D2.3',
      );
    });
    test('R-D2.7 personal leave excludes camera photos', () {
      expect(
        ex(
          asset(),
          periods: [PeriodSpan(week, scope: PeriodScope.personal)],
        ).rule,
        'R-D2.7',
      );
    });
  });

  group('R-C6 never-scan folders', () {
    test('R-C6 default list, case-insensitive', () {
      for (final p in [
        'Pictures/Instagram/',
        'Snapchat/',
        'Pictures/Pinterest/',
        'Pictures/Memes/',
      ]) {
        expect(ex(asset(path: p)).rule, 'R-C6', reason: p);
      }
    });
    test('R-C6 hidden folders', () {
      expect(ex(asset(path: 'DCIM/.thumbnails/')).rule, 'R-C6');
      expect(
        ex(asset(path: 'DCIM/.thumbnails/'), never: const []).excluded,
        isFalse,
      );
    });
    test('R-C6 user-added folder', () {
      expect(
        ex(asset(path: 'Pictures/Gym/'), never: const ['gym']).rule,
        'R-C6',
      );
    });
    test('R-C6 path entries match the folder, not other same-named ones', () {
      const never = ['dcim/camera/'];
      expect(ex(asset(path: 'DCIM/Camera/'), never: never).rule, 'R-C6');
      expect(ex(asset(path: 'DCIM/Camera/Sub/'), never: never).rule, 'R-C6');
      expect(ex(asset(path: 'Pictures/Camera/'), never: never).excluded, false);
      // A bare name still matches any segment.
      expect(
        ex(asset(path: 'Pictures/Camera/'), never: ['camera']).rule,
        'R-C6',
      );
    });
    test('R-C6 game screenshots stay out', () {
      expect(
        ex(
          asset(path: 'Pictures/Screenshots/Games/'),
          source: IngestSource.screenshot,
        ).rule,
        'R-C6',
      );
    });
  });

  test('R-C7 isUnchanged compares modified times', () {
    final t = DateTime.utc(2026, 12, 14, 3);
    expect(isUnchanged(t, DateTime.utc(2026, 12, 14, 3)), isTrue);
    expect(isUnchanged(t, DateTime.utc(2026, 12, 14, 4)), isFalse);
    expect(isUnchanged(null, t), isFalse);
    expect(isUnchanged(t, null), isFalse);
  });
}
