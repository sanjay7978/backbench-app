// Every tunable threshold of the sorting pipeline, in one place.
// Spec: docs/SORTING_RULES.md. Each value cites its rule ID so eval results
// can be traced back to a single line here. Pure Dart, no Flutter imports.

abstract final class IngestionConfig {
  /// Bump when any rule changes: rows with an older `pipeline_version` are
  /// re-scored on the next scan (section N). v3 = M2.5a rules, v4 = M2.5b
  /// two-phase scanner (excluded/duplicate rows, assign_debug). Replaces the
  /// old `kSortingRulesVersion` (which was 2).
  static const pipelineVersion = 4;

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
}
