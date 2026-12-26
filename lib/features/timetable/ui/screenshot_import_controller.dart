import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/screenshot_reader.dart';
import '../parser/screenshot_parser.dart';
import 'review_controller.dart';

enum ScreenshotImportStatus { idle, reading, notRecognised, failed }

class ScreenshotImportState {
  const ScreenshotImportState([
    this.status = ScreenshotImportStatus.idle,
    this.done = 0,
    this.total = 0,
  ]);
  final ScreenshotImportStatus status;

  /// Pictures read so far, while reading.
  final int done, total;

  bool get isReading => status == ScreenshotImportStatus.reading;
}

final screenshotImportProvider =
    NotifierProvider.autoDispose<
      ScreenshotImportController,
      ScreenshotImportState
    >(ScreenshotImportController.new);

class ScreenshotImportController extends Notifier<ScreenshotImportState> {
  @override
  ScreenshotImportState build() => const ScreenshotImportState();

  ScreenshotReader get _reader => ref.read(screenshotReaderProvider);

  /// True when a timetable was found and is ready to review.
  Future<bool> pickAndRead() => _run(_reader.pick);

  /// Goes on with pictures picked before Android closed the app.
  Future<bool> resumeLost() => _run(_reader.recoverLost);

  Future<bool> _run(Future<List<String>> Function() choose) async {
    if (state.isReading) return false;
    // Stays alive while the photo picker covers the app.
    final link = ref.keepAlive();
    var paths = const <String>[];
    try {
      paths = await choose();
      if (!ref.mounted || paths.isEmpty) return false;
      final readings = <List<OcrWord>>[];
      for (final (i, path) in paths.indexed) {
        state = ScreenshotImportState(
          ScreenshotImportStatus.reading,
          i,
          paths.length,
        );
        readings.addAll(await _reader.read(path));
        if (!ref.mounted) return false;
      }
      final found = ref
          .read(reviewControllerProvider.notifier)
          .loadFromScreenshots(readings);
      state = ScreenshotImportState(
        found
            ? ScreenshotImportStatus.idle
            : ScreenshotImportStatus.notRecognised,
      );
      return found;
    } catch (e, st) {
      debugPrint('Reading timetable screenshots failed: $e\n$st');
      if (ref.mounted) {
        state = const ScreenshotImportState(ScreenshotImportStatus.failed);
      }
      return false;
    } finally {
      for (final path in paths) {
        await _reader.discard(path);
      }
      link.close();
    }
  }
}
