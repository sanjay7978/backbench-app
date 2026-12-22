// Section F: is this image study material? (v1 heuristics, after OCR.)
// Pure Dart. Rule ids are recorded in [StudyCheck.reasonRuleIds].

import '../content/text_normalizer.dart';
import '../content/visual_hint.dart';
import '../ingestion_config.dart';
import '../rules/source_rules.dart';
import 'academic_keywords.dart';
import 'doc_type.dart';

class StudyCheck {
  const StudyCheck({
    required this.isStudy,
    required this.visualType,
    required this.reasonRuleIds,
    this.isChat = false,
    this.hasKeyword = false,
    this.hasEvidence = false,
  });

  final bool isStudy;

  /// board, slide, paper_notes, document, screenshot_text, chat_screenshot,
  /// person, meme, scene, other.
  final String visualType;
  final List<String> reasonRuleIds;

  /// R-F6 chat screenshot (R-J6 announcement needs it).
  final bool isChat;
  final bool hasKeyword;

  /// R-F9 academic evidence (also used by R-F4 amended and R-I4 failure).
  final bool hasEvidence;

  Map<String, Object?> toJson() => {
    'isStudy': isStudy,
    'visualType': visualType,
    'rules': reasonRuleIds,
  };
}

/// Presence-type hint (board, slide, paper_notes, document) with enough
/// confidence, else null (R-D2.1 / R-D3 v1.5).
String? presenceVisualType(VisualHint hint) =>
    hint.visualType != null &&
        IngestionConfig.presenceVisualTypes.contains(hint.visualType) &&
        hint.conf >= IngestionConfig.visualMinConf
    ? hint.visualType
    : null;

bool _hasCue(String upper, List<String> cues) => [
  for (final c in cues)
    if (RegExp('(?<![A-Z0-9])${RegExp.escape(c)}').hasMatch(upper)) c,
].isNotEmpty;

int _cueCount(String upper, List<String> cues) => [
  for (final c in cues)
    if (RegExp('(?<![A-Z0-9])${RegExp.escape(c)}').hasMatch(upper)) c,
].length;

final _amPm = RegExp(r'\b\d{1,2}:\d{2}\s?(?:AM|PM)\b');

bool _isChat(String upper) {
  if (_hasCue(upper, IngestionConfig.chatStrongCues)) return true;
  if (_cueCount(upper, IngestionConfig.chatWeakCues) >= 2) return true;
  return _amPm.allMatches(upper).length >= IngestionConfig.chatTimestampMin;
}

/// The look-alike cues of R-F6/R-F7/R-F8/R-F10. They used to drop a photo on
/// the spot; the fusion model (decide/fusion.dart) now weighs them instead.
class StudyCues {
  const StudyCues({
    this.chat = false,
    this.meme = false,
    this.social = false,
    this.registration = false,
  });

  final bool chat, meme, social, registration;
}

/// Computes the cues. Chat, meme and social cues only apply to sources
/// without a camera (a lecture photo is never a chat screenshot).
StudyCues studyCues({
  required NormalizedText text,
  required IngestSource source,
  required AcademicKeywords keywords,
  double? tallestBlockRatio,
}) {
  final registration = isRegistrationScreenshot(text.upper);
  if (timeTrustOf(source) == TimeTrust.strong) {
    return StudyCues(registration: registration);
  }
  final words = text.wordsNoPunct.length;
  final kw = keywords.hasAny(text.upper);
  final hasCode = text.courseCodes.isNotEmpty || text.classIds.isNotEmpty;
  // R-F7: a short text with a meme phrase, or one huge block of text.
  final meme =
      (words <= IngestionConfig.memeCueMaxWords &&
          _hasCue(text.upper, IngestionConfig.memeCues)) ||
      (tallestBlockRatio != null &&
          tallestBlockRatio >= IngestionConfig.memeLargeFontRatio &&
          words < IngestionConfig.memeMaxWords &&
          !kw &&
          !hasCode);
  return StudyCues(
    registration: registration,
    meme: meme,
    chat: _isChat(text.upper),
    social: !kw && _hasCue(text.upper, IngestionConfig.socialCues),
  );
}

