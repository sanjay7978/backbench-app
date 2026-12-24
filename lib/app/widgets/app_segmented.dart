import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Track behind [AppSegmented] and [AppTabBar].
class _Track extends StatelessWidget {
  const _Track({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.of(context).card,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Padding(padding: const EdgeInsets.all(4), child: child),
  );
}

/// One choice out of a few, side by side; the chosen one is filled.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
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
    final style = Theme.of(context).textTheme.labelMedium!;
    return _Track(
      child: Row(
        spacing: 4,
        children: [
          for (final e in options.entries)
            Expanded(
              child: Semantics(
                button: true,
                selected: e.key == selected,
                child: Material(
                  color: e.key == selected ? c.ink : Colors.transparent,
                  borderRadius: BorderRadius.circular(22),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onChanged(e.key),
                    child: SizedBox(
                      height: 44,
                      child: Center(
                        child: Text(
                          e.value,
                          maxLines: 1,
                          style: style.copyWith(
                            color: e.key == selected ? c.background : c.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tabs that look like [AppSegmented]. Still Flutter's own TabBar, so swiping
/// between tabs and screen readers keep working.
class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.labels, this.controller});
  final List<String> labels;
  final TabController? controller;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final style = Theme.of(context).textTheme.labelMedium;
    return _Track(
      child: TabBar(
        controller: controller,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: c.ink,
          borderRadius: BorderRadius.circular(22),
        ),
        splashBorderRadius: BorderRadius.circular(22),
        dividerHeight: 0,
        labelPadding: EdgeInsets.zero,
        labelColor: c.background,
        unselectedLabelColor: c.ink,
        labelStyle: style,
        unselectedLabelStyle: style,
        tabs: [for (final l in labels) Tab(height: 44, text: l)],
      ),
    );
  }
}
