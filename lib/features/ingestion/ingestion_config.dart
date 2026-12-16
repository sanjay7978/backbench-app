// Every tunable threshold of the sorting pipeline, in one place.
// Spec: docs/SORTING_RULES.md. Each value cites its rule ID so eval results
// can be traced back to a single line here. Pure Dart, no Flutter imports.

abstract final class IngestionConfig {
  /// Bump when any rule changes: rows with an older `pipeline_version` are
  /// re-scored on the next scan (section N). v3 = M2.5a rules, v4 = M2.5b
  /// two-phase scanner (excluded/duplicate rows, assign_debug), v5 = M3a
  /// content reading (phase 3: OCR, labels, faces). Replaces the
  /// old `kSortingRulesVersion` (which was 2).
  static const pipelineVersion = 5;

  /// R-I4: a time-only match may be filed automatically only when the
  /// class-presence gate (R-D2.1, needs OCR + image labels) passes. That
  /// gate arrives in M3, so until then time matches go to the Inbox with a
  /// suggestion.
  static const autoFileByTimeOnly = false;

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

  /// A photo whose reading throws is retried on this many later scans, then
  /// left alone (tag `read_failed`) so a corrupt file cannot loop forever.
  static const contentMaxAttempts = 3;

  /// R-D2.1 study-material label confidence needed to count (used in M3b).
  static const visualMinConf = 0.5;

  /// ML Kit ImageLabeler confidence floor (R-D3 v1.5).
  static const labelerMinConf = 0.3;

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
