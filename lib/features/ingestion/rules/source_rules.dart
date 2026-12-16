// R-B: where did this gallery item come from? Pure Dart, metadata only.

import '../../../core/db/enums.dart';
import '../ingestion_config.dart';
import '../model/gallery_asset.dart';

/// R-B source of an image. Mirrors [MediaSource] (the stored form).
enum IngestSource {
  screenshot,
  camera,
  whatsapp,

  /// Telegram, Signal, Instagram, Snapchat (R-B4).
  otherChat,
  download,

  /// Arrived through the Android share sheet (R-B6); not path-detectable.
  shared,

  /// Taken with Backbench's own camera button (R-B7); not path-detectable.
  inApp,
  other;

  MediaSource toMediaSource() => switch (this) {
    IngestSource.screenshot => MediaSource.screenshot,
    IngestSource.camera => MediaSource.camera,
    IngestSource.whatsapp => MediaSource.whatsapp,
    IngestSource.otherChat => MediaSource.otherChat,
    IngestSource.download => MediaSource.download,
    IngestSource.shared => MediaSource.shared,
    IngestSource.inApp => MediaSource.inApp,
    IngestSource.other => MediaSource.other,
  };

  static IngestSource fromMediaSource(MediaSource s) => switch (s) {
    MediaSource.screenshot => IngestSource.screenshot,
    MediaSource.camera => IngestSource.camera,
    MediaSource.whatsapp => IngestSource.whatsapp,
    MediaSource.otherChat => IngestSource.otherChat,
    MediaSource.download => IngestSource.download,
    MediaSource.shared => IngestSource.shared,
    MediaSource.inApp => IngestSource.inApp,
    MediaSource.other => IngestSource.other,
  };
}

/// Which rule fired and why, for evals and "Why is this here?".
class SourceDetection {
  const SourceDetection(this.source, this.rule, this.reason);
  final IngestSource source;
  final String rule; // e.g. 'R-B1'
  final String reason;

  @override
  String toString() => 'SourceDetection($source, $rule, $reason)';
}

/// R-B9: how far the photo's timestamp can be trusted as "class time".
enum TimeTrust {
  /// camera, in_app: strong signal.
  strong,

  /// screenshot: only a small bonus inside a session window.
  weak,

  /// whatsapp, otherChat, download, shared, other: content only.
  /// (Unless real EXIF time exists; GalleryAsset carries no EXIF flag yet,
  /// TODO(M3): read EXIF lazily and lift this for such files.)
  none,
}

/// R-B9.
TimeTrust timeTrustOf(IngestSource s) => switch (s) {
  IngestSource.camera || IngestSource.inApp => TimeTrust.strong,
  IngestSource.screenshot => TimeTrust.weak,
  _ => TimeTrust.none,
};

/// Lower-case, forward slashes, no leading slash, one trailing slash ('' when
/// there is no path). Shared by the B and C rules.
String normalizeFolder(String? path) {
  var p = (path ?? '').replaceAll('\\', '/').toLowerCase().trim();
  while (p.startsWith('/')) {
    p = p.substring(1);
  }
  if (p.isEmpty) return '';
  return p.endsWith('/') ? p : '$p/';
}

/// R-B2 helper. Files directly in or anywhere under DCIM/ count, plus the
/// known camera folders in [IngestionConfig.knownCameraFolders].
///
/// "Camera EXIF present" (R-B2's alternative) is approximated by the camera
/// folder: [GalleryAsset] has no EXIF make/model. photo_manager's date on
/// Android is DATE_TAKEN, which is the EXIF time, so R-A1 still holds.
bool isCameraFolder(String normalizedFolder) =>
    normalizedFolder.startsWith('dcim/') ||
    IngestionConfig.knownCameraFolders.any(normalizedFolder.startsWith);

/// Detects the source of a gallery asset, evaluated in the spec's order,
/// first match wins: B1 screenshot, B2 camera, B3 whatsapp, B4 other chat,
/// B5 download, B8 other. (B6 shared / B7 in_app come from how the item
/// entered the app, not from metadata.)
SourceDetection detectSource(
  GalleryAsset a, {
  Set<(int, int)> screenSizes = IngestionConfig.screenSizes,
  (int, int)? deviceSize,
}) {
  final folder = normalizeFolder(a.relativePath);
  final title = (a.title ?? '').toLowerCase();
  final mime = (a.mimeType ?? '').toLowerCase();
  final inCamera = isCameraFolder(folder);

  // R-B1 screenshot
  if (folder.contains('screenshots')) {
    return const SourceDetection(
      IngestSource.screenshot,
      'R-B1',
      'screenshots folder',
    );
  }
  if (title.startsWith('screenshot')) {
    return const SourceDetection(
      IngestSource.screenshot,
      'R-B1',
      'file name starts with Screenshot',
    );
  }
  if (!inCamera) {
    final w = a.width, h = a.height;
    final sizes = {...screenSizes, ?deviceSize};
    for (final (sw, sh) in sizes) {
      if ((w == sw && h == sh) || (w == sh && h == sw)) {
        return SourceDetection(
          IngestSource.screenshot,
          'R-B1',
          'screen-sized image ${w}x$h, no camera folder',
        );
      }
    }
    final isPng = mime == 'image/png' || title.endsWith('.png');
    if (isPng && h >= w * IngestionConfig.screenshotMinPortraitRatio) {
      return SourceDetection(
        IngestSource.screenshot,
        'R-B1',
        'portrait PNG ${w}x$h (ratio >= '
            '${IngestionConfig.screenshotMinPortraitRatio}), no camera folder',
      );
    }
  }

  // R-B2 camera
  if (inCamera) {
    return const SourceDetection(
      IngestSource.camera,
      'R-B2',
      'camera folder (stands in for camera EXIF)',
    );
  }

  // R-B3 whatsapp: WhatsApp Images (+ Sent/), Android/media/com.whatsapp,
  // Pictures/WhatsApp (saved from WhatsApp). Any "whatsapp" path counts so
  // stickers/animated GIFs reach R-C2 as WhatsApp items.
  if (folder.contains('whatsapp')) {
    return const SourceDetection(
      IngestSource.whatsapp,
      'R-B3',
      'whatsapp folder',
    );
  }

  // R-B4 other chat apps
  for (final app in const ['telegram', 'signal', 'instagram', 'snapchat']) {
    if (folder.contains(app)) {
      return SourceDetection(IngestSource.otherChat, 'R-B4', '$app folder');
    }
    // Amended 2026-12-16: apps also save into shared folders under their own
    // file-name prefix (e.g. "Snapchat-123.jpg" in Pictures/).
    if (title.startsWith(app)) {
      return SourceDetection(IngestSource.otherChat, 'R-B4', '$app file name');
    }
  }

  // R-B5 download
  if (folder.contains('download')) {
    return const SourceDetection(
      IngestSource.download,
      'R-B5',
      'download folder',
    );
  }

  return SourceDetection(
    IngestSource.other,
    'R-B8',
    'unrecognised folder: ${a.relativePath ?? '(none)'}',
  );
}
