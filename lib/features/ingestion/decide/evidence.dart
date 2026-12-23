// S1-S7 evidence of one photo as plain numbers ("features"). Pure Dart.
//
// The old gates (R-F1, R-F4..R-F10, R-D2.x, R-E1/E3) used to drop a photo.
// The helpers behind them still compute the cues, but here they only become
// feature values; fusion.dart weighs them.

import 'dart:math' as math;

import 'package:timezone/timezone.dart' as tz;

import '../../../core/db/enums.dart' show DocType;
import '../../../core/time/ist.dart';
import '../board/board_reading.dart';
import '../content/text_normalizer.dart';
import '../content/visual_hint.dart';
import '../ingestion_config.dart';
import '../pipeline_config.dart';
import '../rules/source_rules.dart';
import '../rules/time_rules.dart';
import 'class_scoring.dart';
import 'doc_type.dart';
import 'photo_type.dart';
import '../scene/scene_classifier.dart';
import 'junk_rules.dart';
import 'presence_gate.dart';
import 'sort_types.dart';
import 'study_material.dart';

/// What `sortDay` prepares once per photo before any scoring.
class PhotoPrep {
  PhotoPrep(this.item, this.ctx)
    : norm = normalizeText(item.ocrText ?? ''),
      zones = normalizeText(
        '${item.headerText ?? ''}\n${item.footerText ?? ''}',
      ),
      hint = visualHint(item.labels),
      camera = timeTrustOf(item.source) == TimeTrust.strong {
    final t = item.takenAt;
    onHoliday =
        t != null &&
        ctx.holidays.any((h) => h.contains(tz.TZDateTime.from(t.toUtc(), ist)));
    // On an academic holiday there is no class: the timetable prior is off.
    cands = t == null || onHoliday
        ? const []
        : timeCandidates(
            t,
            ctx.slots,
            source: item.source,
            cancelled: ctx.cancelled,
            slotOverrides: ctx.overrides,
            now: ctx.now,
          );
    // S2: WhatsApp has the day only; a soft prior over that day's classes.
    dayPrior = t == null || onHoliday || item.source != IngestSource.whatsapp
        ? const {}
        : whatsappDayPrior(
            t,
            ctx.slots,
            cancelled: ctx.cancelled,
            slotOverrides: ctx.overrides,
            now: ctx.now,
          );
    live = [
      for (final c in cands)
        if (c.score > 0) c,
    ];
    chars = norm.upper.length;
    passes = passesVisualCheck(chars: chars, hint: hint);
    personal = personalDominates(chars: chars, hint: hint);
    if (camera && live.isNotEmpty) {
      windowKey = '${live.first.classId}@${live.first.slot.startMin}';
    }
    study = checkStudyMaterial(
      text: norm,
      source: item.source,
      faceRatio: item.faceRatio,
      inClassWindow: windowKey != null,
      keywords: ctx.keywords,
      hint: hint,
      tallestBlockRatio: item.tallestBlockRatio,
    );
    cues = studyCues(
      text: norm,
      source: item.source,
      keywords: ctx.keywords,
      tallestBlockRatio: item.tallestBlockRatio,
    );
  }

  final SortItem item;
  final SortContext ctx;
  final NormalizedText norm;

  /// Header and footer strips together (S5 zones).
  final NormalizedText zones;
  final VisualHint hint;
  final bool camera;
  late final bool onHoliday;
  late final List<TimeCandidate> cands;
  late final List<TimeCandidate> live;

  /// WhatsApp same-day prior per class id (empty for other sources).
  late final Map<String, double> dayPrior;
  late final int chars;
  late final bool passes;
  late final bool personal;
  String? windowKey;
  late final StudyCheck study;
  late final StudyCues cues;
}

