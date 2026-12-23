// Hand-set weights and thresholds of the two fusion models (docs/pipeline.md,
// "Fusion scoring and decision rules"). They are starting values: the plan is
// to learn them offline from the labelled test set and ship them as numbers.
//
// `abstract final class` = a namespace of constants that cannot be
// instantiated or extended; `static const` values are compile-time constants.

abstract final class PipelineConfig {
  // ---- S1 time trust (tau) ------------------------------------------------
  static const tauCamera = 1.0; // camera / in-app, trusted clock
  static const tauClockSuspect = 0.8; // R-D6: phone clock looks wrong
  static const tauScreenshot = 0.4;
  static const tauWhatsapp = 0.25; // day-level only

  // ---- P(study): logit weights -------------------------------------------
  static const b0 = -2.0; // bias: a photo is not study material by default
  static const wSceneAcademic = 2.5; // board / slide / paper / document label
  static const wScenePersonal = 2.5; // person, food, pet, scenery... label
  static const wOcr = 1.5; // amount of text read
  static const wTextMatch = 2.0; // text matches one of the user's classes
  static const wKeywords = 1.0; // generic academic words (quiz, module...)
  static const wSpecific = 1.5; // a word/phrase of a course title
  static const wCode = 3.0; // a course code / class id of the timetable
  static const wSlot = 2.0; // camera photo inside a class slot
  static const wPresence = 0.8; // lecture confirmed by 2+ photos (R-D2.8)
  static const wAbsent = 1.0; // day looks like a day without class (R-D2.5)
  static const wSelfie = 2.0; // large face, no board
  static const wChat = 2.0; // chat screenshot without academic evidence
  static const wMeme = 3.0;
  static const wSocial = 2.0; // social-app screenshot without evidence
  // FFCS / registration page (R-F10). Far above the other cues: such a page
  // names the user's own codes and titles, which would otherwise carry it
  // back up.
  static const wRegistration = 10.0;
  static const wForeign = 1.5; // only other students' course codes
  static const wBlur = 1.0; // camera photo below the hard blur limit
  static const wDark = 2.0; // camera photo too dark / blown out

  /// Generic keywords are weak evidence outside camera photos (R-F9).
  static const keywordNonCameraFactor = 0.3;

  /// `scene_personal` is ignored once the academic scene score reaches this
  /// (heads in front of a board are not a personal photo).
  static const sceneAcademicOverride = 0.5;

  /// Early exit (P6b): a photo whose TinyCLIP personal-scene probability is
  /// at least this, with less OCR text than `studyMinChars`, is ignored.
  static const sceneEarlyExitPersonal = 0.9;

  /// A screenshot or forward whose TinyCLIP "other" (chat, social, meme,
  /// payment, poster, portal, ID/receipt) plus "screen" (a computer screen)
  /// probability is at least this is never auto-filed (same cut-off as the early exit).
  static const sceneOtherNoAuto = 0.9;

  /// OCR term: log(1 + chars) / log(1 + [ocrCharsRef]) (about 0..1).
  static const ocrCharsRef = 400;

  /// Face share at which the selfie term saturates (R-F1 face limit).
  static const selfieSaturation = 0.08;

  /// Text-match term: best class content score / this, capped at 1.
  static const textMatchRef = 1.5;
  static const keywordHitsRef = 3;

  // ---- P(course): score weights ------------------------------------------
  static const aClassId = 6.0;
  static const aCode = 3.0;
  static const aFaculty = 1.5;
  static const aTitle = 2.0;
  static const aSlot = 0.8; // slot id (F1, TF1...) written in the text
  static const aBm25 = 3.0; // BM25 of the text against the class profile
  static const aPhrase = 1.5; // whole syllabus topic phrases found
  static const aVenue = 1.0; // the class venue (SJT505) written in the text
  static const aCodeZone = 2.0; // code / class id in the header or footer
  static const aNeighbor = 1.0; // a filed photo taken nearby
  static const aRecentUser = 1.5; // the user filed a photo nearby
  static const aOther = 0.5; // constant for "study, but none of my classes"
  static const aSession = 1.5; // session propagation bonus

