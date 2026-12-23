// Pictures that are never class material, whatever the scene model says: it
// reads a black frame and a lock screen as a "blackboard". Pure Dart.

import '../ingestion_config.dart';
import '../pipeline_config.dart';

/// A frame with nothing to see: too dark or bright (R-E3 limits), no detail
/// (R-E1 limit) and no text, from any source. All of it is needed: a dark-mode
/// screenshot of notes is just as dark, but sharp and full of text. A photo
/// taken inside a class slot still has that as evidence, so it is left to the
/// score (docs/pipeline.md S4: unreadable AND no other evidence).
bool isBlankImage({
  required double? blur,
  required double? brightness,
  required int ocrChars,
  required bool inSlot,
}) =>
    !inSlot &&
    blur != null &&
    brightness != null &&
    blur < IngestionConfig.blurHard &&
    (brightness < IngestionConfig.brightnessMin ||
        brightness > IngestionConfig.brightnessMax) &&
    ocrChars < PipelineConfig.ocrRetryMinChars;

final RegExp _notifications = RegExp(
  r'\b(?:\d+|NO)\s+(?:NEW\s+)?NOTIFICATIONS?\b|\bSWIPE (?:UP )?TO UNLOCK\b',
);

/// "Mon, Dec 14" / "Monday, 14 December": the date under the clock.
final RegExp _clockDate = RegExp(
  r'\b(?:MON|TUE|WED|THU|FRI|SAT|SUN)[A-Z]*\W+(?:\d{1,2}\W+)?'
  r'(?:JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)[A-Z]*\b',
);

/// Does the text of a screenshot read like a phone's lock screen: a
/// notification count (or "swipe to unlock") together with the clock's date?
bool looksLikeLockScreen(String upper) =>
    _notifications.hasMatch(upper) && _clockDate.hasMatch(upper);
