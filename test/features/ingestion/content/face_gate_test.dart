import 'package:backbench/features/ingestion/content/content_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final long = 'x' * 200;
  const person = ImageLabelResult('Person', 0.5);

  test('short text always runs faces (R-F1 can still fire)', () {
    expect(shouldRunFaceDetection(const [], 'short'), isTrue);
    expect(shouldRunFaceDetection(const [], 'x' * 149), isTrue);
  });

  test('long text without a person label skips faces', () {
    expect(shouldRunFaceDetection(const [], long), isFalse);
    expect(
      shouldRunFaceDetection(const [ImageLabelResult('Whiteboard', 0.9)], long),
      isFalse,
    );
  });

  test('long text with a person-group label (conf >= 0.3) runs faces', () {
    expect(shouldRunFaceDetection(const [person], long), isTrue);
    expect(
      shouldRunFaceDetection(const [ImageLabelResult('Selfie', 0.3)], long),
      isTrue,
    );
  });

  test('low-confidence person label does not count', () {
    expect(
      shouldRunFaceDetection(const [ImageLabelResult('Person', 0.29)], long),
      isFalse,
    );
  });
}
