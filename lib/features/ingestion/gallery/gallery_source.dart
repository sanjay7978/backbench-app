// The only door to the phone's gallery. Everything else (scanner, UI) talks
// to this interface, so an iOS implementation (PhotoKit) can be added later
// without touching them. Tests use a fake.

import 'dart:typed_data';

import '../model/gallery_asset.dart';

/// What the app may see. `limited` = "selected photos only" (Android 14+).
enum GalleryPermission { granted, limited, denied }

abstract class GallerySource {
  /// Current state, without showing any system dialog.
  Future<GalleryPermission> permission();

  /// Shows the system permission dialog (if still allowed) and returns the result.
  Future<GalleryPermission> requestPermission();

  /// Lets the user pick more photos when access is [GalleryPermission.limited].
  Future<void> presentLimitedPicker();

  /// Opens the system settings page where the user can grant photo access.
  Future<void> openSystemSettings();

  /// Number of images created after [after] (all images when null).
  Future<int> countImages({DateTime? after});

  /// One page of images, oldest to newest by creation date. [page] is 0-based.
  Future<List<GalleryAsset>> page({
    required int page,
    int size = 500,
    DateTime? after,
  });

  /// Whether the asset is still in the gallery.
  Future<bool> exists(String id);

  /// Subset of [ids] that still exist (batch version of [exists]).
  Future<Set<String>> existingIds(Iterable<String> ids);

  /// JPEG thumbnail bytes, or null if the asset is gone.
  Future<Uint8List?> thumbnail(String id, {int size = 256});

  /// Thumbnails for many assets at once (the quality pass). Ids whose asset
  /// is gone or unreadable are simply missing from the result.
  Future<Map<String, Uint8List>> thumbnails(List<String> ids, {int size = 256});

  /// Large version for the photo viewer (original bytes when decodable,
  /// otherwise a big thumbnail), or null if the asset is gone.
  Future<Uint8List?> fullImage(String id);

  /// Local file path the content analysers (OCR, labels) can read, or null
  /// if the asset is gone. May be a cached copy, so never write to it.
  Future<String?> filePath(String id);

  /// The first [bytes] bytes of the original file (enough for its EXIF), or
  /// null if the asset is gone or unreadable.
  Future<Uint8List?> fileHead(String id, int bytes);

  /// Path of an image for ML reading whose long side is at most [maxSide]
  /// (a downscaled JPEG in a reusable temp file, one per [slot], overwritten
  /// by the next call with the same slot). Returns the original path when it
  /// is already small, and falls back to it on failure. Null if the asset is
  /// gone. Never write to the file.
  Future<String?> analysisImagePath(
    String id, {
    int maxSide = 1600,
    int slot = 0,
  });

  /// Deletes temp files made by [analysisImagePath].
  Future<void> disposeAnalysisFiles();
}
