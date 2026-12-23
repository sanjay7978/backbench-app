// B12: OCR that returns almost nothing is retried on a rotated copy. Pure
// Dart; the analyser supplies the OCR call and the rotated files.

import '../pipeline_config.dart';

/// One OCR run at a given rotation (degrees clockwise: 0, 90, 270).
class OcrAttempt<T> {
  const OcrAttempt(this.rotation, this.text, this.payload);
  final int rotation;
  final String text;

  /// Whatever the caller needs back for the winner (blocks, confidence...).
  final T payload;

  int get chars => countOcrChars(text);
}

/// Characters that count towards the retry rule: everything but whitespace.
int countOcrChars(String text) => text.replaceAll(RegExp(r'\s'), '').length;

/// True when the first reading is too short and the rotated copies should
/// be tried.
bool needsRotationRetry(String text) =>
    countOcrChars(text) < PipelineConfig.ocrRetryMinChars;

/// Rotations to try after an unreadable upright reading.
const ocrRetryRotations = [90, 270];

/// The attempt with the most characters. The earliest wins a tie, so an
/// upright reading is kept unless a rotation is strictly better.
OcrAttempt<T> pickBestOcr<T>(List<OcrAttempt<T>> attempts) {
  var best = attempts.first;
  for (final a in attempts.skip(1)) {
    if (a.chars > best.chars) best = a;
  }
  return best;
}
