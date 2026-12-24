import 'package:backbench/app/theme.dart';
import 'package:backbench/app/widgets/app_bottom_bar.dart';
import 'package:backbench/app/widgets/app_header.dart';
import 'package:backbench/app/widgets/app_icon.dart';
import 'package:backbench/app/widgets/app_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('every icon parses and stays inside its 24 x 24 grid', () {
    for (final icon in AppIcons.values) {
      // Points on the drawn line. (getBounds also counts the control points
      // of curves, which lie outside it.)
      final points = [
        for (final m in icon.path.computeMetrics())
          for (var d = 0.0; d <= m.length; d += 0.5)
            m.getTangentForOffset(d)!.position,
      ];
      expect(points, isNotEmpty, reason: icon.name);
      for (final p in points) {
        expect(p.dx, inInclusiveRange(0, 24), reason: icon.name);
        expect(p.dy, inInclusiveRange(0, 24), reason: icon.name);
      }
    }
  });

  test('SVG arcs with joined flags are read correctly', () {
    // Half circle of radius 4 from (8, 8) to (16, 8), going over the top.
    final b = parseSvgPath('M8 8a4 4 0 018 0').getBounds();
    expect(b.left, closeTo(8, 0.1));
    expect(b.right, closeTo(16, 0.1));
    expect(b.top, closeTo(4, 0.1));
  });

  Widget app(Widget home) => MaterialApp(theme: lightTheme, home: home);

  testWidgets('bottom bar: taps, badge and selected state', (tester) async {
    final handle = tester.ensureSemantics();
    final taps = <int>[];
    // The narrowest phones are about 320 wide.
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Scaffold(
          bottomNavigationBar: AppBottomBar(
            selected: 0,
            onSelected: taps.add,
            items: const [
              (icon: AppIcons.home, label: 'Home', badge: 0),
              (icon: AppIcons.folder, label: 'Subjects', badge: 0),
              (icon: AppIcons.calendar, label: 'Calendar', badge: 0),
              (icon: AppIcons.inbox, label: 'Inbox', badge: 128),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(Badge), findsOneWidget);
    expect(find.text('128'), findsOneWidget);
    await tester.tap(find.text('Calendar'));
    expect(taps, [2]);
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(isSelected: true, isButton: true),
    );
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('header shows Back only when there is a page to go back to', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            appBar: const AppHeader(title: 'First'),
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const Scaffold(appBar: AppHeader(title: 'Second')),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    expect(find.byTooltip('Back'), findsNothing);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('First'), findsOneWidget);
  });

  testWidgets('sheet returns its value', (tester) async {
    int? result;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showAppSheet<int>(
              context,
              builder: (ctx) => TextButton(
                onPressed: () => Navigator.pop(ctx, 7),
                child: const Text('pick'),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
    expect(result, 7);
  });
}
