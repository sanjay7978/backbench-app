import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/app_kv.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/features/ingestion/gallery/photo_manager_source.dart';
import 'package:backbench/features/ingestion/scanner.dart';
import 'package:backbench/features/onboarding/ui/consent_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../ingestion/fake_gallery_source.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  Future<(AppDatabase, FakeGallerySource)> pump(
    WidgetTester tester,
    GoRouter router,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final gallery = FakeGallerySource(const []);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          gallerySourceProvider.overrideWithValue(gallery),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    return (db, gallery);
  }

  GoRouter makeRouter() => GoRouter(
    initialLocation: '/consent',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Text('HOME')),
      GoRoute(path: '/scanning', builder: (_, _) => const Text('SCANNING')),
      GoRoute(
        path: '/settings/privacy',
        builder: (_, _) => const Text('POLICY'),
      ),
      GoRoute(path: '/consent', builder: (_, _) => const ConsentScreen()),
    ],
  );

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> teardown(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  testWidgets(
    'Allow and scan stores consent, asks permission, shows the scan',
    (tester) async {
      final (db, gallery) = await pump(tester, makeRouter());
      expect(find.textContaining('are never uploaded'), findsOneWidget);

      await tester.tap(find.text('Allow and scan'));
      await tester.pump();
      await settle(tester);
      await tester.pumpAndSettle();

      expect(gallery.requestCalls, 1);
      expect(
        await tester.runAsync(() => AppKvStore(db).getString(kvConsentVersion)),
        '1',
      );
      expect(find.text('SCANNING'), findsOneWidget);
      await teardown(tester, db);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets('the privacy policy can be read before deciding', (tester) async {
    final (db, _) = await pump(tester, makeRouter());
    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    expect(find.text('POLICY'), findsOneWidget);
    await teardown(tester, db);
  });

  testWidgets('Not now goes home without asking or storing consent', (
    tester,
  ) async {
    final (db, gallery) = await pump(tester, makeRouter());
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    expect(gallery.requestCalls, 0);
    expect(
      await tester.runAsync(() => AppKvStore(db).getString(kvConsentVersion)),
      isNull,
    );
    await teardown(tester, db);
  }, timeout: const Timeout(Duration(seconds: 30)));
}
