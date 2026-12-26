import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../../app/theme.dart';
import '../../deadlines/reminders/background_hint.dart' show deviceInfoProvider;

/// Asks first, then deletes everything the app has stored. Android closes the
/// app when that works, so there is no "done" message to show.
Future<void> confirmDeleteAllData(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final device = ref.read(deviceInfoProvider);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete all data?'),
      content: const Text(
        'This deletes your timetable, deadlines, reminders, notes and how '
        'your photos are sorted. It can’t be undone.\n\n'
        'Your gallery photos, PDFs you shared and events in your calendar '
        'stay.\n\n'
        '$kAppName will close. Open it again to start fresh.',
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: dangerButtonStyle,
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete all'),
        ),
      ],
    ),
  );
  if (ok != true) return;
  try {
    if (await device.deleteAllData()) return;
    debugPrint('Android refused to delete the app data');
  } catch (e, st) {
    debugPrint('Deleting all data failed: $e\n$st');
  }
  messenger.showSnackBar(
    const SnackBar(
      content: Text(
        'Nothing was deleted. Use your phone’s Settings > Apps > '
        '$kAppName > Storage > Clear data instead.',
      ),
    ),
  );
}
