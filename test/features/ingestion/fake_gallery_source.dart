import 'dart:math';
import 'dart:typed_data';

import 'package:backbench/features/ingestion/gallery/gallery_source.dart';
import 'package:backbench/features/ingestion/model/gallery_asset.dart';
import 'package:image/image.dart' as img;

/// A valid 1x1 PNG.
final tinyPng = Uint8List.fromList(const [
  0x89,
  0x50,
  0x4e,
  0x47,
  0x0d,
  0x0a,
  0x1a,
  0x0a,
  0x00,
  0x00,
  0x00,
  0x0d,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1f,
  0x15,
  0xc4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0d,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9c,
  0x63,
  0x68,
  0x68,
  0x68,
  0xf8,
  0x0f,
  0x00,
  0x05,
  0x84,
  0x02,
  0x80,
  0x8c,
  0xcd,
  0x66,
  0x26,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4e,
  0x44,
  0xae,
  0x42,
  0x60,
  0x82,
]);

/// A sharp, unique-looking 128 px image: random 8 px black/white blocks. Two
/// different seeds are never near-duplicates (dHash distance ~32 of 64).
Uint8List sharpPng(int seed) {
  final rnd = Random(seed);
  final im = img.Image(width: 128, height: 128);
  final cells = List.generate(256, (_) => rnd.nextBool() ? 15 : 240);
  for (final p in im) {
    final c = cells[(p.y ~/ 8) * 16 + p.x ~/ 8];
    p.setRgb(c, c, c);
  }
  return Uint8List.fromList(img.encodePng(im));
}

/// Uniform grey image: blur score 0 (R-E1).
Uint8List flatPng(int v) {
  final im = img.Image(width: 128, height: 128);
  for (final p in im) {
    p.setRgb(v, v, v);
  }
  return Uint8List.fromList(img.encodePng(im));
}

/// 512 px pixel checkerboard of [a]/[b] (analysed at native size).
Uint8List checkerPng(int a, int b) {
  final im = img.Image(width: 512, height: 512);
  for (final p in im) {
    final c = (p.x + p.y) % 2 == 0 ? a : b;
    p.setRgb(c, c, c);
  }
  return Uint8List.fromList(img.encodePng(im));
}

/// In-memory gallery for tests.
class FakeGallerySource implements GallerySource {
  FakeGallerySource(
    List<GalleryAsset> assets, {
    this.perm = GalleryPermission.granted,
  }) : assets = [...assets];

  final List<GalleryAsset> assets;
  GalleryPermission perm;
  int requestCalls = 0;

  /// Per-asset thumbnail bytes; assets not listed get [tinyPng] from
  /// [thumbnail] and a unique sharp image from [thumbnails].
  final Map<String, Uint8List> thumbs = {};

  /// Ids returned by [page] since the last [resetSeen] (what a scan touched).
  final List<String> seen = [];
  void resetSeen() => seen.clear();

  List<GalleryAsset> _sorted(DateTime? after) =>
      assets.where((a) => after == null || a.createdAt.isAfter(after)).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  @override
  Future<GalleryPermission> permission() async => perm;

  @override
  Future<GalleryPermission> requestPermission() async {
    requestCalls++;
    return perm;
  }

  @override
  Future<void> presentLimitedPicker() async {}

  @override
  Future<void> openSystemSettings() async {}

  @override
  Future<int> countImages({DateTime? after}) async => _sorted(after).length;

  @override
  Future<List<GalleryAsset>> page({
    required int page,
    int size = 500,
    DateTime? after,
  }) async {
    final out = _sorted(after).skip(page * size).take(size).toList();
    seen.addAll(out.map((a) => a.id));
    return out;
  }

  @override
  Future<bool> exists(String id) async => assets.any((a) => a.id == id);

  @override
  Future<Set<String>> existingIds(Iterable<String> ids) async {
    final have = {for (final a in assets) a.id};
    return ids.where(have.contains).toSet();
  }

  @override
  Future<Uint8List?> thumbnail(String id, {int size = 256}) async =>
      assets.any((a) => a.id == id) ? (thumbs[id] ?? tinyPng) : null;

  /// Number of [thumbnails] calls (one per quality batch).
  int thumbnailsCalls = 0;

  /// Ids asked for in each [thumbnails] call, in order.
  final List<List<String>> thumbBatches = [];

  @override
  Future<Map<String, Uint8List>> thumbnails(
    List<String> ids, {
    int size = 256,
  }) async {
    thumbnailsCalls++;
    thumbBatches.add([...ids]);
    final have = {for (final a in assets) a.id};
    return {
      for (final id in ids)
        if (have.contains(id)) id: thumbs[id] ?? sharpPng(id.hashCode),
    };
  }

  /// Replaces an asset with a copy whose [GalleryAsset.modifiedAt] changed
  /// (an edit in the gallery app).
  void touch(String id, DateTime modifiedAt) {
    final i = assets.indexWhere((a) => a.id == id);
    final a = assets[i];
    assets[i] = GalleryAsset(
      id: a.id,
      createdAt: a.createdAt,
      width: a.width,
      height: a.height,
      relativePath: a.relativePath,
      title: a.title,
      mimeType: a.mimeType,
      isVideo: a.isVideo,
      modifiedAt: modifiedAt,
    );
  }

  @override
  Future<Uint8List?> fullImage(String id) => thumbnail(id);

  @override
  Future<String?> filePath(String id) async =>
      assets.any((a) => a.id == id) ? '/fake/$id.jpg' : null;

  /// Start of the original file per asset id, for EXIF.
  final Map<String, Uint8List> heads = {};

  @override
  Future<Uint8List?> fileHead(String id, int bytes) async => heads[id];

  /// Calls to [analysisImagePath]: (id, maxSide, slot).
  final List<(String, int, int)> analysisCalls = [];
  bool analysisDisposed = false;

  @override
  Future<String?> analysisImagePath(
    String id, {
    int maxSide = 1600,
    int slot = 0,
  }) async {
    analysisCalls.add((id, maxSide, slot));
    return filePath(id); // same fake path: "downscaled" = original
  }

  @override
  Future<void> disposeAnalysisFiles() async => analysisDisposed = true;
}