/// Runs R-F1..R-F8 in this order: F1, F7, F6, F8, F5, F2, F3/F4.
///
/// [inClassWindow]: camera photo inside a live time window (R-F3).
/// [tallestBlockRatio]: tallest OCR block / image height (R-F7 "very large
/// font"), null when unknown.
StudyCheck checkStudyMaterial({
  required NormalizedText text,
  required IngestSource source,
  required double faceRatio,
  required bool inClassWindow,
  required AcademicKeywords keywords,
  VisualHint hint = const VisualHint(),
  double? tallestBlockRatio,
}) {
  final chars = text.upper.length;
  final lines = text.withPunct.isEmpty ? 0 : text.withPunct.split('\n').length;
  final kw = keywords.hasAny(text.upper);
  final hasCode = text.courseCodes.isNotEmpty || text.classIds.isNotEmpty;
  final camera = timeTrustOf(source) == TimeTrust.strong;
  final screenshot = source == IngestSource.screenshot;
  final visual = presenceVisualType(hint);

  // R-F9: a course code of the timetable, >= 2 keywords, a specific title
  // word, a title phrase, or a doc-type rule R-J1..R-J5.
  final evidence =
      keywords.hasEvidence(text, lenient: camera && inClassWindow) ||
      // Only a syllabus or rubric page is distinctive enough without naming a
      // subject (amended 2026-12-16; questions, schedules and "important"
      // notes must name one of the user's subjects to count).
      const {'R-J1', 'R-J2'}.contains(
        classifyDoc(
          text: text,
          source: source,
          isChat: false,
          hasKeyword: false,
          inClassWindow: false,
        ).rule,
      );

  StudyCheck no(String type, String rule) => StudyCheck(
    isStudy: false,
    visualType: type,
    reasonRuleIds: [rule],
    hasKeyword: kw,
    hasEvidence: evidence,
  );

  final cues = studyCues(
    text: text,
    source: source,
    keywords: keywords,
    tallestBlockRatio: tallestBlockRatio,
  );

  // R-F10 (added 2026-12-16, device eval): FFCS / course-registration /
  // timetable screenshots list many course codes with slot, faculty and
  // venue, so they looked like an exam schedule (R-I2 general). The user's
  // timetable is already imported from VTOP, so they are not study material.
  if (cues.registration) {
    return no('document', 'R-F10');
  }

  // R-F1
  if (faceRatio > IngestionConfig.faceMaxRatio &&
      chars < IngestionConfig.faceKeepMinChars) {
    return no('person', 'R-F1');
  }

  if (!camera) {
    // R-F7
    if (cues.meme) return no('meme', 'R-F7');
    // R-F6 chat screenshot: keep only with an academic keyword or a code.
    if (cues.chat) {
      return kw || hasCode
          ? StudyCheck(
              isStudy: true,
              visualType: 'chat_screenshot',
              reasonRuleIds: const ['R-F6'],
              isChat: true,
              hasKeyword: kw,
              hasEvidence: evidence,
            )
          : const StudyCheck(
              isStudy: false,
              visualType: 'chat_screenshot',
              reasonRuleIds: ['R-F6'],
              isChat: true,
            );
    }
    // R-F8 social app
    if (cues.social) {
      return no('other', 'R-F8');
    }
    // R-F5
    if (screenshot && chars < IngestionConfig.screenshotMinChars) {
      return no('other', 'R-F5');
    }
    // R-F9 (2026-12-16): R-F2 alone is not enough for these sources.
    if (!evidence) return no('other', 'R-F9');
  }

  // R-F4 amended (2026-12-16): a camera photo outside every session window
  // with text but no academic evidence is ignored, whatever the length.
  if (camera && !inClassWindow && chars > 0 && !evidence) {
    return no('scene', 'R-F4');
  }

  // R-F2
  if (chars >= IngestionConfig.studyMinChars ||
      lines >= IngestionConfig.studyMinLines) {
    return StudyCheck(
      isStudy: true,
      visualType:
          visual ??
          (screenshot
              ? 'screenshot_text'
              : camera
              ? (inClassWindow ? 'board' : 'document')
              : 'document'),
      reasonRuleIds: const ['R-F2'],
      hasKeyword: kw,
      hasEvidence: evidence,
    );
  }

  // R-F3: a camera photo in a class window stays a board candidate.
  if (camera && inClassWindow) {
    return StudyCheck(
      isStudy: true,
      visualType: visual ?? 'board',
      reasonRuleIds: const ['R-F3'],
      hasKeyword: kw,
      hasEvidence: evidence,
    );
  }

  // A board/slide/paper label (R-D2.1) keeps a text-poor photo.
  if (visual != null && !screenshot) {
    return StudyCheck(
      isStudy: true,
      visualType: visual,
      reasonRuleIds: const ['R-D2.1'],
      hasKeyword: kw,
      hasEvidence: evidence,
    );
  }

  // R-F4 (camera outside windows) and its counterpart for short
  // screenshots / chat images: a keyword or course code keeps them.
  if (kw || hasCode) {
    return StudyCheck(
      isStudy: true,
      visualType: screenshot ? 'screenshot_text' : 'document',
      reasonRuleIds: const ['R-F4'],
      hasKeyword: kw,
      hasEvidence: evidence,
    );
  }
  return no(camera ? 'scene' : 'other', 'R-F4');
}

