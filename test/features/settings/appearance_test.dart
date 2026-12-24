import 'package:backbench/app/app.dart';
import 'package:backbench/app/router.dart';
import 'package:backbench/app/theme_mode.dart';
import 'package:backbench/core/db/app_kv.dart';
import 'package:backbench/features/settings/ui/settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../deadlines/ui/ui_harness.dart';

void main() {
  testWidgets('Appearance: follows the phone, then the choice, and keeps it', (
    t,
  ) async {
    t.view.physicalSize = const Size(400, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final h = await newHarness(t);

    Future<void> open(Key scope) async {
      await t.pumpWidget(
        ProviderScope(key: scope, overrides: h.overrides, child: const App()),
      );
      await settle(t, rounds: 4);
      ProviderScope.containerOf(t.element(find.byType(App)))
          .read(routerProvider)
          .go('/settings');
      await settle(t, rounds: 4);
    }

    Brightness shown() =>
        Theme.of(t.element(find.byType(SettingsScreen))).brightness;

    Future<void> pick(String label) async {
      await t.tap(find.text('Appearance'));
      await settle(t);
      await t.tap(find.text(label).last);
      await settle(t, rounds: 4);
    }

    await open(const ValueKey(1));
    expect(find.text('Same as phone'), findsOneWidget);
    expect(shown(), Brightness.light);
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await settle(t, rounds: 4);
    expect(shown(), Brightness.dark);

    await pick('Light');
    expect(shown(), Brightness.light); // although the phone is dark
    expect(find.text('Light'), findsOneWidget); // sheet closed, row updated
    expect(
      await t.runAsync(() => AppKvStore(h.db).getString(kThemeModeKey)),
      'light',
    );

    // A fresh start of the app still has it.
    await open(const ValueKey(2));
    expect(shown(), Brightness.light);

    await pick('Same as phone');
    expect(shown(), Brightness.dark);
    await h.dispose(t);
  });
}
