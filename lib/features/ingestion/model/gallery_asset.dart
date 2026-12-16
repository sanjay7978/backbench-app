// Pure Dart: no Flutter or plugin imports. The gallery layer (photo_manager
// today, PhotoKit later) converts its own types into this.

/// Metadata of one gallery item. We never hold or copy the pixels.
class GalleryAsset {
  const GalleryAsset({
    required this.id,
    required this.createdAt,
    required this.width,
    required this.height,
    this.relativePath,
    this.title,
    this.mimeType,
    this.isVideo = false,
    this.modifiedAt,
  });

  final String id;

  /// When the photo was taken (UTC).
  final DateTime createdAt;
  final int width;
  final int height;

  /// Android folder, e.g. `DCIM/Camera/` or `Pictures/Screenshots/`.
  final String? relativePath;

  /// File name, e.g. `IMG_2026.jpg`.
  final String? title;
  final String? mimeType;
  final bool isVideo;

  /// Last edit time (UTC); used by R-C7 to skip unchanged assets.
  final DateTime? modifiedAt;
}
