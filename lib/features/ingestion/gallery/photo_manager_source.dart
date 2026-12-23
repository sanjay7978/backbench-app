import 'dart:io';
import 'dart:typed_data' show BytesBuilder;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';

import '../model/gallery_asset.dart';
import 'gallery_source.dart';

/// Android implementation backed by the photo_manager plugin.
class PhotoManagerSource implements GallerySource {
  // We only ever read images, so only image permission is requested.
  static const _option = PermissionRequestOption(
    androidPermission: AndroidPermission(
      type: RequestType.image,
      mediaLocation: false,
    ),
  );

  static GalleryPermission _map(PermissionState s) => switch (s) {
    PermissionState.authorized => GalleryPermission.granted,
    PermissionState.limited => GalleryPermission.limited,
    _ => GalleryPermission.denied,
  };

  @override
  Future<GalleryPermission> permission() async =>
      _map(await PhotoManager.getPermissionState(requestOption: _option));

  @override
  Future<GalleryPermission> requestPermission() async =>
      _map(await PhotoManager.requestPermissionExtend(requestOption: _option));

  @override
  Future<void> openSystemSettings() => PhotoManager.openSetting();

  @override
  Future<void> presentLimitedPicker() =>
      PhotoManager.presentLimited(type: RequestType.image);

  // Oldest first, so an interrupted scan can resume by date. createTimeCond
  // is photo_manager's "created between min and max" filter; `after` is
  // exclusive, so we start one second later (its resolution is seconds).
  PMFilter _filter(DateTime? after) => FilterOptionGroup(
    createTimeCond: DateTimeCond(
      min: after?.add(const Duration(seconds: 1)) ?? DateTimeCond.zero,
      max: DateTime.now().add(const Duration(days: 1)),
    ),
    orders: const [OrderOption(type: OrderOptionType.createDate, asc: true)],
  );

  @override
  Future<int> countImages({DateTime? after}) => PhotoManager.getAssetCount(
    filterOption: _filter(after),
    type: RequestType.image,
  );

  @override
  Future<List<GalleryAsset>> page({
    required int page,
    int size = 500,
    DateTime? after,
  }) async {
    final list = await PhotoManager.getAssetListPaged(
      page: page,
      pageCount: size,
      filterOption: _filter(after),
      type: RequestType.image,
    );
    return [for (final e in list) _toAsset(e)];
  }

  GalleryAsset _toAsset(AssetEntity e) => GalleryAsset(
    id: e.id,
    // createDateTime is local time; the app stores/compares UTC.
    createdAt: e.createDateTime.toUtc(),
    // orientated* accounts for EXIF rotation (a portrait photo stored
    // sideways), which matters for the screen-size check.
    width: e.orientatedWidth,
    height: e.orientatedHeight,
    relativePath: e.relativePath, // Android only, e.g. "DCIM/Camera/"
    title: e.title,
    mimeType: e.mimeType,
    isVideo: e.type == AssetType.video,
    modifiedAt: e.modifiedDateTime.toUtc(),
  );

  @override
  Future<bool> exists(String id) async {
    try {
      final e = await AssetEntity.fromId(id);
      return e != null && await e.exists;
    } catch (err) {
      debugPrint('exists($id) failed: $err');
      // When unsure, say "exists": never delete a row because of an error.
      return true;
    }
  }

  @override
  Future<Set<String>> existingIds(Iterable<String> ids) async {
    final all = ids.toList();
    final found = <String>{};
    // photo_manager has no batch lookup; check in small parallel chunks.
    for (var i = 0; i < all.length; i += 20) {
      final chunk = all.skip(i).take(20);
      final results = await Future.wait(chunk.map(exists));
      var j = 0;
      for (final id in chunk) {
        if (results[j++]) found.add(id);
      }
    }
    return found;
  }

