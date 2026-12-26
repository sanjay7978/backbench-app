import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../parser/screenshot_parser.dart';

/// Lets the user pick screenshots and reads the words in them. Behind an
/// interface so that tests need no phone and iOS can get its own later.
abstract class ScreenshotReader {
  /// Paths of the picked copies; empty when the user picked nothing.
  Future<List<String>> pick();

  /// Pictures picked before Android closed the app to free memory.
  Future<List<String>> recoverLost();

  /// Reads one picture several times at different sizes.
  Future<List<List<OcrWord>>> read(String path);

  /// Removes the copy the picker made. The gallery is not touched.
  Future<void> discard(String path);
}

final screenshotReaderProvider = Provider<ScreenshotReader>(
  (_) => MlKitScreenshotReader(),
);

class MlKitScreenshotReader implements ScreenshotReader {
  final _picker = ImagePicker();

  @override
  Future<List<String>> pick() async => [
    // Android's own photo picker: no gallery permission needed.
    for (final f in await _picker.pickMultiImage(requestFullMetadata: false))
      f.path,
  ];

  @override
  Future<List<String>> recoverLost() async {
    if (!Platform.isAndroid) return const [];
    try {
      final lost = await _picker.retrieveLostData();
      return [for (final f in lost.files ?? const <XFile>[]) f.path];
    } catch (e) {
      // The user can simply pick them again.
      debugPrint('Could not recover picked screenshots: $e');
      return const [];
    }
  }

  @override
  Future<void> discard(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException catch (e) {
      debugPrint('Could not remove the screenshot copy: $e');
    }
  }

  @override
  Future<List<List<OcrWord>>> read(String path) async {
    final buffer = await ui.ImmutableBuffer.fromFilePath(path);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    // A very long scrolling screenshot must still fit in memory.
    final pixels = descriptor.width * descriptor.height;
    final shrink = pixels > _maxPixels ? math.sqrt(_maxPixels / pixels) : 1.0;
    final codec = await descriptor.instantiateCodec(
      targetWidth: (descriptor.width * shrink).round(),
    );
    final image = (await codec.getNextFrame()).image;
    final recognizer = TextRecognizer();
    try {
      final first = await _readAt(recognizer, image, 1);
      // Small text is read best enlarged. The second size always differs from
      // the first, so that the two can catch each other's mistakes.
      final heights = [for (final w in first) w.height]..sort();
      final scale = heights.isEmpty
          ? 2.0
          : (_textHeight / heights[heights.length ~/ 2]).clamp(1.5, 4.0);
      final second = await _readAt(recognizer, image, scale);
      return [
        first,
        second,
        // Too small to be read at its own size: compare two enlarged ones.
        if (first.length < second.length * 0.6)
          await _readAt(recognizer, image, scale * 1.4),
      ];
    } finally {
      await recognizer.close();
      image.dispose();
      codec.dispose();
      descriptor.dispose();
      buffer.dispose();
    }
  }

  static const _maxPixels = 40e6;

  /// Line height, in pixels, that text recognition reads well.
  static const _textHeight = 32.0;

  /// Longest side of a tile given to text recognition, and how much
  /// neighbouring tiles share, in pixels of the enlarged picture.
  static const _tile = 1800.0;
  static const _overlap = 480.0;

  /// Reads [image] enlarged by [scale], in tiles. A word belongs to the tile
  /// its middle is in, so one in the shared strip is counted once and is never
  /// one that the edge of a tile cut through.
  Future<List<OcrWord>> _readAt(
    TextRecognizer recognizer,
    ui.Image image,
    double scale,
  ) async {
    final words = <OcrWord>[];
    for (final (top, height, minY, maxY) in _spans(image.height * scale)) {
      for (final (left, width, minX, maxX) in _spans(image.width * scale)) {
        final recorder = ui.PictureRecorder();
        ui.Canvas(recorder).drawImageRect(
          image,
          ui.Rect.fromLTWH(
            left / scale,
            top / scale,
            width / scale,
            height / scale,
          ),
          ui.Rect.fromLTWH(0, 0, width, height),
          ui.Paint()..filterQuality = ui.FilterQuality.high,
        );
        final picture = recorder.endRecording();
        final tile = await picture.toImage(width.ceil(), height.ceil());
        picture.dispose();
        final bytes = await tile.toByteData();
        final input = InputImage.fromBitmap(
          bitmap: bytes!.buffer.asUint8List(),
          width: tile.width,
          height: tile.height,
        );
        tile.dispose();
        final text = await recognizer.processImage(input);
        for (final block in text.blocks) {
          for (final line in block.lines) {
            for (final e in line.elements) {
              final box = e.boundingBox.translate(left, top);
              final c = box.center;
              if (c.dx < minX || c.dx >= maxX || c.dy < minY || c.dy >= maxY) {
                continue;
              }
              words.add(
                OcrWord(
                  e.text,
                  box.left / scale,
                  box.top / scale,
                  box.right / scale,
                  box.bottom / scale,
                ),
              );
            }
          }
        }
      }
    }
    return words;
  }

  /// Start and length of each tile along a side of [length], and the part of
  /// it that is this tile's own.
  static List<(double, double, double, double)> _spans(double length) {
    if (length <= _tile) {
      return [(0, length, double.negativeInfinity, double.infinity)];
    }
    final n = ((length - _overlap) / (_tile - _overlap)).ceil();
    final step = (length - _tile) / (n - 1);
    return [
      for (var i = 0; i < n; i++)
        (
          i * step,
          _tile,
          i == 0 ? double.negativeInfinity : i * step + (_tile - step) / 2,
          i == n - 1 ? double.infinity : (i + 1) * step + (_tile - step) / 2,
        ),
    ];
  }
}
