// Every tunable threshold of the sorting pipeline, in one place.
// Spec: docs/SORTING_RULES.md. Each value cites its rule ID so eval results
// can be traced back to a single line here. Pure Dart, no Flutter imports.

abstract final class IngestionConfig {
  /// Bump when any rule changes: rows with an older `pipeline_version` are
  /// re-scored on the next scan (section N). v3 = M2.5a rules, v4 = M2.5b
  /// two-phase scanner (excluded/duplicate rows, assign_debug), v5 = M3a
  /// content reading (phase 3: OCR, labels, faces), v6 = M3b decisions
  /// (phase 4: F, D2, H, I, J), v7 = re-read after the release-build ML Kit
  /// R8 fix (clears read_fail tags). Replaces the old `kSortingRulesVersion`.
  /// v8 = device-eval amendments (R-F9, R-F4, R-H5, R-I10).
  /// (R-I4's time-only auto-filing is no longer a flag: it needs the
  /// class-presence gate, see decide/presence_gate.dart.)
  // v20: board region, crop and quality on the crop (P7).
  static const pipelineVersion = 22;
  // v17: A3 gap split, WhatsApp same-day prior (v16: photo type, duplicates
  // after OCR)
  // (v15: BM25 absolute per course, hard-evidence course match, BM25
  // lifts P(study) only for academic scenes (v14: course profiles, BM25 +
  // phrases + zones; v13: guard-rails on P(study) terms; v12: soft gates + fusion buckets, schema 7)

  /// With no semester start date a full scan only looks this far back.
  static const fallbackScanDays = 120;

  // ---- R-D1 time windows (minutes) and scores ---------------------------
  /// R-D1 early grace: [start - 10 min, start).
  static const earlyGraceMin = 10;

  /// R-D1 late grace: (end, end + 15 min].
  static const lateGraceMin = 15;

  /// R-D1 core window [start, end].
  static const coreScore = 1.0;

  /// R-D1 early grace score.
  static const earlyScore = 0.6;

  /// R-D1 late grace score (board photo right after class is common).
  static const lateScore = 0.7;

  /// R-D3 added to the candidate whose window edge is closer when windows
  /// of two classes overlap.
  static const overlapTieBreak = 0.1;

  /// R-D7 screenshot inside a core window: score is multiplied by this.
  static const screenshotTimeFactor = 0.3;

  /// R-D2 blocks of the same class on the same day with a gap up to this
  /// many minutes are one block (VTOP lab periods have a 1 min seam).
  static const mergeGapMin = 10;

  /// R-D6 a taken time before this year is a wrong phone clock.
  static const clockMinYear = 2020;

  // ---- R-C excludes -------------------------------------------------------
  /// R-C3 shortest side below this many px is an icon/thumbnail.
  static const minShortSidePx = 300;

  /// R-C4 semester window: [start - 7 d, end + 30 d].
  static const semesterMarginBeforeDays = 7;
  static const semesterMarginAfterDays = 30;

  /// R-C4 when the semester end date is unknown, assume start + this.
  static const semesterFallbackMonths = 6;

  /// R-C6 default never-scan folders (lower-case path segments).
  /// [neverScanHidden] stands for "any hidden folder" (segment starts '.').
  static const neverScanHidden = '.*';
  static const defaultNeverScanFolders = <String>[
    'instagram',
    'snapchat',
    'pinterest',
    'memes',
    neverScanHidden,
  ];

  // ---- R-B source detection ----------------------------------------------
  /// R-B1 a PNG at least this tall relative to its width, with no camera
  /// folder, looks like a phone screenshot.
  static const screenshotMinPortraitRatio = 1.9;

  /// R-B1 common portrait screen sizes (width, height); both orientations
  /// are checked. The device's own size is passed in separately.
  static const screenSizes = <(int, int)>{
    (1080, 2400),
    (1080, 2340),
    (1080, 2412),
    (1080, 2460),
    (1220, 2712),
    (1440, 3200),
    (1440, 3120),
    (1080, 1920),
    (720, 1600),
    (720, 1520),
    (1170, 2532),
  };

  /// R-B2 camera folders (lower-case, trailing slash). Anything directly in
  /// or under `dcim/` also counts.
  static const knownCameraFolders = <String>[
    'dcim/camera/',
    'dcim/100andro/',
    'dcim/100media/',
    'dcim/opencamera/',
    'pictures/camera/',
  ];

  // ---- R-E quality and duplicates ----------------------------------------
  /// R-B2: a camera's EXIF time and the gallery's date may differ by this much.
  static const exifTimeToleranceMin = 2;

  /// R-E long side (px) of the grayscale image used for blur/brightness.
  static const analysisLongSide = 512;

  /// R-E1 Laplacian variance below this: ignored.
  static const blurHard = 40.0;

