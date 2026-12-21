import 'package:drift/drift.dart';

import 'converters.dart';
import '../../features/calendar/domain/calendar_day.dart' show DayKind;
import 'enums.dart';

// drift generates a row class from each table: Semesters -> Semester (drift
// singularises). Names that would clash are overridden with @DataClassName.

class Semesters extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  DateTimeColumn get importedAt => dateTime()();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  TextColumn get rawPaste => text().nullable()();
  // Date-only values (midnight); added in schema v2.
  DateTimeColumn get startDate => dateTime().nullable()();
  DateTimeColumn get endDate => dateTime().nullable()();
}

class Courses extends Table {
  IntColumn get semesterId =>
      integer().references(Semesters, #id, onDelete: KeyAction.cascade)();
  TextColumn get code => text()();
  TextColumn get title => text()();
  TextColumn get type => text().nullable()();

  @override
  Set<Column> get primaryKey => {semesterId, code};
}

@DataClassName('ClassSection')
class ClassSections extends Table {
  TextColumn get classId => text()();
  IntColumn get semesterId =>
      integer().references(Semesters, #id, onDelete: KeyAction.cascade)();
  TextColumn get courseCode => text()();
  TextColumn get slots => text().map(const StringListConverter())();
  TextColumn get venue => text().nullable()();
  TextColumn get faculty => text().nullable()();
  TextColumn get school => text().nullable()();

  @override
  Set<Column> get primaryKey => {classId};
}

@DataClassName('SessionRow')
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get semesterId =>
      integer().references(Semesters, #id, onDelete: KeyAction.cascade)();
  TextColumn get classId => text().nullable().references(
    ClassSections,
    #classId,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get courseCode => text()();
  IntColumn get weekday => integer()(); // 1 = Mon .. 7 = Sun
  IntColumn get startMin => integer()(); // minutes since midnight
  IntColumn get endMin => integer()();
  TextColumn get slot => text()();
  TextColumn get kind => text()(); // TH / LO / SS / ELA / ...
  TextColumn get venue => text().nullable()();
}

class Periods extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get semesterId =>
      integer().references(Semesters, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<PeriodKind>()();
  TextColumn get name => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();

  /// 'academic' or 'personal' (R-D2.7); added in schema v3.
  TextColumn get scope => textEnum<PeriodScope>().withDefault(
    Constant(PeriodScope.academic.name),
  )();

  /// 'calendar' when derived from an imported academic calendar; null =
  /// entered by hand. Added in schema v6.
  TextColumn get origin => text().nullable()();
}

/// One row per day of an imported academic calendar PDF. Added in schema v6.
class AcademicDays extends Table {
  IntColumn get semesterId =>
      integer().references(Semesters, #id, onDelete: KeyAction.cascade)();

  /// Date-only (midnight), like `periods`.
  DateTimeColumn get date => dateTime()();
  TextColumn get kind => textEnum<DayKind>()();
  TextColumn get label => text().nullable()();

  /// CAT1 / CAT2 / FAT on exam days.
  TextColumn get examName => text().nullable()();

  @override
  Set<Column> get primaryKey => {semesterId, date};
}

/// One row per photo with every pipeline stage's outputs (docs/pipeline.md,
/// "PhotoEvidence"). Added in schema v7. `media_items.status` stays the
/// app-facing state; `bucket` here is what the fusion step decided.
@DataClassName('PhotoEvidenceRow')
class PhotoEvidence extends Table {
  TextColumn get assetId =>
      text().references(MediaItems, #assetId, onDelete: KeyAction.cascade)();

  // meta
  IntColumn get pipelineVersion => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  // S1 provenance and time trust
  TextColumn get source => text().nullable()();
  RealColumn get tau => real().nullable()();
  BoolColumn get onHoliday => boolean().nullable()();

  // S2 timetable prior
  RealColumn get inSlot => real().nullable()();
  TextColumn get slotClassId => text().nullable()();

  /// JSON `[{classId, score, zone}]`.
  TextColumn get slotCandidates => text().nullable()();

  // S3 scene (ML Kit image labels for now)
  RealColumn get sceneAcademic => real().nullable()();
  RealColumn get scenePersonal => real().nullable()();
  TextColumn get visualType => text().nullable()();

  // S4 quality
  RealColumn get blur => real().nullable()();
  RealColumn get brightness => real().nullable()();

  // S5 reading
  IntColumn get ocrChars => integer().nullable()();
  IntColumn get ocrLines => integer().nullable()();
  RealColumn get ocrConf => real().nullable()();
  RealColumn get faceRatio => real().nullable()();
  RealColumn get selfie => real().nullable()();

  // S7 text evidence
  IntColumn get academicKwHits => integer().nullable()();
  IntColumn get specificTitleHits => integer().nullable()();
  IntColumn get userCodeHits => integer().nullable()();
  IntColumn get foreignCodeHits => integer().nullable()();
  BoolColumn get classIdHit => boolean().nullable()();
  BoolColumn get chatCue => boolean().nullable()();
  BoolColumn get memeCue => boolean().nullable()();
  BoolColumn get socialCue => boolean().nullable()();
  BoolColumn get registrationCue => boolean().nullable()();

  // S8 presence
  BoolColumn get dayLikelyAbsent => boolean().nullable()();
  BoolColumn get clusterConfirmed => boolean().nullable()();
  TextColumn get sessionKey => text().nullable()();

  // S8 result
  RealColumn get pStudy => real().nullable()();

  /// JSON `[{classId, score, p}]`, top 5 plus `other_study`.
  TextColumn get courseProbs => text().nullable()();
  TextColumn get topClassId => text().nullable()();
  RealColumn get topP => real().nullable()();
  TextColumn get secondClassId => text().nullable()();

  /// auto, review_course, review_keep, ignore, general, excluded, duplicate.
  TextColumn get bucket => text().nullable()();

  /// JSON of every feature value fed to the two models.
  TextColumn get features => text().nullable()();

  @override
  Set<Column> get primaryKey => {assetId};
}

@TableIndex(name: 'media_items_status', columns: {#status})
@TableIndex(name: 'media_items_class_taken', columns: {#classId, #takenAt})
class MediaItems extends Table {
  /// Gallery asset id (we never copy the photo).
  TextColumn get assetId => text()();
  DateTimeColumn get takenAt => dateTime().nullable()();
  TextColumn get source => textEnum<MediaSource>()();
  TextColumn get relativePath => text().nullable()();
  BoolColumn get isScreenshot => boolean().withDefault(const Constant(false))();
  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();
  RealColumn get blurScore => real().nullable()();
  TextColumn get phash => text().nullable()();
  BoolColumn get isLecture => boolean().nullable()();
  RealColumn get lectureConf => real().nullable()();
  TextColumn get ocrText => text().nullable()();
  TextColumn get docType => textEnum<DocType>().nullable()();
  TextColumn get classId => text().nullable().references(
    ClassSections,
    #classId,
    onDelete: KeyAction.setNull,
  )();

  /// Class we think this inbox item belongs to (shown as a chip).
  TextColumn get suggestedClassId => text().nullable().references(
    ClassSections,
    #classId,
    onDelete: KeyAction.setNull,
  )();
  RealColumn get assignConfidence => real().nullable()();
  TextColumn get assignSource => textEnum<AssignSource>().nullable()();
  TextColumn get status =>
      textEnum<MediaStatus>().withDefault(Constant(MediaStatus.inbox.name))();
  BoolColumn get userCorrected =>
      boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get lastSeenAt => dateTime().nullable()();

  // ---- Added in schema v3 (SORTING_RULES.md, M2.5) ----

  /// Gallery modified time (UTC), for R-C7 "skip unchanged".
  DateTimeColumn get modifiedAt => dateTime().nullable()();

  /// Pipeline version that produced this row (section N re-runs).
  IntColumn get pipelineVersion => integer().withDefault(const Constant(0))();

  /// JSON of every signal behind the decision (R-Q "Why is this here?").
  TextColumn get assignDebug => text().nullable()();

  /// JSON list of flags: blurry, clock_suspect, exclude reason...
  TextColumn get tags => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();
  TextColumn get visualType => text().nullable()();
  RealColumn get visualConf => real().nullable()();
  RealColumn get ocrConf => real().nullable()();

  /// The better copy this item duplicates (R-E4/R-E5).
  TextColumn get duplicateOf => text().nullable().references(
    MediaItems,
    #assetId,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get secondSuggestedClassId => text().nullable().references(
    ClassSections,
    #classId,
    onDelete: KeyAction.setNull,
  )();

  /// Exam portion tag (CAT1 / CAT2 / FAT), section K.
  TextColumn get portion => text().nullable()();

  // ---- Added in schema v4 (M3a: OCR + image content) ----

  /// JSON list of OCR blocks: [{t, c?, l, tp, r, b}] (R-G1).
  TextColumn get ocrBlocks => text().nullable()();

  /// JSON list of image labels: [{label, conf}] (R-D3 v1.5).
  TextColumn get labels => text().nullable()();

  /// Largest face area / image area (R-D2.2 personal-photo hint).
  RealColumn get faceRatio => real().nullable()();

  /// R-G2 normalised copy of [ocrText] used for matching.
  TextColumn get textNorm => text().nullable()();

  @override
  Set<Column> get primaryKey => {assetId};
}

/// Extra classes an item belongs to (R-I2), e.g. a shared exam timetable.
class MediaLinks extends Table {
  TextColumn get assetId =>
      text().references(MediaItems, #assetId, onDelete: KeyAction.cascade)();
  TextColumn get classId =>
      text().references(ClassSections, #classId, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {assetId, classId};
}

/// Learned "this weekday+start is really that class" overrides (R-M3).
class SlotOverrides extends Table {
  IntColumn get semesterId =>
      integer().references(Semesters, #id, onDelete: KeyAction.cascade)();
  IntColumn get weekday => integer()(); // 1 = Mon .. 7 = Sun
  IntColumn get startMin => integer()();
  TextColumn get classId =>
      text().references(ClassSections, #classId, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {semesterId, weekday, startMin};
}

/// One-off changes to the timetable, e.g. "cancelled today" (R-D2.6).
class SessionExceptions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The IST calendar day (stored as midnight, date part only).
  DateTimeColumn get date => dateTime()();
  TextColumn get classId =>
      text().references(ClassSections, #classId, onDelete: KeyAction.cascade)();
  TextColumn get kind => text().withDefault(const Constant('cancelled'))();
}

class Deadlines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get classId => text().nullable().references(
    ClassSections,
    #classId,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get kind => textEnum<DeadlineKind>()();
  TextColumn get title => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get dueAt => dateTime()();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();
  TextColumn get source => textEnum<DeadlineSource>()();
  TextColumn get sourceMediaId => text().nullable().references(
    MediaItems,
    #assetId,
    onDelete: KeyAction.setNull,
  )();
  // Minutes before dueAt at which to remind, e.g. [720, 0].
  TextColumn get reminders =>
      text().map(const IntListConverter()).withDefault(const Constant('[]'))();
  TextColumn get notificationIds =>
      text().map(const IntListConverter()).withDefault(const Constant('[]'))();
  TextColumn get calendarEventId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  /// True when only the day matters (a quiz "on 18 Nov"); dueAt is then
  /// midnight of that day. Added in schema v5.
  BoolColumn get allDay => boolean().withDefault(const Constant(true))();

  /// Set on every edit; null until then. Added in schema v5.
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

/// Extra source images of a deadline (R-L7: a duplicate suggestion links its
/// photo here instead of creating a second deadline). Added in schema v5.
class DeadlineMedia extends Table {
  IntColumn get deadlineId =>
      integer().references(Deadlines, #id, onDelete: KeyAction.cascade)();
  TextColumn get assetId =>
      text().references(MediaItems, #assetId, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {deadlineId, assetId};
}

/// Suggestions the user dismissed (R-L6): same photo + same date + same kind
/// is never suggested again. Added in schema v5.
class DismissedSuggestions extends Table {
  TextColumn get assetId =>
      text().references(MediaItems, #assetId, onDelete: KeyAction.cascade)();

  /// 'YYYY-MM-DD'
  TextColumn get date => text()();

  /// DeadlineKind name.
  TextColumn get kind => text()();

  @override
  Set<Column> get primaryKey => {assetId, date, kind};
}

/// Small key/value store for app state (consent version, last scan time...).
class AppKv extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Log of every assignment (scan or user), used for evals and priors.
class AssignmentEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get assetId => text()();
  TextColumn get fromClassId => text().nullable()();
  TextColumn get toClassId => text().nullable()();
  TextColumn get source => textEnum<AssignSource>()();
  RealColumn get confidence => real().nullable()();
  DateTimeColumn get at => dateTime()();

  /// JSON of the signal vector (R-M1); rows with source=user are the
  /// corrections dataset. Added in schema v3.
  TextColumn get signalsJson => text().nullable()();
}

/// Per-class keyword profile (R-H7, R-M2); filled in M3b.
class ClassKeywords extends Table {
  TextColumn get classId =>
      text().references(ClassSections, #classId, onDelete: KeyAction.cascade)();
  TextColumn get term => text()();
  RealColumn get weight => real()();
  IntColumn get nItems => integer()();

  @override
  Set<Column> get primaryKey => {classId, term};
}

/// One row per class of the semester: what the sorter knows about the course
/// besides its timetable row (schema v8). Rebuilt on every timetable import;
/// the syllabus part survives a re-import of the same course code.
class CourseProfiles extends Table {
  TextColumn get classId =>
      text().references(ClassSections, #classId, onDelete: KeyAction.cascade)();
  TextColumn get courseCode => text()();
  TextColumn get title => text()();

  /// 'theory', 'lab', 'soft_skill' or 'other' (from the course type).
  TextColumn get component => text()();
  TextColumn get faculty => text().nullable()();
  TextColumn get venue => text().nullable()();

  /// The faculty teaches 2+ of the user's courses (a name then narrows less).
  BoolColumn get facultyShared =>
      boolean().withDefault(const Constant(false))();

  /// The pasted syllabus text, kept so it can be re-parsed later.
  TextColumn get syllabusRaw => text().nullable()();

  /// JSON `[{n, title, topics: [phrase...]}]`; a lab's experiments are the
  /// topics of one module "Experiments".
  TextColumn get modules => text().withDefault(const Constant('[]'))();

  /// JSON `{term: weight}`, at most 60 terms, copied from `class_keywords`.
  TextColumn get learnedTerms => text().withDefault(const Constant('{}'))();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {classId};
}
