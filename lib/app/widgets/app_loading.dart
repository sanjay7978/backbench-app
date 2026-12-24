import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Grey shapes shown while a screen loads.
class AppLoading extends StatelessWidget {
  const AppLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.of(context).soft;
    Widget block(double height, double radius) => Container(
      height: height,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    return Semantics(
      label: 'Loading',
      // The shapes may be taller than the space: cut them off, no scrolling.
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 0.55,
              child: block(40, 14),
            ),
            for (var i = 0; i < 4; i++) block(108, 28),
          ],
        ),
      ),
    );
  }
}
