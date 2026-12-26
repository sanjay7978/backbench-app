import 'dart:io';

import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/features/deadlines/reminders/background_hint.dart';
import 'package:backbench/features/settings/ui/privacy_screen.dart';
import 'package:backbench/features/settings/ui/settings_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../deadlines/ui/ui_harness.dart' show FakeDeviceInfo;

class _BrokenDevice extends FakeDeviceInfo {
  @override
  Future<bool> deleteAllData() async => throw StateError('no channel');
}

void main() {
  final policy = File('PRIVACY.md').readAsStringSync();

  Future<void> open(
    WidgetTester t,
    Widget screen,
    DeviceInfo device, {
    double textScale = 1,
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
      await t.runAsync(db.close);
    });
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          deviceInfoProvider.overrideWithValue(device),
          policyProvider.overrideWith((_) async => parsePolicy(policy)),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await t.pump();
    await t.pump();
  }

  Future<void> openDialog(WidgetTester t) async {
    final row = find.text('Delete all data');
    await t.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.ensureVisible(row);
    await t.pumpAndSettle();
    await t.tap(row);
    await t.pumpAndSettle();
    expect(find.text('Delete all data?'), findsOneWidget);
  }

  test('PRIVACY.md is bundled and every line of it is read', () {
    expect(
      File('pubspec.yaml')
          .readAsLinesSync()
          .any((l) => l.trim().startsWith('- PRIVACY.md')),
      isTrue,
    );
    final p = parsePolicy(policy);
    expect(p.updated, startsWith('Last updated: '));
    expect(p.headline, 'Your photos stay on your phone.');
    expect(p.sections, hasLength(7));
    expect(p.sections.every((s) => s.lines.isNotEmpty), isTrue);
    // Only the Markdown that the screen can draw.
    expect(policy, isNot(contains('](')));
    expect(policy, isNot(contains('###')));
    expect(policy, isNot(contains('`')));
    for (final s in p.sections) {
      for (final l in s.lines) {
        expect('**'.allMatches(l).length.isEven, isTrue, reason: l);
      }
    }
  });

  testWidgets('the whole policy can be read, also with large text', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await open(t, const PrivacyScreen(), FakeDeviceInfo(), textScale: 2);
    for (final s in parsePolicy(policy).sections) {
      await t.scrollUntilVisible(
        find.text(s.title),
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('Delete all data asks first; Cancel deletes nothing', (t) async {
    final device = FakeDeviceInfo();
    await open(t, const SettingsScreen(), device);
    await openDialog(t);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(device.wipes, 0);

    await openDialog(t);
    await t.tap(find.text('Delete all'));
    await t.pumpAndSettle();
    expect(device.wipes, 1);
    expect(find.textContaining('Nothing was deleted'), findsNothing);
  });

  testWidgets('says so when deleting fails', (t) async {
    for (final device in [
      FakeDeviceInfo()..wipeWorks = false,
      _BrokenDevice(),
    ]) {
      await open(t, const SettingsScreen(), device);
      await openDialog(t);
      await t.tap(find.text('Delete all'));
      await t.pumpAndSettle();
      expect(find.textContaining('Nothing was deleted'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    }
  });

  test('the app data is left out of backups and phone transfers', () {
    const main = 'android/app/src/main';
    final manifest = File('$main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('@xml/data_extraction_rules'));
    final rules = File('$main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();
    for (final part in ['cloud-backup', 'device-transfer']) {
      final body = rules.split('<$part>')[1].split('</$part>')[0];
      for (final d in ['root', 'file', 'database', 'sharedpref', 'external']) {
        expect(body, contains('<exclude domain="$d" path="." />'));
      }
    }
  });
}
