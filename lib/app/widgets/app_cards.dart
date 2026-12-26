import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'app_icon.dart';

/// Big rounded card (radius 28).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(20),
  });
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    color: color,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    child: Padding(padding: padding, child: child),
  );
}

/// One row in its own card: icon, title, subtitle, and a chevron when it
/// opens something.
class AppRow extends StatelessWidget {
  const AppRow({
    super.key,
    this.icon,
    this.stripe,
    this.leading,
    required this.title,
    this.titleStyle,
    this.subtitle,
    this.trailing,
    this.footer,
    this.onTap,
    this.color,
    this.margin = const EdgeInsets.only(bottom: 8),
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
  });
  final AppIcons? icon;

  /// Colour of a bar along the left edge: the subject's colour.
  final Color? stripe;

  /// Any other widget before the text, e.g. a [DateTile].
  final Widget? leading;

  /// Merged into the title's normal style, e.g. a line through it.
  final TextStyle? titleStyle;

  /// Default: the card colour.
  final Color? color;
  final EdgeInsets margin, padding;
  final String title;
  final String? subtitle;

  /// Default: a chevron when [onTap] is set.
  final Widget? trailing;

  /// Along the bottom edge of the card, e.g. a progress line.
  final Widget? footer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = AppColors.of(context).ink;
    final end =
        trailing ??
        (onTap == null ? null : AppIcon(AppIcons.forward, color: ink));
    return Card(
      margin: margin,
      color: color,
      clipBehavior: Clip.antiAlias, // keeps the tap ripple inside
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: padding,
              // IntrinsicHeight lets the stripe stretch to the text's height.
              child: IntrinsicHeight(
                child: Row(
                  spacing: 12,
                  children: [
                    if (icon != null) AppIcon(icon!, color: ink),
                    if (stripe != null)
                      Container(
                        width: 6,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          color: stripe,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ?leading,
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: text.titleSmall!.merge(titleStyle),
                          ),
                          if (subtitle != null)
                            Text(subtitle!, style: text.bodySmall),
                        ],
                      ),
                    ),
                    ?end,
                  ],
                ),
              ),
            ),
            ?footer,
          ],
        ),
      ),
    );
  }
}

/// Heading above a group of cards.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.top = 24, this.trailing});
  final String title;
  final double top;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Square with the day of the month, in the subject's colour.
class DateTile extends StatelessWidget {
  const DateTile(this.day, {super.key, required this.color, this.textColor});
  final int day;
  final Color color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) => Container(
    width: 50,
    height: 50,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      '$day',
      textScaler: TextScaler.noScaling, // the tile has a fixed size
      style: headingStyle(20, color: textColor ?? Accents.ink),
    ),
  );
}

/// Card shaped like a folder: a tab on top of a big rounded card.
class FolderCard extends StatelessWidget {
  const FolderCard({
    super.key,
    required this.color,
    required this.child,
    this.tabWidth = 150,
    this.tabHeight = 20,
    this.tabLeft = 24,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    this.stacked = false,
    this.onTap,
  });
  final Color color;
  final Widget child;
  final double tabWidth, tabHeight, tabLeft;
  final EdgeInsets padding;

  /// For folders in a stack: fills the given height and throws a soft shadow
  /// on the folder behind.
  final bool stacked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);
    final body = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          if (stacked)
            const BoxShadow(
              color: Color(0x33000000),
              offset: Offset(0, -8),
              blurRadius: 20,
            ),
        ],
      ),
      child: Material(
        color: color,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: tabWidth,
            height: tabHeight,
            margin: EdgeInsets.only(left: tabLeft),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
          ),
        ),
        if (stacked) Expanded(child: body) else body,
      ],
    );
  }
}

/// Small rounded label, e.g. "In 2 days". Not tappable.
class AppTag extends StatelessWidget {
  const AppTag(this.label, {super.key, this.color, this.textColor});
  final String label;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: color ?? AppColors.of(context).soft,
      shape: const StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Text(
        label,
        maxLines: 1,
        style: Theme.of(context).textTheme.labelSmall!
            .copyWith(color: textColor),
      ),
    ),
  );
}

/// "Nothing here yet" (or "this failed") card: coloured icon, title, one line
/// of help and an optional button.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    this.body,
    this.action,
  });

  /// Something could not be loaded.
  const EmptyState.error({super.key, required this.title, this.body})
    : icon = AppIcons.warning,
      color = Accents.coral,
      action = null;

  final AppIcons icon;
  final Color color; // one of Accents
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: AppIcon(icon, color: Accents.ink),
            ),
          ),
          const SizedBox(height: 14),
          Text(title, style: text.titleLarge),
          if (body != null) ...[
            const SizedBox(height: 4),
            Text(
              body!,
              style: text.bodyMedium!.copyWith(
                color: AppColors.of(context).mute,
                height: 1.45,
              ),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 14), action!],
        ],
      ),
    );
  }
}

/// An [EmptyState] as the whole body of a screen or tab.
class EmptyPage extends StatelessWidget {
  const EmptyPage(this.state, {super.key});
  final EmptyState state;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      child: state,
    ),
  );
}
