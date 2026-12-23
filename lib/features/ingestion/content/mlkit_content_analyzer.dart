// ML Kit implementation of [ContentAnalyzer]. Only file that imports the
// google_mlkit_* plugins. All three models are the *bundled* variants
// (com.google.mlkit:text-recognition / image-labeling / face-detection), so
// they work offline with no Play Services model download.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';

import '../board/board_reading.dart';
import '../board/board_region.dart';
import '../board/ocr_retry.dart';
import '../board/opencv_board_cropper.dart';
import '../board/opencv_board_detector.dart';
import '../ingestion_config.dart';
import '../scene/onnx_scene_classifier.dart';
import '../scene/scene_classifier.dart';
import 'content_analyzer.dart';

class MlKitContentAnalyzer implements ContentAnalyzer {
  MlKitContentAnalyzer({
    this.scene,
    this.detector,
    this.cropper,
    this.rotator,
    Future<Directory> Function()? tempDir,
  }) : _tempDir = tempDir ?? getTemporaryDirectory;

  /// TinyCLIP scene model (P6b); null = not used.
  final SceneClassifier? scene;

  /// Board stage (P7): finds the board, rectifies it, measures quality. All
  /// three are interfaces (a trained detector can replace the OpenCV
  /// fallback); null = the stage is off and OCR reads the full frame.
  final BoardDetector? detector;
  final BoardCropper? cropper;
  final ImageRotator? rotator;
  final Future<Directory> Function() _tempDir;

  // Unique names for the temp crops: 3 photos are read at once.
  var _tempSeq = 0;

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
  Future<ContentResult> analyze(String filePath, {bool runBoard = true}) async {
    final tempFiles = <String>[]; // crop + rotated copies, removed after
    try {
      return await _analyze(filePath, tempFiles, runBoard: runBoard);
    } finally {
      for (final f in tempFiles) {
        try {
          await File(f).delete();
        } catch (_) {}
      }
    }
  }

