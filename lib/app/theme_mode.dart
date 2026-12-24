import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/ingestion/ingestion_providers.dart' show appKvProvider;

const kThemeModeKey = 'theme_mode'; // "system", "light" or "dark"

/// Settings > Appearance. Follows the phone until the user picks a mode.
final themeModeProvider = AsyncNotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() async {
    final saved = await ref.watch(appKvProvider).getString(kThemeModeKey);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> choose(ThemeMode mode) async {
    await ref.read(appKvProvider).setString(kThemeModeKey, mode.name);
    state = AsyncData(mode);
  }
}

String themeModeLabel(ThemeMode m) => switch (m) {
  ThemeMode.system => 'Same as phone',
  ThemeMode.light => 'Light',
  ThemeMode.dark => 'Dark',
};
