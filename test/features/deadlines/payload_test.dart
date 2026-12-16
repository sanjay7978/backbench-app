import 'package:backbench/features/deadlines/deadlines_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('deadlineIdFromPayload', () {
    expect(deadlineIdFromPayload('deadline:42'), 42);
    expect(deadlineIdFromPayload('test'), isNull);
    expect(deadlineIdFromPayload('deadline:x'), isNull);
  });
}
