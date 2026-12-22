// ML Kit implementation of [ContentAnalyzer]. Only file that imports the
// google_mlkit_* plugins. All three models are the *bundled* variants
// (com.google.mlkit:text-recognition / image-labeling / face-detection), so
// they work offline with no Play Services model download.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../ingestion_config.dart';
import '../scene/onnx_scene_classifier.dart';
import '../scene/scene_classifier.dart';
import 'content_analyzer.dart';

class MlKitContentAnalyzer implements ContentAnalyzer {
  MlKitContentAnalyzer({this.scene});

  /// TinyCLIP scene model (P6b); null = not used.
  final SceneClassifier? scene;

  // Created once; each holds a native object, so we close them in dispose().
  // The ML Kit clients are thread-safe and the plugin queues each
  // processImage call on its own task, so the scanner's 3 parallel workers
  // share this one instance.
  final _text = TextRecognizer(script: TextRecognitionScript.latin);
  final _labeler = ImageLabeler(
    options: ImageLabelerOptions(
      confidenceThreshold: IngestionConfig.labelerMinConf,
    ),
  );
  final _faces = FaceDetector(
    options: FaceDetectorOptions(performanceMode: FaceDetectorMode.fast),
  );

  @override
  Future<ContentResult> analyze(String filePath) async {
    final sw = Stopwatch()..start();
    final input = InputImage.fromFilePath(filePath);
    // Cheap: reads only the header, no pixel decode. (EXIF rotation is not
    // applied, but the face ratio below is a ratio of areas so it is safe.)
    final bytes = await File(filePath).readAsBytes();
    final desc = await ui.ImageDescriptor.encoded(
      await ui.ImmutableBuffer.fromUint8List(bytes),
    );
    final w = desc.width, h = desc.height;
    desc.dispose();

    final tDecode = sw.elapsedMilliseconds;

    // The scene model runs in its own isolate / native thread, so start it
    // now and collect it after the ML Kit steps. It never throws (null).
    Future<(SceneResult?, int)> sceneRun() async {
      final s = scene;
      if (s == null) return (null, 0);
      final t0 = sw.elapsedMilliseconds;
      final r = await s.classify(bytes);
      return (r, sw.elapsedMilliseconds - t0);
    }

    final sceneFuture = sceneRun();

    // Order: labeling (cheap) -> OCR -> faces only if R-F1 needs them.
    final labels = await _labeler.processImage(input);
    final tLabel = sw.elapsedMilliseconds;
    final text = await _text.processImage(input);
    final tOcr = sw.elapsedMilliseconds;
    final labelResults = [
      for (final l in labels) ImageLabelResult(l.label, l.confidence),
    ];
    // The scene result decides whether faces are still needed, so wait for
    // it here (it started before labeling, so it is usually done by now).
    final (sceneRes, sceneMs) = await sceneFuture;
    final runFaces =
        shouldRunFaceDetection(labelResults, text.text) &&
        !sceneMakesFacesMoot(sceneRes, text.text);
    final faces = runFaces ? await _faces.processImage(input) : const <Face>[];
    final tFace = sw.elapsedMilliseconds;

    final confs = <double>[];
    for (final b in text.blocks) {
      for (final l in b.lines) {
        // Only Android reports confidence (null on iOS).
        if (l.confidence != null) confs.add(l.confidence!);
      }
    }
    var biggest = 0.0;
    for (final f in faces) {
      final r = f.boundingBox;
      final a = r.width.abs() * r.height.abs();
      if (a > biggest) biggest = a;
    }
    return ContentResult(
      ocrText: text.text,
      blocks: [
        for (final b in text.blocks)
          OcrBlock(
            text: b.text,
            confidence: _blockConf(b),
            box: BoundingBox(
              b.boundingBox.left,
              b.boundingBox.top,
              b.boundingBox.right,
              b.boundingBox.bottom,
            ),
          ),
      ],
      ocrConf: confs.isEmpty
          ? null
          : confs.reduce((a, b) => a + b) / confs.length,
      labels: labelResults,
      // null = detection skipped (not needed), see ContentResult.faceRatio.
      faceRatio: !runFaces
          ? null
          : w * h == 0
          ? 0
          : (biggest / (w * h)).clamp(0.0, 1.0),
      imageWidth: w,
      imageHeight: h,
      timings: ReadTimings(
        decodeMs: tDecode,
        labelMs: tLabel - tDecode,
        ocrMs: tOcr - tLabel,
        faceMs: tFace - tOcr,
        sceneMs: sceneMs,
      ),
      scene: sceneRes,
    );
  }

  static double? _blockConf(TextBlock b) {
    final c = [
      for (final l in b.lines)
        if (l.confidence != null) l.confidence!,
    ];
    return c.isEmpty ? null : c.reduce((a, b) => a + b) / c.length;
  }

  @override
  Future<void> dispose() async {
    await _text.close();
    await _labeler.close();
    await _faces.close();
    await scene?.dispose();
  }
}

/// One analyser for the app; closes the native models when disposed.
/// Override in tests with a fake.
final contentAnalyzerProvider = Provider<ContentAnalyzer>((ref) {
  final a = MlKitContentAnalyzer(scene: OnnxSceneClassifier());
  ref.onDispose(a.dispose);
  return a;
});
