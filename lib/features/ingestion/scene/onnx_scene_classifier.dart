// ONNX Runtime implementation of [SceneClassifier] (TinyCLIP image tower,
// int8). The only file that imports flutter_onnxruntime.

import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';

import 'scene_classifier.dart';
import 'scene_preprocess.dart';
import 'scene_scoring.dart';

class OnnxSceneClassifier implements SceneClassifier {
  static const modelAsset = 'assets/models/tinyclip_vision_int8.onnx';
  static const promptsAsset = 'assets/models/scene_prompts.json';

  // Loaded once, on first use. A failed load is remembered (null result) so
  // every later photo does not retry and log again.
  Future<({OrtSession session, ScenePrompts prompts})?>? _loading;

  Future<({OrtSession session, ScenePrompts prompts})?> _load() =>
      _loading ??= () async {
        try {
          final prompts = ScenePrompts.fromJsonString(
            await rootBundle.loadString(promptsAsset),
          );
          final session = await OnnxRuntime().createSessionFromAsset(
            modelAsset,
          );
          return (session: session, prompts: prompts);
        } catch (e) {
          debugPrint('Scene model failed to load: $e');
          return null;
        }
      }();

  @override
  Future<SceneResult?> classify(Uint8List imageBytes) async {
    OrtValue? input;
    Map<String, OrtValue>? outputs;
    try {
      final m = await _load();
      if (m == null) return null;
      final p = m.prompts;
      final size = p.size, mean = p.mean, std = p.std;
      // Decode + resize is the slow part: keep it off the UI isolate.
      final data = await Isolate.run(
        () => preprocessForClip(imageBytes, size: size, mean: mean, std: std),
      );
      if (data == null) return null;
      input = await OrtValue.fromList(data, [1, 3, p.size, p.size]);
      outputs = await m.session.run({'pixel_values': input});
      final emb = [
        for (final v in await outputs['image_embeds']!.asFlattenedList())
          (v as num).toDouble(),
      ];
      return scoreScenes(emb, p);
    } catch (e) {
      debugPrint('Scene classification failed: $e');
      return null;
    } finally {
      await input?.dispose();
      if (outputs != null) {
        for (final o in outputs.values) {
          await o.dispose();
        }
      }
    }
  }

  @override
  Future<void> dispose() async {
    final m = await _loading;
    await m?.session.close();
    _loading = null;
  }
}
