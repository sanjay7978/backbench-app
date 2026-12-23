import 'dart:io';

import 'package:backbench/app/app_info.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/app_kv.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/features/updates/update_card.dart';
import 'package:backbench/features/updates/update_check.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeFeed implements ReleaseFeed {
  FakeFeed(this.version);
  String? version;
  bool offline = false;
  int calls = 0;

  @override
  Future<String?> latestVersion() async {
    calls++;
    if (offline) throw const SocketException('offline');
    return version;
  }
}

void main() {
  test('kAppVersion is the version in pubspec.yaml', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    expect(line.split(':')[1].split('+').first.trim(), kAppVersion);
  });

  test('versionFromTagUrl', () {
    const base = 'https://github.com/a/b/releases';
    expect(versionFromTagUrl('$base/tag/v0.9.3'), '0.9.3');
    expect(versionFromTagUrl('$base/tag/v0.10.12'), '0.10.12');
    expect(versionFromTagUrl(base), isNull); // no release yet
    expect(versionFromTagUrl('$base/tag/nightly'), isNull);
    expect(versionFromTagUrl(null), isNull);
  });

  test('isNewerVersion compares numbers, not text', () {
    expect(isNewerVersion('0.9.4', '0.9.3'), isTrue);
    expect(isNewerVersion('0.10.0', '0.9.9'), isTrue);
    expect(isNewerVersion('1.0.0', '0.99.99'), isTrue);
    expect(isNewerVersion('0.9.3', '0.9.3'), isFalse);
    expect(isNewerVersion('0.9.2', '0.9.3'), isFalse);
  });

  group('UpdateChecker', () {
    late AppDatabase db;
    late FakeFeed feed;
    late DateTime now;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      feed = FakeFeed('0.9.5');
      now = DateTime.utc(2026, 12, 24, 9);
    });
    tearDown(() => db.close());

    UpdateChecker checker({String installed = '0.9.3', bool off = false}) =>
        UpdateChecker(
          feed: off ? null : feed,
          kv: AppKvStore(db),
          installed: installed,
          now: () => now,
        );

    test('asks once a day and remembers the answer in between', () async {
      expect(await checker().newerVersion(), '0.9.5');
      now = now.add(const Duration(hours: 23));
      expect(await checker().newerVersion(), '0.9.5');
      expect(feed.calls, 1);
      now = now.add(const Duration(hours: 2));
      feed.version = '0.9.6';
      expect(await checker().newerVersion(), '0.9.6');
      expect(feed.calls, 2);
    });

    test('no notice once the new version is installed', () async {
      await checker().newerVersion();
      expect(await checker(installed: '0.9.5').newerVersion(), isNull);
      expect(feed.calls, 1);
    });

    test('offline: keeps the last answer and tries again next time', () async {
      feed.offline = true;
      expect(await checker().newerVersion(), isNull);
      feed.offline = false;
      expect(await checker().newerVersion(), '0.9.5');
      now = now.add(const Duration(days: 2));
      feed.offline = true;
      expect(await checker().newerVersion(), '0.9.5');
      expect(checker().newerVersion(force: true), throwsA(anything));
    });

    test('a clock that was wrong does not stop the checks', () async {
      now = DateTime.utc(2030);
      await checker().newerVersion();
      now = DateTime.utc(2026, 12, 24);
      await checker().newerVersion();
      expect(feed.calls, 2);
    });

    test('debug builds never go online', () async {
      expect(await checker(off: true).newerVersion(force: true), isNull);
    });
  });

  group('UI', () {
    Future<void> settle(WidgetTester t) async {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
    }

    Future<void> open(WidgetTester t, ReleaseFeed? feed) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() => t.runAsync(db.close));
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            dbProvider.overrideWithValue(db),
            releaseFeedProvider.overrideWithValue(feed),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: Column(children: [UpdateCard(), VersionTile()]),
            ),
          ),
        ),
      );
      await settle(t);
    }

    testWidgets('card shows the new version; Later hides it', (t) async {
      await open(t, FakeFeed('99.0.0'));
      expect(find.text('New version available'), findsOneWidget);
      expect(find.textContaining('99.0.0 is out'), findsOneWidget);
      expect(find.textContaining('Don’t uninstall'), findsOneWidget);
      await t.tap(find.text('Later'));
      await settle(t);
      expect(find.text('New version available'), findsNothing);
      // Settings still finds it.
      await t.tap(find.text('Check for a new version'));
      await settle(t);
      expect(find.text('$kAppName 99.0.0 is available.'), findsOneWidget);
    });

    testWidgets('up to date: no card, and Settings says so', (t) async {
      await open(t, FakeFeed(kAppVersion));
      expect(find.text('New version available'), findsNothing);
      await t.tap(find.text('Check for a new version'));
      await settle(t);
      expect(find.text('You have the newest version.'), findsOneWidget);
    });

    testWidgets('offline: no card, and Settings explains', (t) async {
      await open(t, FakeFeed('99.0.0')..offline = true);
      expect(find.text('New version available'), findsNothing);
      await t.tap(find.text('Check for a new version'));
      await settle(t);
      expect(find.text('Could not check. Are you online?'), findsOneWidget);
    });

    testWidgets('debug build: only the version', (t) async {
      await open(t, null);
      expect(find.text('Version $kAppVersion'), findsOneWidget);
      expect(find.text('Check for a new version'), findsNothing);
    });
  });
}
