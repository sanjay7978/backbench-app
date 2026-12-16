import 'package:drift/drift.dart';

import 'converters.dart';
import 'enums.dart';

// drift generates a row class from each table: Semesters -> Semester (drift
// singularises). Names that would clash are overridden with @DataClassName.

class Semesters extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  DateTimeColumn get importedAt => dateTime()();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  TextColumn get rawPaste => text().nullable()();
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
}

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
  RealColumn get assignConfidence => real().nullable()();
  TextColumn get assignSource => textEnum<AssignSource>().nullable()();
  TextColumn get status =>
      textEnum<MediaStatus>().withDefault(Constant(MediaStatus.inbox.name))();
  BoolColumn get userCorrected =>
      boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get lastSeenAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {assetId};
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
}