/// Every feature value of one photo (one `photo_evidence` row, minus the S8
/// result columns).
class PhotoFeatures {
  const PhotoFeatures({
    required this.source,
    required this.tau,
    required this.onHoliday,
    required this.inSlot,
    required this.slotClassId,
    required this.slotCandidates,
    required this.sceneAcademic,
    required this.scenePersonal,
    this.clip,
    this.board,
    required this.visualType,
    required this.blur,
    required this.brightness,
    required this.blurLow,
    required this.dark,
    required this.ocrChars,
    required this.ocrLines,
    required this.ocrConf,
    required this.faceRatio,
    required this.selfie,
    required this.academicKwHits,
    required this.specificTitleHits,
    required this.userCodeHits,
    required this.foreignCodeHits,
    required this.classIdHit,
    required this.chatCue,
    required this.memeCue,
    required this.socialCue,
    this.blankImage = false,
    this.lockScreen = false,
    required this.registrationCue,
    required this.hasEvidence,
    required this.camera,
    required this.dayLikelyAbsent,
    required this.clusterConfirmed,
    required this.textMatch,
    this.bm25 = 0,
    this.bm25StudyOn = false,
    this.phraseHits = 0,
    this.facultyHit = false,
    this.venueHit = false,
    this.headerChars = 0,
    this.footerChars = 0,
    this.unread = false,
    this.distinctCodes = 0,
    this.portalUiWords = 0,
    this.documentCue = false,
    this.photoType = PhotoType.material,
  });

  final String source;
  final double tau;
  final bool onHoliday;
  final double inSlot;
  final String? slotClassId;
  final List<Map<String, Object?>> slotCandidates;
  final double sceneAcademic, scenePersonal;

  /// TinyCLIP scene result (P6b); null = the model did not run, and
  /// [sceneAcademic] / [scenePersonal] are the ML Kit values.
  final SceneResult? clip;

  /// Board stage result (P7); null = it did not run.
  final BoardReading? board;
  final String visualType;
  final double? blur, brightness;
  final bool blurLow, dark;
  final int ocrChars, ocrLines;
  final double? ocrConf;
  final double faceRatio, selfie;
  final int academicKwHits, specificTitleHits, userCodeHits, foreignCodeHits;
  final bool classIdHit,
      chatCue,
      memeCue,
      socialCue,
      blankImage,
      lockScreen,
      registrationCue,
      hasEvidence,
      camera,
      dayLikelyAbsent,
      clusterConfirmed;

  /// Best class content score (R-H signals that read the image, not time).
  final double textMatch;

  /// Best class bm25 (0..1) and most syllabus phrases found for one class.
  final double bm25;

  /// BM25 was part of [textMatch] (academic scene only).
  final bool bm25StudyOn;
  final int phraseHits;

  /// A faculty name (of a teacher of one course only; a shared teacher only
  /// narrows) or a class venue is written in the text: hard evidence.
  final bool facultyHit, venueHit;

  /// Characters of OCR text in the header / footer strip of the image.
  final int headerChars, footerChars;

  /// Never read (no OCR text, no labels): nothing to judge a time match by.
  final bool unread;

  /// S7 photo type and its inputs: different course codes in the text (any
  /// code, not only the user's), VTOP interface words, and a plain document
  /// (doc type R-J10) with no academic evidence.
  final int distinctCodes, portalUiWords;
  final bool documentCue;
  final PhotoType photoType;

  /// Every value the two models read, for `photo_evidence.features`.
  Map<String, Object?> toJson() => {
    'tau': _r(tau),
    'in_slot': _r(inSlot),
    'scene_academic': _r(sceneAcademic),
    'scene_personal': _r(scenePersonal),
    'clip_academic': clip == null ? null : _r(clip!.academic),
    'clip_screen': clip == null ? null : _r(clip!.screen),
    'clip_personal': clip == null ? null : _r(clip!.personal),
    'clip_other': clip == null ? null : _r(clip!.other),
    'clip_top': clip?.top,
    'blur_low': blurLow,
    'dark': dark,
    // P7: stored for the learned weights, not read by P(study) yet.
    ...?board?.toJson(),
    'ocr_chars': ocrChars,
    'face_ratio': _r(faceRatio),
    'selfie': _r(selfie),
    'text_match': _r(textMatch),
    'bm25': _r(bm25),
    'bm25_study_on': bm25StudyOn,
    'phrase_hits': phraseHits,
    'faculty_hit': facultyHit,
    'venue_hit': venueHit,
    'header_chars': headerChars,
    'footer_chars': footerChars,
    'academic_kw_hits': academicKwHits,
    'specific_title_hits': specificTitleHits,
    'user_code_hits': userCodeHits,
    'foreign_code_hits': foreignCodeHits,
    'class_id_hit': classIdHit,
    'academic_evidence': hasEvidence,
    'chat_cue': chatCue,
    'meme_cue': memeCue,
    'social_cue': socialCue,
    'blank_image': blankImage,
    'lock_screen': lockScreen,
    'registration_cue': registrationCue,
    'day_likely_absent': dayLikelyAbsent,
    'cluster_confirmed': clusterConfirmed,
    'camera': camera,
    'unread': unread,
    'distinct_codes': distinctCodes,
    'portal_ui_words': portalUiWords,
    'document_cue': documentCue,
    'photo_type': photoType.name,
    'ocr_term_on': guards.ocrTermOn,
    'slot_term_on': guards.slotTermOn,
    'personal_term_on': guards.personalTermOn,
  };