  /// A class never gets a prior below this, so strong text can still win
  /// against the timetable (log(0) would be minus infinity).
  static const priorFloor = 0.01;

  // ---- course match (BM25, phrases, zones; course_match.dart) --------------
  // Rule constants of Okapi BM25.
  static const bm25K1 = 1.2;
  static const bm25B = 0.75;

  /// bm25(c) = min(1, raw / ref(c)), ref(c) derived from the course's own
  /// syllabus phrases (course_match.dart); no constant here.

  /// A learned term counts at most this many times in a class document.
  static const learnedTfCap = 3.0;

  /// A course word hidden at the end of a glued one (`findcelebrity`): its
  /// smallest length, and the smallest length of what comes before it ("is").
  static const gluedWordMinLen = 6;
  static const gluedPrefixMinLen = 2;

  /// Learned terms kept per class in `course_profiles`.
  static const learnedTermsMax = 60;

  /// phrase(c) / this (capped at 1) is the phrase signal.
  static const phraseRef = 2;

  /// Zones (S5): a text block whose top is at or below [footerFrom] of the
  /// image height is the footer; one whose bottom is at or above [headerTo]
  /// is the header.
  static const headerTo = 0.15;
  static const footerFrom = 0.88;

  // ---- buckets -------------------------------------------------------------
  static const studyHigh = 0.85; // P(study) at or above: study material
  static const studyLow = 0.35; // below: ignore
  static const courseAuto = 0.80; // top P(course) to file without asking
  static const suggestMinP = 0.20; // smallest P to suggest a class at all
  static const secondMinP = 0.10; // smallest P for a second suggestion

  /// Theory and lab of one course are a tie when their P differ by less.
  static const pairMargin = 0.10;

  /// A theory/lab tie is filed (under both) when the two together reach this:
  /// they share the probability mass, so the bar is a little lower.
  static const pairAuto = 0.75;

  // ---- session propagation (S2 / S8) ----------------------------------------
  static const sessionMinTau = 0.8;
  static const sessionGapMin = 12;
  static const sessionDonorP = 0.9;

  /// S2 "Output": share of the WhatsApp same-day prior that follows the
  /// timetable (the rest is flat).
  static const whatsappDayTau = 0.25;

  /// How many courses are stored in `course_probs` besides other_study.
  static const storedCourses = 5;

  // ---- photo type (S7; decide/photo_type.dart) -------------------------------
  /// A page that names this many different course codes is a portal / list
  /// (FFCS, timetable, marks), not class material.
  static const portalMinDistinctCodes = 3;

  /// ... or this many VTOP interface words.
  static const portalMinUiWords = 2;

  /// VTOP interface words (matched on whole words in the upper-case text).
  static const portalUiWords = <String>[
    'ATTENDANCE',
    'CLASS NBR',
    'COURSE TYPE',
    'FACULTY DETAILS',
    'TIME TABLE',
    'MARKS VIEW',
    'VTOP',
    'VTOPREG',
    'VIT.AC.IN',
    'VENUE',
  ];

  /// Words of a chat window (one is enough for the chat type, non-camera
  /// only). Beyond the R-F6 cues, which need a message bar or several
  /// timestamps. Keep this generic: no phrases taken from eval photos.
  static const chatTypeCues = <String>['WHATSAPP'];

  /// Words of a personal document (C8: hall ticket, fee receipt, ID card).
  /// One is enough, on a text image without course or academic evidence.
  static const documentWords = <String>[
    'HALL TICKET',
    'ADMIT CARD',
    'FEE RECEIPT',
    'RECEIPT NO',
    'TRANSACTION ID',
    'AMOUNT PAID',
    'IDENTITY CARD',
    'ID CARD',
    'DATE OF BIRTH',
    'BLOOD GROUP',
  ];

