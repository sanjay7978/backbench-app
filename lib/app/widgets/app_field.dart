import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'app_icon.dart';

/// A small bold label above a form control. MergeSemantics makes a screen
/// reader say the label together with the control.
class AppField extends StatelessWidget {
  const AppField(this.label, {super.key, required this.child, this.top = 12});
  final String label;
  final Widget child;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top),
    child: MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 6),
          child,
        ],
      ),
    ),
  );
}

/// Looks like a text field but opens a picker when tapped.
class AppPickerField extends StatelessWidget {
  const AppPickerField({super.key, required this.value, required this.onTap});
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final radius = BorderRadius.circular(14);
    return Material(
      color: c.background,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: c.line, width: 1.5),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ),
    );
  }
}

/// Small pills to pick one of a few values, e.g. the day of a class.
class AppChoicePills<T> extends StatelessWidget {
  const AppChoicePills({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final e in options.entries)
          Semantics(
            selected: e.key == selected,
            child: TextButton(
              onPressed: () => onChanged(e.key),
              style: TextButton.styleFrom(
                backgroundColor: e.key == selected ? c.ink : c.soft,
                foregroundColor: e.key == selected ? c.background : c.ink,
                minimumSize: const Size(44, 44),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Text(e.value),
            ),
          ),
      ],
    );
  }
}

/// Coloured square with an icon.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, this.color, {super.key, this.size = 44});
  final AppIcons icon;
  final Color color; // one of Accents
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(size * 0.32),
    ),
    child: AppIcon(icon, color: Accents.ink),
  );
}
