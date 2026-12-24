import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'app_icon.dart';

typedef BottomBarItem = ({AppIcons icon, String label, int badge});

/// The floating pill at the bottom: the selected item is yellow.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
  });
  final List<BottomBarItem> items;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(12, 0, 12, 16),
    child: Padding(
      padding: const EdgeInsets.only(top: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.of(context).nav,
          borderRadius: BorderRadius.circular(34),
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Row(
            spacing: 4,
            children: [
              for (final (i, item) in items.indexed)
                Expanded(
                  child: _Item(
                    item: item,
                    position: 'Tab ${i + 1} of ${items.length}',
                    selected: i == selected,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item({
    required this.item,
    required this.position,
    required this.selected,
    required this.onTap,
  });
  final BottomBarItem item;
  final String position; // read out by screen readers
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Accents.ink : Colors.white;
    final text = Theme.of(context).textTheme.labelSmall!;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        hint: position,
        child: Material(
          color: selected ? Accents.yellow : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 56,
              // The bar has a fixed height, so very large text is capped.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2,
                      children: [
                        AppIcon(item.icon, color: color),
                        Text(
                          item.label,
                          maxLines: 1,
                          style: text.copyWith(color: color),
                        ),
                      ],
                    ),
                    if (item.badge > 0)
                      Positioned(
                        top: 2,
                        right: 16,
                        child: Badge(
                          largeSize: 18,
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          textStyle: text.copyWith(fontSize: 11),
                          label: Text('${item.badge}'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
