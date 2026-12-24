import 'package:material_ui/material_ui.dart';

/// Accent colours: the same in light and dark mode. Text on any of them is
/// always [ink] (wrap such a card in [OnAccent] to get that everywhere).
abstract final class Accents {
  static const yellow = Color(0xFFFFE24B); // main action, selected tab
  static const coral = Color(0xFFFF7A5C);
  static const mint = Color(0xFF8FE3B0);
  static const lilac = Color(0xFFC9B6FF);
  static const sky = Color(0xFF8FD0FF);
  static const ink = Color(0xFF101113);

  /// Text on the mint next-class card.
  static const onMint = Color(0xFF08240F);

  /// Red of the count badge on the bottom bar.
  static const badge = Color(0xFFD93A2B);
}

/// The colours that differ between light and dark. A ThemeExtension is
/// Flutter's way to carry our own named colours inside the theme:
/// `AppColors.of(context).mute`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.card,
    required this.ink,
    required this.mute,
    required this.line,
    required this.soft,
    required this.nav,
    required this.bad,
  });

  static const light = AppColors(
    background: Color(0xFFF6F5F2),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF101113),
    mute: Color(0xFF565963),
    line: Color(0xFFE3E2DD),
    soft: Color(0xFFECEBE6),
    nav: Color(0xFF101113),
    bad: Color(0xFFB3261E),
  );

  static const dark = AppColors(
    background: Color(0xFF101113),
    card: Color(0xFF1C1E23),
    ink: Color(0xFFFFFFFF),
    mute: Color(0xFFB4B7C1),
    line: Color(0xFF2E3138),
    soft: Color(0xFF2A2D33),
    nav: Color(0xFF23252A),
    bad: Color(0xFFFF8A80),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  final Color background; // screen
  final Color card; // cards, sheets
  final Color ink; // main text, filled buttons
  final Color mute; // secondary text
  final Color line; // borders, switch off
  final Color soft; // chips, skeletons
  final Color nav; // bottom bar
  final Color bad; // errors, delete

  @override
  AppColors copyWith({
    Color? background,
    Color? card,
    Color? ink,
    Color? mute,
    Color? line,
    Color? soft,
    Color? nav,
    Color? bad,
  }) => AppColors(
    background: background ?? this.background,
    card: card ?? this.card,
    ink: ink ?? this.ink,
    mute: mute ?? this.mute,
    line: line ?? this.line,
    soft: soft ?? this.soft,
    nav: nav ?? this.nav,
    bad: bad ?? this.bad,
  );

  /// Blends the colours while the phone switches between light and dark.
  @override
  AppColors lerp(AppColors? other, double t) => other == null
      ? this
      : AppColors(
          background: Color.lerp(background, other.background, t)!,
          card: Color.lerp(card, other.card, t)!,
          ink: Color.lerp(ink, other.ink, t)!,
          mute: Color.lerp(mute, other.mute, t)!,
          line: Color.lerp(line, other.line, t)!,
          soft: Color.lerp(soft, other.soft, t)!,
          nav: Color.lerp(nav, other.nav, t)!,
          bad: Color.lerp(bad, other.bad, t)!,
        );
}

const _bodyFont = 'Figtree';
const _headingFont = 'BricolageGrotesque';

/// Bricolage Grotesque 800, letter spacing -0.03em: headings, large numbers.
TextStyle headingStyle(double size, {Color? color, double? height}) =>
    TextStyle(
      fontFamily: _headingFont,
      fontWeight: FontWeight.w800,
      fontSize: size,
      letterSpacing: size * -0.03,
      height: height,
      color: color,
      // The font has a drawing per text size (12 to 96); browsers pick it
      // automatically, Flutter has to be told.
      fontVariations: [FontVariation.opticalSize(size.clamp(12, 96))],
    );

TextTheme _textTheme(AppColors c) {
  TextStyle body(double size, FontWeight w, [Color? color]) => TextStyle(
    fontFamily: _bodyFont,
    fontSize: size,
    fontWeight: w,
    letterSpacing: 0,
    color: color ?? c.ink,
  );
  const regular = FontWeight.w400, bold = FontWeight.w700;
  return TextTheme(
    displayLarge: headingStyle(66, color: c.ink, height: 0.9),
    displayMedium: headingStyle(44, color: c.ink, height: 1),
    displaySmall: headingStyle(40, color: c.ink, height: 1.02),
    headlineLarge: headingStyle(36, color: c.ink, height: 1.05),
    headlineMedium: headingStyle(30, color: c.ink),
    headlineSmall: headingStyle(24, color: c.ink),
    titleLarge: headingStyle(21, color: c.ink),
    titleMedium: body(16, bold),
    titleSmall: body(15, bold),
    bodyLarge: body(15, FontWeight.w500),
    bodyMedium: body(14, regular),
    bodySmall: body(13, regular, c.mute),
    labelLarge: body(14, bold),
    labelMedium: body(13, bold),
    labelSmall: body(12, bold),
  );
}

