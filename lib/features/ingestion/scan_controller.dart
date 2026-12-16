import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'gallery/gallery_source.dart';
import 'ingestion_providers.dart';
import 'scanner.dart';

class ScanState {
  const ScanState({
    this.running = false,
    this.progress,
    this.summary,
    this.error,
    this.lastRunAt,
  });

  final bool running;

  /// Latest progress of the running (or just finished) scan.
  final ScanProgress? progress;

  /// Result of the last finished scan in this session, for Home.
  final ScanProgress? summary;
  final String? error;

  /// Wall-clock time the last scan finished (also persisted).
  final DateTime? lastRunAt;

  ScanState copyWith({
    bool? running,
    ScanProgress? progress,
    ScanProgress? summary,
    String? error,
    DateTime? lastRunAt,
    bool clearError = false,
    bool clearProgress = false,
  }) => ScanState(
    running: running ?? this.running,
    progress: clearProgress ? null : (progress ?? this.progress),
    summary: summary ?? this.summary,
    error: clearError ? null : (error ?? this.error),
    lastRunAt: lastRunAt ?? this.lastRunAt,
  );
}

/// Runs scans one at a time and exposes their progress to the UI.
class ScanController extends Notifier<ScanState> {
  bool _rerunFull = false;

  @override
  ScanState build() {
    // Load the persisted "last scan" time for Settings.
    Future.microtask(() async {
      try {
        final t = await ref.read(appKvProvider).getDateTime(kvLastScanRunAt);
        if (t != null && ref.mounted) state = state.copyWith(lastRunAt: t);
      } catch (e) {
        debugPrint('Reading last scan time failed: $e');
      }
    });
    return const ScanState();
  }

  /// Full scan (after consent, timetable re-import, "Rescan gallery").
  Future<void> startFull() => _run(full: true);

  /// Scan of new photos only, then drop rows of deleted photos.
  Future<void> startIncremental() => _run(full: false);

  /// Settings that change how old photos are sorted (never-scan folders,
  /// holidays, leave, "cancelled today") call this. The scanner notices the
  /// changed context fingerprint and re-evaluates unchanged photos too; if
  /// a scan is already running it is repeated afterwards.
  Future<void> rescanSoon() => state.running ? startFull() : startIncremental();

  Future<void> _run({required bool full}) async {
    var rulesStale = false;
    if (state.running) {
      // A new timetable arrived mid-scan: redo a full scan afterwards.
      if (full) _rerunFull = true;
      return;
    }
    try {
      // No consent yet: do not even touch the gallery plugin.
      final consent = await ref.read(appKvProvider).getString(kvConsentVersion);
      if (consent == null) return;
      final gallery = ref.read(gallerySourceProvider);
      final perm = await gallery.permission();
      if (perm == GalleryPermission.denied) return;
      if (state.running) return; // another call got in while we awaited

      state = state.copyWith(
        running: true,
        clearError: true,
        clearProgress: true,
      );
      final scanner = ref.read(scannerProvider);
      // Sorting rules changed since the last run: re-evaluate every row.
      rulesStale = await scanner.sortingRulesStale();
      if (rulesStale) full = true;
      await for (final p
          in full ? scanner.fullScan() : scanner.incrementalScan()) {
        if (!ref.mounted) return;
        state = state.copyWith(progress: p);
      }
      if (rulesStale) await scanner.markSortingRulesCurrent();
      if (!full) await scanner.cleanup();
      if (!ref.mounted) return;
      final lastRun = await ref
          .read(appKvProvider)
          .getDateTime(kvLastScanRunAt);
      if (!ref.mounted) return;
      state = state.copyWith(
        running: false,
        summary: state.progress,
        lastRunAt: lastRun,
        clearProgress: true,
      );
    } catch (e, st) {
      debugPrint('Gallery scan failed: $e\n$st');
      if (!ref.mounted) return;
      state = state.copyWith(
        running: false,
        clearProgress: true,
        error: 'Could not scan your gallery. Please try again.',
      );
    }
    if (_rerunFull && ref.mounted) {
      _rerunFull = false;
      await _run(full: true);
    }
  }
}

final scanControllerProvider = NotifierProvider<ScanController, ScanState>(
  ScanController.new,
);
