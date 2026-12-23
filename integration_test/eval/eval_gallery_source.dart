// The real gallery (photo_manager), narrowed to the photos of the eval set.
//
// The eval photos stay in the phone's gallery: the scanner reads them exactly
// as it reads any other photo (same metadata, same thumbnails, same files),
// so the run measures the current pipeline and nothing else. Only page() and
// countImages() are narrowed; every other call goes straight to the real
// source.

import 'dart:typed_data';

import 'package:backbench/features/ingestion/gallery/gallery_source.dart';
import 'package:backbench/features/ingestion/gallery/photo_manager_source.dart';
import 'package:backbench/features/ingestion/model/gallery_asset.dart';

class EvalGallerySource implements GallerySource {
  EvalGallerySource(this.ids, {PhotoManagerSource? inner})
    : _inner = inner ?? PhotoManagerSource();

  /// Gallery asset ids of the eval photos.
  final Set<String> ids;
  final PhotoManagerSource _inner;

  List<GalleryAsset>? _assets;

  /// The eval photos' metadata, oldest first (the order page() promises).
  /// Read once by walking the whole gallery: metadata only, a few seconds.
  Future<List<GalleryAsset>> assets() async {
    if (_assets != null) return _assets!;
    final found = <GalleryAsset>[];
    for (var p = 0; ; p++) {
      final batch = await _inner.page(page: p, size: 500);
      found.addAll(batch.where((a) => ids.contains(a.id)));
      if (batch.length < 500) break;
    }
    found.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return _assets = found;
  }

  /// Ids from [ids] that are no longer in the gallery.
  Future<Set<String>> missing() async {
    final seen = {for (final a in await assets()) a.id};
    return ids.difference(seen);
  }

  Future<List<GalleryAsset>> _after(DateTime? after) async => [
    for (final a in await assets())
      if (after == null || a.createdAt.isAfter(after)) a,
  ];

  @override
  Future<int> countImages({DateTime? after}) async =>
      (await _after(after)).length;

  @override
  Future<List<GalleryAsset>> page({
    required int page,
    int size = 500,
    DateTime? after,
  }) async => (await _after(after)).skip(page * size).take(size).toList();

  @override
  Future<GalleryPermission> permission() => _inner.permission();

  @override
  Future<GalleryPermission> requestPermission() => _inner.requestPermission();

  @override
  Future<void> presentLimitedPicker() => _inner.presentLimitedPicker();

  @override
  Future<void> openSystemSettings() => _inner.openSystemSettings();

  @override
  Future<bool> exists(String id) => _inner.exists(id);

  @override
  Future<Set<String>> existingIds(Iterable<String> ids) =>
      _inner.existingIds(ids);

  @override
  Future<Uint8List?> thumbnail(String id, {int size = 256}) =>
      _inner.thumbnail(id, size: size);

  @override
  Future<Map<String, Uint8List>> thumbnails(
    List<String> ids, {
    int size = 256,
  }) => _inner.thumbnails(ids, size: size);

  @override
  Future<Uint8List?> fullImage(String id) => _inner.fullImage(id);

  @override
  Future<String?> filePath(String id) => _inner.filePath(id);

  @override
  Future<Uint8List?> fileHead(String id, int bytes) =>
      _inner.fileHead(id, bytes);

  @override
  Future<String?> analysisImagePath(
    String id, {
    int maxSide = 1600,
    int slot = 0,
  }) => _inner.analysisImagePath(id, maxSide: maxSide, slot: slot);

  @override
  Future<void> disposeAnalysisFiles() => _inner.disposeAnalysisFiles();
}
