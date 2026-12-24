import 'package:backbench/app/app_info.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/features/deadlines/reminders/background_hint.dart';
import 'package:backbench/features/feedback/report_problem.dart';
import 'package:backbench/features/settings/ui/settings_screen.dart';
import 'package:backbench/features/timetable/ui/paste_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../deadlines/ui/ui_harness.dart' show FakeDeviceInfo;

class _FakeSharer implements TextSharer {
  final sent = <String>[];
  bool fails = false;
  @override
  Future<void> shareText(String text) async {
    if (fails) throw StateError('no share sheet');
    sent.add(text);
  }
}

class _BrokenDevice extends FakeDeviceInfo {
  @override
  Future<String> describe() async => throw StateError('no channel');
}

void main() {
  late _FakeSharer sharer;
  setUp(() => sharer = _FakeSharer());

  Future<void> open(WidgetTester t, Widget screen, {DeviceInfo? device}) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      // Unmount first: closing waits for the screen's live queries to end.
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
      await t.runAsync(db.close);
    });
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          textSharerProvider.overrideWithValue(sharer),
          deviceInfoProvider.overrideWithValue(
            device ?? FakeDeviceInfo('Samsung'),
          ),
        ],
        child: MaterialApp(home: screen),
      ),
    );
    await t.pump();
  }

  Finder field() => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byType(TextField),
  );

  testWidgets('import screen: the report never holds the pasted text', (
    t,
  ) async {
    await open(t, const PasteScreen());
    await t.enterText(find.byType(TextField), 'my private timetable');
    await t.tap(find.byTooltip('Report a problem'));
    await t.pumpAndSettle();
    // What is sent along is shown first.
    expect(find.textContaining('Samsung Model, Android 16'), findsOneWidget);
    // Nothing to send yet.
    await t.tap(find.text('Send'));
    await t.pumpAndSettle();
    expect(sharer.sent, isEmpty);

    await t.enterText(field(), ' Paste does nothing ');
    await t.pump();
    await t.tap(find.text('Send'));
    await t.pumpAndSettle();
    expect(
      sharer.sent.single,
      '$kAppName problem\nPaste does nothing\n\n'
      '$kAppName $kAppVersion · Import timetable\nSamsung Model, Android 16',
    );
  });

  testWidgets('Settings has it too; Cancel sends nothing', (t) async {
    await open(t, const SettingsScreen());
    await t.scrollUntilVisible(find.text('Report a problem'), 200);
    await t.tap(find.text('Report a problem'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(sharer.sent, isEmpty);
  });

  testWidgets('unknown phone and a failing share sheet are handled', (t) async {
    sharer.fails = true;
    await open(t, const PasteScreen(), device: _BrokenDevice());
    await t.tap(find.byTooltip('Report a problem'));
    await t.pumpAndSettle();
    expect(find.textContaining('Unknown phone'), findsOneWidget);
    await t.enterText(field(), 'x');
    await t.pump();
    await t.tap(find.text('Send'));
    await t.pumpAndSettle();
    expect(find.text('Could not open the share menu.'), findsOneWidget);
  });
}
