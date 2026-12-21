// R-D3 v1.5: turn ML Kit image labels into a visual-type hint for the
// class-presence gate (R-D2.1 / R-D2.2). Pure Dart; the label table lives in
// IngestionConfig.labelHints.

import '../ingestion_config.dart';
import 'content_analyzer.dart';

class VisualHint {
  const VisualHint({
    this.visualType,
    this.conf = 0,
    this.personalScore = 0,
    this.academicConf = 0,
  });

  /// Best study group (board, slide, paper_notes, document, screen) or null.
  final String? visualType;

  /// Weighted confidence of [visualType] (0 when null).
  final double conf;

  /// Strongest personal-photo evidence (person, food, pet, scenery, vehicle,
  /// party), weighted. M3b compares it with [conf] for R-D2.2.
  final double personalScore;

  /// Best weighted confidence among board / slide / paper_notes / document
  /// labels only (a phone "screen" is not an academic scene). Feature
  /// `scene_academic` of the fusion model.
  final double academicConf;
}

VisualHint visualHint(Iterable<ImageLabelResult> labels) {
  String? best;
  var bestConf = 0.0, personal = 0.0, academic = 0.0;
  for (final l in labels) {
    final hint = IngestionConfig.labelHints[l.label.toLowerCase()];
    if (hint == null) continue;
    final score = l.conf * hint.$2;
    if (IngestionConfig.studyGroups.contains(hint.$1)) {
      if (IngestionConfig.presenceVisualTypes.contains(hint.$1) &&
          score > academic) {
        academic = score;
      }
      if (score > bestConf) {
        bestConf = score;
        best = hint.$1;
      }
    } else if (score > personal) {
      personal = score;
    }
  }
  return VisualHint(
    visualType: best,
    conf: bestConf,
    personalScore: personal,
    academicConf: academic,
  );
}