ColorScheme _scheme(AppColors c, Brightness b) => ColorScheme(
  brightness: b,
  primary: c.ink,
  onPrimary: c.background,
  primaryContainer: Accents.mint,
  onPrimaryContainer: Accents.onMint,
  secondary: c.ink,
  onSecondary: c.background,
  secondaryContainer: Accents.sky,
  onSecondaryContainer: Accents.ink,
  tertiary: c.ink,
  onTertiary: c.background,
  tertiaryContainer: Accents.lilac,
  onTertiaryContainer: Accents.ink,
  error: c.bad,
  onError: b == Brightness.light ? Colors.white : Accents.ink,
  errorContainer: Accents.coral,
  onErrorContainer: Accents.ink,
  surface: c.background,
  onSurface: c.ink,
  onSurfaceVariant: c.mute,
  surfaceContainerLowest: c.card,
  surfaceContainerLow: c.card,
  surfaceContainer: c.card,
  surfaceContainerHigh: c.card,
  surfaceContainerHighest: c.soft,
  outline: c.mute,
  outlineVariant: c.line,
  // Snackbars are dark in both modes.
  inverseSurface: AppColors.dark.nav,
  onInverseSurface: Colors.white,
  inversePrimary: Accents.yellow,
  surfaceTint: Colors.transparent,
  shadow: Colors.black,
  scrim: Colors.black,
);

ThemeData _build(AppColors c, Brightness b) {
  final text = _textTheme(c);
  final buttonText = text.titleMedium!;
  const buttonPadding = EdgeInsets.symmetric(horizontal: 18);
  OutlineInputBorder field(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color, width: 1.5),
  );
  WidgetStateProperty<Color> onOff(Color on, Color off) =>
      WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? on : off,
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: _scheme(c, b),
    extensions: [c],
    fontFamily: _bodyFont,
    textTheme: text,
    scaffoldBackgroundColor: c.background,
    dividerTheme: DividerThemeData(color: c.line),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.headlineSmall,
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.ink,
      titleTextStyle: text.titleSmall,
      subtitleTextStyle: text.bodySmall,
    ),
    badgeTheme: const BadgeThemeData(
      backgroundColor: Accents.badge,
      textColor: Colors.white,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Accents.yellow,
        foregroundColor: Accents.ink,
        disabledBackgroundColor: c.soft,
        disabledForegroundColor: c.mute,
        minimumSize: const Size(48, 48),
        padding: buttonPadding,
        shape: const StadiumBorder(),
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.ink,
        side: BorderSide(color: c.line, width: 1.5),
        minimumSize: const Size(48, 48),
        padding: buttonPadding,
        shape: const StadiumBorder(),
        textStyle: buttonText,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: c.ink),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.ink,
        minimumSize: const Size(44, 44),
        shape: const StadiumBorder(),
        textStyle: text.labelLarge,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.ink,
      foregroundColor: c.background,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: const StadiumBorder(),
      extendedTextStyle: buttonText,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: onOff(c.ink, c.card),
        foregroundColor: onOff(c.background, c.ink),
        side: WidgetStatePropertyAll(BorderSide(color: c.card)),
        minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
        textStyle: WidgetStatePropertyAll(text.labelMedium),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: c.ink,
      unselectedLabelColor: c.mute,
      indicatorColor: c.ink,
      dividerColor: c.line,
      labelStyle: text.labelLarge,
      unselectedLabelStyle: text.labelLarge,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.soft,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      labelStyle: text.labelSmall,
    ),
    switchTheme: SwitchThemeData(
      trackColor: onOff(Accents.mint, c.line),
      thumbColor: onOff(Accents.ink, Colors.white),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      // Yellow on the light background is too faint for a thin spinner.
      color: b == Brightness.light ? c.ink : Accents.yellow,
      linearTrackColor: c.soft,
      linearMinHeight: 6,
      borderRadius: BorderRadius.circular(3),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      hintStyle: text.bodyLarge!.copyWith(color: c.mute),
      labelStyle: text.bodyLarge!.copyWith(color: c.mute),
      border: field(c.line),
      enabledBorder: field(c.line),
      focusedBorder: field(c.ink),
      errorBorder: field(c.bad),
      focusedErrorBorder: field(c.bad),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium!.copyWith(color: c.mute, height: 1.45),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.card,
      modalBackgroundColor: c.card,
      dragHandleColor: c.line,
      dragHandleSize: const Size(44, 5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: text.titleSmall,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.dark.nav,
      contentTextStyle: text.bodyMedium!.copyWith(color: Colors.white),
      actionTextColor: Accents.yellow,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      insetPadding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFF3A3D45)),
      ),
    ),
  );
}

final ThemeData lightTheme = _build(AppColors.light, Brightness.light);
final ThemeData darkTheme = _build(AppColors.dark, Brightness.dark);

/// For the FilledButton of a "Remove" or "Replace" confirmation.
final ButtonStyle dangerButtonStyle = FilledButton.styleFrom(
  backgroundColor: AppColors.light.bad, // the same red in both modes
  foregroundColor: Colors.white,
);

/// For an outlined "Delete" button.
ButtonStyle dangerOutlinedStyle(BuildContext context) {
  final bad = AppColors.of(context).bad;
  return OutlinedButton.styleFrom(
    foregroundColor: bad,
    side: BorderSide(color: bad, width: 1.5),
  );
}

/// Light text colours plus dark filled buttons: what every accent card uses.
final ThemeData onAccentTheme = lightTheme.copyWith(
  filledButtonTheme: FilledButtonThemeData(
    style: lightTheme.filledButtonTheme.style!.copyWith(
      backgroundColor: const WidgetStatePropertyAll(Accents.ink),
      foregroundColor: const WidgetStatePropertyAll(Colors.white),
    ),
  ),
);

/// Put this around a card filled with an accent colour. The accents are bright
/// in both modes, so what is inside needs dark text even in dark mode.
class OnAccent extends StatelessWidget {
  const OnAccent({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Theme(data: onAccentTheme, child: child);
}
