import 'package:backbench/features/ingestion/decide/evidence.dart';
import 'package:backbench/features/ingestion/decide/fusion.dart';
import 'package:backbench/features/ingestion/decide/junk_rules.dart';
import 'package:backbench/features/ingestion/decide/sorting_pipeline.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:backbench/features/ingestion/scene/scene_classifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../rules/rule_fixtures.dart';
import 'decide_fixtures.dart';

void main() {
  late SortContext ctx;
  setUpAll(() {
    tzdata.initializeTimeZones();
    ctx = DecideFix.load().ctx();
  });

  // The scene model calls a black frame or a lock screen a blackboard.
  const board = SceneResult(
    scenes: {},
    academic: 0.9,
    screen: 0,
    personal: 0.05,
    other: 0.05,
    top: 'blackboard',
  );

  SortOutcome sort(
    String text, {
    IngestSource source = IngestSource.screenshot,
    double blur = 900,
    double brightness = 100,
    DateTime? at,
  }) => sortDay([
    SortItem(
      id: 'x',
      takenAt: at ?? istTime(14, 22, 0), // Monday, after class
      source: source,
      ocrText: text,
      clip: board,
      blur: blur,
      brightness: brightness,
      width: 1080,
      height: 2400,
    ),
  ], ctx)['x']!;

  group('blank image', () {
    test('a black or white frame with no text is ignored, from any source', () {
      for (final source in [IngestSource.whatsapp, IngestSource.camera]) {
        for (final light in [1.0, 254.0]) {
          final o = sort('', source: source, blur: 1, brightness: light);
          expect(o.fusion.bucket, PhotoBucket.ignore);
          expect(ignoreReasonOf(o.features), 'blank image');
        }
      }
    });

    test('dark-mode notes are just as dark, but sharp and full of text', () {
      final o = sort(
        'Module 3 normal forms: 1NF 2NF 3NF BCNF decomposition and keys',
        blur: 840,
        brightness: 1.5,
      );
      expect(o.features.blankImage, isFalse);
      expect(o.fusion.bucket, isNot(PhotoBucket.ignore));
    });

    test('needs all of it: no detail, no light, no text, no class slot', () {
      bool blank({
        double? blur = 1,
        double? light = 1,
        int chars = 0,
        bool slot = false,
      }) => isBlankImage(
        blur: blur,
        brightness: light,
        ocrChars: chars,
        inSlot: slot,
      );
      expect(blank(), isTrue);
      expect(blank(blur: 300), isFalse);
      expect(blank(light: 90), isFalse);
      expect(blank(chars: 30), isFalse);
      expect(blank(slot: true), isFalse);
      expect(blank(blur: null), isFalse); // not measured
      expect(blank(light: null), isFalse);
    });
  });

  group('lock screen', () {
    test('notification count with the date under the clock is ignored', () {
      for (final text in [
        '1 notification\nMon, Dec 14\n5G+\n100%\nFrom Gmail\n19 minutes ago',
        '09:41\nTuesday, 8 December\nNo notifications',
        'Wed 16 Dec\nSwipe up to unlock',
      ]) {
        final o = sort(text);
        expect(ignoreReasonOf(o.features), 'lock screen', reason: text);
        expect(o.fusion.bucket, PhotoBucket.ignore);
      }
    });

    test('a class notice on the lock screen is kept', () {
      final o = sort(
        '2 notifications\nMon, Dec 14\nBCSE305L quiz on Friday, module 3',
      );
      expect(o.features.lockScreen, isFalse);
      expect(o.fusion.bucket, isNot(PhotoBucket.ignore));
    });

    test('a date or a notification count alone is not a lock screen', () {
      expect(looksLikeLockScreen('QUIZ 2 ON MON, DEC 14 IN SJT 603'), isFalse);
      expect(looksLikeLockScreen('YOU HAVE 3 NOTIFICATIONS'), isFalse);
      expect(
        looksLikeLockScreen('MONDAY SLOTS, DECIDE BY NOTIFICATION'),
        isFalse,
      );
    });

    test('never applies to camera photos', () {
      final o = sort(
        '1 notification\nMon, Dec 14\n5G+',
        source: IngestSource.camera,
      );
      expect(o.features.lockScreen, isFalse);
    });
  });

  test('both cues survive the JSON round trip; old rows read as false', () {
    final j = sort('', blur: 1, brightness: 1).features.toJson();
    expect(PhotoFeatures.fromJson(j).blankImage, isTrue);
    j
      ..remove('blank_image')
      ..remove('lock_screen');
    expect(PhotoFeatures.fromJson(j).blankImage, isFalse);
    expect(PhotoFeatures.fromJson(j).lockScreen, isFalse);
  });
}