  /// Structural guard-rails of P(study) (v13), see [StudyGuards].
  StudyGuards get guards => StudyGuards.of(this);

  /// Rebuilds the model input from a stored `features` map (toJson output).
  /// Fields the models do not read (blur value, slot candidates...) default.
  factory PhotoFeatures.fromJson(Map<String, Object?> j) {
    double d(String k) => (j[k] as num?)?.toDouble() ?? 0;
    int i(String k) => (j[k] as num?)?.toInt() ?? 0;
    bool b(String k) => j[k] as bool? ?? false;
    final clip = j['clip_academic'] == null
        ? null
        : SceneResult.fromJson({
            'academic': j['clip_academic'],
            'screen': j['clip_screen'] ?? 0,
            'personal': j['clip_personal'] ?? 0,
            'other': j['clip_other'] ?? 0,
            'top': j['clip_top'],
          });
    return PhotoFeatures(
      source: j['source'] as String? ?? '',
      tau: d('tau'),
      onHoliday: false,
      inSlot: d('in_slot'),
      slotClassId: null,
      slotCandidates: const [],
      // Same rule as buildFeatures: TinyCLIP when it ran, else ML Kit.
      sceneAcademic: clip?.academic ?? d('scene_academic'),
      scenePersonal: clip?.personal ?? d('scene_personal'),
      clip: clip,
      visualType: '',
      blur: null,
      brightness: null,
      blurLow: b('blur_low'),
      dark: b('dark'),
      ocrChars: i('ocr_chars'),
      ocrLines: 0,
      ocrConf: null,
      faceRatio: d('face_ratio'),
      selfie: d('selfie'),
      academicKwHits: i('academic_kw_hits'),
      specificTitleHits: i('specific_title_hits'),
      userCodeHits: i('user_code_hits'),
      foreignCodeHits: i('foreign_code_hits'),
      classIdHit: b('class_id_hit'),
      chatCue: b('chat_cue'),
      memeCue: b('meme_cue'),
      socialCue: b('social_cue'),
      blankImage: b('blank_image'),
      lockScreen: b('lock_screen'),
      registrationCue: b('registration_cue'),
      hasEvidence: b('academic_evidence'),
      camera: b('camera'),
      dayLikelyAbsent: b('day_likely_absent'),
      clusterConfirmed: b('cluster_confirmed'),
      textMatch: d('text_match'),
      bm25: d('bm25'),
      bm25StudyOn: b('bm25_study_on'),
      phraseHits: i('phrase_hits'),
      facultyHit: b('faculty_hit'),
      venueHit: b('venue_hit'),
      headerChars: i('header_chars'),
      footerChars: i('footer_chars'),
      unread: b('unread'),
      distinctCodes: i('distinct_codes'),
      portalUiWords: i('portal_ui_words'),
      documentCue: b('document_cue'),
      photoType: PhotoType.values.firstWhere(
        (t) => t.name == j['photo_type'],
        orElse: () => PhotoType.material,
      ),
    );
  }
}

/// Which P(study) terms apply to a photo. Rules from docs/pipeline.md
/// ("Is it study material?"), not tuned numbers: they only gate terms.
class StudyGuards {
  const StudyGuards({
    required this.boardPresent,
    required this.ocrTermOn,
    required this.slotTermOn,
    required this.personalTermOn,
  });

  factory StudyGuards.of(PhotoFeatures f) {
    final board = f.sceneAcademic >= PipelineConfig.sceneAcademicOverride;
    // (a) text length counts for an academic scene or a course match.
    final courseMatch =
        f.hasEvidence ||
        f.userCodeHits > 0 ||
        f.classIdHit ||
        f.specificTitleHits > 0 ||
        f.phraseHits > 0 ||
        f.facultyHit ||
        f.venueHit;
    // (BM25 alone is never a course match: it only ranks courses.)
    // (c) a personal-looking photo: no board and personal beats academic.
    final personalLooking = !board && f.scenePersonal > f.sceneAcademic;
    // (b) the old presence rule as a condition on the time bonus.
    final slot =
        f.camera &&
        (f.unread || board || f.ocrChars >= IngestionConfig.studyMinChars) &&
        !personalLooking;
    return StudyGuards(
      boardPresent: board,
      ocrTermOn: board || courseMatch,
      slotTermOn: slot,
      personalTermOn: !board,
    );
  }

