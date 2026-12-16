import 'dart:typed_data';

import 'package:backbench/features/ingestion/gallery/gallery_source.dart';
import 'package:backbench/features/ingestion/model/gallery_asset.dart';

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

/// In-memory gallery for tests.
class FakeGallerySource implements GallerySource {
  FakeGallerySource(
    List<GalleryAsset> assets, {
    this.perm = GalleryPermission.granted,
  }) : assets = [...assets];

  final List<GalleryAsset> assets;
  GalleryPermission perm;
  int requestCalls = 0;

  /// Per-asset thumbnail bytes; assets not listed get [tinyPng].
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

  @override
  Future<Uint8List?> fullImage(String id) => thumbnail(id);
}