  Future<ContentResult> _analyze(
    String filePath,
    List<String> tempFiles, {
    required bool runBoard,
  }) async {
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
    // Board detect + warp also run in their own isolate, in parallel with
    // the ML Kit labeler. Never throws (a failure means "no board").
    final boardFuture = runBoard
        ? _boardRun(filePath, tempFiles, sw)
        : Future.value(const _BoardRun(null, null, 0));

    // Order: labeling (cheap) -> OCR -> faces only if R-F1 needs them.
    final labels = await _labeler.processImage(input);
    final tLabel = sw.elapsedMilliseconds;
    final board = await boardFuture;
    final tBoard = sw.elapsedMilliseconds;
    final read = await _readText(input, filePath, board, tempFiles);
    final tOcr = sw.elapsedMilliseconds;
    final labelResults = [
      for (final l in labels) ImageLabelResult(l.label, l.confidence),
    ];
    // The scene result decides whether faces are still needed, so wait for
    // it here (it started before labeling, so it is usually done by now).
    final (sceneRes, sceneMs) = await sceneFuture;
    final runFaces =
        shouldRunFaceDetection(labelResults, read.text) &&
        !sceneMakesFacesMoot(sceneRes, read.text);
    final faces = runFaces ? await _faces.processImage(input) : const <Face>[];
    final tFace = sw.elapsedMilliseconds;

    final confs = <double>[];
    for (final b in read.blocks) {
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
      ocrText: read.text,
      blocks: [
        for (final b in read.blocks)
          OcrBlock(
            text: b.text,
            confidence: _blockConf(b),
            box: BoundingBox(
              b.boundingBox.left * read.scaleX,
              b.boundingBox.top * read.scaleY,
              b.boundingBox.right * read.scaleX,
              b.boundingBox.bottom * read.scaleY,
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
        ocrMs: tOcr - tBoard,
        faceMs: tFace - tOcr,
        sceneMs: sceneMs,
        boardMs: board.ms,
      ),
      scene: sceneRes,
      board: read.reading,
    );
  }

  /// Board detect + crop. Never throws: a failure is logged and the photo
  /// is read as a full frame (a photo is never dropped here).
  Future<_BoardRun> _boardRun(
    String filePath,
    List<String> tempFiles,
    Stopwatch sw,
  ) async {
    final d = detector, c = cropper;
    if (d == null || c == null) return const _BoardRun(null, null, 0);
    final t0 = sw.elapsedMilliseconds;
    try {
      final region = await d.detect(filePath);
      if (region == null) {
        return _BoardRun(null, null, sw.elapsedMilliseconds - t0);
      }
      final out = await _tempPath('crop', tempFiles);
      final crop = await c.crop(filePath, region, out);
      return _BoardRun(region, crop, sw.elapsedMilliseconds - t0);
    } catch (e) {
      debugPrint('Board stage failed for $filePath, using full frame: $e');
      return _BoardRun(null, null, sw.elapsedMilliseconds - t0);
    }
  }

  Future<String> _tempPath(String kind, List<String> tempFiles) async {
    final dir = await _tempDir();
    final p = '${dir.path}/bb_board_${kind}_${_tempSeq++}.jpg';
    tempFiles.add(p);
    return p;
  }

  /// OCR on the crop when there is one, else on the full frame. B12: under
  /// [PipelineConfig.ocrRetryMinChars] characters, retry at 90 and 270
  /// degrees and keep the longest. If a crop still reads almost nothing, the
  /// full frame is read too (a bad crop must not lose text); the longest
  /// wins.
  Future<_Read> _readText(
    InputImage fullInput,
    String filePath,
    _BoardRun board,
    List<String> tempFiles,
  ) async {
    final crop = board.crop;
    Future<OcrAttempt<RecognizedText>> run(InputImage i, int rot) async {
      final t = await _text.processImage(i);
      return OcrAttempt(rot, t.text, t);
    }

    final basePath = crop?.path ?? filePath;
    final attempts = [
      await run(
        crop == null ? fullInput : InputImage.fromFilePath(basePath),
        0,
      ),
    ];
    final r = rotator;
    if (needsRotationRetry(attempts.first.text) && r != null) {
      for (final deg in ocrRetryRotations) {
        try {
          final dst = await _tempPath('rot$deg', tempFiles);
          if (await r.rotate(basePath, dst, deg)) {
            attempts.add(await run(InputImage.fromFilePath(dst), deg));
          }
        } catch (e) {
          debugPrint('OCR rotation $deg failed: $e');
        }
      }
    }
    var best = pickBestOcr(attempts);
    var onCrop = crop != null;
    if (crop != null && needsRotationRetry(best.text)) {
      final full = await run(fullInput, 0);
      if (full.chars > best.chars) {
        best = full;
        onCrop = false;
      }
    }

    // Box coordinates: the rest of the pipeline reads them as positions in
    // the frame (header / footer zones, block height share), so boxes from
    // the crop are scaled onto the frame. The zones are then those of the
    // board, which is what S5 wants (slide footers).
    var sx = 1.0, sy = 1.0;
    if (onCrop) {
      final turned = best.rotation != 0;
      final cw = (turned ? crop!.height : crop!.width).toDouble();
      final ch = (turned ? crop.width : crop.height).toDouble();
      final fw = board.region!.imageWidth.toDouble();
      final fh = board.region!.imageHeight.toDouble();
      sx = fw / cw;
      sy = fh / ch;
    }
    final BoardReading? reading = board.region == null
        ? (detector == null
              ? null
              : BoardReading.none(ocrRotation: best.rotation))
        : BoardReading.found(
            board.region!,
            crop?.quality,
            ocrRotation: best.rotation,
            ocrOnCrop: onCrop,
          );
    return _Read(best.payload, best.text, sx, sy, reading);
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

class _BoardRun {
  const _BoardRun(this.region, this.crop, this.ms);
  final BoardRegion? region;
  final BoardCrop? crop;
  final int ms;
}

class _Read {
  const _Read(
    this.recognized,
    this.ocr,
    this.scaleX,
    this.scaleY,
    this.reading,
  );
  final RecognizedText recognized;
  final String ocr;
  final double scaleX, scaleY;
  final BoardReading? reading;
  String get text => ocr;
  List<TextBlock> get blocks => recognized.blocks;
}

/// The full reading stack (scene model + board stage). The app and the eval
/// harness both build it here, so they always read photos the same way.
MlKitContentAnalyzer standardContentAnalyzer() => MlKitContentAnalyzer(
  scene: OnnxSceneClassifier(),
  detector: const OpenCvBoardDetector(),
  cropper: const OpenCvBoardCropper(),
  rotator: const OpenCvImageRotator(),
);

/// One analyser for the app; closes the native models when disposed.
/// Override in tests with a fake.
final contentAnalyzerProvider = Provider<ContentAnalyzer>((ref) {
  final a = standardContentAnalyzer();
  ref.onDispose(a.dispose);
  return a;
});
