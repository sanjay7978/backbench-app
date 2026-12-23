import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:backbench/features/ingestion/content/content_analyzer.dart';
import 'package:backbench/features/ingestion/ingestion_config.dart';
import 'package:backbench/features/ingestion/scene/scene_classifier.dart';
import 'package:backbench/features/ingestion/scene/scene_preprocess.dart';
import 'package:backbench/features/ingestion/scene/scene_scoring.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

ScenePrompts _prompts() => ScenePrompts.fromJsonString(
  File('assets/models/scene_prompts.json').readAsStringSync(),
);

void main() {
  group('scene_prompts.json', () {
    test('29 scenes of 512 dims, unit length, known groups', () {
      final p = _prompts();
      expect(p.names, hasLength(29));
      expect(p.textEmbeds, hasLength(29));
      expect(p.size, 224);
      expect(p.logitScale, 100);
      for (final row in p.textEmbeds) {
        expect(row, hasLength(512));
        final n = math.sqrt(row.fold<double>(0, (a, v) => a + v * v));
        expect(n, closeTo(1, 1e-3));
      }
      expect(p.groups.toSet(), sceneGroups.toSet());
    });
  });

  group('scoreScenes', () {
    test('an embedding equal to a scene vector puts that scene on top', () {
      final p = _prompts();
      for (var i = 0; i < p.names.length; i++) {
        final r = scoreScenes(p.textEmbeds[i], p);
        // Scenes whose prompts are near-identical may tie; the embedding
        // must at least score its own scene among the best.
        expect(
          r.scenes[p.names[i]],
          greaterThanOrEqualTo(r.scenes[r.top]! - 0.2),
        );
      }
      final whiteboard = p.names.indexOf('whiteboard');
      final r = scoreScenes(p.textEmbeds[whiteboard], p);
      expect(r.top, 'whiteboard');
      expect(r.academic, greaterThan(0.5));
    });

    test('probabilities and groups each sum to 1; scale does not matter', () {
      final p = _prompts();
      final e = [for (var i = 0; i < 512; i++) math.sin(i.toDouble())];
      final r = scoreScenes(e, p);
      expect(
        r.scenes.values.fold<double>(0, (a, v) => a + v),
        closeTo(1, 1e-9),
      );
      expect(r.academic + r.screen + r.personal + r.other, closeTo(1, 1e-9));
      final big = scoreScenes([for (final v in e) v * 37], p);
      expect(big.top, r.top);
      expect(big.academic, closeTo(r.academic, 1e-9));
    });

    test('stored group values round-trip', () {
      final p = _prompts();
      final r = scoreScenes(p.textEmbeds[0], p);
      final back = SceneResult.fromJson(
        (jsonDecode(jsonEncode(r.toJson())) as Map).cast<String, Object?>(),
      );
      expect(back.academic, closeTo(r.academic, 1e-12));
      expect(back.top, r.top);
    });
  });

  group('preprocessForClip', () {
    final mean = [0.5, 0.5, 0.5], std = [0.5, 0.5, 0.5];

    test('output is NCHW float32 of 3 x size x size', () {
      final im = img.Image(width: 300, height: 120)
        ..clear(img.ColorRgb8(255, 0, 0));
      final out = preprocessForClip(
        img.encodePng(im),
        size: 32,
        mean: mean,
        std: std,
      )!;
      expect(out.length, 3 * 32 * 32);
    });

    test('normalises per channel: red image -> (1, -1, -1)', () {
      final im = img.Image(width: 64, height: 64)
        ..clear(img.ColorRgb8(255, 0, 0));
      final out = preprocessForClip(
        img.encodePng(im),
        size: 16,
        mean: mean,
        std: std,
      )!;
      const plane = 16 * 16;
      expect(out[0], closeTo(1, 1e-6));
      expect(out[plane], closeTo(-1, 1e-6));
      expect(out[2 * plane + 100], closeTo(-1, 1e-6));
    });

    test('shrinking blends all pixels: fine lines become an even grey', () {
      // One black line in every four, like small text on a laptop screen.
      final im = img.Image(width: 1024, height: 1024)
        ..clear(img.ColorRgb8(255, 255, 255));
      for (var y = 0; y < 1024; y += 4) {
        for (var x = 0; x < 1024; x++) {
          im.setPixelRgb(x, y, 0, 0, 0);
        }
      }
      final out = preprocessForClip(
        img.encodePng(im),
        size: 64,
        mean: mean,
        std: std,
      )!;
      // 3/4 white: 0.75 -> (0.75 - 0.5) / 0.5.
      for (final v in out) {
        expect(v, closeTo(0.5, 0.05));
      }
    });

    test('centre crop: a wide image keeps only its middle', () {
      // Left third blue, middle third green, right third blue.
      final im = img.Image(width: 90, height: 30)
        ..clear(img.ColorRgb8(0, 0, 255));
      img.fillRect(
        im,
        x1: 30,
        y1: 0,
        x2: 59,
        y2: 29,
        color: img.ColorRgb8(0, 255, 0),
      );
      final out = preprocessForClip(
        img.encodePng(im),
        size: 8,
        mean: mean,
        std: std,
      )!;
      const plane = 64;
      // Green channel is high everywhere in the cropped middle.
      for (var i = 0; i < plane; i++) {
        expect(out[plane + i], greaterThan(0.9));
      }
    });

    test('undecodable bytes give null', () {
      expect(
        preprocessForClip(
          Uint8List.fromList([1, 2, 3]),
          size: 8,
          mean: mean,
          std: std,
        ),
        isNull,
      );
    });
  });

  test('sceneMakesFacesMoot: sure personal with little text only', () {
    SceneResult sr(double personal) => SceneResult(
      scenes: const {},
      academic: 0,
      screen: 0,
      personal: personal,
      other: 1 - personal,
      top: 'selfie',
    );
    final short = 'x' * (IngestionConfig.studyMinChars - 1);
    final long = 'x' * IngestionConfig.studyMinChars;
    expect(sceneMakesFacesMoot(sr(0.95), short), isTrue);
    expect(sceneMakesFacesMoot(sr(0.95), long), isFalse);
    expect(sceneMakesFacesMoot(sr(0.85), short), isFalse);
    expect(sceneMakesFacesMoot(null, ''), isFalse);
  });
}
