import 'package:backbench/features/ingestion/filters/source_classifier.dart';
import 'package:backbench/features/ingestion/model/gallery_asset.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

GalleryAsset asset({
  String? path = 'DCIM/Camera/',
  String? title,
  int w = 3000,
  int h = 4000,
  bool video = false,
  String? mime,
  DateTime? at,
}) => GalleryAsset(
  id: 'x',
  createdAt: at ?? DateTime.utc(2026, 12, 14, 3, 0),
  width: w,
  height: h,
  relativePath: path,
  title: title,
  mimeType: mime,
  isVideo: video,
);

MediaSourceKind kind(GalleryAsset a, {DateTime? start, List<DateRange>? p}) =>
    classifySource(a, semesterStart: start, pauses: p ?? const []).kind;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  group('paths (case-insensitive)', () {
    test('camera folder', () {
      expect(kind(asset(path: 'DCIM/Camera/')), MediaSourceKind.camera);
      expect(kind(asset(path: 'dcim/camera/')), MediaSourceKind.camera);
    });
    test('screenshot folders', () {
      expect(
        kind(asset(path: 'Pictures/Screenshots/')),
        MediaSourceKind.screenshot,
      );
      expect(
        kind(asset(path: 'DCIM/Screenshots/')),
        MediaSourceKind.screenshot,
      );
      expect(
        kind(asset(path: 'pictures/SCREENSHOTS/')),
        MediaSourceKind.screenshot,
      );
    });
    test('whatsapp images, old and new locations, Sent subfolder', () {
      for (final p in [
        'WhatsApp/Media/WhatsApp Images/',
        'WhatsApp/Media/WhatsApp Images/Sent/',
        'Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Images/',
        'Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Images/Sent/',
        'whatsapp/media/whatsapp images/',
      ]) {
        expect(kind(asset(path: p)), MediaSourceKind.whatsapp, reason: p);
      }
    });
    test('known camera folders', () {
      for (final p in [
        'DCIM/Camera/',
        'DCIM/100ANDRO/',
        'DCIM/100MEDIA/',
        'DCIM/',
        'Pictures/Camera/',
        'DCIM/OpenCamera/',
      ]) {
        expect(kind(asset(path: p)), MediaSourceKind.camera, reason: p);
      }
    });
    test('Pictures/WhatsApp is whatsapp (saved from WhatsApp)', () {
      expect(kind(asset(path: 'Pictures/WhatsApp/')), MediaSourceKind.whatsapp);
    });
    test('observed non-study folders are skipped', () {
      for (final p in [
        'DCIM/Snapchat/',
        'Pictures/ChatGPT/',
        'Pictures/Instagram/',
        'Pictures/Telegram/',
        'Download/',
        'Pictures/',
        'Movies/',
        'Android/data/com.some.app/files/',
        'Pictures/Screenshots/Games/',
        'DCIM/Screenshots/Games/Pubg/',
      ]) {
        final c = classifySource(asset(path: p, w: 1080, h: 2400));
        expect(c.kind, MediaSourceKind.skip, reason: p);
      }
      expect(
        classifySource(asset(path: 'Pictures/ChatGPT/')).reason,
        'unknown folder: Pictures/ChatGPT/',
      );
    });
    test('Screenshots folder (non-game subfolder) still counts', () {
      expect(
        kind(asset(path: 'Pictures/Screenshots/Chats/')),
        MediaSourceKind.screenshot,
      );
    });
    test('null path without a screen size is skipped', () {
      expect(kind(asset(path: null)), MediaSourceKind.skip);
    });
  });

  group('screen size', () {
    test(
      'no-folder screen-sized image is a screenshot (both orientations)',
      () {
        expect(
          kind(asset(path: null, w: 1080, h: 2400)),
          MediaSourceKind.screenshot,
        );
        expect(
          kind(asset(path: null, w: 2400, h: 1080)),
          MediaSourceKind.screenshot,
        );
      },
    );
    test('device own size is accepted', () {
      final a = asset(path: null, w: 1000, h: 2222);
      expect(classifySource(a).kind, MediaSourceKind.skip);
      expect(
        classifySource(a, deviceSize: (1000, 2222)).kind,
        MediaSourceKind.screenshot,
      );
    });
    test('screen size never makes a known-folder photo a screenshot', () {
      expect(
        kind(asset(path: 'DCIM/Camera/', w: 1080, h: 1920)),
        MediaSourceKind.camera,
      );
    });
  });

  group('skips', () {
    test('video', () {
      expect(kind(asset(video: true)), MediaSourceKind.skip);
      expect(kind(asset(mime: 'video/mp4')), MediaSourceKind.skip);
    });
    test('small image', () {
      expect(kind(asset(w: 250, h: 4000)), MediaSourceKind.skip);
      expect(kind(asset(w: 299, h: 299)), MediaSourceKind.skip);
      expect(kind(asset(w: 300, h: 300)), MediaSourceKind.camera);
    });
    test('whatsapp stickers', () {
      expect(
        kind(asset(path: 'WhatsApp/Media/WhatsApp Stickers/', w: 512, h: 512)),
        MediaSourceKind.skip,
      );
      expect(
        kind(
          asset(path: 'WhatsApp/Media/WhatsApp Images/', title: 'sticker.webp'),
        ),
        MediaSourceKind.skip,
      );
    });
    test('before semester start (IST date)', () {
      final start = DateTime(2026, 11, 2);
      // 2026-11-01 19:00 UTC = 2026-11-02 00:30 IST -> on the start date.
      expect(
        kind(asset(at: DateTime.utc(2026, 11, 1, 19)), start: start),
        MediaSourceKind.camera,
      );
      expect(
        kind(asset(at: DateTime.utc(2026, 11, 1, 18)), start: start),
        MediaSourceKind.skip,
      );
    });
    test('inside a pause range, inclusive of both ends', () {
      final p = [DateRange(DateTime(2026, 12, 14), DateTime(2026, 12, 20))];
      expect(kind(asset(), p: p), MediaSourceKind.skip);
      expect(
        kind(asset(at: DateTime.utc(2026, 12, 20, 10)), p: p),
        MediaSourceKind.skip,
      );
      expect(
        kind(asset(at: DateTime.utc(2026, 12, 21, 10)), p: p),
        MediaSourceKind.camera,
      );
    });
    test('reason is reported', () {
      expect(classifySource(asset(video: true)).reason, 'video');
    });
  });
}
