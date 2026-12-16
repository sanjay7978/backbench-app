import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../ingestion/ingestion_providers.dart';

/// Small in-memory LRU cache of thumbnail bytes, so scrolling a grid back and
/// forth does not hit the gallery plugin again.
class ThumbnailCache {
  ThumbnailCache({this.capacity = 200});
  final int capacity;

  // Dart's default Map keeps insertion order: the first key is the oldest.
  final _map = <String, Uint8List>{};

  Uint8List? get(String key) {
    final v = _map.remove(key);
    if (v != null) _map[key] = v; // re-insert = mark as most recently used
    return v;
  }

  void put(String key, Uint8List bytes) {
    _map.remove(key);
    _map[key] = bytes;
    while (_map.length > capacity) {
      _map.remove(_map.keys.first);
    }
  }

  int get length => _map.length;
}

final thumbnailCacheProvider = Provider<ThumbnailCache>(
  (_) => ThumbnailCache(),
);

/// One media row, live.
final mediaItemProvider = StreamProvider.family<MediaItem?, String>(
  (ref, id) => ref.watch(ingestionRepositoryProvider).watchMedia(id),
);

/// Full-size bytes for the viewer; freed when the page is off screen.
final fullImageProvider = FutureProvider.autoDispose.family<Uint8List?, String>(
  (ref, id) => ref.watch(gallerySourceProvider).fullImage(id),
);
