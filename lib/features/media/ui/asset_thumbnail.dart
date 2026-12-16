import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ingestion/ingestion_providers.dart';
import '../media_providers.dart';

/// A gallery photo's thumbnail. Loads bytes through the [GallerySource] (never
/// copies the photo), keeps them in an LRU cache and shows a grey tile while
/// loading or when the photo no longer exists.
class AssetThumbnail extends ConsumerStatefulWidget {
  const AssetThumbnail(
    this.assetId, {
    super.key,
    this.size = 256,
    this.fit = BoxFit.cover,
  });
  final String assetId;
  final int size;
  final BoxFit fit;

  @override
  ConsumerState<AssetThumbnail> createState() => _AssetThumbnailState();
}

class _AssetThumbnailState extends ConsumerState<AssetThumbnail> {
  Uint8List? _bytes;
  bool _missing = false;

  String get _key => '${widget.assetId}@${widget.size}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  // A reused State (e.g. in a recycled list slot) may get a new asset id.
  @override
  void didUpdateWidget(AssetThumbnail old) {
    super.didUpdateWidget(old);
    if (old.assetId != widget.assetId || old.size != widget.size) _load();
  }

  Future<void> _load() async {
    final cache = ref.read(thumbnailCacheProvider);
    final cached = cache.get(_key);
    if (cached != null) {
      _bytes = cached;
      _missing = false;
      return;
    }
    _bytes = null;
    _missing = false;
    final key = _key;
    try {
      final bytes = await ref
          .read(gallerySourceProvider)
          .thumbnail(widget.assetId, size: widget.size);
      if (bytes != null) cache.put(key, bytes);
      if (!mounted || key != _key) return;
      setState(() {
        _bytes = bytes;
        _missing = bytes == null;
      });
    } catch (e, st) {
      debugPrint('Thumbnail load failed for ${widget.assetId}: $e\n$st');
      if (mounted && key == _key) setState(() => _missing = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bytes = _bytes;
    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: widget.fit,
        gaplessPlayback: true, // no flash when the bytes change
        errorBuilder: (_, _, _) => _tile(scheme, broken: true),
      );
    }
    return _tile(scheme, broken: _missing);
  }

  Widget _tile(ColorScheme scheme, {required bool broken}) => ColoredBox(
    color: scheme.surfaceContainerHighest,
    child: broken
        ? Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: scheme.onSurfaceVariant,
            ),
          )
        : null,
  );
}
