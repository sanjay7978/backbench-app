// The inputs of the sorting pipeline: one photo (SortItem) and everything
// else it needs (SortContext). Split from sorting_pipeline.dart so that
// evidence.dart and fusion.dart can use them without importing each other in
// a circle. sorting_pipeline.dart re-exports this file.

import '../content/content_analyzer.dart';
import '../rules/exclude_rules.dart';
import '../rules/source_rules.dart';
import '../rules/time_rules.dart';
import '../../timetable/domain/schedule.dart';
import 'academic_keywords.dart';
import 'class_scoring.dart';
import 'keyword_profile.dart';

/// One photo as the pipeline sees it.
class SortItem {
  const SortItem({
    required this.id,
    required this.takenAt,
    required this.source,
    this.ocrText,
    this.ocrConf,
    this.faceRatio = 0,
    this.labels = const [],
    this.width,
    this.height,
    this.tallestBlockRatio,
    this.tags = const [],
    this.keepInInbox = false,
    this.lockedClassId,
    this.locked = false,
    this.lockedByUser = false,
    this.blur,
    this.brightness,
  });

  final String id;
  final DateTime? takenAt;
  final IngestSource source;

  /// Raw OCR text; null = the photo has not been read.
  final String? ocrText;
  final double? ocrConf;
  final double faceRatio;
  final List<ImageLabelResult> labels;
  final int? width, height;
  final double? tallestBlockRatio;

  /// Tags the row already has (blurry, clock_suspect...).
  final List<String> tags;

  /// Section N: a photo whose class vanished in a timetable re-import goes
  /// to the Inbox rather than being ignored.
  final bool keepInInbox;

  /// R-00: a user-owned photo. It is only context (day stats, neighbours).
  final bool locked;
  final String? lockedClassId;
  final bool lockedByUser;

  /// Phase 2 quality numbers (Laplacian variance, mean luminance 0..255);
  /// null = not measured yet.
  final double? blur, brightness;
}

/// Everything the pipeline needs besides the photos.
class SortContext {
  SortContext({
    required this.classes,
    required this.slots,
    this.cancelled = const [],
    this.overrides = const [],
    this.profiles = const {},
    this.holidays = const [],
    DateTime? now,
  }) : keywords = AcademicKeywords.forTitles(
         [for (final c in classes) c.title],
         codes: {for (final c in classes) c.courseCode},
         classIds: {for (final c in classes) c.classId},
       ),
       model = KeywordModel.build(profiles, {
         for (final c in classes) c.classId: c.title,
       }),
       now = now ?? DateTime.now();

  final List<ClassInfo> classes;
  final List<ClassSlot> slots;
  final List<CancelledSession> cancelled;
  final List<SlotOverrideSpec> overrides;
  final Map<String, KeywordProfile> profiles;

  /// Academic-calendar holidays (IST dates). On these days the timetable
  /// prior is switched off; photos are still read and sorted by content.
  final List<DateRange> holidays;
  final DateTime now;
  final AcademicKeywords keywords;
  final KeywordModel model;

  Set<String> get userCodes => {for (final c in classes) c.courseCode};
  Set<String> get classIds => {for (final c in classes) c.classId};
}
