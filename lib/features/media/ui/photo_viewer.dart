import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/app_info.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../deadlines/ui/suggestion_card.dart';
import '../../subjects/domain/photo_grouping.dart';
import '../../subjects/subjects_providers.dart';
import '../../subjects/ui/subject_color.dart';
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
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: dangerButtonStyle,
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

    String subject = 'Not in a subject';
    var filed = false;
    if (item != null) {
      if ((item.status == MediaStatus.auto ||
              item.status == MediaStatus.user) &&
          item.classId != null) {
        final info = infos[item.classId];
        subject = info == null ? 'Subject' : '${info.title} · ${info.kind}';
        filed = true;
      } else if (item.status == MediaStatus.inbox) {
        subject = 'In Inbox';
      }
    }

    // Photos are shown on black in both modes, so everything here uses the
    // dark theme. Dialogs and sheets still follow the phone: they are opened
    // with this State's context, which is outside the Theme below.
    final text = darkTheme.textTheme;
    return Theme(
      data: darkTheme,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          automaticallyImplyLeading: false,
          toolbarHeight: 72,
          titleSpacing: 18,
          title: Row(
            spacing: 12,
            children: [
              RoundIconButton(
                color: _button,
                iconColor: Colors.white,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: AppIcons.back,
                onPressed: () => Navigator.maybePop(context),
              ),
              Expanded(
                child: Text(
                  _ids.length > 1 ? '${_index + 1} / ${_ids.length}' : '',
                  textAlign: TextAlign.center,
                  style: text.titleMedium,
                ),
              ),
              RoundIconButton(
                color: _button,
                iconColor: Colors.white,
                tooltip: 'Why is this here?',
                icon: AppIcons.info,
                onPressed: item == null
                    ? null
                    : () => showWhySheet(this.context, item),
              ),
            ],
          ),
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
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item != null)
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AppTag(
                          subject,
                          color: filed
                              ? ref.watch(classColorProvider(item.classId))
                              : Colors.white,
                          textColor: Accents.ink,
                        ),
                        if (item.takenAt != null)
                          Text(
                            formatPhotoTime(item.takenAt!),
                            style: text.bodySmall!.copyWith(
                              color: const Color(0xFFCFD2DA),
                            ),
                          ),
                      ],
                    ),
                  // A date found in this screenshot: "Add 'Quiz 2' ...?"
                  // (R-L6).
                  PhotoSuggestions(assetId: _currentId),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _Action(
                        icon: AppIcons.note,
                        label: 'Note',
                        // Yellow: there is a note already.
                        color: item?.note == null ? null : Accents.yellow,
                        onTap: item == null
                            ? null
                            : () => showNoteSheet(this.context, item),
                      ),
                      _Action(
                        icon: AppIcons.move,
                        label: 'Move',
                        tooltip: 'Move to subject',
                        onTap: item == null ? null : () => _move(item),
                      ),
                      _Action(
                        icon: AppIcons.trash,
                        label: 'Remove',
                        tooltip: 'Remove from $kAppName',
                        onTap: item == null ? null : () => _remove(item),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _button = Color(0xFF1F1F1F);

/// Icon above a short label, for the bottom of the viewer.
class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
    this.tooltip,
    this.color,
  });
  final AppIcons icon;
  final String label;
  final String? tooltip; // when the label alone is too short to be clear
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? Colors.white;
    return Expanded(
      child: Tooltip(
        message: tooltip ?? label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 3,
              children: [
                AppIcon(icon, color: color),
                Text(
                  label,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelSmall!
                      .copyWith(color: color),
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
            // Center lets the image take its own shape, so that the rounded
            // corners are the photo's and not the page's.
            ? Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => const _Gone(),
                  ),
                ),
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
    child: EmptyPage(
      EmptyState.error(
        title: 'Photo not available',
        body: 'It may have been deleted from your gallery.',
      ),
    ),
  );
}
