import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../../core/time/ist.dart';
import '../../ingestion/ingestion_providers.dart';
import '../../ingestion/rules/learning_rules.dart';
import '../../ingestion/rules/time_rules.dart';
import '../../ingestion/scan_controller.dart';
import '../../subjects/subjects_providers.dart';
import '../../timetable/data/timetable_providers.dart';
import '../../timetable/domain/labels.dart';
import '../../ingestion/ingestion_repository.dart' show UndoSnapshot;
import 'undo_snackbar.dart';

/// What happens after the user filed photos under [toClassId] by hand:
/// R-M4 (offer to move the rest of that lecture) and R-M3 (learn that this
/// weekday + start really is that class). [moved] are the rows as they were
/// before the move (their taken time and source are what matter).
Future<void> afterUserMove(
  BuildContext context,
  WidgetRef ref, {
  required List<MediaItem> moved,
  required String toClassId,
  required UndoSnapshot moveSnapshot,
  required String moveMessage,
}) async {
  if (moved.isEmpty) return;
  final infos = ref.read(classInfosProvider);
  final label = infos[toClassId]?.label ?? 'subject';

  // ---- R-M4: single move only ----
  if (moved.length == 1) {
    final repo = ref.read(ingestionRepositoryProvider);
    final others = await repo.lectureNeighbourRows(moved.first, toClassId);
    if (others.isNotEmpty && context.mounted) {
      final n = others.length;
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            'Move the other $n photo${n == 1 ? '' : 's'} from this lecture too?',
          ),
          content: Text(
            'They were taken within 20 minutes. They go to $label.',
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Move them'),
            ),
          ],
        ),
      );
      if (yes == true && context.mounted) {
        await runUndoable(
          context,
          ref,
          message: 'Moved $n more photo${n == 1 ? '' : 's'} to $label',
          action: (r) =>
              r.assignToClass([for (final o in others) o.assetId], toClassId),
        );
      }
    }
  }

  // ---- R-M3 ----
  if (!context.mounted) return;
  await _learnSlotOverride(
    context,
    ref,
    moved,
    toClassId,
    moveSnapshot,
    moveMessage,
  );
}

Future<void> _learnSlotOverride(
  BuildContext context,
  WidgetRef ref,
  List<MediaItem> moved,
  String toClassId,
  UndoSnapshot moveSnapshot,
  String moveMessage,
) async {
  final t = ref.read(activeTimetableProvider).value;
  if (t == null) return;
  final repo = ref.read(ingestionRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);
  // Captured now: the Undo button may outlive this widget.
  final scan = ref.read(scanControllerProvider.notifier);
  final semesterId = t.semester.id;
  try {
    final slots = applySlotOverrides(
      t.classSlots(),
      await repo.slotOverrideSpecs(semesterId),
    );
    final moves = await repo.userCameraMoves({
      for (final c in t.classSections) c.classId,
    });
    for (final m in moved) {
      if (m.takenAt == null ||
          (m.source != MediaSource.camera && m.source != MediaSource.inApp)) {
        continue;
      }
      final specs = detectSlotOverrides(
        moves: moves,
        latest: UserMove(m.assetId, m.takenAt!, toClassId),
        slots: slots,
      );
      if (specs.isEmpty) continue;
      final previous = await repo.saveSlotOverrides(semesterId, specs);
      unawaited(scan.rescanSoon()); // re-sort with the new rule
      final start = specs
          .map((s) => s.startMin)
          .reduce((a, b) => a < b ? a : b);
      final title = ref.read(classInfosProvider)[toClassId]?.title ?? 'subject';
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '$moveMessage · From now on ${weekdayName(specs.first.weekday)} '
              '${formatMinutes(start)} photos go to $title',
            ),
            persist: false, // else it stays until swiped away
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () async {
                // One Undo reverts both the move and the learned override.
                await repo.undo(moveSnapshot);
                await repo.revertSlotOverrides(semesterId, specs, previous);
                unawaited(scan.rescanSoon());
              },
            ),
          ),
        );
      return;
    }
  } catch (e, st) {
    debugPrint('Learning slot override failed: $e\n$st');
  }
}
