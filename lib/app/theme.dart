import 'package:material_ui/material_ui.dart';

const _seed = Color(0xFF3F51B5); // calm indigo

ThemeData _build(Brightness b) => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: b),
);

final ThemeData lightTheme = _build(Brightness.light);
final ThemeData darkTheme = _build(Brightness.dark);