final _numberedQuestion = RegExp(r'^\s*(?:Q\s?\d+[.):]?|\d{1,2}[.):])\s+\S');
final _questionCue = RegExp(
  r'\?|\b(?:EXPLAIN|DEFINE|DERIVE|PROVE|DIFFERENTIATE|DESCRIBE|DISCUSS|WRITE|WHAT IS|LIST|COMPARE|ILLUSTRATE)\b',
  caseSensitive: false,
);

/// R-F9 evidence via R-J5 (amended 2026-12-16): only numbered question lines
/// ("Q1 ...", "2) ...") that also carry a question cue count. Plain lines
/// ending in "?" are everyday chat and no longer count as exam questions.
bool hasNumberedQuestions(String textWithPunct) {
  final lines = textWithPunct.split(RegExp(r'[\r\n]+'));
  var n = 0;
  for (final l in lines) {
    if (_numberedQuestion.hasMatch(l) && _questionCue.hasMatch(l)) n++;
    if (n >= 2) return true;
  }
  return false;
}

final _regCues = <RegExp>[
  RegExp(r'\bFFCS\b'),
  RegExp(r'\bREGISTRATION\b'),
  RegExp(r'\bREGISTERED\b'),
  RegExp(r'\bCLASS\s*NBR\b'),
  RegExp(r'\bCREDITS?\b'),
  RegExp(r'\bCOURSE\s+CODE\b'),
  RegExp(r'\bCOURSE\s+TITLE\b'),
  RegExp(r'\bALLOCAT(ION|ED)\b'),
  RegExp(r'\bSLOT\b'),
  RegExp(r'\bVENUE\b'),
  RegExp(r'\bFACULTY\b'),
];
// Exam/deadline words that make a code-heavy page a real schedule. "TEST"
// is left out on purpose: it is part of course titles (Penetration Testing).
final _examEvent = RegExp(
  r'\b(QUIZ|CAT\s?-?\s?[12I]{0,2}|FAT|ASSIGNMENT|SUBMISSION|DEADLINE|DUE|PRESENTATION|REVIEW|VIVA|EXAM(INATION)?|SEATING)\b',
);

/// R-F10: a VTOP/FFCS registration or timetable screenshot: at least
/// [IngestionConfig.registrationMinCues] registration cues and no exam or
/// deadline word.
bool isRegistrationScreenshot(String upper) {
  final cues = _regCues.where((r) => r.hasMatch(upper)).length;
  return cues >= IngestionConfig.registrationMinCues &&
      !_examEvent.hasMatch(upper);
}
