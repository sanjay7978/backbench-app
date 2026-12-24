import 'package:backbench/app/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG contrast ratio of two opaque colours (1 to 21).
double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  for (final (name, theme) in [('light', lightTheme), ('dark', darkTheme)]) {
    test('$name: text is readable on every background', () {
      final c = theme.extension<AppColors>()!;
      final s = theme.colorScheme;
      for (final (fg, bg) in [
        (c.ink, c.background),
        (c.ink, c.card),
        (c.ink, c.soft),
        (c.mute, c.background),
        (c.mute, c.card),
        (c.bad, c.background),
        (c.bad, c.card),
        (s.onPrimary, s.primary),
        (s.onError, s.error),
        (s.onPrimaryContainer, s.primaryContainer),
        (s.onSecondaryContainer, s.secondaryContainer),
        (s.onTertiaryContainer, s.tertiaryContainer),
        (s.onErrorContainer, s.errorContainer),
        (Accents.ink, Accents.yellow),
      ]) {
        expect(contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: '$fg $bg');
      }
    });
  }

  testWidgets('OnAccent gives dark text in dark mode', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: darkTheme,
        home: const OnAccent(
          child: Card(color: Accents.lilac, child: Text('hi')),
        ),
      ),
    );
    final style = DefaultTextStyle.of(tester.element(find.text('hi'))).style;
    expect(style.color, Accents.ink);
  });
}
