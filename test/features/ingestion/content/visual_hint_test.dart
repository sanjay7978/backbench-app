import 'dart:io';

import 'package:backbench/features/ingestion/content/content_analyzer.dart';
import 'package:backbench/features/ingestion/content/visual_hint.dart';
import 'package:backbench/features/ingestion/ingestion_config.dart';
import 'package:flutter_test/flutter_test.dart';

ImageLabelResult l(String n, double c) => ImageLabelResult(n, c);

void main() {
  test('every mapped label exists in the ML Kit base label map', () {
    final official = {
      for (final line in File(
        'test/fixtures/mlkit_base_labels.txt',
      ).readAsLinesSync())
        if (line.trim().isNotEmpty) line.trim().toLowerCase(),
    };
    final missing = IngestionConfig.labelHints.keys.where(
      (k) => !official.contains(k),
    );
    expect(missing, isEmpty);
  });

  test('every group is either study or a known personal group', () {
    const personal = {'person', 'food', 'pet', 'scenery', 'vehicle', 'party'};
    for (final e in IngestionConfig.labelHints.entries) {
      expect(
        IngestionConfig.studyGroups.contains(e.value.$1) ||
            personal.contains(e.value.$1),
        isTrue,
        reason: e.key,
      );
      expect(e.value.$2, inInclusiveRange(0.1, 1.0), reason: e.key);
    }
  });

  group('R-D3 visualHint', () {
    test('whiteboard photo', () {
      final h = visualHint([
        l('Whiteboard', 0.8),
        l('Room', 0.6),
        l('Person', 0.4),
      ]);
      expect(h.visualType, 'board');
      expect(h.conf, closeTo(0.8, 1e-9));
      expect(h.personalScore, closeTo(0.24, 1e-9));
    });

    test('lookup is case-insensitive; weight scales confidence', () {
      final h = visualHint([l('PAPER', 0.9)]);
      expect(h.visualType, 'paper_notes');
      expect(h.conf, closeTo(0.72, 1e-9));
    });

    test('best study group wins', () {
      final h = visualHint([l('Television', 0.9), l('Presentation', 0.7)]);
      expect(h.visualType, 'slide');
      expect(h.conf, closeTo(0.7, 1e-9));
    });

    test('screenshots map to screen', () {
      expect(visualHint([l('Screenshot', 0.95)]).visualType, 'screen');
      expect(visualHint([l('Web page', 0.6)]).visualType, 'screen');
    });

    test('selfie / food scene: personal score high, no study type', () {
      final h = visualHint([l('Selfie', 0.9), l('Smile', 0.8), l('Food', 0.4)]);
      expect(h.visualType, isNull);
      expect(h.conf, 0);
      expect(h.personalScore, closeTo(0.9, 1e-9));
    });

    test('unknown labels and empty list are neutral', () {
      final h = visualHint([l('Pomacentridae', 0.9)]);
      expect(h.visualType, isNull);
      expect(h.personalScore, 0);
      expect(visualHint(const []).conf, 0);
    });
  });
}