  /// R-E2 variance in [blurHard, blurSoft): keep, flag blurry.
  static const blurSoft = 100.0;

  /// R-E3 mean brightness (0-255) below / above: ignored.
  static const brightnessMin = 25.0;
  static const brightnessMax = 245.0;

  /// R-E4 burst duplicates: dHash Hamming distance (of 64 bits)...
  static const dupMaxHamming = 6;

  /// ...and taken within this long of each other.
  static const dupMaxGap = Duration(minutes: 10);

  /// R-E5 same picture in camera and WhatsApp: any time gap.
  static const crossSourceMaxHamming = 8;

  // ---- R-O2 / R-G content reading (phase 3) --------------------------------
  /// Photos read (OCR + labels + faces) per batch.
  static const contentBatchSize = 10;

  /// Photos read at the same time (small worker pool; DB writes stay serial).
  static const readConcurrency = 3;

  /// Photos are downscaled to this long side before ML Kit sees them (a
  /// 12 MP original costs seconds to decode; 1600 px is plenty for OCR).
  static const readMaxSide = 1600;

  /// Print per-batch and end-of-phase reading timings, also in release builds
  /// (via `print`), so a real phone can report where the time goes.
  static const logTimings = true;

  /// R-F1 gating: face detection only runs when a person-group label has at
  /// least this confidence (or OCR text is below [faceKeepMinChars]).
  static const faceGateMinLabelConf = 0.3;

  /// A photo whose reading throws is retried on this many later scans, then
  /// left alone (tag `read_failed`) so a corrupt file cannot loop forever.
  static const contentMaxAttempts = 3;

  /// R-D2.1 study-material label confidence needed to count.
  static const visualMinConf = 0.5;

  /// ML Kit ImageLabeler confidence floor (R-D3 v1.5).
  static const labelerMinConf = 0.3;

  // ---- R-F study-material check (M3b) ---------------------------------------
  /// R-F1 a face covering more than this share of the image = person...
  static const faceMaxRatio = 0.08;

  /// ...unless the OCR text is at least this long (faculty in front of a
  /// full board).
  static const faceKeepMinChars = 150;

  /// R-F2 / R-D2.1 / R-F4 "enough text": characters, or lines.
  static const studyMinChars = 40;
  static const studyMinLines = 4;

  /// R-F5 a screenshot with fewer characters is ignored.
  static const screenshotMinChars = 20;

  /// R-I4 gate failed: a photo with at least this much text goes to the
  /// Inbox instead of being ignored.
  static const timeOnlyInboxMinChars = 15;

  /// R-F7 meme: short text is fewer words than this...
  static const memeMaxWords = 15;

  /// ...text cues only count in texts up to this many words (a lecture page
  /// may contain "me:" somewhere).
  static const memeCueMaxWords = 30;

  /// R-F7 "very large font": tallest OCR block / image height at least this.
  static const memeLargeFontRatio = 0.12;
  static const memeCues = <String>['WHEN THE', 'ME:', 'POV', 'NOBODY:'];

  /// R-F6 chat UI cues. Strong cues alone mark a chat screenshot; weak cues
  /// need two; `chatTimestampMin` AM/PM timestamps also do.
  static const chatStrongCues = <String>[
    'TYPE A MESSAGE',
    'LAST SEEN',
    'FORWARDED',
  ];
  static const chatWeakCues = <String>['ONLINE', 'TYPING', 'DELIVERED'];
  static const chatTimestampMin = 3;

  /// R-F8 social-app cues.
  static const socialCues = <String>[
    'FOLLOW',
    'FOLLOWERS',
    'SUBSCRIBE',
    'LIKES',
    'VIEWS',
  ];

  /// Academic keyword set (used across F, H, J), exactly as in the spec.
  /// Matched case-insensitively on word boundaries.
  static const academicKeywords = <String>[
    'module', 'unit', 'syllabus', 'course', 'objective', 'outcome',
    'text book', 'reference', 'CAT', 'FAT', 'DA', 'digital assignment',
    'quiz', 'assignment', 'lab', 'experiment', 'record', 'viva',
    'presentation', 'ppt', 'review', 'project', 'rubric', 'marks',
    'weightage', 'deadline', 'due', 'submit', 'submission', 'exam', 'test',
    'important', 'imp', 'question', 'define', 'explain', 'derive', 'prove',
    'theorem', 'algorithm', 'diagram', 'example', 'slot', 'venue',
    'faculty', 'prof', 'sir', "ma'am", //
  ];

  /// Course-title words shorter than this are not keywords (R-F, R-H5).
  static const titleWordMinLen = 4;

  /// R-F9 (new 2026-12-16): academic evidence needs this many distinct
  /// keywords of the spec set (or 1 keyword + 1 specific title word, a
  /// course code of the timetable, a full title phrase, or R-J1..R-J5).
  static const evidenceMinKeywords = 2;