  final bool boardPresent, ocrTermOn, slotTermOn, personalTermOn;
}

double _r(double v) => double.parse(v.toStringAsFixed(3));

/// S1 time trust of a source (`hasTime`: the photo has a taken time).
double tauOf(
  IngestSource source, {
  required bool clockSuspect,
  required bool hasTime,
}) {
  switch (source) {
    case IngestSource.camera:
    case IngestSource.inApp:
      return clockSuspect
          ? PipelineConfig.tauClockSuspect
          : PipelineConfig.tauCamera;
    case IngestSource.screenshot:
      return PipelineConfig.tauScreenshot;
    case IngestSource.whatsapp:
      // Only the day is reliable. (The file-name day is not stored, so the
      // taken day stands in for it.)
      return hasTime ? PipelineConfig.tauWhatsapp : 0;
    default:
      return 0;
  }
}

/// Builds the features of one photo. [scores] are its class scores (for
/// `text_match`), [day] the day-level presence verdict.
PhotoFeatures buildFeatures(
  PhotoPrep p,
  SortContext ctx,
  DayPresence day,
  List<ClassScore> scores,
) {
  final it = p.item;
  final clockSuspect =
      it.tags.contains('clock_suspect') || p.cands.any((c) => c.clockSuspect);
  // TinyCLIP group probabilities when the model ran, else the ML Kit values.
  final clip = it.clip;
  final academic = clip?.academic ?? p.hint.academicConf;
  final faceRatio = it.faceRatio;
  // P7: when a board crop was measured, sharpness and exposure come from the
  // crop (the board), not the whole frame; its own blur limit has the same
  // value and scale (see PipelineConfig.boardBlurHard).
  final board = it.board;
  final onCrop = board?.sharpness != null && board?.meanLuma != null;
  final blur = onCrop ? board!.sharpness : it.blur;
  final brightness = onCrop ? board!.meanLuma : it.brightness;
  final blurHard = onCrop
      ? PipelineConfig.boardBlurHard
      : IngestionConfig.blurHard;
  final codes = p.norm.courseCodes.toSet();
  // BM25 ranks courses for every photo, but lifts P(study) only when the
  // scene is academic (board/slide/notes/document/code screen).
  final bm25StudyOn = academic >= PipelineConfig.sceneAcademicOverride;
  final textMatch = scores.fold<double>(
    0,
    (m, s) => math.max(m, s.contentPart - (bm25StudyOn ? 0 : s.part('s_bm25'))),
  );
  final courseHit =
      ctx.keywords.specificHits(p.norm) > 0 ||
      codes.any(ctx.userCodes.contains) ||
      p.norm.classIds.any(ctx.classIds.contains);
  // A personal document (C8: hall ticket, receipt, ID card): a text image
  // (R-J10) that names one of the document words. Anything with an academic
  // or course hit stays study material.
  final documentCue =
      hasDocumentWord(p.norm.upper) &&
      !courseHit &&
      !p.study.hasEvidence &&
      ctx.keywords.fixedMatches(p.norm.upper).isEmpty &&
      classifyDoc(
            text: p.norm,
            source: it.source,
            isChat: p.study.isChat,
            hasKeyword: p.study.hasKeyword,
            inClassWindow: p.windowKey != null,
            ocrConf: it.ocrConf,
            width: it.width,
            height: it.height,
          ).docType ==
          DocType.document;
  final portalUiWords = countPortalUiWords(p.norm.upper);
  return PhotoFeatures(
    source: it.source.name,
    distinctCodes: codes.length,
    portalUiWords: portalUiWords,
    documentCue: documentCue,
    photoType: classifyPhotoType(
      camera: p.camera,
      sceneAcademic: academic,
      distinctCodes: codes.length,
      portalUiWords: portalUiWords,
      registrationCue: p.cues.registration,
      documentCue: documentCue,
      chatCue: p.cues.chat || (!p.camera && hasChatTypeCue(p.norm.upper)),
    ),
    tau: tauOf(
      it.source,
      clockSuspect: clockSuspect,
      hasTime: it.takenAt != null,
    ),
    onHoliday: p.onHoliday,
    inSlot: p.live.isEmpty ? 0 : p.live.first.score,
    slotClassId: p.live.isEmpty ? null : p.live.first.classId,
    slotCandidates: [
      for (final c in p.live)
        {'classId': c.classId, 'score': _r(c.score), 'zone': c.zone.name},
    ],
    sceneAcademic: academic,
    scenePersonal: clip?.personal ?? p.hint.personalScore,
    clip: clip,
    board: board,
    visualType: p.study.visualType,
    blur: blur,
    brightness: brightness,
    blurLow: p.camera && blur != null && blur < blurHard,
    dark:
        p.camera &&
        brightness != null &&
        (brightness < IngestionConfig.brightnessMin ||
            brightness > IngestionConfig.brightnessMax),
    ocrChars: p.chars,
    ocrLines: p.norm.withPunct.isEmpty
        ? 0
        : p.norm.withPunct.split('\n').length,
    ocrConf: it.ocrConf,
    faceRatio: faceRatio,
    selfie: faceRatio * (1 - academic.clamp(0.0, 1.0)),
    academicKwHits: ctx.keywords.fixedMatches(p.norm.upper).length,
    specificTitleHits: ctx.keywords.specificHits(p.norm),
    userCodeHits: codes.where(ctx.userCodes.contains).length,
    foreignCodeHits: codes.where((c) => !ctx.userCodes.contains(c)).length,
    classIdHit: p.norm.classIds.any(ctx.classIds.contains),
    chatCue: p.cues.chat,
    memeCue: p.cues.meme,
    socialCue: p.cues.social,
    blankImage:
        it.ocrText != null &&
        isBlankImage(
          blur: blur,
          brightness: brightness,
          ocrChars: p.chars,
          inSlot: p.live.isNotEmpty,
        ),
    // A lock screen that shows a notice about a class is still worth a look.
    lockScreen:
        !p.camera &&
        !courseHit &&
        !p.study.hasEvidence &&
        ctx.keywords.fixedMatches(p.norm.upper).isEmpty &&
        looksLikeLockScreen(p.norm.withPunct.toUpperCase()),
    registrationCue: p.cues.registration,
    hasEvidence: p.study.hasEvidence,
    camera: p.camera,
    dayLikelyAbsent: p.camera && p.windowKey != null && day.likelyAbsent,
    clusterConfirmed:
        p.windowKey != null && day.confirmedWindows.contains(p.windowKey),
    textMatch: textMatch,
    bm25StudyOn: bm25StudyOn && scores.any((s) => s.part('s_bm25') > 0),
    bm25: scores.fold<double>(0, (m, s) => math.max(m, s.signal('s_bm25'))),
    phraseHits: scores.fold<int>(0, (m, s) => math.max(m, s.phraseHits)),
    facultyHit: scores.any((s) => s.signal('s_faculty') >= 1),
    venueHit: scores.any((s) => s.signal('s_venue') >= 1),
    headerChars: normalizeText(it.headerText ?? '').upper.length,
    footerChars: normalizeText(it.footerText ?? '').upper.length,
    unread: it.ocrText == null && it.labels.isEmpty,
  );
}

/// S2 session clusters: camera photos with time trust >= 0.8 less than
/// [PipelineConfig.sessionGapMin] minutes apart share a key. Returns
/// id -> key; other photos get no entry.
Map<String, String> assignSessions(
  Iterable<({String id, DateTime takenAt, double tau})> photos,
) {
  final sorted = [
    for (final p in photos)
      if (p.tau >= PipelineConfig.sessionMinTau) p,
  ]..sort((a, b) => a.takenAt.compareTo(b.takenAt));
  final out = <String, String>{};
  String? key;
  DateTime? last;
  for (final p in sorted) {
    final gap = last == null ? null : p.takenAt.difference(last).inMinutes;
    if (key == null || gap! >= PipelineConfig.sessionGapMin) {
      // Key = first photo's time in whole UTC minutes: stable across rescans.
      key = 's${p.takenAt.toUtc().millisecondsSinceEpoch ~/ 60000}';
    }
    out[p.id] = key;
    last = p.takenAt;
  }
  return out;
}
