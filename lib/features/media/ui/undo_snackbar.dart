import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ingestion/ingestion_providers.dart';
import '../../ingestion/ingestion_repository.dart';
import '../../ingestion/scan_controller.dart';

/// Runs a user action that returns an [UndoSnapshot] and shows a snackbar with
/// an Undo button. Failures are logged and shown, never swallowed.
Future<UndoSnapshot?> runUndoable(
  BuildContext context,
  WidgetRef ref, {
  required String message,
  required Future<UndoSnapshot> Function(IngestionRepository repo) action,
}) async {
  // Grab these before the await: the context may be gone afterwards.
  final messenger = ScaffoldMessenger.of(context);
  final repo = ref.read(ingestionRepositoryProvider);
  final scan = ref.read(scanControllerProvider.notifier);
  try {
    final snapshot = await action(repo);
    // Section N: neighbours within +-60 min may now decide differently.
    unawaited(scan.rescanSoon());
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false, // else it stays until swiped away
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              try {
                await repo.undo(snapshot);
              } catch (e, st) {
                debugPrint('Undo failed: $e\n$st');
                messenger.showSnackBar(
                  const SnackBar(content: Text('Could not undo that.')),
                );
              }
            },
          ),
        ),
      );
    return snapshot;
  } catch (e, st) {
    debugPrint('Action failed: $e\n$st');
    messenger.showSnackBar(
      const SnackBar(content: Text('Something went wrong. Please try again.')),
    );
    return null;
  }
}
