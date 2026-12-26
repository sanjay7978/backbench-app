import 'package:backbench/features/timetable/ui/timetable_view_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  testWidgets('follows the clock: at the minute, and on coming back', (
    tester,
  ) async {
    // 23:59:40 IST on 16 December.
    var clock = DateTime.utc(2026, 12, 16, 18, 29, 40);
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => clock)],
    );
    DateTime? now;
    container.listen(nowProvider, (_, v) => now = v.value);
    await tester.pump();
    expect(now!.day, 16);

    // 20 seconds later it is midnight.
    clock = clock.add(const Duration(seconds: 20));
    await tester.pump(const Duration(seconds: 20));
    await tester.pump();
    expect(now!.day, 17);

    // The phone slept for a day: no timer ran, the app is opened again.
    clock = clock.add(const Duration(days: 1));
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(now!.day, 18);
    container.dispose();
  });
}
