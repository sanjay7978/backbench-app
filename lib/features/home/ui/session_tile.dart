import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../core/time/ist.dart' show formatMinutes, minutesOfDay;
import '../../subjects/subjects_providers.dart' show courseKeyOf;
import '../../subjects/ui/subject_color.dart';
import '../../timetable/domain/labels.dart';
import '../../timetable/domain/schedule.dart';
import '../../timetable/domain/venue.dart';
import '../../timetable/domain/week.dart' show slotProgress;

/// Opens Google Maps for the venue's block. Shows a SnackBar if it fails.
Future<void> openVenueInMaps(BuildContext context, String venue) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final ok = await launchUrl(
      mapsSearchUri(venue),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) throw StateError('launchUrl returned false');
  } catch (e, st) {
    debugPrint('Could not open maps: $e\n$st');
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not open Maps on this device.')),
    );
  }
}

/// One class: time, subject and room. For today also whether it is done, on
/// now, next, later or cancelled. The menu (also on long-press) opens Maps and
/// marks the class as cancelled.
class SessionTile extends ConsumerStatefulWidget {
  const SessionTile({
    super.key,
    required this.slot,
    this.status,
    this.now,
    this.isNext = false,
    this.cancelled = false,
    this.onCancel,
    this.onUndoCancel,
  });
  final ClassSlot slot;

  /// Null for a class of another day.
  final SlotStatus? status;

  /// The time now, for the progress of the class that is on.
  final DateTime? now;
  final bool isNext;

  /// R-D2.6: marked "Cancelled today" (shown struck through).
  final bool cancelled;

  /// Null when the class cannot be cancelled.
  final VoidCallback? onCancel;
  final VoidCallback? onUndoCancel;

  @override
  ConsumerState<SessionTile> createState() => _SessionTileState();
}

class _SessionTileState extends ConsumerState<SessionTile> {
  final _menuKey = GlobalKey<PopupMenuButtonState<String>>();

  @override
  Widget build(BuildContext context) {
    final slot = widget.slot;
    final cancelled = widget.cancelled;
    final text = Theme.of(context).textTheme;
    final canCancel = widget.onCancel != null && !cancelled;
    final hasMenu = canCancel || slot.venue != null;

    final tag = cancelled
        ? AppTag(
            'Cancelled',
            color: AppColors.light.bad, // the same red in both modes
            textColor: Colors.white,
          )
        : switch (widget.status) {
            SlotStatus.done => const AppTag('Done'),
            SlotStatus.now => const AppTag(
              'Now',
              color: Accents.yellow,
              textColor: Accents.ink,
            ),
            SlotStatus.upcoming when widget.isNext => const AppTag(
              'Next',
              color: Accents.mint,
              textColor: Accents.onMint,
            ),
            SlotStatus.upcoming => const AppTag('Later'),
            null => null,
          };

    final color = ref.watch(subjectColorProvider(courseKeyOf(slot.courseCode)));
    final now = widget.now;
    final minute = now == null || cancelled || widget.status != SlotStatus.now
        ? null
        : minutesOfDay(now);

    final row = AppRow(
      stripe: color,
      footer: minute == null
          ? null
          : LinearProgressIndicator(
              value: slotProgress(slot, minute),
              minHeight: 5,
              color: color,
              backgroundColor: AppColors.of(context).soft,
              semanticsLabel: 'Class progress',
            ),
      padding: EdgeInsets.fromLTRB(12, 11, hasMenu ? 0 : 12, 11),
      title: slot.title,
      titleStyle: cancelled
          ? const TextStyle(decoration: TextDecoration.lineThrough)
          : null,
      subtitle: [
        ?slot.venue,
        if (slot.slotLabel.isNotEmpty) slot.slotLabel,
        if (cancelled)
          'cancelled today'
        // With the time left, the line is full; the slot tells the kind.
        else if (minute == null || slot.slotLabel.isEmpty)
          kindLabel(slot.kind),
        if (minute != null) '${slot.endMin - minute} min left',
      ].join(cancelled ? ', ' : ' · '),
      trailing: Row(
        children: [
          ?tag,
          if (hasMenu)
            // The row is lower than a 48 px button; let the button overlap
            // the row's padding instead of making every row taller.
            SizedBox(
              width: 40,
              height: 36,
              child: OverflowBox(
                maxHeight: 48,
                child: PopupMenuButton<String>(
                  key: _menuKey,
                  tooltip: 'More',
                  padding: EdgeInsets.zero,
                  icon: AppIcon(
                    AppIcons.more,
                    color: AppColors.of(context).mute,
                  ),
                  onSelected: (v) => v == 'cancel'
                      ? widget.onCancel!()
                      : openVenueInMaps(context, slot.venue!),
                  itemBuilder: (_) => [
                    if (slot.venue != null)
                      const PopupMenuItem(
                        value: 'maps',
                        child: Text('Open in Maps'),
                      ),
                    if (canCancel)
                      const PopupMenuItem(
                        value: 'cancel',
                        child: Text('Cancelled today'),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SizedBox(
                width: 40,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formatMinutes(slot.startMin), style: text.labelLarge),
                    Text(
                      formatMinutes(slot.endMin),
                      style: text.labelSmall!.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppColors.of(context).mute,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onLongPress: hasMenu
                    ? () => _menuKey.currentState?.showButtonMenu()
                    : null,
                child: row,
              ),
            ),
          ],
        ),
        if (cancelled)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: widget.onUndoCancel,
                child: const Text('Undo cancellation'),
              ),
            ),
          ),
      ],
    );
  }
}
