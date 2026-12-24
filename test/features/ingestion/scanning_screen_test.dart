import 'package:backbench/app/app.dart';
import 'package:backbench/app/router.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/gallery/gallery_source.dart';
import 'package:backbench/features/ingestion/ingestion_providers.dart';
import 'package:backbench/features/ingestion/scan_controller.dart';
import 'package:backbench/features/ingestion/scanner.dart';
import 'package:backbench/features/ingestion/ui/scanning_screen.dart';
import 'package:backbench/features/media/ui/undo_snackbar.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../deadlines/ui/ui_harness.dart';

/// Lets a test say what the scan is doing; never touches a gallery.
class _FakeScan extends ScanController {
  void show(ScanState s) => state = s;
  @override
  Future<void> startIncremental() async {}
  @override
  Future<void> rescanSoon() async {}
}

ScanState _running(ScanPhase phase, int done, int total) => ScanState(
  running: true,
  progress: ScanProgress(phase: phase, processed: done, total: total),
);

void main() {
  setUpAll(tzdata.initializeTimeZones);

  testWidgets('scanning screen: counts, live subjects, then the result', (
    t,
  ) async {
    t.view.physicalSize = const Size(400, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final h = await newHarness(t);
    final classes = await t.runAsync(
      () => h.db.select(h.db.classSections).get(),
    );
    final embedded = classes!
        .firstWhere((s) => s.courseCode == 'BCSE305L')
        .classId;
    late _FakeScan scan;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          ...h.overrides,
          scanControllerProvider.overrideWith(() => scan = _FakeScan()),
          consentVersionProvider.overrideWith((ref) async => '1'),
          galleryPermissionProvider.overrideWith(
            (ref) async => GalleryPermission.granted,
          ),
        ],
        child: const App(),
      ),
    );
    await settle(t, rounds: 4);
    final c = ProviderScope.containerOf(t.element(find.byType(App)));
    c.read(scanControllerProvider);

    // An older result must not look like this scan's result.
    const old = ScanProgress(phase: ScanPhase.done, processed: 9, total: 9);
    scan.show(const ScanState(summary: old));
    c.read(routerProvider).go('/scanning');
    await settle(t);
    expect(find.text('Checking your photos…'), findsOneWidget);
    expect(find.text('Go to Home while it runs'), findsOneWidget);

    scan.show(_running(ScanPhase.reading, 1214, 2630));
    await settle(t);
    expect(find.text('1,214'), findsOneWidget);
    expect(find.text('of 2,630 photos read'), findsOneWidget);
    expect(find.text('Photos appear here in the last step'), findsOneWidget);

    // Photos get sorted: the rows fill while the screen is open.
    // One batch: with the screen listening, a second write would wait for a
    // frame that cannot come inside runAsync.
    MediaItemsCompanion photo(String id, MediaStatus s, [String? classId]) =>
        MediaItemsCompanion.insert(
          assetId: id,
          source: MediaSource.camera,
          status: Value(s),
          classId: Value(classId),
        );
    await t.runAsync(
      () => h.db.batch(
        (b) => b.insertAll(h.db.mediaItems, [
          photo('a', MediaStatus.auto, embedded),
          photo('b', MediaStatus.auto, embedded),
          photo('c', MediaStatus.inbox),
          photo('d', MediaStatus.ignored),
          photo('e', MediaStatus.duplicate),
        ]),
      ),
    );
    scan.show(_running(ScanPhase.sorting, 3, 40));
    await settle(t, rounds: 4);
    expect(find.text('of 40 days sorted'), findsOneWidget);
    expect(find.text('Embedded Systems'), findsOneWidget);
    expect(find.text('2 found so far'), findsOneWidget);
    expect(find.text('1 photo for you to check'), findsOneWidget);
    expect(find.text('2 photos left out'), findsOneWidget);

    scan.show(
      const ScanState(
        summary: ScanProgress(
          phase: ScanPhase.done,
          processed: 2630,
          total: 2630,
        ),
      ),
    );
    await settle(t);
    expect(find.text('photos checked'), findsOneWidget);
    expect(find.text('2 photos'), findsOneWidget);

    await t.tap(find.text('Go to Home'));
    await settle(t);
    expect(find.byType(ScanningScreen), findsNothing);

    // The card on Home leads back to it while a scan runs.
    scan.show(_running(ScanPhase.quality, 5, 10));
    await settle(t);
    await t.tap(find.text('of 10 photos checked'));
    await settle(t, rounds: 4);
    expect(find.byType(ScanningScreen), findsOneWidget);

    scan.show(const ScanState(error: 'Could not scan.'));
    await settle(t);
    expect(find.text('The scan stopped'), findsOneWidget);
    await h.dispose(t);
  });

  testWidgets('the Undo pop-up goes away by itself', (t) async {
    final h = await newHarness(t);
    await h.pump(
      t,
      Scaffold(
        body: Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () => runUndoable(
              context,
              ref,
              message: 'Moved',
              action: (_) async => const UndoSnapshot([], []),
            ),
            child: const Text('go'),
          ),
        ),
      ),
      extra: [scanControllerProvider.overrideWith(_FakeScan.new)],
    );
    await t.tap(find.text('go'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Undo'), findsOneWidget);
    await t.pump(const Duration(seconds: 4));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Undo'), findsNothing);
    await h.dispose(t);
  });
}
