import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'app_icon.dart';

/// Round 48 px button used in headers.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.iconColor,
  });

  /// Fill colour; default the card colour.
  final Color? color;

  /// Default: the text colour, or black on a [color] of its own (an accent).
  final Color? iconColor;
  final AppIcons icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: color ?? c.card,
        foregroundColor: iconColor ?? (color == null ? c.ink : Accents.ink),
        disabledBackgroundColor: color ?? c.card,
        disabledForegroundColor: c.mute.withValues(alpha: 0.5),
        fixedSize: const Size.square(48),
        padding: EdgeInsets.zero,
      ),
      icon: AppIcon(icon),
    );
  }
}

/// The top of a screen: round back button, title, round action buttons.
/// It wraps Flutter's AppBar, so the status bar and screen readers keep
/// working as before.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({
    super.key,
    this.title = '',
    this.titleWidget,
    this.large = false,
    this.eyebrow,
    this.subtitle,
    this.oneLine = false,
    this.leading,
    this.actions = const [],
    this.actionSpacing = 8,
    this.bottom,
  });

  final String title;

  /// Replaces [title], e.g. by a search field.
  final Widget? titleWidget;

  /// The big title of the four main tabs.
  final bool large;

  /// Small line above the title of a main tab, e.g. the date.
  final String? eyebrow;

  /// Small line below the title of a sub-page.
  final String? subtitle;

  /// Keeps the title on one line, shrinking it when space is short. For
  /// headers with many buttons.
  final bool oneLine;

  /// Default: a back button when there is a screen to go back to.
  final Widget? leading;
  final List<Widget> actions;
  final double actionSpacing;
  final PreferredSizeWidget? bottom;

  double get _height => large ? 88 : 72;
  static const _side = 18.0;

  @override
  Size get preferredSize =>
      Size.fromHeight(_height + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final canGoBack = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final start =
        leading ??
        (canGoBack
            ? RoundIconButton(
                icon: AppIcons.back,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      toolbarHeight: _height,
      leadingWidth: _side + 48,
      leading: start == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: _side),
              child: Center(child: start),
            ),
      titleSpacing: start == null ? _side : 12,
      title:
          titleWidget ??
          (large || oneLine
              // Shrinks rather than cuts the title on narrow phones.
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (eyebrow != null)
                        Text(
                          eyebrow!,
                          style: text.bodyMedium!.copyWith(
                            color: AppColors.of(context).mute,
                          ),
                        ),
                      Text(
                        title,
                        style: large ? text.headlineLarge : text.headlineSmall,
                      ),
                    ],
                  ),
                )
              : subtitle != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.headlineSmall!.copyWith(height: 1.1),
                    ),
                    Text(subtitle!, style: text.bodySmall),
                  ],
                )
              : Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.headlineSmall!.copyWith(height: 1.1),
                )),
      actions: actions.isEmpty
          // Tops titleSpacing up to the side padding.
          ? [if (start != null) const SizedBox(width: _side - 12)]
          : [
              Row(spacing: actionSpacing, children: actions),
              const SizedBox(width: _side),
            ],
      bottom: bottom,
    );
  }
}

/// Pill button in a main tab's header, e.g. "Today" on Calendar.
class HeaderButton extends StatelessWidget {
  const HeaderButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      backgroundColor: AppColors.of(context).card,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      textStyle: Theme.of(context).textTheme.titleMedium,
    ),
    child: Text(label),
  );
}
