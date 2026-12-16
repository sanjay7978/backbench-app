import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../timetable/domain/labels.dart';
import '../../timetable/domain/schedule.dart';
import '../../timetable/domain/venue.dart';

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

class SessionTile extends StatelessWidget {
  const SessionTile({
    super.key,
    required this.slot,
    required this.status,
    this.isNext = false,
  });
  final ClassSlot slot;
  final SlotStatus status;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isNow = status == SlotStatus.now;
    final done = status == SlotStatus.done;

    final card = Card(
      color: isNow ? scheme.primaryContainer : null,
      shape: isNext
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.primary, width: 1.5),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 56,
              child: Text(
                slot.timeRange.replaceFirst('–', '\n'),
                style: theme.textTheme.labelLarge,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(slot.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(slot.courseCode, style: theme.textTheme.bodySmall),
                      Chip(
                        label: Text(kindLabel(slot.kind)),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  if (slot.venue != null)
                    Text(slot.venue!, style: theme.textTheme.bodyMedium),
                  if (slot.faculty != null)
                    Text(slot.faculty!, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            if (slot.venue != null)
              IconButton(
                tooltip: 'Navigate',
                icon: const Icon(Icons.directions),
                onPressed: () => openVenueInMaps(context, slot.venue!),
              ),
          ],
        ),
      ),
    );
    // Dim finished classes.
    return done ? Opacity(opacity: 0.5, child: card) : card;
  }
}
