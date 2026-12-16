// Pure Dart: decides where a gallery item came from, using metadata only.

import 'package:timezone/timezone.dart' as tz;

import '../../../core/time/ist.dart';
import '../model/gallery_asset.dart';

enum MediaSourceKind { camera, screenshot, whatsapp, skip }

/// Inclusive date range (compared by calendar date, in the same zone as the
/// asset times you pass in; the scanner passes IST dates).
class DateRange {
  const DateRange(this.start, this.end);
  final DateTime start;
  final DateTime end;

  bool contains(DateTime t) {
    final d = DateTime(t.year, t.month, t.day);
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    return !d.isBefore(s) && !d.isAfter(e);
  }
}

class SourceClassification {
  const SourceClassification(this.kind, this.reason);
  final MediaSourceKind kind;

  /// Human-readable why, for debugging and evals.
  final String reason;

  @override
  String toString() => 'SourceClassification($kind, $reason)';
}

/// Common Android/iPhone portrait screen sizes as (width, height). Both
/// orientations are checked, so list each once.
const defaultScreenSizes = <(int, int)>{
  (1080, 2400),
  (1080, 2340),
  (1080, 2412),
  (1080, 2460),
  (1220, 2712),
  (1440, 3200),
  (1440, 3120),
  (1080, 1920),
  (720, 1600),
  (720, 1520),
  (1170, 2532),
};

/// Images with a shorter side below this are icons/thumbnails, not photos.
const minShortSidePx = 300;

/// Classifies one asset by metadata only. Rules, in order: skip videos,
/// stickers, tiny images, photos before [semesterStart] and inside [pauses]
/// (dates compared in IST); then WhatsApp folders, Screenshots folders,
/// screen-sized images (either orientation, unless in a Camera folder);
/// everything else is a camera photo.
///
/// Needs `tz.initializeTimeZones()` (see lib/core/time/ist.dart).
SourceClassification classifySource(
  GalleryAsset a, {
  Set<(int, int)> screenSizes = defaultScreenSizes,
  (int, int)? deviceSize,
  DateTime? semesterStart,
  List<DateRange> pauses = const [],
}) {
  SourceClassification skip(String why) =>
      SourceClassification(MediaSourceKind.skip, why);

  if (a.isVideo || (a.mimeType?.toLowerCase().startsWith('video/') ?? false)) {
    return skip('video');
  }

  final path = (a.relativePath ?? '').replaceAll('\\', '/').toLowerCase();
  final title = (a.title ?? '').toLowerCase();
  final mime = (a.mimeType ?? '').toLowerCase();

  if (path.contains('whatsapp stickers') ||
      path.contains('whatsapp animated gifs') ||
      (path.contains('whatsapp') &&
          (title.endsWith('.webp') || mime == 'image/webp'))) {
    return skip('whatsapp sticker/gif');
  }

  final shortSide = a.width < a.height ? a.width : a.height;
  if (shortSide < minShortSidePx) {
    return skip('too small (${a.width}x${a.height})');
  }

  // Date rules use the asset's IST calendar date.
  final t = tz.TZDateTime.from(a.createdAt, ist);
  if (semesterStart != null) {
    final d = DateTime(t.year, t.month, t.day);
    final s = DateTime(
      semesterStart.year,
      semesterStart.month,
      semesterStart.day,
    );
    if (d.isBefore(s)) return skip('before semester start');
  }
  for (final p in pauses) {
    if (p.contains(t)) return skip('inside pause period');
  }

  // Covers WhatsApp/Media/WhatsApp Images/ (+ Sent/) and
  // Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Images/.
  if (path.contains('whatsapp images')) {
    return SourceClassification(
      MediaSourceKind.whatsapp,
      path.contains('/sent') ? 'whatsapp images (sent)' : 'whatsapp images',
    );
  }

  if (path.contains('screenshots')) {
    return const SourceClassification(
      MediaSourceKind.screenshot,
      'screenshots folder',
    );
  }

  // A Camera-folder photo is never a screenshot, even if its pixel size
  // happens to equal a screen size (1080x1920 video-ratio photos exist).
  if (path.contains('dcim/camera')) {
    return const SourceClassification(MediaSourceKind.camera, 'camera folder');
  }

  final w = a.width, h = a.height;
  final sizes = {...screenSizes, ?deviceSize};
  for (final (sw, sh) in sizes) {
    if ((w == sw && h == sh) || (w == sh && h == sw)) {
      return SourceClassification(
        MediaSourceKind.screenshot,
        'screen-sized image ${w}x$h',
      );
    }
  }

  return const SourceClassification(MediaSourceKind.camera, 'camera default');
}