  /// R-F10: registration cues (FFCS, registered, slot, venue, faculty,
  /// credits, course code/title...) needed to call a page a registration or
  /// timetable screenshot.
  static const registrationMinCues = 3;

  /// R-H5 amended 2026-12-16: title tokens too common to identify a course
  /// (lower-case). A token in >= 2 of the user's titles is generic too.
  static const genericTitleWords = <String>{
    'data', 'information', 'application', 'applications', 'advanced',
    'network', 'networks', 'security', 'testing', 'test', 'coding', 'code',
    'engineering', 'software', 'systems', 'system', 'analysis', 'design',
    'basics', 'introduction', 'management', 'computer', 'programming', 'web',
    'lab', 'laboratory', 'theory', 'competitive', 'principles',
    'fundamentals', //
  };

  /// R-H5 s_title of generic tokens that form an adjacent phrase in the text
  /// (e.g. "network security"): this many distinct tokens, this value.
  static const genericPhraseMinTokens = 2;
  static const genericPhraseScore = 0.5;

  /// R-H5 one specific token found scores at least this.
  static const specificTitleMinScore = 0.6;

  /// R-I10 theory/lab pair: best must reach this (= [autoScore]).
  static const pairMinScore = 3.0;

  /// R-H5 title words that say nothing about the subject.
  static const titleStopwords = <String>{
    'AND', 'OF', 'THE', 'SYSTEMS', 'ANALYSIS', 'LAB', 'WITH', 'FOR', 'TO',
    'IN', 'ON', 'AN', 'A', //
  };

  // ---- R-D2 class-presence gate (M3b) ------------------------------------
  /// R-D2.1 visual types that count as study material for the gate (a phone
  /// "screen" does not: it is not a class photo).
  static const presenceVisualTypes = {
    'board',
    'slide',
    'paper_notes',
    'document',
  };

  /// R-D2.2 personal labels dominate when their weighted score reaches this
  /// and beats the study score (and the text is below [studyMinChars]).
  static const personalMinScore = 0.5;

  /// R-D2.5 day-level: at least this many camera photos in class windows,
  /// none passing R-D2.1, and at least this many hitting R-D2.2.
  static const absentMinWindowPhotos = 3;
  static const absentMinPersonal = 2;

  /// R-D2.8 photos passing R-D2.1 in one class window confirm the lecture.
  static const clusterMinPhotos = 2;

  // ---- R-H class scoring (M3b) -------------------------------------------
  /// R-H11 weights (start values, tune on evals).
  static const wClassId = 6.0;
  static const wCode = 3.0;
  static const wSlot = 0.8;
  static const wFaculty = 1.5;
  static const wTitle = 1.2;
  static const wTime = 2.5;
  static const wBm25 = 2.0; // v14: replaces the TF-IDF keyword weight
  static const wPhrase = 1.0;
  static const wNeighbor = 1.0;
  static const wRecentUser = 1.5;

  /// R-H2 base code (BCSE301) found but the suffix differs.
  static const baseCodeScore = 0.5;

  /// R-H4 a faculty name shared by 2+ of the user's courses counts this much.
  static const sharedFacultyScore = 0.5;

  /// R-H3 slot token found in the text.
  static const slotScore = 0.6;

  /// R-H4 faculty tokens: min length, max edit distance, ignored titles.
  static const facultyMinTokenLen = 4;
  static const facultyMaxEdits = 1;
  static const facultyTitles = {'DR', 'PROF', 'MR', 'MS', 'MRS'};

  /// R-H7 keyword profile counts fully with this many items.
  static const profileFullItems = 5;

  /// R-H7 / R-M2 only auto items at least this confident (and all user
  /// items) feed a class keyword profile. Terms kept per class.
  static const profileMinConfidence = 0.8;
  static const profileMaxTerms = 300;
  static const keywordMinLen = 3;

  /// R-H8 / R-H10 neighbour windows (minutes) and scores.
  static const neighborNearMin = 20;
  static const neighborFarMin = 60;
  static const neighborFarScore = 0.5;

  // ---- R-I decision (M3b) ------------------------------------------------
  /// R-I3 auto: best >= [autoScore] and best - second >= [autoMargin].
  static const autoScore = 3.0;
  static const autoMargin = 1.0;

  /// R-I5 inbox with suggestion when best >= this; R-I6 below it.
  static const suggestScore = 1.5;

  /// R-I5 the second one-tap suggestion needs at least this score.
  static const secondSuggestMin = 1.0;

  /// R-I2 course codes of this many different user classes = General.
  static const generalMinClasses = 3;

  /// R-I3 on a camera photo needs this much score from content signals
  /// (time/neighbour alone is a time-only decision: R-I4 + gate).
  static const contentSignalMin = 0.5;

  /// assign_confidence = sigmoid(best - [confidenceCenter]).
  static const confidenceCenter = 3.0;

