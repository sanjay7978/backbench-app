// Zero-shot scoring of an image embedding against the scene prompts.
// Pure Dart. Data comes from assets/models/scene_prompts.json, which holds
// the L2-normalised text embeddings computed offline (tools/eval/scene).

import 'dart:convert';
import 'dart:math' as math;

import 'scene_classifier.dart';

class ScenePrompts {
  ScenePrompts({
    required this.size,
    required this.mean,
    required this.std,
    required this.logitScale,
    required this.names,
    required this.groups,
    required this.textEmbeds,
  });

  factory ScenePrompts.fromJsonString(String source) {
    final j = jsonDecode(source) as Map<String, dynamic>;
    final input = j['input'] as Map<String, dynamic>;
    final scenes = (j['scenes'] as List).cast<Map<String, dynamic>>();
    return ScenePrompts(
      size: (input['size'] as num).toInt(),
      mean: [for (final v in input['mean'] as List) (v as num).toDouble()],
      std: [for (final v in input['std'] as List) (v as num).toDouble()],
      logitScale: (j['logit_scale'] as num).toDouble(),
      names: [for (final s in scenes) s['name'] as String],
      groups: [for (final s in scenes) s['group'] as String],
      textEmbeds: [
        for (final row in j['text_embeds'] as List)
          [for (final v in row as List) (v as num).toDouble()],
      ],
    );
  }

  final int size;
  final List<double> mean, std;
  final double logitScale;
  final List<String> names, groups;
  final List<List<double>> textEmbeds;
}

/// logits = logitScale * T . normalise(embedding); softmax over the scenes;
/// group probability = sum of its scenes.
SceneResult scoreScenes(List<double> embedding, ScenePrompts prompts) {
  var norm = 0.0;
  for (final v in embedding) {
    norm += v * v;
  }
  norm = math.sqrt(norm);
  if (norm == 0) norm = 1;
  final logits = [
    for (final t in prompts.textEmbeds)
      prompts.logitScale * _dot(t, embedding) / norm,
  ];
  final maxLogit = logits.reduce(math.max);
  final exps = [for (final l in logits) math.exp(l - maxLogit)];
  final sum = exps.reduce((a, b) => a + b);
  final scenes = <String, double>{};
  final groupSum = {for (final g in sceneGroups) g: 0.0};
  var topIdx = 0;
  for (var i = 0; i < exps.length; i++) {
    final p = exps[i] / sum;
    scenes[prompts.names[i]] = p;
    groupSum[prompts.groups[i]] = (groupSum[prompts.groups[i]] ?? 0) + p;
    if (p > scenes[prompts.names[topIdx]]!) topIdx = i;
  }
  return SceneResult(
    scenes: scenes,
    academic: groupSum['academic']!,
    screen: groupSum['screen']!,
    personal: groupSum['personal']!,
    other: groupSum['other']!,
    top: prompts.names[topIdx],
  );
}

double _dot(List<double> a, List<double> b) {
  var s = 0.0;
  for (var i = 0; i < a.length; i++) {
    s += a[i] * b[i];
  }
  return s;
}
