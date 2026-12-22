// S7 "Photo type": what kind of picture this is, before any bucket is chosen.
// Pure Dart. Thresholds and the VTOP word list live in pipeline_config.dart.

import '../pipeline_config.dart';

/// Precedence when several apply: portal > document > chat > material.
enum PhotoType { material, chat, portal, document }

final RegExp _uiWords = RegExp(
  '(?<![A-Z0-9])(?:${[for (final w in PipelineConfig.portalUiWords) RegExp.escape(w).replaceAll(' ', r'\s+')].join('|')})(?![A-Z0-9])',
);

final RegExp _chatWords = RegExp(
  '(?<![A-Z0-9])(?:${[for (final w in PipelineConfig.chatTypeCues) RegExp.escape(w).replaceAll(' ', r'\s+')].join('|')})',
);

final RegExp _docWords = RegExp(
  '(?<![A-Z0-9])(?:${[for (final w in PipelineConfig.documentWords) RegExp.escape(w).replaceAll(' ', r'\s+')].join('|')})(?![A-Z0-9])',
);

/// A personal-document word of [PipelineConfig.documentWords] in the text.
bool hasDocumentWord(String upper) => _docWords.hasMatch(upper);

/// A chat / advice-thread word of [PipelineConfig.chatTypeCues] in the text.
bool hasChatTypeCue(String upper) => _chatWords.hasMatch(upper);

/// How many different VTOP interface words the (upper-case) text holds.
int countPortalUiWords(String upper) => {
  for (final m in _uiWords.allMatches(upper))
    m.group(0)!.replaceAll(RegExp(r'\s+'), ' '),
}.length;

/// Classifies one photo from numbers already in its features.
///
/// A camera photo of an academic scene (a board, slide or notebook page) is
/// always [PhotoType.material]: it is never a chat or a portal page.
PhotoType classifyPhotoType({
  required bool camera,
  required double sceneAcademic,
  required int distinctCodes,
  required int portalUiWords,
  required bool registrationCue,
  required bool documentCue,
  required bool chatCue,
}) {
  if (camera && sceneAcademic >= PipelineConfig.sceneAcademicOverride) {
    return PhotoType.material;
  }
  if (distinctCodes >= PipelineConfig.portalMinDistinctCodes ||
      registrationCue ||
      portalUiWords >= PipelineConfig.portalMinUiWords) {
    return PhotoType.portal;
  }
  if (documentCue) return PhotoType.document;
  if (chatCue) return PhotoType.chat;
  return PhotoType.material;
}