  // ---- duplicates after reading (S9; rules/duplicate_rules.dart) -------------
  /// Two candidate photos are copies only when the token sets of their text
  /// overlap at least this much (Jaccard).
  static const dupMinTextJaccard = 0.8;

  /// A text shorter than this is "no text": the pair falls back to the image.
  static const dupShortTextChars = 20;

  /// Image-only fallback (both texts short): dHash Hamming distance limit.
  static const dupShortTextMaxHamming = 3;

  // ---- S4 board region, rectification, quality (lib/.../board/) -----------
  /// A board quadrilateral must cover this share of the frame (spec: 10-90%).
  static const boardMinArea = 0.10;
  static const boardMaxArea = 0.90;

  /// Detection runs on the upright image shrunk to this long side (px).
  static const boardDetectLongSide = 640;

  /// Canny hysteresis thresholds of the edge candidates (OpenCV defaults).
  static const boardCannyLow = 50.0;
  static const boardCannyHigh = 150.0;

  /// `approxPolyDP` tolerance as a share of the contour perimeter (the usual
  /// 2% for "is this contour a quadrilateral").
  static const boardPolyEpsilon = 0.02;

  /// "Bright quadrilateral": mean luma inside minus outside, at least this.
  /// A dark board (blackboard) is accepted when the inside is darker by the
  /// same amount and the type rule below calls it a blackboard.
  static const boardMinContrast = 10.0;

  /// Contrast at which the confidence term saturates.
  static const boardContrastFull = 60.0;

  /// Board type rule on the quadrilateral's mean luma (0..255) and mean HSV
  /// saturation (0..1): dark + low saturation = blackboard; bright + very
  /// low saturation = whiteboard; bright + slightly tinted (projector light)
  /// = projector_screen; anything else = unknown.
  static const boardDarkMaxLuma = 90.0;
  static const boardDarkMaxSat = 0.5;
  static const boardBrightMinLuma = 150.0;
  static const boardWhiteboardMaxSat = 0.12;
  static const boardProjectorMaxSat = 0.35;

  /// Flat crop: long side of the rectified board (spec 1600-2000); never
  /// larger than the longest edge of the quadrilateral in the source file
  /// (no upsampling).
  static const boardCropLongSide = 1600;

  /// CLAHE on the crop (OpenCV's usual 2.0 clip limit, 8x8 tiles).
  static const boardClaheClip = 2.0;
  static const boardClaheTiles = 8;

  /// Crop quality is measured on the crop resized to this long side, the
  /// same scale as the phase 2 numbers (IngestionConfig.analysisLongSide), so
  /// sharpness (Laplacian variance) is comparable to `blur`.
  static const boardQualityLongSide = 512;

  /// Sharpness below this on a camera photo = `blur_low` (same value and
  /// scale as IngestionConfig.blurHard; separate so it can be learned later).
  static const boardBlurHard = 40.0;

  /// Glare: pixels at or above this luma are saturated; a blob of them
  /// covering at least [glareMinBlobRatio] of the crop is glare. The mask is
  /// applied only when all blobs together stay under [glareMaxMaskRatio]
  /// (above that the board itself is blown out, nothing to fill).
  static const glareLevel = 250;
  static const glareMinBlobRatio = 0.005;
  static const glareMaxMaskRatio = 0.5;

  /// Exposure: a pixel at or below / at or above these is clipped.
  static const exposureClipLow = 5;
  static const exposureClipHigh = 250;

  /// B12: OCR text shorter than this (non-space characters) is retried at
  /// 90 and 270 degrees; the longest result wins.
  static const ocrRetryMinChars = 10;

  // ---- Inbox ("Review queue rules") ------------------------------------------
  /// The Inbox asks about at most this many cards; the rest wait in "Older
  /// photos".
  static const inboxMaxCards = 15;

  /// A dated notice (quiz, deadline) this recent goes ahead of other photos.
  static const inboxNoticeDays = 7;
}