  @override
  Future<Uint8List?> thumbnail(String id, {int size = 256}) async {
    final e = await AssetEntity.fromId(id);
    return e?.thumbnailDataWithSize(ThumbnailSize.square(size));
  }

  /// How many assets are looked up / decoded at the same time. Each call is a
  /// platform-channel round trip, so a few in flight hide the latency without
  /// flooding the native side.
  static const _thumbConcurrency = 6;

  @override
  Future<Map<String, Uint8List>> thumbnails(
    List<String> ids, {
    int size = 256,
  }) async {
    final out = <String, Uint8List>{};
    var next = 0;
    // A tiny worker pool: each worker takes the next id until none is left.
    // (Dart is single-threaded, so `next++` needs no lock.)
    Future<void> worker() async {
      while (next < ids.length) {
        final id = ids[next++];
        try {
          final e = await AssetEntity.fromId(id);
          final bytes = await e?.thumbnailDataWithSize(
            ThumbnailSize.square(size),
          );
          if (bytes != null) out[id] = bytes;
        } catch (err) {
          debugPrint('thumbnail($id) failed: $err');
        }
      }
    }

    await Future.wait([for (var i = 0; i < _thumbConcurrency; i++) worker()]);
    return out;
  }

  @override
  Future<Uint8List?> fullImage(String id) async {
    final e = await AssetEntity.fromId(id);
    if (e == null) return null;
    try {
      final bytes = await e.originBytes;
      if (bytes != null) return bytes;
    } catch (err) {
      // Some formats can't be read raw; fall through to a big thumbnail.
      debugPrint('originBytes($id) failed: $err');
    }
    return e.thumbnailDataWithSize(const ThumbnailSize.square(2048));
  }

  // `AssetEntity.file` is the (possibly cached) image file; `originFile`
  // would force the untouched original, which ML Kit does not need.
  @override
  Future<String?> filePath(String id) async {
    final e = await AssetEntity.fromId(id);
    return (await e?.file)?.path;
  }

  @override
  Future<Uint8List?> fileHead(String id, int bytes) async {
    try {
      final path = await filePath(id);
      if (path == null) return null;
      final out = BytesBuilder(copy: false);
      await File(path).openRead(0, bytes).forEach(out.add);
      return out.takeBytes();
    } catch (e) {
      debugPrint('fileHead($id) failed: $e');
      return null;
    }
  }

  final _slotFiles = <int, File>{};

  @override
  Future<String?> analysisImagePath(
    String id, {
    int maxSide = 1600,
    int slot = 0,
  }) async {
    final e = await AssetEntity.fromId(id);
    if (e == null) return null;
    final original = (await e.file)?.path;
    try {
      final w = e.orientatedWidth, h = e.orientatedHeight;
      if (w <= 0 || h <= 0 || (w <= maxSide && h <= maxSide)) return original;
      final scale = maxSide / (w > h ? w : h);
      final size = ThumbnailSize(
        (w * scale).round().clamp(1, maxSide),
        (h * scale).round().clamp(1, maxSide),
      );
      final bytes = await e.thumbnailDataWithOption(
        ThumbnailOption(size: size, format: ThumbnailFormat.jpeg, quality: 90),
      );
      if (bytes == null || bytes.isEmpty) return original;
      var f = _slotFiles[slot];
      if (f == null) {
        final dir = await getTemporaryDirectory();
        f = File('${dir.path}/bb_read_slot$slot.jpg');
        _slotFiles[slot] = f;
      }
      await f.writeAsBytes(bytes, flush: false);
      return f.path;
    } catch (err) {
      debugPrint('analysisImagePath($id) failed, using original: $err');
      return original;
    }
  }

  @override
  Future<void> disposeAnalysisFiles() async {
    for (final f in _slotFiles.values) {
      try {
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
    _slotFiles.clear();
  }
}

/// Override in tests with a fake source.
final gallerySourceProvider = Provider<GallerySource>(
  (_) => PhotoManagerSource(),
);
