import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rule_fixtures.dart';

IngestSource src(
  String? path, {
  String? title,
  int w = 3000,
  int h = 4000,
  String? mime,
  (int, int)? device,
}) => detectSource(
  asset(path: path, title: title, w: w, h: h, mime: mime),
  deviceSize: device,
).source;

void main() {
  group('R-B1 screenshot', () {
    test('R-B1 folder contains Screenshots, any case', () {
      expect(src('Pictures/Screenshots/'), IngestSource.screenshot);
      expect(src('DCIM/screenshots/'), IngestSource.screenshot);
      expect(src('DCIM/Screenshots/Games/'), IngestSource.screenshot);
    });
    test('R-B1 file name starts with Screenshot (no folder)', () {
      expect(src(null, title: 'Screenshot_2026.png'), IngestSource.screenshot);
      expect(src(null, title: 'screenshot-1.jpg'), IngestSource.screenshot);
    });
    test('R-B1 screen-sized image outside camera folders', () {
      expect(src(null, w: 1080, h: 2400), IngestSource.screenshot);
      expect(src('Pictures/', w: 2400, h: 1080), IngestSource.screenshot);
      expect(src(null, w: 1000, h: 2222), IngestSource.other);
      expect(
        src(null, w: 1000, h: 2222, device: (1000, 2222)),
        IngestSource.screenshot,
      );
    });
    test('R-B1 portrait PNG with ratio >= 1.9 and no camera folder', () {
      expect(
        src('Pictures/', w: 1000, h: 2000, mime: 'image/png'),
        IngestSource.screenshot,
      );
      expect(
        src('Pictures/', w: 1000, h: 1800, mime: 'image/png'),
        IngestSource.other,
      );
      // Same shape as JPEG is not enough.
      expect(
        src('Pictures/', w: 1000, h: 2000, mime: 'image/jpeg'),
        IngestSource.other,
      );
    });
    test('R-B1 never applies inside a camera folder', () {
      expect(src('DCIM/Camera/', w: 1080, h: 2400), IngestSource.camera);
    });
  });

  group('R-B2 camera', () {
    test('R-B2 DCIM/Camera and DCIM/ (any case, any subfolder)', () {
      for (final p in [
        'DCIM/Camera/',
        'dcim/camera/',
        'DCIM/',
        'DCIM/100MEDIA/',
        'DCIM/OpenCamera/',
        'Pictures/Camera/',
      ]) {
        expect(src(p), IngestSource.camera, reason: p);
      }
    });
    test('R-B2 documents the EXIF approximation', () {
      expect(
        detectSource(asset()).reason,
        contains('stands in for camera EXIF'),
      );
    });
  });

  group('R-B3..B8 other sources', () {
    test('R-B3 WhatsApp folders (incl. Sent and Android/media)', () {
      for (final p in [
        'WhatsApp/Media/WhatsApp Images/',
        'WhatsApp/Media/WhatsApp Images/Sent/',
        'Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Images/',
        'Pictures/WhatsApp/',
      ]) {
        expect(src(p), IngestSource.whatsapp, reason: p);
      }
    });
    test('R-B4 other chat apps', () {
      for (final p in [
        'Telegram/Telegram Images/',
        'Pictures/Signal/',
        'Pictures/Instagram/',
        'Pictures/Snapchat/',
      ]) {
        expect(src(p), IngestSource.otherChat, reason: p);
      }
      // File-name prefix outside those folders (amended 2026-12-16).
      expect(
        src('Pictures/', title: 'Snapchat-12345.jpg'),
        IngestSource.otherChat,
      );
    });
    test('R-B5 download', () {
      expect(src('Download/'), IngestSource.download);
    });
    test('R-B8 everything else', () {
      expect(src('Pictures/ChatGPT/'), IngestSource.other);
      expect(src(null), IngestSource.other);
    });
    test('R-B order: screenshot beats camera beats whatsapp', () {
      expect(
        src('DCIM/Camera/', title: 'Screenshot_1.png'),
        IngestSource.screenshot,
      );
      expect(
        src('WhatsApp/Media/WhatsApp Images/', w: 1080, h: 2400),
        IngestSource.screenshot,
      );
    });
  });

  group('R-B9 time trust', () {
    test('R-B9 per source', () {
      expect(timeTrustOf(IngestSource.camera), TimeTrust.strong);
      expect(timeTrustOf(IngestSource.inApp), TimeTrust.strong);
      expect(timeTrustOf(IngestSource.screenshot), TimeTrust.weak);
      for (final s in [
        IngestSource.whatsapp,
        IngestSource.otherChat,
        IngestSource.download,
        IngestSource.shared,
        IngestSource.other,
      ]) {
        expect(timeTrustOf(s), TimeTrust.none, reason: '$s');
      }
    });
  });

  test('IngestSource maps to MediaSource and back', () {
    for (final s in IngestSource.values) {
      expect(IngestSource.fromMediaSource(s.toMediaSource()), s);
    }
    expect(IngestSource.otherChat.toMediaSource(), MediaSource.otherChat);
  });
}