  // ---- R-J doc type (M3b) ------------------------------------------------
  /// R-J7 slide: typed text confidence, and the short title line.
  static const slideMinOcrConf = 0.8;
  static const slideTitleMaxWords = 8;

  /// R-J8 board / R-J9 notes: low OCR confidence.
  static const lowOcrConf = 0.6;

  // ---- R-D3 v1.5 label -> visual type table --------------------------------
  /// Source: the ML Kit *base model* label map
  /// (https://developers.google.com/ml-kit/vision/image-labeling/label-map,
  /// ~440 labels). Every key below is an exact label of that list (a test
  /// checks against test/fixtures/mlkit_base_labels.txt). Keys are lower-case.
  /// Value = (group, weight): the weight scales the label confidence because
  /// some labels are only weak evidence (a "Person" appears in class photos
  /// too). Study groups feed R-D2.1, personal groups R-D2.2.
  static const studyGroups = {
    'board',
    'slide',
    'paper_notes',
    'document',
    'screen',
  };

  static const labelHints = <String, (String, double)>{
    // board
    'whiteboard': ('board', 1.0),
    'blackboard': ('board', 1.0),
    'class': ('board', 0.3),
    // slide / projector
    'presentation': ('slide', 1.0),
    'television': ('slide', 0.5),
    // paper notes
    'paper': ('paper_notes', 0.8),
    // printed documents
    'poster': ('document', 0.6),
    'newspaper': ('document', 0.6),
    'news': ('document', 0.4),
    'passport': ('document', 0.3),
    // phone / computer screens (screenshots, photos of a monitor)
    'screenshot': ('screen', 1.0),
    'web page': ('screen', 1.0),
    'computer': ('screen', 0.6),
    'icon': ('screen', 0.4),
    'mobile phone': ('screen', 0.4),
    // personal: people (weak: classmates appear in class photos)
    'selfie': ('person', 1.0),
    'person': ('person', 0.6),
    'smile': ('person', 0.7),
    'laugh': ('person', 0.7),
    'dude': ('person', 0.6),
    'beard': ('person', 0.6),
    'moustache': ('person', 0.6),
    'hair': ('person', 0.5),
    'crowd': ('person', 0.5),
    'fun': ('person', 0.5),
    // food
    'food': ('food', 1.0),
    'fast food': ('food', 1.0),
    'cuisine': ('food', 1.0),
    'meal': ('food', 1.0),
    'lunch': ('food', 1.0),
    'supper': ('food', 1.0),
    'eating': ('food', 0.8),
    'pizza': ('food', 1.0),
    'cake': ('food', 1.0),
    'coffee': ('food', 0.8),
    'juice': ('food', 0.8),
    'cappuccino': ('food', 0.8),
    'fruit': ('food', 0.9),
    'vegetable': ('food', 0.9),
    'bread': ('food', 0.9),
    'cheeseburger': ('food', 1.0),
    'hot dog': ('food', 1.0),
    'sushi': ('food', 1.0),
    'cookie': ('food', 0.9),
    // pets / animals
    'pet': ('pet', 1.0),
    'dog': ('pet', 1.0),
    'cat': ('pet', 1.0),
    'bird': ('pet', 0.9),
    'horse': ('pet', 0.9),
    'insect': ('pet', 0.8),
    'butterfly': ('pet', 0.8),
    // scenery
    'sky': ('scenery', 0.9),
    'sunset': ('scenery', 1.0),
    'beach': ('scenery', 1.0),
    'mountain': ('scenery', 1.0),
    'lake': ('scenery', 1.0),
    'river': ('scenery', 1.0),
    'forest': ('scenery', 1.0),
    'garden': ('scenery', 0.9),
    'flower': ('scenery', 0.9),
    'plant': ('scenery', 0.7),
    'field': ('scenery', 0.8),
    'park': ('scenery', 0.8),
    'waterfall': ('scenery', 1.0),
    'rainbow': ('scenery', 1.0),
    // vehicles
    'car': ('vehicle', 1.0),
    'vehicle': ('vehicle', 1.0),
    'motorcycle': ('vehicle', 1.0),
    'bus': ('vehicle', 1.0),
    'train': ('vehicle', 1.0),
    'van': ('vehicle', 1.0),
    'bicycle': ('vehicle', 0.9),
    'airplane': ('vehicle', 1.0),
    'road': ('vehicle', 0.6),
    // party / events
    'party': ('party', 1.0),
    'event': ('party', 0.5),
    'concert': ('party', 1.0),
    'nightclub': ('party', 1.0),
    'dance': ('party', 0.9),
    'fireworks': ('party', 1.0),
    'balloon': ('party', 0.8),
    'carnival': ('party', 1.0),
    'prom': ('party', 1.0),
    'graduation': ('party', 0.8),
  };
}
