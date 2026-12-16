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
/// (dates compared in IST); then WhatsApp folders, Screenshots folders (not
/// game subfolders), known camera folders; a screen-sized image counts as a
/// screenshot only when it has no folder at all. Anything else is skipped.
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

  // Folder rules use an allow-list: only folders we recognise are sorted,
  // everything else (Snapchat, ChatGPT, Instagram, Download...) is skipped.
  final folder = _normalizeFolder(path);

  // Covers WhatsApp/Media/WhatsApp Images/ (+ Sent/),
  // Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Images/, and
  // Pictures/WhatsApp/ (images the user saved from WhatsApp).
  if (folder.contains('whatsapp images') ||
      folder.startsWith('pictures/whatsapp/')) {
    return SourceClassification(
      MediaSourceKind.whatsapp,
      folder.contains('/sent') ? 'whatsapp images (sent)' : 'whatsapp images',
    );
  }

  final segments = folder.split('/').where((s) => s.isNotEmpty).toList();
  final shotAt = segments.indexOf('screenshots');
  if (shotAt >= 0) {
    // Screenshots/Games/ etc. are game captures, not study material.
    if (segments.skip(shotAt + 1).any((s) => s.contains('game'))) {
      return skip('game screenshots folder: ${a.relativePath}');
    }
    return const SourceClassification(
      MediaSourceKind.screenshot,
      'screenshots folder',
    );
  }

  if (_isCameraFolder(folder)) {
    return const SourceClassification(MediaSourceKind.camera, 'camera folder');
  }

  // Only a photo with no folder info at all may still be a screenshot, by
  // its exact screen size. A known non-screenshot folder never is.
  if (folder.isEmpty) {
    final w = a.width, h = a.height;
    final sizes = {...screenSizes, ?deviceSize};
    for (final (sw, sh) in sizes) {
      if ((w == sw && h == sh) || (w == sh && h == sw)) {
        return SourceClassification(
          MediaSourceKind.screenshot,
          'screen-sized image ${w}x$h (no folder)',
        );
      }
    }
  }

  return skip('unknown folder: ${a.relativePath ?? '(none)'}');
}

/// Folders (lower-case, trailing slash) whose photos come from a real camera.
/// A photo is "camera" only when its folder is one of these or inside one.
const knownCameraFolders = <String>[
  'dcim/camera/',
  'dcim/100andro/',
  'dcim/100media/',
  'dcim/opencamera/',
  'pictures/camera/',
];

/// Lower-case, forward slashes, no leading slash, one trailing slash ('' when
/// there is no path).
String _normalizeFolder(String path) {
  var p = path.trim();
  while (p.startsWith('/')) {
    p = p.substring(1);
  }
  if (p.isEmpty) return '';
  return p.endsWith('/') ? p : '$p/';
}

bool _isCameraFolder(String folder) =>
    folder == 'dcim/' || // files directly in the DCIM root
    knownCameraFolders.any(folder.startsWith);
