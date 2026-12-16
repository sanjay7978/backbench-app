import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../deadlines/ui/suggestion_card.dart';
import '../../subjects/domain/photo_grouping.dart';
import '../../subjects/subjects_providers.dart';
import '../media_providers.dart';
import 'asset_thumbnail.dart';
import 'move_followups.dart';
import 'photo_details_sheets.dart';
import 'subject_picker.dart';
import 'undo_snackbar.dart';

/// Full-screen viewer. [assetIds] is the list it was opened from (swipe
/// through it); [initialId] is the one to show first.
class PhotoViewer extends ConsumerStatefulWidget {
  const PhotoViewer({super.key, required this.initialId, this.assetIds});
  final String initialId;
  final List<String>? assetIds;

  @override
  ConsumerState<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends ConsumerState<PhotoViewer> {
  late final List<String> _ids;
  late final PageController _pages;
  late int _index;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    final given = widget.assetIds;
    _ids = (given != null && given.contains(widget.initialId))
        ? [...given]
        : [widget.initialId];
    _index = _ids.indexOf(widget.initialId);
    _pages = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  String get _currentId => _ids[_index];

  Future<void> _move(MediaItem item) async {
    final to = await pickClass(context, currentClassId: item.classId);
    if (to == null || to == item.classId || !mounted) return;
    final label = ref.read(classInfosProvider)[to]?.label ?? 'subject';
    final snapshot = await runUndoable(
      context,
      ref,
      message: 'Moved to $label',
      action: (repo) => repo.assignToClass([item.assetId], to),
    );
    if (snapshot == null || !mounted) return;
    await afterUserMove(
      context,
      ref,
      moved: [item],
      toClassId: to,
      moveSnapshot: snapshot,
      moveMessage: 'Moved to $label',
    );
  }

  Future<void> _remove(MediaItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove from $kAppName?'),
        content: const Text(
          'The photo stays in your gallery. It just stops showing up here.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final removedAt = _index;
    final snapshot = await runUndoable(
      context,
      ref,
      message: 'Removed from $kAppName',
      action: (repo) => repo.ignore([item.assetId]),
    );
    if (snapshot == null || !mounted) return;
    // Drop it from the swipe list; leave when nothing is left.
    if (_ids.length == 1) {
      context.pop();
      return;
    }
    setState(() {
      _ids.removeAt(removedAt);
      if (_index >= _ids.length) _index = _ids.length - 1;
    });
    _pages.jumpToPage(_index);
  }

  @override
  Widget build(BuildContext context) {
    final item = ref.watch(mediaItemProvider(_currentId)).value;
    final infos = ref.watch(classInfosProvider);
    final theme = Theme.of(context);

    String subject = 'Not in a subject';
    if (item != null) {
      if ((item.status == MediaStatus.auto ||
              item.status == MediaStatus.user) &&
          item.classId != null) {
        final info = infos[item.classId];
        subject = info == null ? 'Subject' : '${info.title} · ${info.kind}';
      } else if (item.status == MediaStatus.inbox) {
        subject = 'In Inbox';
      }
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          _ids.length > 1 ? '${_index + 1} / ${_ids.length}' : '',
          style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Note',
            icon: Icon(
              item?.note == null ? Icons.edit_note : Icons.sticky_note_2,
            ),
            onPressed: item == null ? null : () => showNoteSheet(context, item),
          ),
          IconButton(
            tooltip: 'Why is this here?',
            icon: const Icon(Icons.info_outline),
            onPressed: item == null ? null : () => showWhySheet(context, item),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: _ids.length,
        // While zoomed in, one-finger drags pan the image instead of paging.
        physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
        onPageChanged: (i) => setState(() {
          _index = i;
          _zoomed = false;
        }),
        itemBuilder: (_, i) => _ZoomPage(
          key: ValueKey(_ids[i]),
          assetId: _ids[i],
          onZoomChanged: (z) {
            if (z != _zoomed) setState(() => _zoomed = z);
          },
        ),
      ),
      bottomNavigationBar: Material(
        color: Colors.black,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item != null) ...[
                  Text(
                    subject,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  if (item.takenAt != null)
                    Text(
                      formatPhotoTime(item.takenAt!),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                ],
                // A date found in this screenshot: "Add 'Quiz 2' ...?" (R-L6).
                PhotoSuggestions(assetId: _currentId),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: item == null ? null : () => _move(item),
                        icon: const Icon(Icons.drive_file_move_outlined),
                        label: const Text('Move to subject'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: item == null ? null : () => _remove(item),
                        icon: const Icon(Icons.visibility_off_outlined),
                        label: const Text('Remove from $kAppName'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One zoomable page: shows the cached thumbnail until the full image loads.
class _ZoomPage extends ConsumerStatefulWidget {
  const _ZoomPage({
    super.key,
    required this.assetId,
    required this.onZoomChanged,
  });
  final String assetId;
  final ValueChanged<bool> onZoomChanged;

  @override
  ConsumerState<_ZoomPage> createState() => _ZoomPageState();
}

class _ZoomPageState extends ConsumerState<_ZoomPage> {
  final _controller = TransformationController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final full = ref.watch(fullImageProvider(widget.assetId));
    final Uint8List? bytes = full.value;
    return InteractiveViewer(
      transformationController: _controller,
      minScale: 1,
      maxScale: 5,
      onInteractionEnd: (_) =>
          widget.onZoomChanged(_controller.value.getMaxScaleOnAxis() > 1.05),
      child: SizedBox.expand(
        child: bytes != null
            ? Image.memory(
                bytes,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const _Gone(),
              )
            : full.hasError || (!full.isLoading && bytes == null)
            ? const _Gone()
            : AssetThumbnail(widget.assetId, size: 256, fit: BoxFit.contain),
      ),
    );
  }
}

class _Gone extends StatelessWidget {
  const _Gone();
  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
        SizedBox(height: 8),
        Text('Photo not available', style: TextStyle(color: Colors.white70)),
      ],
    ),
  );
}
