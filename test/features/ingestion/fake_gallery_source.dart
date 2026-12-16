import 'dart:typed_data';

import 'package:backbench/features/ingestion/gallery/gallery_source.dart';
import 'package:backbench/features/ingestion/model/gallery_asset.dart';

/// In-memory gallery for tests.
class FakeGallerySource implements GallerySource {
  FakeGallerySource(
    List<GalleryAsset> assets, {
    this.perm = GalleryPermission.granted,
  }) : assets = [...assets];

  final List<GalleryAsset> assets;
  GalleryPermission perm;
  int requestCalls = 0;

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
  Future<Uint8List?> thumbnail(String id, {int size = 256}) async => null;
}
