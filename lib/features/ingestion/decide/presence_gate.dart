// Section D2: the class-presence gate ("was I in class, and is this a class
// photo?"). Pure Dart. R-D2.3/2.6/2.7 are handled by the time rules
// (periods, cancelled sessions); R-D2.4 (GPS) is not implemented.

import '../content/visual_hint.dart';
import '../ingestion_config.dart';
import 'study_material.dart';

/// R-D2.1 visual check: a board/slide/paper/document label with confidence
/// >= [IngestionConfig.visualMinConf], or OCR text >= 40 chars.
bool passesVisualCheck({required int chars, required VisualHint hint}) =>
    chars >= IngestionConfig.studyMinChars || presenceVisualType(hint) != null;

/// R-D2.2 personal-photo labels (person, food, pet, scenery, vehicle, party)
/// dominate: strong enough, stronger than the study evidence, and the image
/// has no real text (an OCR-rich image passes R-D2.1 instead).
bool personalDominates({required int chars, required VisualHint hint}) =>
    chars < IngestionConfig.studyMinChars &&
    hint.personalScore >= IngestionConfig.personalMinScore &&
    hint.personalScore > hint.conf;

/// What the day-level rules need to know about one camera photo.
class GateItem {
  const GateItem({
    required this.id,
    required this.windowKey,
    required this.passes,
    required this.personal,
  });

  final String id;

  /// Class window it was taken in (e.g. "classId@540"), null = none.
  final String? windowKey;

  /// R-D2.1 passed.
  final bool passes;

  /// R-D2.2 hit.
  final bool personal;
}

/// Day-level verdict (R-D2.5 and R-D2.8) for one IST day.
class DayPresence {
  const DayPresence({
    this.likelyAbsent = false,
    this.confirmedWindows = const {},
  });

  /// R-D2.5
  final bool likelyAbsent;

  /// R-D2.8 windows with >= 2 photos passing R-D2.1.
  final Set<String> confirmedWindows;
}

/// Evaluates one day's camera photos (all of them, including ones already
/// filed, so a late arrival can change yesterday's verdicts).
DayPresence evaluateDay(List<GateItem> items) {
  final inWindow = items.where((i) => i.windowKey != null).toList();
  final passing = inWindow.where((i) => i.passes).toList();
  final personal = inWindow.where((i) => i.personal).length;
  final absent =
      inWindow.length >= IngestionConfig.absentMinWindowPhotos &&
      passing.isEmpty &&
      personal >= IngestionConfig.absentMinPersonal;
  final counts = <String, int>{};
  for (final i in passing) {
    counts[i.windowKey!] = (counts[i.windowKey!] ?? 0) + 1;
  }
  return DayPresence(
    likelyAbsent: absent,
    confirmedWindows: {
      for (final e in counts.entries)
        if (e.value >= IngestionConfig.clusterMinPhotos) e.key,
    },
  );
}

class GateResult {
  const GateResult(this.allowed, this.rule);

  /// May time alone file this photo (R-I4)?
  final bool allowed;

  /// The rule that decided: R-D2.1, R-D2.2, R-D2.5, R-D2.8 or 'none'.
  final String rule;

  Map<String, Object?> toJson() => {'allowed': allowed, 'rule': rule};
}

/// The gate for one photo given its day.
GateResult gateFor(GateItem item, DayPresence day) {
  if (item.personal) return const GateResult(false, 'R-D2.2');
  if (day.likelyAbsent) return const GateResult(false, 'R-D2.5');
  if (item.passes) return const GateResult(true, 'R-D2.1');
  if (item.windowKey != null && day.confirmedWindows.contains(item.windowKey)) {
    return const GateResult(true, 'R-D2.8');
  }
  return const GateResult(false, 'none');
}
