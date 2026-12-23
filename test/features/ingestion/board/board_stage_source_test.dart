import 'package:backbench/features/ingestion/content/content_analyzer.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the board stage runs on camera photos and WhatsApp images only', () {
    expect(
      IngestSource.values.where(boardStageFor),
      unorderedEquals([IngestSource.camera, IngestSource.whatsapp]),
    );
  });
}
