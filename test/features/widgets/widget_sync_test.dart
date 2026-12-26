import 'dart:convert';

import 'package:backbench/app/router.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/deadlines/data/deadlines_repository.dart';
import 'package:backbench/features/widgets/home_widgets.dart';
import 'package:backbench/features/widgets/widget_sync_hook.dart';
import 'package:backbench/features/widgets/widgets_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../deadlines/ui/ui_harness.dart';

class FakeHomeWidgets implements HomeWidgets {
  final saved = <Map<String, Object?>>[];
  final added = <HomeWidgetKind>[];
  bool canAdd = true;
  late void Function(String) tap;

  @override
  Future<void> save(String snapshot) async =>
      saved.add(jsonDecode(snapshot) as Map<String, Object?>);
  @override
  Future<bool> add(HomeWidgetKind kind) async {
    added.add(kind);
    return canAdd;
  }

  @override
  Future<void> listenForTaps(void Function(String route) onRoute) async =>
      tap = onRoute;
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  testWidgets('the widgets follow the timetable and the deadlines', (
    tester,
  ) async {
    final h = await newHarness(tester);
    final widgets = FakeHomeWidgets();
    await h.pump(
      tester,
      const WidgetSyncHook(child: SizedBox()),
      extra: [homeWidgetsProvider.overrideWithValue(widgets)],
    );
    expect(widgets.saved, hasLength(1)); // not once per loaded table
    final days = (widgets.saved.last['days']! as List).cast<Map>();
    expect(days.first['date'], '2026-12-16');
    expect(days.first['classes'], isNotEmpty);

    final classId = await classIdOf(tester, h, 'BCSE301L');
    await tester.runAsync(
      () => DeadlinesRepository(h.db).add(
        DeadlineDraft(
          classId: classId,
          kind: DeadlineKind.quiz,
          title: 'Module 3',
          dueAt: DateTime(2026, 12, 18),
        ),
      ),
    );
    await settle(tester);
    final deadline = (widgets.saved.last['deadlines']! as List).single as Map;
    expect(deadline['title'], 'Module 3');
    expect(deadline['subtitle'], startsWith('Quiz · '));
    expect(deadline['date'], '2026-12-18');

    await tester.runAsync(
      () => DeadlinesRepository(h.db).add(
        DeadlineDraft(
          kind: DeadlineKind.quiz,
          title: 'Quiz · module 4',
          dueAt: DateTime(2026, 12, 19),
        ),
      ),
    );
    await settle(tester);
    final second = (widgets.saved.last['deadlines']! as List).last as Map;
    expect(second['subtitle'], '');
    await h.dispose(tester);
  });

  testWidgets('a tapped widget opens its page, above Home', (tester) async {
    final h = await newHarness(tester);
    final widgets = FakeHomeWidgets();
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('home')),
        GoRoute(
          path: '/deadline/:id',
          builder: (_, s) => Text('deadline ${s.pathParameters['id']}'),
        ),
        GoRoute(path: '/settings', builder: (_, _) => const Text('settings')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...h.overrides,
          homeWidgetsProvider.overrideWithValue(widgets),
          routerProvider.overrideWithValue(router),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          builder: (_, child) => WidgetSyncHook(child: child!),
        ),
      ),
    );
    await settle(tester);
    widgets.tap('/deadline/7');
    await tester.pumpAndSettle();
    expect(find.text('deadline 7'), findsOneWidget);
    widgets.tap('/deadline/8');
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    widgets.tap('/settings'); // not a page a widget opens
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    await h.dispose(tester);
  });

  test('only the pages of the widgets can be opened', () {
    for (final r in ['/', '/deadlines', '/deadline/12', '/subjects/BCSE301']) {
      expect(isWidgetRoute(r), isTrue, reason: r);
    }
    for (final r in ['', '/import', '/deadline/x', '/subjects/A/../..']) {
      expect(isWidgetRoute(r), isFalse, reason: r);
    }
  });

  testWidgets('the sheet adds a widget', (tester) async {
    final h = await newHarness(tester);
    final widgets = FakeHomeWidgets();
    await h.pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showWidgetsSheet(context),
          child: const Text('open'),
        ),
      ),
      extra: [homeWidgetsProvider.overrideWithValue(widgets)],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next deadline'));
    await tester.pumpAndSettle();
    expect(widgets.added, [HomeWidgetKind.nextDeadline]);
    expect(find.text('Home-screen widgets'), findsNothing);
    await h.dispose(tester);
  });
}
