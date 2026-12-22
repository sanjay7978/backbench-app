// Scene classifier interface (docs/plans/P6b.md). Pure Dart: the ONNX
// implementation lives in onnx_scene_classifier.dart, so iOS (Core ML) or a
// fake in tests can replace it.

import 'dart:typed_data';

/// Group names, in the order they are reported.
const sceneGroups = ['academic', 'screen', 'personal', 'other'];

class SceneResult {
  const SceneResult({
    required this.scenes,
    required this.academic,
    required this.screen,
    required this.personal,
    required this.other,
    required this.top,
  });

  /// Rebuilds a result from the stored group values (no per-scene map).
  factory SceneResult.fromJson(Map<String, Object?> j) => SceneResult(
    scenes: const {},
    academic: (j['academic'] as num).toDouble(),
    screen: (j['screen'] as num).toDouble(),
    personal: (j['personal'] as num).toDouble(),
    other: (j['other'] as num).toDouble(),
    top: j['top'] as String? ?? '',
  );

  /// Softmax probability of each scene (sums to 1).
  final Map<String, double> scenes;

  /// Group probabilities: sums of the scenes in each group (sum to 1).
  final double academic, screen, personal, other;

  /// Name of the most likely scene.
  final String top;

  /// What is kept between reading (phase 3) and deciding (phase 4).
  Map<String, Object?> toJson() => {
    'academic': academic,
    'screen': screen,
    'personal': personal,
    'other': other,
    'top': top,
  };
}

abstract class SceneClassifier {
  /// Classifies an encoded image (JPEG/PNG). Returns null, never throws, when
  /// the model is unavailable or fails: the caller falls back to ML Kit.
  Future<SceneResult?> classify(Uint8List imageBytes);

  Future<void> dispose();
}
