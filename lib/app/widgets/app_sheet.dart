import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Bottom sheet in the app's style. It opens over the bottom bar and may grow
/// taller than half the screen (needed when the keyboard is open).
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true, // above the bottom bar, not between it and the page
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => SafeArea(
    top: false,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 5,
          margin: const EdgeInsets.only(top: 10, bottom: 14),
          decoration: BoxDecoration(
            color: AppColors.of(context).line,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        Flexible(child: builder(context)),
      ],
    ),
  ),
);

/// Title and content of a sheet, scrolling when it does not fit. Stays above
/// the keyboard.
class AppSheetBody extends StatelessWidget {
  const AppSheetBody({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      24 + MediaQuery.viewInsetsOf(context).bottom, // keyboard height
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        ...children,
      ],
    ),
  );
}
