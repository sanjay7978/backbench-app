// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SemestersTable extends Semesters
    with TableInfo<$SemestersTable, Semester> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SemestersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _rawPasteMeta = const VerificationMeta(
    'rawPaste',
  );
  @override
  late final GeneratedColumn<String> rawPaste = GeneratedColumn<String>(
    'raw_paste',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    importedAt,
    isActive,
    rawPaste,
    startDate,
    endDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'semesters';
  @override
  VerificationContext validateIntegrity(
    Insertable<Semester> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('raw_paste')) {
      context.handle(
        _rawPasteMeta,
        rawPaste.isAcceptableOrUnknown(data['raw_paste']!, _rawPasteMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Semester map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Semester(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_at'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      rawPaste: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_paste'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      ),
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
    );
  }

  @override
  $SemestersTable createAlias(String alias) {
    return $SemestersTable(attachedDatabase, alias);
  }
}

class Semester extends DataClass implements Insertable<Semester> {
  final int id;
  final String name;
  final DateTime importedAt;
  final bool isActive;
  final String? rawPaste;
  final DateTime? startDate;
  final DateTime? endDate;
  const Semester({
    required this.id,
    required this.name,
    required this.importedAt,
    required this.isActive,
    this.rawPaste,
    this.startDate,
    this.endDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['imported_at'] = Variable<DateTime>(importedAt);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || rawPaste != null) {
      map['raw_paste'] = Variable<String>(rawPaste);
    }
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<DateTime>(startDate);
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    return map;
  }

  SemestersCompanion toCompanion(bool nullToAbsent) {
    return SemestersCompanion(
      id: Value(id),
      name: Value(name),
      importedAt: Value(importedAt),
      isActive: Value(isActive),
      rawPaste: rawPaste == null && nullToAbsent
          ? const Value.absent()
          : Value(rawPaste),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
    );
  }

  factory Semester.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Semester(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      rawPaste: serializer.fromJson<String?>(json['rawPaste']),
      startDate: serializer.fromJson<DateTime?>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'importedAt': serializer.toJson<DateTime>(importedAt),
      'isActive': serializer.toJson<bool>(isActive),
      'rawPaste': serializer.toJson<String?>(rawPaste),
      'startDate': serializer.toJson<DateTime?>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
    };
  }

  Semester copyWith({
    int? id,
    String? name,
    DateTime? importedAt,
    bool? isActive,
    Value<String?> rawPaste = const Value.absent(),
    Value<DateTime?> startDate = const Value.absent(),
    Value<DateTime?> endDate = const Value.absent(),
  }) => Semester(
    id: id ?? this.id,
    name: name ?? this.name,
    importedAt: importedAt ?? this.importedAt,
    isActive: isActive ?? this.isActive,
    rawPaste: rawPaste.present ? rawPaste.value : this.rawPaste,
    startDate: startDate.present ? startDate.value : this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
  );
  Semester copyWithCompanion(SemestersCompanion data) {
    return Semester(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      rawPaste: data.rawPaste.present ? data.rawPaste.value : this.rawPaste,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Semester(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('importedAt: $importedAt, ')
          ..write('isActive: $isActive, ')
          ..write('rawPaste: $rawPaste, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, importedAt, isActive, rawPaste, startDate, endDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Semester &&
          other.id == this.id &&
          other.name == this.name &&
          other.importedAt == this.importedAt &&
          other.isActive == this.isActive &&
          other.rawPaste == this.rawPaste &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate);
}

class SemestersCompanion extends UpdateCompanion<Semester> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> importedAt;
  final Value<bool> isActive;
  final Value<String?> rawPaste;
  final Value<DateTime?> startDate;
  final Value<DateTime?> endDate;
  const SemestersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rawPaste = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
  });
  SemestersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DateTime importedAt,
    this.isActive = const Value.absent(),
    this.rawPaste = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
  }) : name = Value(name),
       importedAt = Value(importedAt);
  static Insertable<Semester> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? importedAt,
    Expression<bool>? isActive,
    Expression<String>? rawPaste,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (importedAt != null) 'imported_at': importedAt,
      if (isActive != null) 'is_active': isActive,
      if (rawPaste != null) 'raw_paste': rawPaste,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
    });
  }

  SemestersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? importedAt,
    Value<bool>? isActive,
    Value<String?>? rawPaste,
    Value<DateTime?>? startDate,
    Value<DateTime?>? endDate,
  }) {
    return SemestersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      importedAt: importedAt ?? this.importedAt,
      isActive: isActive ?? this.isActive,
      rawPaste: rawPaste ?? this.rawPaste,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rawPaste.present) {
      map['raw_paste'] = Variable<String>(rawPaste.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SemestersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('importedAt: $importedAt, ')
          ..write('isActive: $isActive, ')
          ..write('rawPaste: $rawPaste, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }
}

class $CoursesTable extends Courses with TableInfo<$CoursesTable, Course> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CoursesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _semesterIdMeta = const VerificationMeta(
    'semesterId',
  );
  @override
  late final GeneratedColumn<int> semesterId = GeneratedColumn<int>(
    'semester_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES semesters (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [semesterId, code, title, type];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'courses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Course> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('semester_id')) {
      context.handle(
        _semesterIdMeta,
        semesterId.isAcceptableOrUnknown(data['semester_id']!, _semesterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_semesterIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {semesterId, code};
  @override
  Course map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Course(
      semesterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}semester_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      ),
    );
  }

  @override
  $CoursesTable createAlias(String alias) {
    return $CoursesTable(attachedDatabase, alias);
  }
}

class Course extends DataClass implements Insertable<Course> {
  final int semesterId;
  final String code;
  final String title;
  final String? type;
  const Course({
    required this.semesterId,
    required this.code,
    required this.title,
    this.type,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['semester_id'] = Variable<int>(semesterId);
    map['code'] = Variable<String>(code);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    return map;
  }

  CoursesCompanion toCompanion(bool nullToAbsent) {
    return CoursesCompanion(
      semesterId: Value(semesterId),
      code: Value(code),
      title: Value(title),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
    );
  }

  factory Course.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Course(
      semesterId: serializer.fromJson<int>(json['semesterId']),
      code: serializer.fromJson<String>(json['code']),
      title: serializer.fromJson<String>(json['title']),
      type: serializer.fromJson<String?>(json['type']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'semesterId': serializer.toJson<int>(semesterId),
      'code': serializer.toJson<String>(code),
      'title': serializer.toJson<String>(title),
      'type': serializer.toJson<String?>(type),
    };
  }

  Course copyWith({
    int? semesterId,
    String? code,
    String? title,
    Value<String?> type = const Value.absent(),
  }) => Course(
    semesterId: semesterId ?? this.semesterId,
    code: code ?? this.code,
    title: title ?? this.title,
    type: type.present ? type.value : this.type,
  );
  Course copyWithCompanion(CoursesCompanion data) {
    return Course(
      semesterId: data.semesterId.present
          ? data.semesterId.value
          : this.semesterId,
      code: data.code.present ? data.code.value : this.code,
      title: data.title.present ? data.title.value : this.title,
      type: data.type.present ? data.type.value : this.type,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Course(')
          ..write('semesterId: $semesterId, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('type: $type')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(semesterId, code, title, type);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Course &&
          other.semesterId == this.semesterId &&
          other.code == this.code &&
          other.title == this.title &&
          other.type == this.type);
}

class CoursesCompanion extends UpdateCompanion<Course> {
  final Value<int> semesterId;
  final Value<String> code;
  final Value<String> title;
  final Value<String?> type;
  final Value<int> rowid;
  const CoursesCompanion({
    this.semesterId = const Value.absent(),
    this.code = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CoursesCompanion.insert({
    required int semesterId,
    required String code,
    required String title,
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : semesterId = Value(semesterId),
       code = Value(code),
       title = Value(title);
  static Insertable<Course> custom({
    Expression<int>? semesterId,
    Expression<String>? code,
    Expression<String>? title,
    Expression<String>? type,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (semesterId != null) 'semester_id': semesterId,
      if (code != null) 'code': code,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CoursesCompanion copyWith({
    Value<int>? semesterId,
    Value<String>? code,
    Value<String>? title,
    Value<String?>? type,
    Value<int>? rowid,
  }) {
    return CoursesCompanion(
      semesterId: semesterId ?? this.semesterId,
      code: code ?? this.code,
      title: title ?? this.title,
      type: type ?? this.type,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (semesterId.present) {
      map['semester_id'] = Variable<int>(semesterId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CoursesCompanion(')
          ..write('semesterId: $semesterId, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClassSectionsTable extends ClassSections
    with TableInfo<$ClassSectionsTable, ClassSection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClassSectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _semesterIdMeta = const VerificationMeta(
    'semesterId',
  );
  @override
  late final GeneratedColumn<int> semesterId = GeneratedColumn<int>(
    'semester_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES semesters (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _courseCodeMeta = const VerificationMeta(
    'courseCode',
  );
  @override
  late final GeneratedColumn<String> courseCode = GeneratedColumn<String>(
    'course_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> slots =
      GeneratedColumn<String>(
        'slots',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($ClassSectionsTable.$converterslots);
  static const VerificationMeta _venueMeta = const VerificationMeta('venue');
  @override
  late final GeneratedColumn<String> venue = GeneratedColumn<String>(
    'venue',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _facultyMeta = const VerificationMeta(
    'faculty',
  );
  @override
  late final GeneratedColumn<String> faculty = GeneratedColumn<String>(
    'faculty',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _schoolMeta = const VerificationMeta('school');
  @override
  late final GeneratedColumn<String> school = GeneratedColumn<String>(
    'school',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    classId,
    semesterId,
    courseCode,
    slots,
    venue,
    faculty,
    school,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'class_sections';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClassSection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('semester_id')) {
      context.handle(
        _semesterIdMeta,
        semesterId.isAcceptableOrUnknown(data['semester_id']!, _semesterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_semesterIdMeta);
    }
    if (data.containsKey('course_code')) {
      context.handle(
        _courseCodeMeta,
        courseCode.isAcceptableOrUnknown(data['course_code']!, _courseCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_courseCodeMeta);
    }
    if (data.containsKey('venue')) {
      context.handle(
        _venueMeta,
        venue.isAcceptableOrUnknown(data['venue']!, _venueMeta),
      );
    }
    if (data.containsKey('faculty')) {
      context.handle(
        _facultyMeta,
        faculty.isAcceptableOrUnknown(data['faculty']!, _facultyMeta),
      );
    }
    if (data.containsKey('school')) {
      context.handle(
        _schoolMeta,
        school.isAcceptableOrUnknown(data['school']!, _schoolMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {classId};
  @override
  ClassSection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClassSection(
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      semesterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}semester_id'],
      )!,
      courseCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_code'],
      )!,
      slots: $ClassSectionsTable.$converterslots.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}slots'],
        )!,
      ),
      venue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}venue'],
      ),
      faculty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}faculty'],
      ),
      school: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}school'],
      ),
    );
  }

  @override
  $ClassSectionsTable createAlias(String alias) {
    return $ClassSectionsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterslots =
      const StringListConverter();
}

class ClassSection extends DataClass implements Insertable<ClassSection> {
  final String classId;
  final int semesterId;
  final String courseCode;
  final List<String> slots;
  final String? venue;
  final String? faculty;
  final String? school;
  const ClassSection({
    required this.classId,
    required this.semesterId,
    required this.courseCode,
    required this.slots,
    this.venue,
    this.faculty,
    this.school,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['class_id'] = Variable<String>(classId);
    map['semester_id'] = Variable<int>(semesterId);
    map['course_code'] = Variable<String>(courseCode);
    {
      map['slots'] = Variable<String>(
        $ClassSectionsTable.$converterslots.toSql(slots),
      );
    }
    if (!nullToAbsent || venue != null) {
      map['venue'] = Variable<String>(venue);
    }
    if (!nullToAbsent || faculty != null) {
      map['faculty'] = Variable<String>(faculty);
    }
    if (!nullToAbsent || school != null) {
      map['school'] = Variable<String>(school);
    }
    return map;
  }

  ClassSectionsCompanion toCompanion(bool nullToAbsent) {
    return ClassSectionsCompanion(
      classId: Value(classId),
      semesterId: Value(semesterId),
      courseCode: Value(courseCode),
      slots: Value(slots),
      venue: venue == null && nullToAbsent
          ? const Value.absent()
          : Value(venue),
      faculty: faculty == null && nullToAbsent
          ? const Value.absent()
          : Value(faculty),
      school: school == null && nullToAbsent
          ? const Value.absent()
          : Value(school),
    );
  }

  factory ClassSection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClassSection(
      classId: serializer.fromJson<String>(json['classId']),
      semesterId: serializer.fromJson<int>(json['semesterId']),
      courseCode: serializer.fromJson<String>(json['courseCode']),
      slots: serializer.fromJson<List<String>>(json['slots']),
      venue: serializer.fromJson<String?>(json['venue']),
      faculty: serializer.fromJson<String?>(json['faculty']),
      school: serializer.fromJson<String?>(json['school']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'classId': serializer.toJson<String>(classId),
      'semesterId': serializer.toJson<int>(semesterId),
      'courseCode': serializer.toJson<String>(courseCode),
      'slots': serializer.toJson<List<String>>(slots),
      'venue': serializer.toJson<String?>(venue),
      'faculty': serializer.toJson<String?>(faculty),
      'school': serializer.toJson<String?>(school),
    };
  }

  ClassSection copyWith({
    String? classId,
    int? semesterId,
    String? courseCode,
    List<String>? slots,
    Value<String?> venue = const Value.absent(),
    Value<String?> faculty = const Value.absent(),
    Value<String?> school = const Value.absent(),
  }) => ClassSection(
    classId: classId ?? this.classId,
    semesterId: semesterId ?? this.semesterId,
    courseCode: courseCode ?? this.courseCode,
    slots: slots ?? this.slots,
    venue: venue.present ? venue.value : this.venue,
    faculty: faculty.present ? faculty.value : this.faculty,
    school: school.present ? school.value : this.school,
  );
  ClassSection copyWithCompanion(ClassSectionsCompanion data) {
    return ClassSection(
      classId: data.classId.present ? data.classId.value : this.classId,
      semesterId: data.semesterId.present
          ? data.semesterId.value
          : this.semesterId,
      courseCode: data.courseCode.present
          ? data.courseCode.value
          : this.courseCode,
      slots: data.slots.present ? data.slots.value : this.slots,
      venue: data.venue.present ? data.venue.value : this.venue,
      faculty: data.faculty.present ? data.faculty.value : this.faculty,
      school: data.school.present ? data.school.value : this.school,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClassSection(')
          ..write('classId: $classId, ')
          ..write('semesterId: $semesterId, ')
          ..write('courseCode: $courseCode, ')
          ..write('slots: $slots, ')
          ..write('venue: $venue, ')
          ..write('faculty: $faculty, ')
          ..write('school: $school')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    classId,
    semesterId,
    courseCode,
    slots,
    venue,
    faculty,
    school,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClassSection &&
          other.classId == this.classId &&
          other.semesterId == this.semesterId &&
          other.courseCode == this.courseCode &&
          other.slots == this.slots &&
          other.venue == this.venue &&
          other.faculty == this.faculty &&
          other.school == this.school);
}

class ClassSectionsCompanion extends UpdateCompanion<ClassSection> {
  final Value<String> classId;
  final Value<int> semesterId;
  final Value<String> courseCode;
  final Value<List<String>> slots;
  final Value<String?> venue;
  final Value<String?> faculty;
  final Value<String?> school;
  final Value<int> rowid;
  const ClassSectionsCompanion({
    this.classId = const Value.absent(),
    this.semesterId = const Value.absent(),
    this.courseCode = const Value.absent(),
    this.slots = const Value.absent(),
    this.venue = const Value.absent(),
    this.faculty = const Value.absent(),
    this.school = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClassSectionsCompanion.insert({
    required String classId,
    required int semesterId,
    required String courseCode,
    required List<String> slots,
    this.venue = const Value.absent(),
    this.faculty = const Value.absent(),
    this.school = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : classId = Value(classId),
       semesterId = Value(semesterId),
       courseCode = Value(courseCode),
       slots = Value(slots);
  static Insertable<ClassSection> custom({
    Expression<String>? classId,
    Expression<int>? semesterId,
    Expression<String>? courseCode,
    Expression<String>? slots,
    Expression<String>? venue,
    Expression<String>? faculty,
    Expression<String>? school,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (classId != null) 'class_id': classId,
      if (semesterId != null) 'semester_id': semesterId,
      if (courseCode != null) 'course_code': courseCode,
      if (slots != null) 'slots': slots,
      if (venue != null) 'venue': venue,
      if (faculty != null) 'faculty': faculty,
      if (school != null) 'school': school,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClassSectionsCompanion copyWith({
    Value<String>? classId,
    Value<int>? semesterId,
    Value<String>? courseCode,
    Value<List<String>>? slots,
    Value<String?>? venue,
    Value<String?>? faculty,
    Value<String?>? school,
    Value<int>? rowid,
  }) {
    return ClassSectionsCompanion(
      classId: classId ?? this.classId,
      semesterId: semesterId ?? this.semesterId,
      courseCode: courseCode ?? this.courseCode,
      slots: slots ?? this.slots,
      venue: venue ?? this.venue,
      faculty: faculty ?? this.faculty,
      school: school ?? this.school,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (semesterId.present) {
      map['semester_id'] = Variable<int>(semesterId.value);
    }
    if (courseCode.present) {
      map['course_code'] = Variable<String>(courseCode.value);
    }
    if (slots.present) {
      map['slots'] = Variable<String>(
        $ClassSectionsTable.$converterslots.toSql(slots.value),
      );
    }
    if (venue.present) {
      map['venue'] = Variable<String>(venue.value);
    }
    if (faculty.present) {
      map['faculty'] = Variable<String>(faculty.value);
    }
    if (school.present) {
      map['school'] = Variable<String>(school.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClassSectionsCompanion(')
          ..write('classId: $classId, ')
          ..write('semesterId: $semesterId, ')
          ..write('courseCode: $courseCode, ')
          ..write('slots: $slots, ')
          ..write('venue: $venue, ')
          ..write('faculty: $faculty, ')
          ..write('school: $school, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _semesterIdMeta = const VerificationMeta(
    'semesterId',
  );
  @override
  late final GeneratedColumn<int> semesterId = GeneratedColumn<int>(
    'semester_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES semesters (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES class_sections (class_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _courseCodeMeta = const VerificationMeta(
    'courseCode',
  );
  @override
  late final GeneratedColumn<String> courseCode = GeneratedColumn<String>(
    'course_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMinMeta = const VerificationMeta(
    'startMin',
  );
  @override
  late final GeneratedColumn<int> startMin = GeneratedColumn<int>(
    'start_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMinMeta = const VerificationMeta('endMin');
  @override
  late final GeneratedColumn<int> endMin = GeneratedColumn<int>(
    'end_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<String> slot = GeneratedColumn<String>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _venueMeta = const VerificationMeta('venue');
  @override
  late final GeneratedColumn<String> venue = GeneratedColumn<String>(
    'venue',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    semesterId,
    classId,
    courseCode,
    weekday,
    startMin,
    endMin,
    slot,
    kind,
    venue,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('semester_id')) {
      context.handle(
        _semesterIdMeta,
        semesterId.isAcceptableOrUnknown(data['semester_id']!, _semesterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_semesterIdMeta);
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    }
    if (data.containsKey('course_code')) {
      context.handle(
        _courseCodeMeta,
        courseCode.isAcceptableOrUnknown(data['course_code']!, _courseCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_courseCodeMeta);
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdayMeta);
    }
    if (data.containsKey('start_min')) {
      context.handle(
        _startMinMeta,
        startMin.isAcceptableOrUnknown(data['start_min']!, _startMinMeta),
      );
    } else if (isInserting) {
      context.missing(_startMinMeta);
    }
    if (data.containsKey('end_min')) {
      context.handle(
        _endMinMeta,
        endMin.isAcceptableOrUnknown(data['end_min']!, _endMinMeta),
      );
    } else if (isInserting) {
      context.missing(_endMinMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('venue')) {
      context.handle(
        _venueMeta,
        venue.isAcceptableOrUnknown(data['venue']!, _venueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      semesterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}semester_id'],
      )!,
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      ),
      courseCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_code'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      startMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_min'],
      )!,
      endMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_min'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      venue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}venue'],
      ),
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final int id;
  final int semesterId;
  final String? classId;
  final String courseCode;
  final int weekday;
  final int startMin;
  final int endMin;
  final String slot;
  final String kind;
  final String? venue;
  const SessionRow({
    required this.id,
    required this.semesterId,
    this.classId,
    required this.courseCode,
    required this.weekday,
    required this.startMin,
    required this.endMin,
    required this.slot,
    required this.kind,
    this.venue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['semester_id'] = Variable<int>(semesterId);
    if (!nullToAbsent || classId != null) {
      map['class_id'] = Variable<String>(classId);
    }
    map['course_code'] = Variable<String>(courseCode);
    map['weekday'] = Variable<int>(weekday);
    map['start_min'] = Variable<int>(startMin);
    map['end_min'] = Variable<int>(endMin);
    map['slot'] = Variable<String>(slot);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || venue != null) {
      map['venue'] = Variable<String>(venue);
    }
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      semesterId: Value(semesterId),
      classId: classId == null && nullToAbsent
          ? const Value.absent()
          : Value(classId),
      courseCode: Value(courseCode),
      weekday: Value(weekday),
      startMin: Value(startMin),
      endMin: Value(endMin),
      slot: Value(slot),
      kind: Value(kind),
      venue: venue == null && nullToAbsent
          ? const Value.absent()
          : Value(venue),
    );
  }

  factory SessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<int>(json['id']),
      semesterId: serializer.fromJson<int>(json['semesterId']),
      classId: serializer.fromJson<String?>(json['classId']),
      courseCode: serializer.fromJson<String>(json['courseCode']),
      weekday: serializer.fromJson<int>(json['weekday']),
      startMin: serializer.fromJson<int>(json['startMin']),
      endMin: serializer.fromJson<int>(json['endMin']),
      slot: serializer.fromJson<String>(json['slot']),
      kind: serializer.fromJson<String>(json['kind']),
      venue: serializer.fromJson<String?>(json['venue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'semesterId': serializer.toJson<int>(semesterId),
      'classId': serializer.toJson<String?>(classId),
      'courseCode': serializer.toJson<String>(courseCode),
      'weekday': serializer.toJson<int>(weekday),
      'startMin': serializer.toJson<int>(startMin),
      'endMin': serializer.toJson<int>(endMin),
      'slot': serializer.toJson<String>(slot),
      'kind': serializer.toJson<String>(kind),
      'venue': serializer.toJson<String?>(venue),
    };
  }

  SessionRow copyWith({
    int? id,
    int? semesterId,
    Value<String?> classId = const Value.absent(),
    String? courseCode,
    int? weekday,
    int? startMin,
    int? endMin,
    String? slot,
    String? kind,
    Value<String?> venue = const Value.absent(),
  }) => SessionRow(
    id: id ?? this.id,
    semesterId: semesterId ?? this.semesterId,
    classId: classId.present ? classId.value : this.classId,
    courseCode: courseCode ?? this.courseCode,
    weekday: weekday ?? this.weekday,
    startMin: startMin ?? this.startMin,
    endMin: endMin ?? this.endMin,
    slot: slot ?? this.slot,
    kind: kind ?? this.kind,
    venue: venue.present ? venue.value : this.venue,
  );
  SessionRow copyWithCompanion(SessionsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      semesterId: data.semesterId.present
          ? data.semesterId.value
          : this.semesterId,
      classId: data.classId.present ? data.classId.value : this.classId,
      courseCode: data.courseCode.present
          ? data.courseCode.value
          : this.courseCode,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      startMin: data.startMin.present ? data.startMin.value : this.startMin,
      endMin: data.endMin.present ? data.endMin.value : this.endMin,
      slot: data.slot.present ? data.slot.value : this.slot,
      kind: data.kind.present ? data.kind.value : this.kind,
      venue: data.venue.present ? data.venue.value : this.venue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('semesterId: $semesterId, ')
          ..write('classId: $classId, ')
          ..write('courseCode: $courseCode, ')
          ..write('weekday: $weekday, ')
          ..write('startMin: $startMin, ')
          ..write('endMin: $endMin, ')
          ..write('slot: $slot, ')
          ..write('kind: $kind, ')
          ..write('venue: $venue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    semesterId,
    classId,
    courseCode,
    weekday,
    startMin,
    endMin,
    slot,
    kind,
    venue,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.semesterId == this.semesterId &&
          other.classId == this.classId &&
          other.courseCode == this.courseCode &&
          other.weekday == this.weekday &&
          other.startMin == this.startMin &&
          other.endMin == this.endMin &&
          other.slot == this.slot &&
          other.kind == this.kind &&
          other.venue == this.venue);
}

class SessionsCompanion extends UpdateCompanion<SessionRow> {
  final Value<int> id;
  final Value<int> semesterId;
  final Value<String?> classId;
  final Value<String> courseCode;
  final Value<int> weekday;
  final Value<int> startMin;
  final Value<int> endMin;
  final Value<String> slot;
  final Value<String> kind;
  final Value<String?> venue;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.semesterId = const Value.absent(),
    this.classId = const Value.absent(),
    this.courseCode = const Value.absent(),
    this.weekday = const Value.absent(),
    this.startMin = const Value.absent(),
    this.endMin = const Value.absent(),
    this.slot = const Value.absent(),
    this.kind = const Value.absent(),
    this.venue = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    required int semesterId,
    this.classId = const Value.absent(),
    required String courseCode,
    required int weekday,
    required int startMin,
    required int endMin,
    required String slot,
    required String kind,
    this.venue = const Value.absent(),
  }) : semesterId = Value(semesterId),
       courseCode = Value(courseCode),
       weekday = Value(weekday),
       startMin = Value(startMin),
       endMin = Value(endMin),
       slot = Value(slot),
       kind = Value(kind);
  static Insertable<SessionRow> custom({
    Expression<int>? id,
    Expression<int>? semesterId,
    Expression<String>? classId,
    Expression<String>? courseCode,
    Expression<int>? weekday,
    Expression<int>? startMin,
    Expression<int>? endMin,
    Expression<String>? slot,
    Expression<String>? kind,
    Expression<String>? venue,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (semesterId != null) 'semester_id': semesterId,
      if (classId != null) 'class_id': classId,
      if (courseCode != null) 'course_code': courseCode,
      if (weekday != null) 'weekday': weekday,
      if (startMin != null) 'start_min': startMin,
      if (endMin != null) 'end_min': endMin,
      if (slot != null) 'slot': slot,
      if (kind != null) 'kind': kind,
      if (venue != null) 'venue': venue,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<int>? semesterId,
    Value<String?>? classId,
    Value<String>? courseCode,
    Value<int>? weekday,
    Value<int>? startMin,
    Value<int>? endMin,
    Value<String>? slot,
    Value<String>? kind,
    Value<String?>? venue,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      semesterId: semesterId ?? this.semesterId,
      classId: classId ?? this.classId,
      courseCode: courseCode ?? this.courseCode,
      weekday: weekday ?? this.weekday,
      startMin: startMin ?? this.startMin,
      endMin: endMin ?? this.endMin,
      slot: slot ?? this.slot,
      kind: kind ?? this.kind,
      venue: venue ?? this.venue,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (semesterId.present) {
      map['semester_id'] = Variable<int>(semesterId.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (courseCode.present) {
      map['course_code'] = Variable<String>(courseCode.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (startMin.present) {
      map['start_min'] = Variable<int>(startMin.value);
    }
    if (endMin.present) {
      map['end_min'] = Variable<int>(endMin.value);
    }
    if (slot.present) {
      map['slot'] = Variable<String>(slot.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (venue.present) {
      map['venue'] = Variable<String>(venue.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('semesterId: $semesterId, ')
          ..write('classId: $classId, ')
          ..write('courseCode: $courseCode, ')
          ..write('weekday: $weekday, ')
          ..write('startMin: $startMin, ')
          ..write('endMin: $endMin, ')
          ..write('slot: $slot, ')
          ..write('kind: $kind, ')
          ..write('venue: $venue')
          ..write(')'))
        .toString();
  }
}

class $PeriodsTable extends Periods with TableInfo<$PeriodsTable, Period> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeriodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _semesterIdMeta = const VerificationMeta(
    'semesterId',
  );
  @override
  late final GeneratedColumn<int> semesterId = GeneratedColumn<int>(
    'semester_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES semesters (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PeriodKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PeriodKind>($PeriodsTable.$converterkind);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    semesterId,
    kind,
    name,
    startDate,
    endDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'periods';
  @override
  VerificationContext validateIntegrity(
    Insertable<Period> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('semester_id')) {
      context.handle(
        _semesterIdMeta,
        semesterId.isAcceptableOrUnknown(data['semester_id']!, _semesterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_semesterIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Period map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Period(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      semesterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}semester_id'],
      )!,
      kind: $PeriodsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      )!,
    );
  }

  @override
  $PeriodsTable createAlias(String alias) {
    return $PeriodsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PeriodKind, String, String> $converterkind =
      const EnumNameConverter<PeriodKind>(PeriodKind.values);
}

class Period extends DataClass implements Insertable<Period> {
  final int id;
  final int semesterId;
  final PeriodKind kind;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  const Period({
    required this.id,
    required this.semesterId,
    required this.kind,
    required this.name,
    required this.startDate,
    required this.endDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['semester_id'] = Variable<int>(semesterId);
    {
      map['kind'] = Variable<String>($PeriodsTable.$converterkind.toSql(kind));
    }
    map['name'] = Variable<String>(name);
    map['start_date'] = Variable<DateTime>(startDate);
    map['end_date'] = Variable<DateTime>(endDate);
    return map;
  }

  PeriodsCompanion toCompanion(bool nullToAbsent) {
    return PeriodsCompanion(
      id: Value(id),
      semesterId: Value(semesterId),
      kind: Value(kind),
      name: Value(name),
      startDate: Value(startDate),
      endDate: Value(endDate),
    );
  }

  factory Period.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Period(
      id: serializer.fromJson<int>(json['id']),
      semesterId: serializer.fromJson<int>(json['semesterId']),
      kind: $PeriodsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      name: serializer.fromJson<String>(json['name']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime>(json['endDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'semesterId': serializer.toJson<int>(semesterId),
      'kind': serializer.toJson<String>(
        $PeriodsTable.$converterkind.toJson(kind),
      ),
      'name': serializer.toJson<String>(name),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime>(endDate),
    };
  }

  Period copyWith({
    int? id,
    int? semesterId,
    PeriodKind? kind,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
  }) => Period(
    id: id ?? this.id,
    semesterId: semesterId ?? this.semesterId,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
  );
  Period copyWithCompanion(PeriodsCompanion data) {
    return Period(
      id: data.id.present ? data.id.value : this.id,
      semesterId: data.semesterId.present
          ? data.semesterId.value
          : this.semesterId,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Period(')
          ..write('id: $id, ')
          ..write('semesterId: $semesterId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, semesterId, kind, name, startDate, endDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Period &&
          other.id == this.id &&
          other.semesterId == this.semesterId &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate);
}

class PeriodsCompanion extends UpdateCompanion<Period> {
  final Value<int> id;
  final Value<int> semesterId;
  final Value<PeriodKind> kind;
  final Value<String> name;
  final Value<DateTime> startDate;
  final Value<DateTime> endDate;
  const PeriodsCompanion({
    this.id = const Value.absent(),
    this.semesterId = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
  });
  PeriodsCompanion.insert({
    this.id = const Value.absent(),
    required int semesterId,
    required PeriodKind kind,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
  }) : semesterId = Value(semesterId),
       kind = Value(kind),
       name = Value(name),
       startDate = Value(startDate),
       endDate = Value(endDate);
  static Insertable<Period> custom({
    Expression<int>? id,
    Expression<int>? semesterId,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (semesterId != null) 'semester_id': semesterId,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
    });
  }

  PeriodsCompanion copyWith({
    Value<int>? id,
    Value<int>? semesterId,
    Value<PeriodKind>? kind,
    Value<String>? name,
    Value<DateTime>? startDate,
    Value<DateTime>? endDate,
  }) {
    return PeriodsCompanion(
      id: id ?? this.id,
      semesterId: semesterId ?? this.semesterId,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (semesterId.present) {
      map['semester_id'] = Variable<int>(semesterId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $PeriodsTable.$converterkind.toSql(kind.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeriodsCompanion(')
          ..write('id: $id, ')
          ..write('semesterId: $semesterId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }
}

class $MediaItemsTable extends MediaItems
    with TableInfo<$MediaItemsTable, MediaItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MediaSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MediaSource>($MediaItemsTable.$convertersource);
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isScreenshotMeta = const VerificationMeta(
    'isScreenshot',
  );
  @override
  late final GeneratedColumn<bool> isScreenshot = GeneratedColumn<bool>(
    'is_screenshot',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_screenshot" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _blurScoreMeta = const VerificationMeta(
    'blurScore',
  );
  @override
  late final GeneratedColumn<double> blurScore = GeneratedColumn<double>(
    'blur_score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phashMeta = const VerificationMeta('phash');
  @override
  late final GeneratedColumn<String> phash = GeneratedColumn<String>(
    'phash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isLectureMeta = const VerificationMeta(
    'isLecture',
  );
  @override
  late final GeneratedColumn<bool> isLecture = GeneratedColumn<bool>(
    'is_lecture',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_lecture" IN (0, 1))',
    ),
  );
  static const VerificationMeta _lectureConfMeta = const VerificationMeta(
    'lectureConf',
  );
  @override
  late final GeneratedColumn<double> lectureConf = GeneratedColumn<double>(
    'lecture_conf',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ocrTextMeta = const VerificationMeta(
    'ocrText',
  );
  @override
  late final GeneratedColumn<String> ocrText = GeneratedColumn<String>(
    'ocr_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DocType?, String> docType =
      GeneratedColumn<String>(
        'doc_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DocType?>($MediaItemsTable.$converterdocTypen);
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES class_sections (class_id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _suggestedClassIdMeta = const VerificationMeta(
    'suggestedClassId',
  );
  @override
  late final GeneratedColumn<String> suggestedClassId = GeneratedColumn<String>(
    'suggested_class_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES class_sections (class_id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _assignConfidenceMeta = const VerificationMeta(
    'assignConfidence',
  );
  @override
  late final GeneratedColumn<double> assignConfidence = GeneratedColumn<double>(
    'assign_confidence',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AssignSource?, String>
  assignSource = GeneratedColumn<String>(
    'assign_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<AssignSource?>($MediaItemsTable.$converterassignSourcen);
  @override
  late final GeneratedColumnWithTypeConverter<MediaStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(MediaStatus.inbox.name),
      ).withConverter<MediaStatus>($MediaItemsTable.$converterstatus);
  static const VerificationMeta _userCorrectedMeta = const VerificationMeta(
    'userCorrected',
  );
  @override
  late final GeneratedColumn<bool> userCorrected = GeneratedColumn<bool>(
    'user_corrected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("user_corrected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeenAt = GeneratedColumn<DateTime>(
    'last_seen_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    assetId,
    takenAt,
    source,
    relativePath,
    isScreenshot,
    width,
    height,
    blurScore,
    phash,
    isLecture,
    lectureConf,
    ocrText,
    docType,
    classId,
    suggestedClassId,
    assignConfidence,
    assignSource,
    status,
    userCorrected,
    note,
    lastSeenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    }
    if (data.containsKey('is_screenshot')) {
      context.handle(
        _isScreenshotMeta,
        isScreenshot.isAcceptableOrUnknown(
          data['is_screenshot']!,
          _isScreenshotMeta,
        ),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('blur_score')) {
      context.handle(
        _blurScoreMeta,
        blurScore.isAcceptableOrUnknown(data['blur_score']!, _blurScoreMeta),
      );
    }
    if (data.containsKey('phash')) {
      context.handle(
        _phashMeta,
        phash.isAcceptableOrUnknown(data['phash']!, _phashMeta),
      );
    }
    if (data.containsKey('is_lecture')) {
      context.handle(
        _isLectureMeta,
        isLecture.isAcceptableOrUnknown(data['is_lecture']!, _isLectureMeta),
      );
    }
    if (data.containsKey('lecture_conf')) {
      context.handle(
        _lectureConfMeta,
        lectureConf.isAcceptableOrUnknown(
          data['lecture_conf']!,
          _lectureConfMeta,
        ),
      );
    }
    if (data.containsKey('ocr_text')) {
      context.handle(
        _ocrTextMeta,
        ocrText.isAcceptableOrUnknown(data['ocr_text']!, _ocrTextMeta),
      );
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    }
    if (data.containsKey('suggested_class_id')) {
      context.handle(
        _suggestedClassIdMeta,
        suggestedClassId.isAcceptableOrUnknown(
          data['suggested_class_id']!,
          _suggestedClassIdMeta,
        ),
      );
    }
    if (data.containsKey('assign_confidence')) {
      context.handle(
        _assignConfidenceMeta,
        assignConfidence.isAcceptableOrUnknown(
          data['assign_confidence']!,
          _assignConfidenceMeta,
        ),
      );
    }
    if (data.containsKey('user_corrected')) {
      context.handle(
        _userCorrectedMeta,
        userCorrected.isAcceptableOrUnknown(
          data['user_corrected']!,
          _userCorrectedMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId};
  @override
  MediaItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaItem(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      ),
      source: $MediaItemsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      ),
      isScreenshot: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_screenshot'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      ),
      blurScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}blur_score'],
      ),
      phash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phash'],
      ),
      isLecture: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_lecture'],
      ),
      lectureConf: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lecture_conf'],
      ),
      ocrText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ocr_text'],
      ),
      docType: $MediaItemsTable.$converterdocTypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}doc_type'],
        ),
      ),
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      ),
      suggestedClassId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggested_class_id'],
      ),
      assignConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}assign_confidence'],
      ),
      assignSource: $MediaItemsTable.$converterassignSourcen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}assign_source'],
        ),
      ),
      status: $MediaItemsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      userCorrected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}user_corrected'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen_at'],
      ),
    );
  }

  @override
  $MediaItemsTable createAlias(String alias) {
    return $MediaItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MediaSource, String, String> $convertersource =
      const EnumNameConverter<MediaSource>(MediaSource.values);
  static JsonTypeConverter2<DocType, String, String> $converterdocType =
      const EnumNameConverter<DocType>(DocType.values);
  static JsonTypeConverter2<DocType?, String?, String?> $converterdocTypen =
      JsonTypeConverter2.asNullable($converterdocType);
  static JsonTypeConverter2<AssignSource, String, String>
  $converterassignSource = const EnumNameConverter<AssignSource>(
    AssignSource.values,
  );
  static JsonTypeConverter2<AssignSource?, String?, String?>
  $converterassignSourcen = JsonTypeConverter2.asNullable(
    $converterassignSource,
  );
  static JsonTypeConverter2<MediaStatus, String, String> $converterstatus =
      const EnumNameConverter<MediaStatus>(MediaStatus.values);
}

class MediaItem extends DataClass implements Insertable<MediaItem> {
  /// Gallery asset id (we never copy the photo).
  final String assetId;
  final DateTime? takenAt;
  final MediaSource source;
  final String? relativePath;
  final bool isScreenshot;
  final int? width;
  final int? height;
  final double? blurScore;
  final String? phash;
  final bool? isLecture;
  final double? lectureConf;
  final String? ocrText;
  final DocType? docType;
  final String? classId;

  /// Class we think this inbox item belongs to (shown as a chip).
  final String? suggestedClassId;
  final double? assignConfidence;
  final AssignSource? assignSource;
  final MediaStatus status;
  final bool userCorrected;
  final String? note;
  final DateTime? lastSeenAt;
  const MediaItem({
    required this.assetId,
    this.takenAt,
    required this.source,
    this.relativePath,
    required this.isScreenshot,
    this.width,
    this.height,
    this.blurScore,
    this.phash,
    this.isLecture,
    this.lectureConf,
    this.ocrText,
    this.docType,
    this.classId,
    this.suggestedClassId,
    this.assignConfidence,
    this.assignSource,
    required this.status,
    required this.userCorrected,
    this.note,
    this.lastSeenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<String>(assetId);
    if (!nullToAbsent || takenAt != null) {
      map['taken_at'] = Variable<DateTime>(takenAt);
    }
    {
      map['source'] = Variable<String>(
        $MediaItemsTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || relativePath != null) {
      map['relative_path'] = Variable<String>(relativePath);
    }
    map['is_screenshot'] = Variable<bool>(isScreenshot);
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    if (!nullToAbsent || blurScore != null) {
      map['blur_score'] = Variable<double>(blurScore);
    }
    if (!nullToAbsent || phash != null) {
      map['phash'] = Variable<String>(phash);
    }
    if (!nullToAbsent || isLecture != null) {
      map['is_lecture'] = Variable<bool>(isLecture);
    }
    if (!nullToAbsent || lectureConf != null) {
      map['lecture_conf'] = Variable<double>(lectureConf);
    }
    if (!nullToAbsent || ocrText != null) {
      map['ocr_text'] = Variable<String>(ocrText);
    }
    if (!nullToAbsent || docType != null) {
      map['doc_type'] = Variable<String>(
        $MediaItemsTable.$converterdocTypen.toSql(docType),
      );
    }
    if (!nullToAbsent || classId != null) {
      map['class_id'] = Variable<String>(classId);
    }
    if (!nullToAbsent || suggestedClassId != null) {
      map['suggested_class_id'] = Variable<String>(suggestedClassId);
    }
    if (!nullToAbsent || assignConfidence != null) {
      map['assign_confidence'] = Variable<double>(assignConfidence);
    }
    if (!nullToAbsent || assignSource != null) {
      map['assign_source'] = Variable<String>(
        $MediaItemsTable.$converterassignSourcen.toSql(assignSource),
      );
    }
    {
      map['status'] = Variable<String>(
        $MediaItemsTable.$converterstatus.toSql(status),
      );
    }
    map['user_corrected'] = Variable<bool>(userCorrected);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || lastSeenAt != null) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt);
    }
    return map;
  }

  MediaItemsCompanion toCompanion(bool nullToAbsent) {
    return MediaItemsCompanion(
      assetId: Value(assetId),
      takenAt: takenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(takenAt),
      source: Value(source),
      relativePath: relativePath == null && nullToAbsent
          ? const Value.absent()
          : Value(relativePath),
      isScreenshot: Value(isScreenshot),
      width: width == null && nullToAbsent
          ? const Value.absent()
          : Value(width),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      blurScore: blurScore == null && nullToAbsent
          ? const Value.absent()
          : Value(blurScore),
      phash: phash == null && nullToAbsent
          ? const Value.absent()
          : Value(phash),
      isLecture: isLecture == null && nullToAbsent
          ? const Value.absent()
          : Value(isLecture),
      lectureConf: lectureConf == null && nullToAbsent
          ? const Value.absent()
          : Value(lectureConf),
      ocrText: ocrText == null && nullToAbsent
          ? const Value.absent()
          : Value(ocrText),
      docType: docType == null && nullToAbsent
          ? const Value.absent()
          : Value(docType),
      classId: classId == null && nullToAbsent
          ? const Value.absent()
          : Value(classId),
      suggestedClassId: suggestedClassId == null && nullToAbsent
          ? const Value.absent()
          : Value(suggestedClassId),
      assignConfidence: assignConfidence == null && nullToAbsent
          ? const Value.absent()
          : Value(assignConfidence),
      assignSource: assignSource == null && nullToAbsent
          ? const Value.absent()
          : Value(assignSource),
      status: Value(status),
      userCorrected: Value(userCorrected),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      lastSeenAt: lastSeenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeenAt),
    );
  }

  factory MediaItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaItem(
      assetId: serializer.fromJson<String>(json['assetId']),
      takenAt: serializer.fromJson<DateTime?>(json['takenAt']),
      source: $MediaItemsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      relativePath: serializer.fromJson<String?>(json['relativePath']),
      isScreenshot: serializer.fromJson<bool>(json['isScreenshot']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      blurScore: serializer.fromJson<double?>(json['blurScore']),
      phash: serializer.fromJson<String?>(json['phash']),
      isLecture: serializer.fromJson<bool?>(json['isLecture']),
      lectureConf: serializer.fromJson<double?>(json['lectureConf']),
      ocrText: serializer.fromJson<String?>(json['ocrText']),
      docType: $MediaItemsTable.$converterdocTypen.fromJson(
        serializer.fromJson<String?>(json['docType']),
      ),
      classId: serializer.fromJson<String?>(json['classId']),
      suggestedClassId: serializer.fromJson<String?>(json['suggestedClassId']),
      assignConfidence: serializer.fromJson<double?>(json['assignConfidence']),
      assignSource: $MediaItemsTable.$converterassignSourcen.fromJson(
        serializer.fromJson<String?>(json['assignSource']),
      ),
      status: $MediaItemsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      userCorrected: serializer.fromJson<bool>(json['userCorrected']),
      note: serializer.fromJson<String?>(json['note']),
      lastSeenAt: serializer.fromJson<DateTime?>(json['lastSeenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<String>(assetId),
      'takenAt': serializer.toJson<DateTime?>(takenAt),
      'source': serializer.toJson<String>(
        $MediaItemsTable.$convertersource.toJson(source),
      ),
      'relativePath': serializer.toJson<String?>(relativePath),
      'isScreenshot': serializer.toJson<bool>(isScreenshot),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'blurScore': serializer.toJson<double?>(blurScore),
      'phash': serializer.toJson<String?>(phash),
      'isLecture': serializer.toJson<bool?>(isLecture),
      'lectureConf': serializer.toJson<double?>(lectureConf),
      'ocrText': serializer.toJson<String?>(ocrText),
      'docType': serializer.toJson<String?>(
        $MediaItemsTable.$converterdocTypen.toJson(docType),
      ),
      'classId': serializer.toJson<String?>(classId),
      'suggestedClassId': serializer.toJson<String?>(suggestedClassId),
      'assignConfidence': serializer.toJson<double?>(assignConfidence),
      'assignSource': serializer.toJson<String?>(
        $MediaItemsTable.$converterassignSourcen.toJson(assignSource),
      ),
      'status': serializer.toJson<String>(
        $MediaItemsTable.$converterstatus.toJson(status),
      ),
      'userCorrected': serializer.toJson<bool>(userCorrected),
      'note': serializer.toJson<String?>(note),
      'lastSeenAt': serializer.toJson<DateTime?>(lastSeenAt),
    };
  }

  MediaItem copyWith({
    String? assetId,
    Value<DateTime?> takenAt = const Value.absent(),
    MediaSource? source,
    Value<String?> relativePath = const Value.absent(),
    bool? isScreenshot,
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
    Value<double?> blurScore = const Value.absent(),
    Value<String?> phash = const Value.absent(),
    Value<bool?> isLecture = const Value.absent(),
    Value<double?> lectureConf = const Value.absent(),
    Value<String?> ocrText = const Value.absent(),
    Value<DocType?> docType = const Value.absent(),
    Value<String?> classId = const Value.absent(),
    Value<String?> suggestedClassId = const Value.absent(),
    Value<double?> assignConfidence = const Value.absent(),
    Value<AssignSource?> assignSource = const Value.absent(),
    MediaStatus? status,
    bool? userCorrected,
    Value<String?> note = const Value.absent(),
    Value<DateTime?> lastSeenAt = const Value.absent(),
  }) => MediaItem(
    assetId: assetId ?? this.assetId,
    takenAt: takenAt.present ? takenAt.value : this.takenAt,
    source: source ?? this.source,
    relativePath: relativePath.present ? relativePath.value : this.relativePath,
    isScreenshot: isScreenshot ?? this.isScreenshot,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
    blurScore: blurScore.present ? blurScore.value : this.blurScore,
    phash: phash.present ? phash.value : this.phash,
    isLecture: isLecture.present ? isLecture.value : this.isLecture,
    lectureConf: lectureConf.present ? lectureConf.value : this.lectureConf,
    ocrText: ocrText.present ? ocrText.value : this.ocrText,
    docType: docType.present ? docType.value : this.docType,
    classId: classId.present ? classId.value : this.classId,
    suggestedClassId: suggestedClassId.present
        ? suggestedClassId.value
        : this.suggestedClassId,
    assignConfidence: assignConfidence.present
        ? assignConfidence.value
        : this.assignConfidence,
    assignSource: assignSource.present ? assignSource.value : this.assignSource,
    status: status ?? this.status,
    userCorrected: userCorrected ?? this.userCorrected,
    note: note.present ? note.value : this.note,
    lastSeenAt: lastSeenAt.present ? lastSeenAt.value : this.lastSeenAt,
  );
  MediaItem copyWithCompanion(MediaItemsCompanion data) {
    return MediaItem(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      source: data.source.present ? data.source.value : this.source,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      isScreenshot: data.isScreenshot.present
          ? data.isScreenshot.value
          : this.isScreenshot,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      blurScore: data.blurScore.present ? data.blurScore.value : this.blurScore,
      phash: data.phash.present ? data.phash.value : this.phash,
      isLecture: data.isLecture.present ? data.isLecture.value : this.isLecture,
      lectureConf: data.lectureConf.present
          ? data.lectureConf.value
          : this.lectureConf,
      ocrText: data.ocrText.present ? data.ocrText.value : this.ocrText,
      docType: data.docType.present ? data.docType.value : this.docType,
      classId: data.classId.present ? data.classId.value : this.classId,
      suggestedClassId: data.suggestedClassId.present
          ? data.suggestedClassId.value
          : this.suggestedClassId,
      assignConfidence: data.assignConfidence.present
          ? data.assignConfidence.value
          : this.assignConfidence,
      assignSource: data.assignSource.present
          ? data.assignSource.value
          : this.assignSource,
      status: data.status.present ? data.status.value : this.status,
      userCorrected: data.userCorrected.present
          ? data.userCorrected.value
          : this.userCorrected,
      note: data.note.present ? data.note.value : this.note,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaItem(')
          ..write('assetId: $assetId, ')
          ..write('takenAt: $takenAt, ')
          ..write('source: $source, ')
          ..write('relativePath: $relativePath, ')
          ..write('isScreenshot: $isScreenshot, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('blurScore: $blurScore, ')
          ..write('phash: $phash, ')
          ..write('isLecture: $isLecture, ')
          ..write('lectureConf: $lectureConf, ')
          ..write('ocrText: $ocrText, ')
          ..write('docType: $docType, ')
          ..write('classId: $classId, ')
          ..write('suggestedClassId: $suggestedClassId, ')
          ..write('assignConfidence: $assignConfidence, ')
          ..write('assignSource: $assignSource, ')
          ..write('status: $status, ')
          ..write('userCorrected: $userCorrected, ')
          ..write('note: $note, ')
          ..write('lastSeenAt: $lastSeenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    assetId,
    takenAt,
    source,
    relativePath,
    isScreenshot,
    width,
    height,
    blurScore,
    phash,
    isLecture,
    lectureConf,
    ocrText,
    docType,
    classId,
    suggestedClassId,
    assignConfidence,
    assignSource,
    status,
    userCorrected,
    note,
    lastSeenAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaItem &&
          other.assetId == this.assetId &&
          other.takenAt == this.takenAt &&
          other.source == this.source &&
          other.relativePath == this.relativePath &&
          other.isScreenshot == this.isScreenshot &&
          other.width == this.width &&
          other.height == this.height &&
          other.blurScore == this.blurScore &&
          other.phash == this.phash &&
          other.isLecture == this.isLecture &&
          other.lectureConf == this.lectureConf &&
          other.ocrText == this.ocrText &&
          other.docType == this.docType &&
          other.classId == this.classId &&
          other.suggestedClassId == this.suggestedClassId &&
          other.assignConfidence == this.assignConfidence &&
          other.assignSource == this.assignSource &&
          other.status == this.status &&
          other.userCorrected == this.userCorrected &&
          other.note == this.note &&
          other.lastSeenAt == this.lastSeenAt);
}

class MediaItemsCompanion extends UpdateCompanion<MediaItem> {
  final Value<String> assetId;
  final Value<DateTime?> takenAt;
  final Value<MediaSource> source;
  final Value<String?> relativePath;
  final Value<bool> isScreenshot;
  final Value<int?> width;
  final Value<int?> height;
  final Value<double?> blurScore;
  final Value<String?> phash;
  final Value<bool?> isLecture;
  final Value<double?> lectureConf;
  final Value<String?> ocrText;
  final Value<DocType?> docType;
  final Value<String?> classId;
  final Value<String?> suggestedClassId;
  final Value<double?> assignConfidence;
  final Value<AssignSource?> assignSource;
  final Value<MediaStatus> status;
  final Value<bool> userCorrected;
  final Value<String?> note;
  final Value<DateTime?> lastSeenAt;
  final Value<int> rowid;
  const MediaItemsCompanion({
    this.assetId = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.source = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.isScreenshot = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.blurScore = const Value.absent(),
    this.phash = const Value.absent(),
    this.isLecture = const Value.absent(),
    this.lectureConf = const Value.absent(),
    this.ocrText = const Value.absent(),
    this.docType = const Value.absent(),
    this.classId = const Value.absent(),
    this.suggestedClassId = const Value.absent(),
    this.assignConfidence = const Value.absent(),
    this.assignSource = const Value.absent(),
    this.status = const Value.absent(),
    this.userCorrected = const Value.absent(),
    this.note = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaItemsCompanion.insert({
    required String assetId,
    this.takenAt = const Value.absent(),
    required MediaSource source,
    this.relativePath = const Value.absent(),
    this.isScreenshot = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.blurScore = const Value.absent(),
    this.phash = const Value.absent(),
    this.isLecture = const Value.absent(),
    this.lectureConf = const Value.absent(),
    this.ocrText = const Value.absent(),
    this.docType = const Value.absent(),
    this.classId = const Value.absent(),
    this.suggestedClassId = const Value.absent(),
    this.assignConfidence = const Value.absent(),
    this.assignSource = const Value.absent(),
    this.status = const Value.absent(),
    this.userCorrected = const Value.absent(),
    this.note = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : assetId = Value(assetId),
       source = Value(source);
  static Insertable<MediaItem> custom({
    Expression<String>? assetId,
    Expression<DateTime>? takenAt,
    Expression<String>? source,
    Expression<String>? relativePath,
    Expression<bool>? isScreenshot,
    Expression<int>? width,
    Expression<int>? height,
    Expression<double>? blurScore,
    Expression<String>? phash,
    Expression<bool>? isLecture,
    Expression<double>? lectureConf,
    Expression<String>? ocrText,
    Expression<String>? docType,
    Expression<String>? classId,
    Expression<String>? suggestedClassId,
    Expression<double>? assignConfidence,
    Expression<String>? assignSource,
    Expression<String>? status,
    Expression<bool>? userCorrected,
    Expression<String>? note,
    Expression<DateTime>? lastSeenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (takenAt != null) 'taken_at': takenAt,
      if (source != null) 'source': source,
      if (relativePath != null) 'relative_path': relativePath,
      if (isScreenshot != null) 'is_screenshot': isScreenshot,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (blurScore != null) 'blur_score': blurScore,
      if (phash != null) 'phash': phash,
      if (isLecture != null) 'is_lecture': isLecture,
      if (lectureConf != null) 'lecture_conf': lectureConf,
      if (ocrText != null) 'ocr_text': ocrText,
      if (docType != null) 'doc_type': docType,
      if (classId != null) 'class_id': classId,
      if (suggestedClassId != null) 'suggested_class_id': suggestedClassId,
      if (assignConfidence != null) 'assign_confidence': assignConfidence,
      if (assignSource != null) 'assign_source': assignSource,
      if (status != null) 'status': status,
      if (userCorrected != null) 'user_corrected': userCorrected,
      if (note != null) 'note': note,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaItemsCompanion copyWith({
    Value<String>? assetId,
    Value<DateTime?>? takenAt,
    Value<MediaSource>? source,
    Value<String?>? relativePath,
    Value<bool>? isScreenshot,
    Value<int?>? width,
    Value<int?>? height,
    Value<double?>? blurScore,
    Value<String?>? phash,
    Value<bool?>? isLecture,
    Value<double?>? lectureConf,
    Value<String?>? ocrText,
    Value<DocType?>? docType,
    Value<String?>? classId,
    Value<String?>? suggestedClassId,
    Value<double?>? assignConfidence,
    Value<AssignSource?>? assignSource,
    Value<MediaStatus>? status,
    Value<bool>? userCorrected,
    Value<String?>? note,
    Value<DateTime?>? lastSeenAt,
    Value<int>? rowid,
  }) {
    return MediaItemsCompanion(
      assetId: assetId ?? this.assetId,
      takenAt: takenAt ?? this.takenAt,
      source: source ?? this.source,
      relativePath: relativePath ?? this.relativePath,
      isScreenshot: isScreenshot ?? this.isScreenshot,
      width: width ?? this.width,
      height: height ?? this.height,
      blurScore: blurScore ?? this.blurScore,
      phash: phash ?? this.phash,
      isLecture: isLecture ?? this.isLecture,
      lectureConf: lectureConf ?? this.lectureConf,
      ocrText: ocrText ?? this.ocrText,
      docType: docType ?? this.docType,
      classId: classId ?? this.classId,
      suggestedClassId: suggestedClassId ?? this.suggestedClassId,
      assignConfidence: assignConfidence ?? this.assignConfidence,
      assignSource: assignSource ?? this.assignSource,
      status: status ?? this.status,
      userCorrected: userCorrected ?? this.userCorrected,
      note: note ?? this.note,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $MediaItemsTable.$convertersource.toSql(source.value),
      );
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (isScreenshot.present) {
      map['is_screenshot'] = Variable<bool>(isScreenshot.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (blurScore.present) {
      map['blur_score'] = Variable<double>(blurScore.value);
    }
    if (phash.present) {
      map['phash'] = Variable<String>(phash.value);
    }
    if (isLecture.present) {
      map['is_lecture'] = Variable<bool>(isLecture.value);
    }
    if (lectureConf.present) {
      map['lecture_conf'] = Variable<double>(lectureConf.value);
    }
    if (ocrText.present) {
      map['ocr_text'] = Variable<String>(ocrText.value);
    }
    if (docType.present) {
      map['doc_type'] = Variable<String>(
        $MediaItemsTable.$converterdocTypen.toSql(docType.value),
      );
    }
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (suggestedClassId.present) {
      map['suggested_class_id'] = Variable<String>(suggestedClassId.value);
    }
    if (assignConfidence.present) {
      map['assign_confidence'] = Variable<double>(assignConfidence.value);
    }
    if (assignSource.present) {
      map['assign_source'] = Variable<String>(
        $MediaItemsTable.$converterassignSourcen.toSql(assignSource.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $MediaItemsTable.$converterstatus.toSql(status.value),
      );
    }
    if (userCorrected.present) {
      map['user_corrected'] = Variable<bool>(userCorrected.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaItemsCompanion(')
          ..write('assetId: $assetId, ')
          ..write('takenAt: $takenAt, ')
          ..write('source: $source, ')
          ..write('relativePath: $relativePath, ')
          ..write('isScreenshot: $isScreenshot, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('blurScore: $blurScore, ')
          ..write('phash: $phash, ')
          ..write('isLecture: $isLecture, ')
          ..write('lectureConf: $lectureConf, ')
          ..write('ocrText: $ocrText, ')
          ..write('docType: $docType, ')
          ..write('classId: $classId, ')
          ..write('suggestedClassId: $suggestedClassId, ')
          ..write('assignConfidence: $assignConfidence, ')
          ..write('assignSource: $assignSource, ')
          ..write('status: $status, ')
          ..write('userCorrected: $userCorrected, ')
          ..write('note: $note, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeadlinesTable extends Deadlines
    with TableInfo<$DeadlinesTable, Deadline> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeadlinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES class_sections (class_id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DeadlineKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DeadlineKind>($DeadlinesTable.$converterkind);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDoneMeta = const VerificationMeta('isDone');
  @override
  late final GeneratedColumn<bool> isDone = GeneratedColumn<bool>(
    'is_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DeadlineSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DeadlineSource>($DeadlinesTable.$convertersource);
  static const VerificationMeta _sourceMediaIdMeta = const VerificationMeta(
    'sourceMediaId',
  );
  @override
  late final GeneratedColumn<String> sourceMediaId = GeneratedColumn<String>(
    'source_media_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_items (asset_id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> reminders =
      GeneratedColumn<String>(
        'reminders',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<int>>($DeadlinesTable.$converterreminders);
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String>
  notificationIds = GeneratedColumn<String>(
    'notification_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<int>>($DeadlinesTable.$converternotificationIds);
  static const VerificationMeta _calendarEventIdMeta = const VerificationMeta(
    'calendarEventId',
  );
  @override
  late final GeneratedColumn<String> calendarEventId = GeneratedColumn<String>(
    'calendar_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    classId,
    kind,
    title,
    note,
    dueAt,
    isDone,
    source,
    sourceMediaId,
    reminders,
    notificationIds,
    calendarEventId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deadlines';
  @override
  VerificationContext validateIntegrity(
    Insertable<Deadline> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('is_done')) {
      context.handle(
        _isDoneMeta,
        isDone.isAcceptableOrUnknown(data['is_done']!, _isDoneMeta),
      );
    }
    if (data.containsKey('source_media_id')) {
      context.handle(
        _sourceMediaIdMeta,
        sourceMediaId.isAcceptableOrUnknown(
          data['source_media_id']!,
          _sourceMediaIdMeta,
        ),
      );
    }
    if (data.containsKey('calendar_event_id')) {
      context.handle(
        _calendarEventIdMeta,
        calendarEventId.isAcceptableOrUnknown(
          data['calendar_event_id']!,
          _calendarEventIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Deadline map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Deadline(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      ),
      kind: $DeadlinesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      )!,
      isDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_done'],
      )!,
      source: $DeadlinesTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      sourceMediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_media_id'],
      ),
      reminders: $DeadlinesTable.$converterreminders.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reminders'],
        )!,
      ),
      notificationIds: $DeadlinesTable.$converternotificationIds.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}notification_ids'],
        )!,
      ),
      calendarEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_event_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DeadlinesTable createAlias(String alias) {
    return $DeadlinesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DeadlineKind, String, String> $converterkind =
      const EnumNameConverter<DeadlineKind>(DeadlineKind.values);
  static JsonTypeConverter2<DeadlineSource, String, String> $convertersource =
      const EnumNameConverter<DeadlineSource>(DeadlineSource.values);
  static TypeConverter<List<int>, String> $converterreminders =
      const IntListConverter();
  static TypeConverter<List<int>, String> $converternotificationIds =
      const IntListConverter();
}

class Deadline extends DataClass implements Insertable<Deadline> {
  final int id;
  final String? classId;
  final DeadlineKind kind;
  final String title;
  final String? note;
  final DateTime dueAt;
  final bool isDone;
  final DeadlineSource source;
  final String? sourceMediaId;
  final List<int> reminders;
  final List<int> notificationIds;
  final String? calendarEventId;
  final DateTime createdAt;
  const Deadline({
    required this.id,
    this.classId,
    required this.kind,
    required this.title,
    this.note,
    required this.dueAt,
    required this.isDone,
    required this.source,
    this.sourceMediaId,
    required this.reminders,
    required this.notificationIds,
    this.calendarEventId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || classId != null) {
      map['class_id'] = Variable<String>(classId);
    }
    {
      map['kind'] = Variable<String>(
        $DeadlinesTable.$converterkind.toSql(kind),
      );
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['due_at'] = Variable<DateTime>(dueAt);
    map['is_done'] = Variable<bool>(isDone);
    {
      map['source'] = Variable<String>(
        $DeadlinesTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || sourceMediaId != null) {
      map['source_media_id'] = Variable<String>(sourceMediaId);
    }
    {
      map['reminders'] = Variable<String>(
        $DeadlinesTable.$converterreminders.toSql(reminders),
      );
    }
    {
      map['notification_ids'] = Variable<String>(
        $DeadlinesTable.$converternotificationIds.toSql(notificationIds),
      );
    }
    if (!nullToAbsent || calendarEventId != null) {
      map['calendar_event_id'] = Variable<String>(calendarEventId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DeadlinesCompanion toCompanion(bool nullToAbsent) {
    return DeadlinesCompanion(
      id: Value(id),
      classId: classId == null && nullToAbsent
          ? const Value.absent()
          : Value(classId),
      kind: Value(kind),
      title: Value(title),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      dueAt: Value(dueAt),
      isDone: Value(isDone),
      source: Value(source),
      sourceMediaId: sourceMediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceMediaId),
      reminders: Value(reminders),
      notificationIds: Value(notificationIds),
      calendarEventId: calendarEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(calendarEventId),
      createdAt: Value(createdAt),
    );
  }

  factory Deadline.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Deadline(
      id: serializer.fromJson<int>(json['id']),
      classId: serializer.fromJson<String?>(json['classId']),
      kind: $DeadlinesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      title: serializer.fromJson<String>(json['title']),
      note: serializer.fromJson<String?>(json['note']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      isDone: serializer.fromJson<bool>(json['isDone']),
      source: $DeadlinesTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      sourceMediaId: serializer.fromJson<String?>(json['sourceMediaId']),
      reminders: serializer.fromJson<List<int>>(json['reminders']),
      notificationIds: serializer.fromJson<List<int>>(json['notificationIds']),
      calendarEventId: serializer.fromJson<String?>(json['calendarEventId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'classId': serializer.toJson<String?>(classId),
      'kind': serializer.toJson<String>(
        $DeadlinesTable.$converterkind.toJson(kind),
      ),
      'title': serializer.toJson<String>(title),
      'note': serializer.toJson<String?>(note),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'isDone': serializer.toJson<bool>(isDone),
      'source': serializer.toJson<String>(
        $DeadlinesTable.$convertersource.toJson(source),
      ),
      'sourceMediaId': serializer.toJson<String?>(sourceMediaId),
      'reminders': serializer.toJson<List<int>>(reminders),
      'notificationIds': serializer.toJson<List<int>>(notificationIds),
      'calendarEventId': serializer.toJson<String?>(calendarEventId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Deadline copyWith({
    int? id,
    Value<String?> classId = const Value.absent(),
    DeadlineKind? kind,
    String? title,
    Value<String?> note = const Value.absent(),
    DateTime? dueAt,
    bool? isDone,
    DeadlineSource? source,
    Value<String?> sourceMediaId = const Value.absent(),
    List<int>? reminders,
    List<int>? notificationIds,
    Value<String?> calendarEventId = const Value.absent(),
    DateTime? createdAt,
  }) => Deadline(
    id: id ?? this.id,
    classId: classId.present ? classId.value : this.classId,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    note: note.present ? note.value : this.note,
    dueAt: dueAt ?? this.dueAt,
    isDone: isDone ?? this.isDone,
    source: source ?? this.source,
    sourceMediaId: sourceMediaId.present
        ? sourceMediaId.value
        : this.sourceMediaId,
    reminders: reminders ?? this.reminders,
    notificationIds: notificationIds ?? this.notificationIds,
    calendarEventId: calendarEventId.present
        ? calendarEventId.value
        : this.calendarEventId,
    createdAt: createdAt ?? this.createdAt,
  );
  Deadline copyWithCompanion(DeadlinesCompanion data) {
    return Deadline(
      id: data.id.present ? data.id.value : this.id,
      classId: data.classId.present ? data.classId.value : this.classId,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      note: data.note.present ? data.note.value : this.note,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      isDone: data.isDone.present ? data.isDone.value : this.isDone,
      source: data.source.present ? data.source.value : this.source,
      sourceMediaId: data.sourceMediaId.present
          ? data.sourceMediaId.value
          : this.sourceMediaId,
      reminders: data.reminders.present ? data.reminders.value : this.reminders,
      notificationIds: data.notificationIds.present
          ? data.notificationIds.value
          : this.notificationIds,
      calendarEventId: data.calendarEventId.present
          ? data.calendarEventId.value
          : this.calendarEventId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Deadline(')
          ..write('id: $id, ')
          ..write('classId: $classId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('dueAt: $dueAt, ')
          ..write('isDone: $isDone, ')
          ..write('source: $source, ')
          ..write('sourceMediaId: $sourceMediaId, ')
          ..write('reminders: $reminders, ')
          ..write('notificationIds: $notificationIds, ')
          ..write('calendarEventId: $calendarEventId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    classId,
    kind,
    title,
    note,
    dueAt,
    isDone,
    source,
    sourceMediaId,
    reminders,
    notificationIds,
    calendarEventId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Deadline &&
          other.id == this.id &&
          other.classId == this.classId &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.note == this.note &&
          other.dueAt == this.dueAt &&
          other.isDone == this.isDone &&
          other.source == this.source &&
          other.sourceMediaId == this.sourceMediaId &&
          other.reminders == this.reminders &&
          other.notificationIds == this.notificationIds &&
          other.calendarEventId == this.calendarEventId &&
          other.createdAt == this.createdAt);
}

class DeadlinesCompanion extends UpdateCompanion<Deadline> {
  final Value<int> id;
  final Value<String?> classId;
  final Value<DeadlineKind> kind;
  final Value<String> title;
  final Value<String?> note;
  final Value<DateTime> dueAt;
  final Value<bool> isDone;
  final Value<DeadlineSource> source;
  final Value<String?> sourceMediaId;
  final Value<List<int>> reminders;
  final Value<List<int>> notificationIds;
  final Value<String?> calendarEventId;
  final Value<DateTime> createdAt;
  const DeadlinesCompanion({
    this.id = const Value.absent(),
    this.classId = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.note = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.isDone = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceMediaId = const Value.absent(),
    this.reminders = const Value.absent(),
    this.notificationIds = const Value.absent(),
    this.calendarEventId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DeadlinesCompanion.insert({
    this.id = const Value.absent(),
    this.classId = const Value.absent(),
    required DeadlineKind kind,
    required String title,
    this.note = const Value.absent(),
    required DateTime dueAt,
    this.isDone = const Value.absent(),
    required DeadlineSource source,
    this.sourceMediaId = const Value.absent(),
    this.reminders = const Value.absent(),
    this.notificationIds = const Value.absent(),
    this.calendarEventId = const Value.absent(),
    required DateTime createdAt,
  }) : kind = Value(kind),
       title = Value(title),
       dueAt = Value(dueAt),
       source = Value(source),
       createdAt = Value(createdAt);
  static Insertable<Deadline> custom({
    Expression<int>? id,
    Expression<String>? classId,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? note,
    Expression<DateTime>? dueAt,
    Expression<bool>? isDone,
    Expression<String>? source,
    Expression<String>? sourceMediaId,
    Expression<String>? reminders,
    Expression<String>? notificationIds,
    Expression<String>? calendarEventId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (classId != null) 'class_id': classId,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (note != null) 'note': note,
      if (dueAt != null) 'due_at': dueAt,
      if (isDone != null) 'is_done': isDone,
      if (source != null) 'source': source,
      if (sourceMediaId != null) 'source_media_id': sourceMediaId,
      if (reminders != null) 'reminders': reminders,
      if (notificationIds != null) 'notification_ids': notificationIds,
      if (calendarEventId != null) 'calendar_event_id': calendarEventId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DeadlinesCompanion copyWith({
    Value<int>? id,
    Value<String?>? classId,
    Value<DeadlineKind>? kind,
    Value<String>? title,
    Value<String?>? note,
    Value<DateTime>? dueAt,
    Value<bool>? isDone,
    Value<DeadlineSource>? source,
    Value<String?>? sourceMediaId,
    Value<List<int>>? reminders,
    Value<List<int>>? notificationIds,
    Value<String?>? calendarEventId,
    Value<DateTime>? createdAt,
  }) {
    return DeadlinesCompanion(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      note: note ?? this.note,
      dueAt: dueAt ?? this.dueAt,
      isDone: isDone ?? this.isDone,
      source: source ?? this.source,
      sourceMediaId: sourceMediaId ?? this.sourceMediaId,
      reminders: reminders ?? this.reminders,
      notificationIds: notificationIds ?? this.notificationIds,
      calendarEventId: calendarEventId ?? this.calendarEventId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $DeadlinesTable.$converterkind.toSql(kind.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (isDone.present) {
      map['is_done'] = Variable<bool>(isDone.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $DeadlinesTable.$convertersource.toSql(source.value),
      );
    }
    if (sourceMediaId.present) {
      map['source_media_id'] = Variable<String>(sourceMediaId.value);
    }
    if (reminders.present) {
      map['reminders'] = Variable<String>(
        $DeadlinesTable.$converterreminders.toSql(reminders.value),
      );
    }
    if (notificationIds.present) {
      map['notification_ids'] = Variable<String>(
        $DeadlinesTable.$converternotificationIds.toSql(notificationIds.value),
      );
    }
    if (calendarEventId.present) {
      map['calendar_event_id'] = Variable<String>(calendarEventId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeadlinesCompanion(')
          ..write('id: $id, ')
          ..write('classId: $classId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('dueAt: $dueAt, ')
          ..write('isDone: $isDone, ')
          ..write('source: $source, ')
          ..write('sourceMediaId: $sourceMediaId, ')
          ..write('reminders: $reminders, ')
          ..write('notificationIds: $notificationIds, ')
          ..write('calendarEventId: $calendarEventId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AppKvTable extends AppKv with TableInfo<$AppKvTable, AppKvData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppKvTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_kv';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppKvData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppKvData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppKvData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppKvTable createAlias(String alias) {
    return $AppKvTable(attachedDatabase, alias);
  }
}

class AppKvData extends DataClass implements Insertable<AppKvData> {
  final String key;
  final String value;
  const AppKvData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppKvCompanion toCompanion(bool nullToAbsent) {
    return AppKvCompanion(key: Value(key), value: Value(value));
  }

  factory AppKvData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppKvData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppKvData copyWith({String? key, String? value}) =>
      AppKvData(key: key ?? this.key, value: value ?? this.value);
  AppKvData copyWithCompanion(AppKvCompanion data) {
    return AppKvData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppKvData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppKvData &&
          other.key == this.key &&
          other.value == this.value);
}

class AppKvCompanion extends UpdateCompanion<AppKvData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppKvCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppKvCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppKvData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppKvCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppKvCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppKvCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssignmentEventsTable extends AssignmentEvents
    with TableInfo<$AssignmentEventsTable, AssignmentEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssignmentEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromClassIdMeta = const VerificationMeta(
    'fromClassId',
  );
  @override
  late final GeneratedColumn<String> fromClassId = GeneratedColumn<String>(
    'from_class_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toClassIdMeta = const VerificationMeta(
    'toClassId',
  );
  @override
  late final GeneratedColumn<String> toClassId = GeneratedColumn<String>(
    'to_class_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AssignSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AssignSource>($AssignmentEventsTable.$convertersource);
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    assetId,
    fromClassId,
    toClassId,
    source,
    confidence,
    at,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assignment_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssignmentEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('from_class_id')) {
      context.handle(
        _fromClassIdMeta,
        fromClassId.isAcceptableOrUnknown(
          data['from_class_id']!,
          _fromClassIdMeta,
        ),
      );
    }
    if (data.containsKey('to_class_id')) {
      context.handle(
        _toClassIdMeta,
        toClassId.isAcceptableOrUnknown(data['to_class_id']!, _toClassIdMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssignmentEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssignmentEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      fromClassId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_class_id'],
      ),
      toClassId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_class_id'],
      ),
      source: $AssignmentEventsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $AssignmentEventsTable createAlias(String alias) {
    return $AssignmentEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AssignSource, String, String> $convertersource =
      const EnumNameConverter<AssignSource>(AssignSource.values);
}

class AssignmentEvent extends DataClass implements Insertable<AssignmentEvent> {
  final int id;
  final String assetId;
  final String? fromClassId;
  final String? toClassId;
  final AssignSource source;
  final double? confidence;
  final DateTime at;
  const AssignmentEvent({
    required this.id,
    required this.assetId,
    this.fromClassId,
    this.toClassId,
    required this.source,
    this.confidence,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['asset_id'] = Variable<String>(assetId);
    if (!nullToAbsent || fromClassId != null) {
      map['from_class_id'] = Variable<String>(fromClassId);
    }
    if (!nullToAbsent || toClassId != null) {
      map['to_class_id'] = Variable<String>(toClassId);
    }
    {
      map['source'] = Variable<String>(
        $AssignmentEventsTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<double>(confidence);
    }
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  AssignmentEventsCompanion toCompanion(bool nullToAbsent) {
    return AssignmentEventsCompanion(
      id: Value(id),
      assetId: Value(assetId),
      fromClassId: fromClassId == null && nullToAbsent
          ? const Value.absent()
          : Value(fromClassId),
      toClassId: toClassId == null && nullToAbsent
          ? const Value.absent()
          : Value(toClassId),
      source: Value(source),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      at: Value(at),
    );
  }

  factory AssignmentEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssignmentEvent(
      id: serializer.fromJson<int>(json['id']),
      assetId: serializer.fromJson<String>(json['assetId']),
      fromClassId: serializer.fromJson<String?>(json['fromClassId']),
      toClassId: serializer.fromJson<String?>(json['toClassId']),
      source: $AssignmentEventsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      confidence: serializer.fromJson<double?>(json['confidence']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'assetId': serializer.toJson<String>(assetId),
      'fromClassId': serializer.toJson<String?>(fromClassId),
      'toClassId': serializer.toJson<String?>(toClassId),
      'source': serializer.toJson<String>(
        $AssignmentEventsTable.$convertersource.toJson(source),
      ),
      'confidence': serializer.toJson<double?>(confidence),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  AssignmentEvent copyWith({
    int? id,
    String? assetId,
    Value<String?> fromClassId = const Value.absent(),
    Value<String?> toClassId = const Value.absent(),
    AssignSource? source,
    Value<double?> confidence = const Value.absent(),
    DateTime? at,
  }) => AssignmentEvent(
    id: id ?? this.id,
    assetId: assetId ?? this.assetId,
    fromClassId: fromClassId.present ? fromClassId.value : this.fromClassId,
    toClassId: toClassId.present ? toClassId.value : this.toClassId,
    source: source ?? this.source,
    confidence: confidence.present ? confidence.value : this.confidence,
    at: at ?? this.at,
  );
  AssignmentEvent copyWithCompanion(AssignmentEventsCompanion data) {
    return AssignmentEvent(
      id: data.id.present ? data.id.value : this.id,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      fromClassId: data.fromClassId.present
          ? data.fromClassId.value
          : this.fromClassId,
      toClassId: data.toClassId.present ? data.toClassId.value : this.toClassId,
      source: data.source.present ? data.source.value : this.source,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssignmentEvent(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('fromClassId: $fromClassId, ')
          ..write('toClassId: $toClassId, ')
          ..write('source: $source, ')
          ..write('confidence: $confidence, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, assetId, fromClassId, toClassId, source, confidence, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssignmentEvent &&
          other.id == this.id &&
          other.assetId == this.assetId &&
          other.fromClassId == this.fromClassId &&
          other.toClassId == this.toClassId &&
          other.source == this.source &&
          other.confidence == this.confidence &&
          other.at == this.at);
}

class AssignmentEventsCompanion extends UpdateCompanion<AssignmentEvent> {
  final Value<int> id;
  final Value<String> assetId;
  final Value<String?> fromClassId;
  final Value<String?> toClassId;
  final Value<AssignSource> source;
  final Value<double?> confidence;
  final Value<DateTime> at;
  const AssignmentEventsCompanion({
    this.id = const Value.absent(),
    this.assetId = const Value.absent(),
    this.fromClassId = const Value.absent(),
    this.toClassId = const Value.absent(),
    this.source = const Value.absent(),
    this.confidence = const Value.absent(),
    this.at = const Value.absent(),
  });
  AssignmentEventsCompanion.insert({
    this.id = const Value.absent(),
    required String assetId,
    this.fromClassId = const Value.absent(),
    this.toClassId = const Value.absent(),
    required AssignSource source,
    this.confidence = const Value.absent(),
    required DateTime at,
  }) : assetId = Value(assetId),
       source = Value(source),
       at = Value(at);
  static Insertable<AssignmentEvent> custom({
    Expression<int>? id,
    Expression<String>? assetId,
    Expression<String>? fromClassId,
    Expression<String>? toClassId,
    Expression<String>? source,
    Expression<double>? confidence,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetId != null) 'asset_id': assetId,
      if (fromClassId != null) 'from_class_id': fromClassId,
      if (toClassId != null) 'to_class_id': toClassId,
      if (source != null) 'source': source,
      if (confidence != null) 'confidence': confidence,
      if (at != null) 'at': at,
    });
  }

  AssignmentEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? assetId,
    Value<String?>? fromClassId,
    Value<String?>? toClassId,
    Value<AssignSource>? source,
    Value<double?>? confidence,
    Value<DateTime>? at,
  }) {
    return AssignmentEventsCompanion(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      fromClassId: fromClassId ?? this.fromClassId,
      toClassId: toClassId ?? this.toClassId,
      source: source ?? this.source,
      confidence: confidence ?? this.confidence,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (fromClassId.present) {
      map['from_class_id'] = Variable<String>(fromClassId.value);
    }
    if (toClassId.present) {
      map['to_class_id'] = Variable<String>(toClassId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $AssignmentEventsTable.$convertersource.toSql(source.value),
      );
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssignmentEventsCompanion(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('fromClassId: $fromClassId, ')
          ..write('toClassId: $toClassId, ')
          ..write('source: $source, ')
          ..write('confidence: $confidence, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SemestersTable semesters = $SemestersTable(this);
  late final $CoursesTable courses = $CoursesTable(this);
  late final $ClassSectionsTable classSections = $ClassSectionsTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $PeriodsTable periods = $PeriodsTable(this);
  late final $MediaItemsTable mediaItems = $MediaItemsTable(this);
  late final $DeadlinesTable deadlines = $DeadlinesTable(this);
  late final $AppKvTable appKv = $AppKvTable(this);
  late final $AssignmentEventsTable assignmentEvents = $AssignmentEventsTable(
    this,
  );
  late final Index mediaItemsStatus = Index(
    'media_items_status',
    'CREATE INDEX media_items_status ON media_items (status)',
  );
  late final Index mediaItemsClassTaken = Index(
    'media_items_class_taken',
    'CREATE INDEX media_items_class_taken ON media_items (class_id, taken_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    semesters,
    courses,
    classSections,
    sessions,
    periods,
    mediaItems,
    deadlines,
    appKv,
    assignmentEvents,
    mediaItemsStatus,
    mediaItemsClassTaken,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'semesters',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('courses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'semesters',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('class_sections', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'semesters',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sessions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'class_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sessions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'semesters',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('periods', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'class_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('media_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'class_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('media_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'class_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deadlines', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deadlines', kind: UpdateKind.update)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$SemestersTableCreateCompanionBuilder = SemestersCompanion Function({
  Value<int> id,
  required String name,
  required DateTime importedAt,
  Value<bool> isActive,
  Value<String?> rawPaste,
  Value<DateTime?> startDate,
  Value<DateTime?> endDate,
});
typedef $$SemestersTableUpdateCompanionBuilder = SemestersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<DateTime> importedAt,
  Value<bool> isActive,
  Value<String?> rawPaste,
  Value<DateTime?> startDate,
  Value<DateTime?> endDate,
});

final class $$SemestersTableReferences
    extends BaseReferences<_$AppDatabase, $SemestersTable, Semester> {
  $$SemestersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CoursesTable, List<Course>> _coursesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.courses,
    aliasName: 'semesters__id__courses__semester_id',
  );

  $$CoursesTableProcessedTableManager get coursesRefs {
    final manager = $$CoursesTableTableManager(
      $_db,
      $_db.courses,
    ).filter((f) => f.semesterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_coursesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ClassSectionsTable, List<ClassSection>>
  _classSectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.classSections,
    aliasName: 'semesters__id__class_sections__semester_id',
  );

  $$ClassSectionsTableProcessedTableManager get classSectionsRefs {
    final manager = $$ClassSectionsTableTableManager(
      $_db,
      $_db.classSections,
    ).filter((f) => f.semesterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_classSectionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionsTable, List<SessionRow>>
  _sessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessions,
    aliasName: 'semesters__id__sessions__semester_id',
  );

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.semesterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PeriodsTable, List<Period>> _periodsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.periods,
    aliasName: 'semesters__id__periods__semester_id',
  );

  $$PeriodsTableProcessedTableManager get periodsRefs {
    final manager = $$PeriodsTableTableManager(
      $_db,
      $_db.periods,
    ).filter((f) => f.semesterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_periodsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SemestersTableFilterComposer
    extends Composer<_$AppDatabase, $SemestersTable> {
  $$SemestersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawPaste => $composableBuilder(
    column: $table.rawPaste,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> coursesRefs(
    Expression<bool> Function($$CoursesTableFilterComposer f) f,
  ) {
    final $$CoursesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.courses,
      getReferencedColumn: (t) => t.semesterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoursesTableFilterComposer(
            $db: $db,
            $table: $db.courses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> classSectionsRefs(
    Expression<bool> Function($$ClassSectionsTableFilterComposer f) f,
  ) {
    final $$ClassSectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.semesterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableFilterComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionsRefs(
    Expression<bool> Function($$SessionsTableFilterComposer f) f,
  ) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.semesterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> periodsRefs(
    Expression<bool> Function($$PeriodsTableFilterComposer f) f,
  ) {
    final $$PeriodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.periods,
      getReferencedColumn: (t) => t.semesterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodsTableFilterComposer(
            $db: $db,
            $table: $db.periods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SemestersTableOrderingComposer
    extends Composer<_$AppDatabase, $SemestersTable> {
  $$SemestersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawPaste => $composableBuilder(
    column: $table.rawPaste,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SemestersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SemestersTable> {
  $$SemestersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get rawPaste =>
      $composableBuilder(column: $table.rawPaste, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  Expression<T> coursesRefs<T extends Object>(
    Expression<T> Function($$CoursesTableAnnotationComposer a) f,
  ) {
    final $$CoursesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.courses,
      getReferencedColumn: (t) => t.semesterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoursesTableAnnotationComposer(
            $db: $db,
            $table: $db.courses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> classSectionsRefs<T extends Object>(
    Expression<T> Function($$ClassSectionsTableAnnotationComposer a) f,
  ) {
    final $$ClassSectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.semesterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionsRefs<T extends Object>(
    Expression<T> Function($$SessionsTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.semesterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> periodsRefs<T extends Object>(
    Expression<T> Function($$PeriodsTableAnnotationComposer a) f,
  ) {
    final $$PeriodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.periods,
      getReferencedColumn: (t) => t.semesterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodsTableAnnotationComposer(
            $db: $db,
            $table: $db.periods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SemestersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SemestersTable,
          Semester,
          $$SemestersTableFilterComposer,
          $$SemestersTableOrderingComposer,
          $$SemestersTableAnnotationComposer,
          $$SemestersTableCreateCompanionBuilder,
          $$SemestersTableUpdateCompanionBuilder,
          (Semester, $$SemestersTableReferences),
          Semester,
          PrefetchHooks Function({
            bool coursesRefs,
            bool classSectionsRefs,
            bool sessionsRefs,
            bool periodsRefs,
          })
        > {
  $$SemestersTableTableManager(_$AppDatabase db, $SemestersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SemestersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SemestersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SemestersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> rawPaste = const Value.absent(),
                Value<DateTime?> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
              }) => SemestersCompanion(
                id: id,
                name: name,
                importedAt: importedAt,
                isActive: isActive,
                rawPaste: rawPaste,
                startDate: startDate,
                endDate: endDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DateTime importedAt,
                Value<bool> isActive = const Value.absent(),
                Value<String?> rawPaste = const Value.absent(),
                Value<DateTime?> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
              }) => SemestersCompanion.insert(
                id: id,
                name: name,
                importedAt: importedAt,
                isActive: isActive,
                rawPaste: rawPaste,
                startDate: startDate,
                endDate: endDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SemestersTable, Semester>(table),
                  $$SemestersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                coursesRefs = false,
                classSectionsRefs = false,
                sessionsRefs = false,
                periodsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (coursesRefs) db.courses,
                    if (classSectionsRefs) db.classSections,
                    if (sessionsRefs) db.sessions,
                    if (periodsRefs) db.periods,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (coursesRefs)
                        await $_getPrefetchedDataByColumns<
                          Semester,
                          $SemestersTable,
                          Course,
                          $CoursesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SemestersTableReferences
                              ._coursesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SemestersTableReferences(
                                db,
                                table,
                                p0,
                              ).coursesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'semester_id',
                          typedResults: items,
                        ),
                      if (classSectionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Semester,
                          $SemestersTable,
                          ClassSection,
                          $ClassSectionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SemestersTableReferences
                              ._classSectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SemestersTableReferences(
                                db,
                                table,
                                p0,
                              ).classSectionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'semester_id',
                          typedResults: items,
                        ),
                      if (sessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Semester,
                          $SemestersTable,
                          SessionRow,
                          $SessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SemestersTableReferences
                              ._sessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SemestersTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'semester_id',
                          typedResults: items,
                        ),
                      if (periodsRefs)
                        await $_getPrefetchedDataByColumns<
                          Semester,
                          $SemestersTable,
                          Period,
                          $PeriodsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SemestersTableReferences
                              ._periodsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SemestersTableReferences(
                                db,
                                table,
                                p0,
                              ).periodsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'semester_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SemestersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SemestersTable,
      Semester,
      $$SemestersTableFilterComposer,
      $$SemestersTableOrderingComposer,
      $$SemestersTableAnnotationComposer,
      $$SemestersTableCreateCompanionBuilder,
      $$SemestersTableUpdateCompanionBuilder,
      (Semester, $$SemestersTableReferences),
      Semester,
      PrefetchHooks Function({
        bool coursesRefs,
        bool classSectionsRefs,
        bool sessionsRefs,
        bool periodsRefs,
      })
    >;
typedef $$CoursesTableCreateCompanionBuilder = CoursesCompanion Function({
  required int semesterId,
  required String code,
  required String title,
  Value<String?> type,
  Value<int> rowid,
});
typedef $$CoursesTableUpdateCompanionBuilder = CoursesCompanion Function({
  Value<int> semesterId,
  Value<String> code,
  Value<String> title,
  Value<String?> type,
  Value<int> rowid,
});

final class $$CoursesTableReferences
    extends BaseReferences<_$AppDatabase, $CoursesTable, Course> {
  $$CoursesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SemestersTable _semesterIdTable(_$AppDatabase db) =>
      db.semesters.createAlias('courses__semester_id__semesters__id');

  $$SemestersTableProcessedTableManager get semesterId {
    final $_column = $_itemColumn<int>('semester_id')!;

    final manager = $$SemestersTableTableManager(
      $_db,
      $_db.semesters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_semesterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CoursesTableFilterComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  $$SemestersTableFilterComposer get semesterId {
    final $$SemestersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.semesterId,
      referencedTable: $db.semesters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SemestersTableFilterComposer(
            $db: $db,
            $table: $db.semesters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CoursesTableOrderingComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  $$SemestersTableOrderingComposer get semesterId {
    final $$SemestersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.semesterId,
      referencedTable: $db.semesters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SemestersTableOrderingComposer(
            $db: $db,
            $table: $db.semesters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CoursesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  $$SemestersTableAnnotationComposer get semesterId {
    final $$SemestersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.semesterId,
      referencedTable: $db.semesters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SemestersTableAnnotationComposer(
            $db: $db,
            $table: $db.semesters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CoursesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CoursesTable,
          Course,
          $$CoursesTableFilterComposer,
          $$CoursesTableOrderingComposer,
          $$CoursesTableAnnotationComposer,
          $$CoursesTableCreateCompanionBuilder,
          $$CoursesTableUpdateCompanionBuilder,
          (Course, $$CoursesTableReferences),
          Course,
          PrefetchHooks Function({bool semesterId})
        > {
  $$CoursesTableTableManager(_$AppDatabase db, $CoursesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CoursesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CoursesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CoursesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> semesterId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> type = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CoursesCompanion(
                semesterId: semesterId,
                code: code,
                title: title,
                type: type,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int semesterId,
                required String code,
                required String title,
                Value<String?> type = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CoursesCompanion.insert(
                semesterId: semesterId,
                code: code,
                title: title,
                type: type,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CoursesTable, Course>(table),
                  $$CoursesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({semesterId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (semesterId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.semesterId,
                        referencedTable: $$CoursesTableReferences
                            ._semesterIdTable(db),
                        referencedColumn: $$CoursesTableReferences
                            ._semesterIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CoursesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CoursesTable,
      Course,
      $$CoursesTableFilterComposer,
      $$CoursesTableOrderingComposer,
      $$CoursesTableAnnotationComposer,
      $$CoursesTableCreateCompanionBuilder,
      $$CoursesTableUpdateCompanionBuilder,
      (Course, $$CoursesTableReferences),
      Course,
      PrefetchHooks Function({bool semesterId})
    >;
typedef $$ClassSectionsTableCreateCompanionBuilder =
    ClassSectionsCompanion Function({
      required String classId,
      required int semesterId,
      required String courseCode,
      required List<String> slots,
      Value<String?> venue,
      Value<String?> faculty,
      Value<String?> school,
      Value<int> rowid,
    });
typedef $$ClassSectionsTableUpdateCompanionBuilder =
    ClassSectionsCompanion Function({
      Value<String> classId,
      Value<int> semesterId,
      Value<String> courseCode,
      Value<List<String>> slots,
      Value<String?> venue,
      Value<String?> faculty,
      Value<String?> school,
      Value<int> rowid,
    });

final class $$ClassSectionsTableReferences
    extends BaseReferences<_$AppDatabase, $ClassSectionsTable, ClassSection> {
  $$ClassSectionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SemestersTable _semesterIdTable(_$AppDatabase db) =>
      db.semesters.createAlias('class_sections__semester_id__semesters__id');

  $$SemestersTableProcessedTableManager get semesterId {
    final $_column = $_itemColumn<int>('semester_id')!;

    final manager = $$SemestersTableTableManager(
      $_db,
      $_db.semesters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_semesterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SessionsTable, List<SessionRow>>
  _sessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessions,
    aliasName: 'class_sections__class_id__sessions__class_id',
  );

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager($_db, $_db.sessions).filter(
      (f) => f.classId.classId.sqlEquals($_itemColumn<String>('class_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DeadlinesTable, List<Deadline>>
  _deadlinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.deadlines,
    aliasName: 'class_sections__class_id__deadlines__class_id',
  );

  $$DeadlinesTableProcessedTableManager get deadlinesRefs {
    final manager = $$DeadlinesTableTableManager($_db, $_db.deadlines).filter(
      (f) => f.classId.classId.sqlEquals($_itemColumn<String>('class_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_deadlinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ClassSectionsTableFilterComposer
    extends Composer<_$AppDatabase, $ClassSectionsTable> {
  $$ClassSectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get slots => $composableBuilder(
    column: $table.slots,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get faculty => $composableBuilder(
    column: $table.faculty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get school => $composableBuilder(
    column: $table.school,
    builder: (column) => ColumnFilters(column),
  );

  $$SemestersTableFilterComposer get semesterId {
    final $$SemestersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.semesterId,
      referencedTable: $db.semesters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SemestersTableFilterComposer(
            $db: $db,
            $table: $db.semesters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sessionsRefs(
    Expression<bool> Function($$SessionsTableFilterComposer f) f,
  ) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> deadlinesRefs(
    Expression<bool> Function($$DeadlinesTableFilterComposer f) f,
  ) {
    final $$DeadlinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableFilterComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClassSectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClassSectionsTable> {
  $$ClassSectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slots => $composableBuilder(
    column: $table.slots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get faculty => $composableBuilder(
    column: $table.faculty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get school => $composableBuilder(
    column: $table.school,
    builder: (column) => ColumnOrderings(column),
  );

  $$SemestersTableOrderingComposer get semesterId {
    final $$SemestersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.semesterId,
      referencedTable: $db.semesters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SemestersTableOrderingComposer(
            $db: $db,
            $table: $db.semesters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClassSectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClassSectionsTable> {
  $$ClassSectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get classId =>
      $composableBuilder(column: $table.classId, builder: (column) => column);

  GeneratedColumn<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<String>, String> get slots =>
      $composableBuilder(column: $table.slots, builder: (column) => column);

  GeneratedColumn<String> get venue =>
      $composableBuilder(column: $table.venue, builder: (column) => column);

  GeneratedColumn<String> get faculty =>
      $composableBuilder(column: $table.faculty, builder: (column) => column);

  GeneratedColumn<String> get school =>
      $composableBuilder(column: $table.school, builder: (column) => column);

  $$SemestersTableAnnotationComposer get semesterId {
    final $$SemestersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.semesterId,
      referencedTable: $db.semesters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SemestersTableAnnotationComposer(
            $db: $db,
            $table: $db.semesters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sessionsRefs<T extends Object>(
    Expression<T> Function($$SessionsTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> deadlinesRefs<T extends Object>(
    Expression<T> Function($$DeadlinesTableAnnotationComposer a) f,
  ) {
    final $$DeadlinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableAnnotationComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClassSectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClassSectionsTable,
          ClassSection,
          $$ClassSectionsTableFilterComposer,
          $$ClassSectionsTableOrderingComposer,
          $$ClassSectionsTableAnnotationComposer,
          $$ClassSectionsTableCreateCompanionBuilder,
          $$ClassSectionsTableUpdateCompanionBuilder,
          (ClassSection, $$ClassSectionsTableReferences),
          ClassSection,
          PrefetchHooks Function({
            bool semesterId,
            bool sessionsRefs,
            bool deadlinesRefs,
          })
        > {
  $$ClassSectionsTableTableManager(_$AppDatabase db, $ClassSectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClassSectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClassSectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClassSectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> classId = const Value.absent(),
                Value<int> semesterId = const Value.absent(),
                Value<String> courseCode = const Value.absent(),
                Value<List<String>> slots = const Value.absent(),
                Value<String?> venue = const Value.absent(),
                Value<String?> faculty = const Value.absent(),
                Value<String?> school = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClassSectionsCompanion(
                classId: classId,
                semesterId: semesterId,
                courseCode: courseCode,
                slots: slots,
                venue: venue,
                faculty: faculty,
                school: school,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String classId,
                required int semesterId,
                required String courseCode,
                required List<String> slots,
                Value<String?> venue = const Value.absent(),
                Value<String?> faculty = const Value.absent(),
                Value<String?> school = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClassSectionsCompanion.insert(
                classId: classId,
                semesterId: semesterId,
                courseCode: courseCode,
                slots: slots,
                venue: venue,
                faculty: faculty,
                school: school,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClassSectionsTable, ClassSection>(table),
                  $$ClassSectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                semesterId = false,
                sessionsRefs = false,
                deadlinesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionsRefs) db.sessions,
                    if (deadlinesRefs) db.deadlines,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (semesterId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.semesterId,
                            referencedTable: $$ClassSectionsTableReferences
                                ._semesterIdTable(db),
                            referencedColumn: $$ClassSectionsTableReferences
                                ._semesterIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ClassSection,
                          $ClassSectionsTable,
                          SessionRow,
                          $SessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClassSectionsTableReferences
                              ._sessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClassSectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionsRefs,
                          currentColumn: 'class_id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                      if (deadlinesRefs)
                        await $_getPrefetchedDataByColumns<
                          ClassSection,
                          $ClassSectionsTable,
                          Deadline,
                          $DeadlinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClassSectionsTableReferences
                              ._deadlinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClassSectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).deadlinesRefs,
                          currentColumn: 'class_id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ClassSectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClassSectionsTable,
      ClassSection,
      $$ClassSectionsTableFilterComposer,
      $$ClassSectionsTableOrderingComposer,
      $$ClassSectionsTableAnnotationComposer,
      $$ClassSectionsTableCreateCompanionBuilder,
      $$ClassSectionsTableUpdateCompanionBuilder,
      (ClassSection, $$ClassSectionsTableReferences),
      ClassSection,
      PrefetchHooks Function({
        bool semesterId,
        bool sessionsRefs,
        bool deadlinesRefs,
      })
    >;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  required int semesterId,
  Value<String?> classId,
  required String courseCode,
  required int weekday,
  required int startMin,
  required int endMin,
  required String slot,
  required String kind,
  Value<String?> venue,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<int> semesterId,
  Value<String?> classId,
  Value<String> courseCode,
  Value<int> weekday,
  Value<int> startMin,
  Value<int> endMin,
  Value<String> slot,
  Value<String> kind,
  Value<String?> venue,
});

final class $$SessionsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionsTable, SessionRow> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SemestersTable _semesterIdTable(_$AppDatabase db) =>
      db.semesters.createAlias('sessions__semester_id__semesters__id');

  $$SemestersTableProcessedTableManager get semesterId {
    final $_column = $_itemColumn<int>('semester_id')!;

    final manager = $$SemestersTableTableManager(
      $_db,
      $_db.semesters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_semesterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ClassSectionsTable _classIdTable(_$AppDatabase db) => db.classSections
      .createAlias('sessions__class_id__class_sections__class_id');

  $$ClassSectionsTableProcessedTableManager? get classId {
    final $_column = $_itemColumn<String>('class_id');
    if ($_column == null) return null;
    final manager = $$ClassSectionsTableTableManager(
      $_db,
      $_db.classSections,
    ).filter((f) => f.classId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_classIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMin => $composableBuilder(
    column: $table.startMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMin => $composableBuilder(
    column: $table.endMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnFilters(column),
  );

  $$SemestersTableFilterComposer get semesterId {
    final $$SemestersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.semesterId,
      referencedTable: $db.semesters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SemestersTableFilterComposer(
            $db: $db,
            $table: $db.semesters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClassSectionsTableFilterComposer get classId {
    final $$ClassSectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableFilterComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMin => $composableBuilder(
    column: $table.startMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMin => $composableBuilder(
    column: $table.endMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnOrderings(column),
  );

  $$SemestersTableOrderingComposer get semesterId {
    final $$SemestersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.semesterId,
      referencedTable: $db.semesters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SemestersTableOrderingComposer(
            $db: $db,
            $table: $db.semesters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClassSectionsTableOrderingComposer get classId {
    final $$ClassSectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableOrderingComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<int> get startMin =>
      $composableBuilder(column: $table.startMin, builder: (column) => column);

  GeneratedColumn<int> get endMin =>
      $composableBuilder(column: $table.endMin, builder: (column) => column);

  GeneratedColumn<String> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get venue =>
      $composableBuilder(column: $table.venue, builder: (column) => column);

  $$SemestersTableAnnotationComposer get semesterId {
    final $$SemestersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.semesterId,
      referencedTable: $db.semesters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SemestersTableAnnotationComposer(
            $db: $db,
            $table: $db.semesters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClassSectionsTableAnnotationComposer get classId {
    final $$ClassSectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTable,
          SessionRow,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (SessionRow, $$SessionsTableReferences),
          SessionRow,
          PrefetchHooks Function({bool semesterId, bool classId})
        > {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> semesterId = const Value.absent(),
                Value<String?> classId = const Value.absent(),
                Value<String> courseCode = const Value.absent(),
                Value<int> weekday = const Value.absent(),
                Value<int> startMin = const Value.absent(),
                Value<int> endMin = const Value.absent(),
                Value<String> slot = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> venue = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                semesterId: semesterId,
                classId: classId,
                courseCode: courseCode,
                weekday: weekday,
                startMin: startMin,
                endMin: endMin,
                slot: slot,
                kind: kind,
                venue: venue,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int semesterId,
                Value<String?> classId = const Value.absent(),
                required String courseCode,
                required int weekday,
                required int startMin,
                required int endMin,
                required String slot,
                required String kind,
                Value<String?> venue = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                semesterId: semesterId,
                classId: classId,
                courseCode: courseCode,
                weekday: weekday,
                startMin: startMin,
                endMin: endMin,
                slot: slot,
                kind: kind,
                venue: venue,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, SessionRow>(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({semesterId = false, classId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (semesterId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.semesterId,
                        referencedTable: $$SessionsTableReferences
                            ._semesterIdTable(db),
                        referencedColumn: $$SessionsTableReferences
                            ._semesterIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (classId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.classId,
                        referencedTable: $$SessionsTableReferences
                            ._classIdTable(db),
                        referencedColumn: $$SessionsTableReferences
                            ._classIdTable(db)
                            .classId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTable,
      SessionRow,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (SessionRow, $$SessionsTableReferences),
      SessionRow,
      PrefetchHooks Function({bool semesterId, bool classId})
    >;
typedef $$PeriodsTableCreateCompanionBuilder = PeriodsCompanion Function({
  Value<int> id,
  required int semesterId,
  required PeriodKind kind,
  required String name,
  required DateTime startDate,
  required DateTime endDate,
});
typedef $$PeriodsTableUpdateCompanionBuilder = PeriodsCompanion Function({
  Value<int> id,
  Value<int> semesterId,
  Value<PeriodKind> kind,
  Value<String> name,
  Value<DateTime> startDate,
  Value<DateTime> endDate,
});

final class $$PeriodsTableReferences
    extends BaseReferences<_$AppDatabase, $PeriodsTable, Period> {
  $$PeriodsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SemestersTable _semesterIdTable(_$AppDatabase db) =>
      db.semesters.createAlias('periods__semester_id__semesters__id');

  $$SemestersTableProcessedTableManager get semesterId {
    final $_column = $_itemColumn<int>('semester_id')!;

    final manager = $$SemestersTableTableManager(
      $_db,
      $_db.semesters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_semesterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PeriodsTableFilterComposer
    extends Composer<_$AppDatabase, $PeriodsTable> {
  $$PeriodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PeriodKind, PeriodKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  $$SemestersTableFilterComposer get semesterId {
    final $$SemestersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.semesterId,
      referencedTable: $db.semesters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SemestersTableFilterComposer(
            $db: $db,
            $table: $db.semesters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PeriodsTableOrderingComposer
    extends Composer<_$AppDatabase, $PeriodsTable> {
  $$PeriodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$SemestersTableOrderingComposer get semesterId {
    final $$SemestersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.semesterId,
      referencedTable: $db.semesters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SemestersTableOrderingComposer(
            $db: $db,
            $table: $db.semesters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PeriodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PeriodsTable> {
  $$PeriodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PeriodKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  $$SemestersTableAnnotationComposer get semesterId {
    final $$SemestersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.semesterId,
      referencedTable: $db.semesters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SemestersTableAnnotationComposer(
            $db: $db,
            $table: $db.semesters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PeriodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PeriodsTable,
          Period,
          $$PeriodsTableFilterComposer,
          $$PeriodsTableOrderingComposer,
          $$PeriodsTableAnnotationComposer,
          $$PeriodsTableCreateCompanionBuilder,
          $$PeriodsTableUpdateCompanionBuilder,
          (Period, $$PeriodsTableReferences),
          Period,
          PrefetchHooks Function({bool semesterId})
        > {
  $$PeriodsTableTableManager(_$AppDatabase db, $PeriodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeriodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeriodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeriodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> semesterId = const Value.absent(),
                Value<PeriodKind> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> endDate = const Value.absent(),
              }) => PeriodsCompanion(
                id: id,
                semesterId: semesterId,
                kind: kind,
                name: name,
                startDate: startDate,
                endDate: endDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int semesterId,
                required PeriodKind kind,
                required String name,
                required DateTime startDate,
                required DateTime endDate,
              }) => PeriodsCompanion.insert(
                id: id,
                semesterId: semesterId,
                kind: kind,
                name: name,
                startDate: startDate,
                endDate: endDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PeriodsTable, Period>(table),
                  $$PeriodsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({semesterId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (semesterId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.semesterId,
                        referencedTable: $$PeriodsTableReferences
                            ._semesterIdTable(db),
                        referencedColumn: $$PeriodsTableReferences
                            ._semesterIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PeriodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PeriodsTable,
      Period,
      $$PeriodsTableFilterComposer,
      $$PeriodsTableOrderingComposer,
      $$PeriodsTableAnnotationComposer,
      $$PeriodsTableCreateCompanionBuilder,
      $$PeriodsTableUpdateCompanionBuilder,
      (Period, $$PeriodsTableReferences),
      Period,
      PrefetchHooks Function({bool semesterId})
    >;
typedef $$MediaItemsTableCreateCompanionBuilder = MediaItemsCompanion Function({
  required String assetId,
  Value<DateTime?> takenAt,
  required MediaSource source,
  Value<String?> relativePath,
  Value<bool> isScreenshot,
  Value<int?> width,
  Value<int?> height,
  Value<double?> blurScore,
  Value<String?> phash,
  Value<bool?> isLecture,
  Value<double?> lectureConf,
  Value<String?> ocrText,
  Value<DocType?> docType,
  Value<String?> classId,
  Value<String?> suggestedClassId,
  Value<double?> assignConfidence,
  Value<AssignSource?> assignSource,
  Value<MediaStatus> status,
  Value<bool> userCorrected,
  Value<String?> note,
  Value<DateTime?> lastSeenAt,
  Value<int> rowid,
});
typedef $$MediaItemsTableUpdateCompanionBuilder = MediaItemsCompanion Function({
  Value<String> assetId,
  Value<DateTime?> takenAt,
  Value<MediaSource> source,
  Value<String?> relativePath,
  Value<bool> isScreenshot,
  Value<int?> width,
  Value<int?> height,
  Value<double?> blurScore,
  Value<String?> phash,
  Value<bool?> isLecture,
  Value<double?> lectureConf,
  Value<String?> ocrText,
  Value<DocType?> docType,
  Value<String?> classId,
  Value<String?> suggestedClassId,
  Value<double?> assignConfidence,
  Value<AssignSource?> assignSource,
  Value<MediaStatus> status,
  Value<bool> userCorrected,
  Value<String?> note,
  Value<DateTime?> lastSeenAt,
  Value<int> rowid,
});

final class $$MediaItemsTableReferences
    extends BaseReferences<_$AppDatabase, $MediaItemsTable, MediaItem> {
  $$MediaItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ClassSectionsTable _classIdTable(_$AppDatabase db) => db.classSections
      .createAlias('media_items__class_id__class_sections__class_id');

  $$ClassSectionsTableProcessedTableManager? get classId {
    final $_column = $_itemColumn<String>('class_id');
    if ($_column == null) return null;
    final manager = $$ClassSectionsTableTableManager(
      $_db,
      $_db.classSections,
    ).filter((f) => f.classId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_classIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ClassSectionsTable _suggestedClassIdTable(_$AppDatabase db) => db
      .classSections
      .createAlias('media_items__suggested_class_id__class_sections__class_id');

  $$ClassSectionsTableProcessedTableManager? get suggestedClassId {
    final $_column = $_itemColumn<String>('suggested_class_id');
    if ($_column == null) return null;
    final manager = $$ClassSectionsTableTableManager(
      $_db,
      $_db.classSections,
    ).filter((f) => f.classId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_suggestedClassIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DeadlinesTable, List<Deadline>>
  _deadlinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.deadlines,
    aliasName: 'media_items__asset_id__deadlines__source_media_id',
  );

  $$DeadlinesTableProcessedTableManager get deadlinesRefs {
    final manager = $$DeadlinesTableTableManager($_db, $_db.deadlines).filter(
      (f) =>
          f.sourceMediaId.assetId.sqlEquals($_itemColumn<String>('asset_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_deadlinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MediaItemsTableFilterComposer
    extends Composer<_$AppDatabase, $MediaItemsTable> {
  $$MediaItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MediaSource, MediaSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isScreenshot => $composableBuilder(
    column: $table.isScreenshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get blurScore => $composableBuilder(
    column: $table.blurScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phash => $composableBuilder(
    column: $table.phash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLecture => $composableBuilder(
    column: $table.isLecture,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lectureConf => $composableBuilder(
    column: $table.lectureConf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ocrText => $composableBuilder(
    column: $table.ocrText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DocType?, DocType, String> get docType =>
      $composableBuilder(
        column: $table.docType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get assignConfidence => $composableBuilder(
    column: $table.assignConfidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AssignSource?, AssignSource, String>
  get assignSource => $composableBuilder(
    column: $table.assignSource,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<MediaStatus, MediaStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get userCorrected => $composableBuilder(
    column: $table.userCorrected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ClassSectionsTableFilterComposer get classId {
    final $$ClassSectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableFilterComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClassSectionsTableFilterComposer get suggestedClassId {
    final $$ClassSectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.suggestedClassId,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableFilterComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> deadlinesRefs(
    Expression<bool> Function($$DeadlinesTableFilterComposer f) f,
  ) {
    final $$DeadlinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.sourceMediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableFilterComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaItemsTable> {
  $$MediaItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isScreenshot => $composableBuilder(
    column: $table.isScreenshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get blurScore => $composableBuilder(
    column: $table.blurScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phash => $composableBuilder(
    column: $table.phash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLecture => $composableBuilder(
    column: $table.isLecture,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lectureConf => $composableBuilder(
    column: $table.lectureConf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ocrText => $composableBuilder(
    column: $table.ocrText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get docType => $composableBuilder(
    column: $table.docType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get assignConfidence => $composableBuilder(
    column: $table.assignConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assignSource => $composableBuilder(
    column: $table.assignSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get userCorrected => $composableBuilder(
    column: $table.userCorrected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClassSectionsTableOrderingComposer get classId {
    final $$ClassSectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableOrderingComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClassSectionsTableOrderingComposer get suggestedClassId {
    final $$ClassSectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.suggestedClassId,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableOrderingComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaItemsTable> {
  $$MediaItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MediaSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isScreenshot => $composableBuilder(
    column: $table.isScreenshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<double> get blurScore =>
      $composableBuilder(column: $table.blurScore, builder: (column) => column);

  GeneratedColumn<String> get phash =>
      $composableBuilder(column: $table.phash, builder: (column) => column);

  GeneratedColumn<bool> get isLecture =>
      $composableBuilder(column: $table.isLecture, builder: (column) => column);

  GeneratedColumn<double> get lectureConf => $composableBuilder(
    column: $table.lectureConf,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ocrText =>
      $composableBuilder(column: $table.ocrText, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DocType?, String> get docType =>
      $composableBuilder(column: $table.docType, builder: (column) => column);

  GeneratedColumn<double> get assignConfidence => $composableBuilder(
    column: $table.assignConfidence,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<AssignSource?, String> get assignSource =>
      $composableBuilder(
        column: $table.assignSource,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<MediaStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get userCorrected => $composableBuilder(
    column: $table.userCorrected,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );

  $$ClassSectionsTableAnnotationComposer get classId {
    final $$ClassSectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClassSectionsTableAnnotationComposer get suggestedClassId {
    final $$ClassSectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.suggestedClassId,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> deadlinesRefs<T extends Object>(
    Expression<T> Function($$DeadlinesTableAnnotationComposer a) f,
  ) {
    final $$DeadlinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.sourceMediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableAnnotationComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaItemsTable,
          MediaItem,
          $$MediaItemsTableFilterComposer,
          $$MediaItemsTableOrderingComposer,
          $$MediaItemsTableAnnotationComposer,
          $$MediaItemsTableCreateCompanionBuilder,
          $$MediaItemsTableUpdateCompanionBuilder,
          (MediaItem, $$MediaItemsTableReferences),
          MediaItem,
          PrefetchHooks Function({
            bool classId,
            bool suggestedClassId,
            bool deadlinesRefs,
          })
        > {
  $$MediaItemsTableTableManager(_$AppDatabase db, $MediaItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> assetId = const Value.absent(),
                Value<DateTime?> takenAt = const Value.absent(),
                Value<MediaSource> source = const Value.absent(),
                Value<String?> relativePath = const Value.absent(),
                Value<bool> isScreenshot = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<double?> blurScore = const Value.absent(),
                Value<String?> phash = const Value.absent(),
                Value<bool?> isLecture = const Value.absent(),
                Value<double?> lectureConf = const Value.absent(),
                Value<String?> ocrText = const Value.absent(),
                Value<DocType?> docType = const Value.absent(),
                Value<String?> classId = const Value.absent(),
                Value<String?> suggestedClassId = const Value.absent(),
                Value<double?> assignConfidence = const Value.absent(),
                Value<AssignSource?> assignSource = const Value.absent(),
                Value<MediaStatus> status = const Value.absent(),
                Value<bool> userCorrected = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime?> lastSeenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaItemsCompanion(
                assetId: assetId,
                takenAt: takenAt,
                source: source,
                relativePath: relativePath,
                isScreenshot: isScreenshot,
                width: width,
                height: height,
                blurScore: blurScore,
                phash: phash,
                isLecture: isLecture,
                lectureConf: lectureConf,
                ocrText: ocrText,
                docType: docType,
                classId: classId,
                suggestedClassId: suggestedClassId,
                assignConfidence: assignConfidence,
                assignSource: assignSource,
                status: status,
                userCorrected: userCorrected,
                note: note,
                lastSeenAt: lastSeenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String assetId,
                Value<DateTime?> takenAt = const Value.absent(),
                required MediaSource source,
                Value<String?> relativePath = const Value.absent(),
                Value<bool> isScreenshot = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<double?> blurScore = const Value.absent(),
                Value<String?> phash = const Value.absent(),
                Value<bool?> isLecture = const Value.absent(),
                Value<double?> lectureConf = const Value.absent(),
                Value<String?> ocrText = const Value.absent(),
                Value<DocType?> docType = const Value.absent(),
                Value<String?> classId = const Value.absent(),
                Value<String?> suggestedClassId = const Value.absent(),
                Value<double?> assignConfidence = const Value.absent(),
                Value<AssignSource?> assignSource = const Value.absent(),
                Value<MediaStatus> status = const Value.absent(),
                Value<bool> userCorrected = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime?> lastSeenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaItemsCompanion.insert(
                assetId: assetId,
                takenAt: takenAt,
                source: source,
                relativePath: relativePath,
                isScreenshot: isScreenshot,
                width: width,
                height: height,
                blurScore: blurScore,
                phash: phash,
                isLecture: isLecture,
                lectureConf: lectureConf,
                ocrText: ocrText,
                docType: docType,
                classId: classId,
                suggestedClassId: suggestedClassId,
                assignConfidence: assignConfidence,
                assignSource: assignSource,
                status: status,
                userCorrected: userCorrected,
                note: note,
                lastSeenAt: lastSeenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaItemsTable, MediaItem>(table),
                  $$MediaItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                classId = false,
                suggestedClassId = false,
                deadlinesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (deadlinesRefs) db.deadlines],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (classId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.classId,
                            referencedTable: $$MediaItemsTableReferences
                                ._classIdTable(db),
                            referencedColumn: $$MediaItemsTableReferences
                                ._classIdTable(db)
                                .classId,
                          ) as T;
                        }
                        if (suggestedClassId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.suggestedClassId,
                            referencedTable: $$MediaItemsTableReferences
                                ._suggestedClassIdTable(db),
                            referencedColumn: $$MediaItemsTableReferences
                                ._suggestedClassIdTable(db)
                                .classId,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (deadlinesRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaItem,
                          $MediaItemsTable,
                          Deadline,
                          $DeadlinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaItemsTableReferences
                              ._deadlinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).deadlinesRefs,
                          currentColumn: 'asset_id',
                          referencedColumn: 'source_media_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MediaItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaItemsTable,
      MediaItem,
      $$MediaItemsTableFilterComposer,
      $$MediaItemsTableOrderingComposer,
      $$MediaItemsTableAnnotationComposer,
      $$MediaItemsTableCreateCompanionBuilder,
      $$MediaItemsTableUpdateCompanionBuilder,
      (MediaItem, $$MediaItemsTableReferences),
      MediaItem,
      PrefetchHooks Function({
        bool classId,
        bool suggestedClassId,
        bool deadlinesRefs,
      })
    >;
typedef $$DeadlinesTableCreateCompanionBuilder = DeadlinesCompanion Function({
  Value<int> id,
  Value<String?> classId,
  required DeadlineKind kind,
  required String title,
  Value<String?> note,
  required DateTime dueAt,
  Value<bool> isDone,
  required DeadlineSource source,
  Value<String?> sourceMediaId,
  Value<List<int>> reminders,
  Value<List<int>> notificationIds,
  Value<String?> calendarEventId,
  required DateTime createdAt,
});
typedef $$DeadlinesTableUpdateCompanionBuilder = DeadlinesCompanion Function({
  Value<int> id,
  Value<String?> classId,
  Value<DeadlineKind> kind,
  Value<String> title,
  Value<String?> note,
  Value<DateTime> dueAt,
  Value<bool> isDone,
  Value<DeadlineSource> source,
  Value<String?> sourceMediaId,
  Value<List<int>> reminders,
  Value<List<int>> notificationIds,
  Value<String?> calendarEventId,
  Value<DateTime> createdAt,
});

final class $$DeadlinesTableReferences
    extends BaseReferences<_$AppDatabase, $DeadlinesTable, Deadline> {
  $$DeadlinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ClassSectionsTable _classIdTable(_$AppDatabase db) => db.classSections
      .createAlias('deadlines__class_id__class_sections__class_id');

  $$ClassSectionsTableProcessedTableManager? get classId {
    final $_column = $_itemColumn<String>('class_id');
    if ($_column == null) return null;
    final manager = $$ClassSectionsTableTableManager(
      $_db,
      $_db.classSections,
    ).filter((f) => f.classId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_classIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MediaItemsTable _sourceMediaIdTable(_$AppDatabase db) => db.mediaItems
      .createAlias('deadlines__source_media_id__media_items__asset_id');

  $$MediaItemsTableProcessedTableManager? get sourceMediaId {
    final $_column = $_itemColumn<String>('source_media_id');
    if ($_column == null) return null;
    final manager = $$MediaItemsTableTableManager(
      $_db,
      $_db.mediaItems,
    ).filter((f) => f.assetId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceMediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DeadlinesTableFilterComposer
    extends Composer<_$AppDatabase, $DeadlinesTable> {
  $$DeadlinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DeadlineKind, DeadlineKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDone => $composableBuilder(
    column: $table.isDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DeadlineSource, DeadlineSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String> get reminders =>
      $composableBuilder(
        column: $table.reminders,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get notificationIds => $composableBuilder(
    column: $table.notificationIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get calendarEventId => $composableBuilder(
    column: $table.calendarEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ClassSectionsTableFilterComposer get classId {
    final $$ClassSectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableFilterComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaItemsTableFilterComposer get sourceMediaId {
    final $$MediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceMediaId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableFilterComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeadlinesTableOrderingComposer
    extends Composer<_$AppDatabase, $DeadlinesTable> {
  $$DeadlinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDone => $composableBuilder(
    column: $table.isDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminders => $composableBuilder(
    column: $table.reminders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notificationIds => $composableBuilder(
    column: $table.notificationIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calendarEventId => $composableBuilder(
    column: $table.calendarEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClassSectionsTableOrderingComposer get classId {
    final $$ClassSectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableOrderingComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaItemsTableOrderingComposer get sourceMediaId {
    final $$MediaItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceMediaId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableOrderingComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeadlinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeadlinesTable> {
  $$DeadlinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DeadlineKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<bool> get isDone =>
      $composableBuilder(column: $table.isDone, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DeadlineSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get reminders =>
      $composableBuilder(column: $table.reminders, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get notificationIds =>
      $composableBuilder(
        column: $table.notificationIds,
        builder: (column) => column,
      );

  GeneratedColumn<String> get calendarEventId => $composableBuilder(
    column: $table.calendarEventId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ClassSectionsTableAnnotationComposer get classId {
    final $$ClassSectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.classSections,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassSectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.classSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaItemsTableAnnotationComposer get sourceMediaId {
    final $$MediaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceMediaId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeadlinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeadlinesTable,
          Deadline,
          $$DeadlinesTableFilterComposer,
          $$DeadlinesTableOrderingComposer,
          $$DeadlinesTableAnnotationComposer,
          $$DeadlinesTableCreateCompanionBuilder,
          $$DeadlinesTableUpdateCompanionBuilder,
          (Deadline, $$DeadlinesTableReferences),
          Deadline,
          PrefetchHooks Function({bool classId, bool sourceMediaId})
        > {
  $$DeadlinesTableTableManager(_$AppDatabase db, $DeadlinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeadlinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeadlinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeadlinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> classId = const Value.absent(),
                Value<DeadlineKind> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<bool> isDone = const Value.absent(),
                Value<DeadlineSource> source = const Value.absent(),
                Value<String?> sourceMediaId = const Value.absent(),
                Value<List<int>> reminders = const Value.absent(),
                Value<List<int>> notificationIds = const Value.absent(),
                Value<String?> calendarEventId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DeadlinesCompanion(
                id: id,
                classId: classId,
                kind: kind,
                title: title,
                note: note,
                dueAt: dueAt,
                isDone: isDone,
                source: source,
                sourceMediaId: sourceMediaId,
                reminders: reminders,
                notificationIds: notificationIds,
                calendarEventId: calendarEventId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> classId = const Value.absent(),
                required DeadlineKind kind,
                required String title,
                Value<String?> note = const Value.absent(),
                required DateTime dueAt,
                Value<bool> isDone = const Value.absent(),
                required DeadlineSource source,
                Value<String?> sourceMediaId = const Value.absent(),
                Value<List<int>> reminders = const Value.absent(),
                Value<List<int>> notificationIds = const Value.absent(),
                Value<String?> calendarEventId = const Value.absent(),
                required DateTime createdAt,
              }) => DeadlinesCompanion.insert(
                id: id,
                classId: classId,
                kind: kind,
                title: title,
                note: note,
                dueAt: dueAt,
                isDone: isDone,
                source: source,
                sourceMediaId: sourceMediaId,
                reminders: reminders,
                notificationIds: notificationIds,
                calendarEventId: calendarEventId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeadlinesTable, Deadline>(table),
                  $$DeadlinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({classId = false, sourceMediaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (classId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.classId,
                        referencedTable: $$DeadlinesTableReferences
                            ._classIdTable(db),
                        referencedColumn: $$DeadlinesTableReferences
                            ._classIdTable(db)
                            .classId,
                      ) as T;
                    }
                    if (sourceMediaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceMediaId,
                        referencedTable: $$DeadlinesTableReferences
                            ._sourceMediaIdTable(db),
                        referencedColumn: $$DeadlinesTableReferences
                            ._sourceMediaIdTable(db)
                            .assetId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DeadlinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeadlinesTable,
      Deadline,
      $$DeadlinesTableFilterComposer,
      $$DeadlinesTableOrderingComposer,
      $$DeadlinesTableAnnotationComposer,
      $$DeadlinesTableCreateCompanionBuilder,
      $$DeadlinesTableUpdateCompanionBuilder,
      (Deadline, $$DeadlinesTableReferences),
      Deadline,
      PrefetchHooks Function({bool classId, bool sourceMediaId})
    >;
typedef $$AppKvTableCreateCompanionBuilder = AppKvCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$AppKvTableUpdateCompanionBuilder = AppKvCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$AppKvTableFilterComposer extends Composer<_$AppDatabase, $AppKvTable> {
  $$AppKvTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppKvTableOrderingComposer
    extends Composer<_$AppDatabase, $AppKvTable> {
  $$AppKvTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppKvTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppKvTable> {
  $$AppKvTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppKvTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppKvTable,
          AppKvData,
          $$AppKvTableFilterComposer,
          $$AppKvTableOrderingComposer,
          $$AppKvTableAnnotationComposer,
          $$AppKvTableCreateCompanionBuilder,
          $$AppKvTableUpdateCompanionBuilder,
          (AppKvData, BaseReferences<_$AppDatabase, $AppKvTable, AppKvData>),
          AppKvData,
          PrefetchHooks Function()
        > {
  $$AppKvTableTableManager(_$AppDatabase db, $AppKvTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppKvTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppKvTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppKvTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppKvCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => AppKvCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppKvTable, AppKvData>(table),
                  BaseReferences<_$AppDatabase, $AppKvTable, AppKvData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppKvTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppKvTable,
      AppKvData,
      $$AppKvTableFilterComposer,
      $$AppKvTableOrderingComposer,
      $$AppKvTableAnnotationComposer,
      $$AppKvTableCreateCompanionBuilder,
      $$AppKvTableUpdateCompanionBuilder,
      (AppKvData, BaseReferences<_$AppDatabase, $AppKvTable, AppKvData>),
      AppKvData,
      PrefetchHooks Function()
    >;
typedef $$AssignmentEventsTableCreateCompanionBuilder =
    AssignmentEventsCompanion Function({
      Value<int> id,
      required String assetId,
      Value<String?> fromClassId,
      Value<String?> toClassId,
      required AssignSource source,
      Value<double?> confidence,
      required DateTime at,
    });
typedef $$AssignmentEventsTableUpdateCompanionBuilder =
    AssignmentEventsCompanion Function({
      Value<int> id,
      Value<String> assetId,
      Value<String?> fromClassId,
      Value<String?> toClassId,
      Value<AssignSource> source,
      Value<double?> confidence,
      Value<DateTime> at,
    });

class $$AssignmentEventsTableFilterComposer
    extends Composer<_$AppDatabase, $AssignmentEventsTable> {
  $$AssignmentEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromClassId => $composableBuilder(
    column: $table.fromClassId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toClassId => $composableBuilder(
    column: $table.toClassId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AssignSource, AssignSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssignmentEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssignmentEventsTable> {
  $$AssignmentEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromClassId => $composableBuilder(
    column: $table.fromClassId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toClassId => $composableBuilder(
    column: $table.toClassId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssignmentEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssignmentEventsTable> {
  $$AssignmentEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<String> get fromClassId => $composableBuilder(
    column: $table.fromClassId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toClassId =>
      $composableBuilder(column: $table.toClassId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AssignSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$AssignmentEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssignmentEventsTable,
          AssignmentEvent,
          $$AssignmentEventsTableFilterComposer,
          $$AssignmentEventsTableOrderingComposer,
          $$AssignmentEventsTableAnnotationComposer,
          $$AssignmentEventsTableCreateCompanionBuilder,
          $$AssignmentEventsTableUpdateCompanionBuilder,
          (
            AssignmentEvent,
            BaseReferences<
              _$AppDatabase,
              $AssignmentEventsTable,
              AssignmentEvent
            >,
          ),
          AssignmentEvent,
          PrefetchHooks Function()
        > {
  $$AssignmentEventsTableTableManager(
    _$AppDatabase db,
    $AssignmentEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssignmentEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssignmentEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssignmentEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> assetId = const Value.absent(),
                Value<String?> fromClassId = const Value.absent(),
                Value<String?> toClassId = const Value.absent(),
                Value<AssignSource> source = const Value.absent(),
                Value<double?> confidence = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => AssignmentEventsCompanion(
                id: id,
                assetId: assetId,
                fromClassId: fromClassId,
                toClassId: toClassId,
                source: source,
                confidence: confidence,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String assetId,
                Value<String?> fromClassId = const Value.absent(),
                Value<String?> toClassId = const Value.absent(),
                required AssignSource source,
                Value<double?> confidence = const Value.absent(),
                required DateTime at,
              }) => AssignmentEventsCompanion.insert(
                id: id,
                assetId: assetId,
                fromClassId: fromClassId,
                toClassId: toClassId,
                source: source,
                confidence: confidence,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AssignmentEventsTable, AssignmentEvent>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AssignmentEventsTable,
                    AssignmentEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssignmentEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssignmentEventsTable,
      AssignmentEvent,
      $$AssignmentEventsTableFilterComposer,
      $$AssignmentEventsTableOrderingComposer,
      $$AssignmentEventsTableAnnotationComposer,
      $$AssignmentEventsTableCreateCompanionBuilder,
      $$AssignmentEventsTableUpdateCompanionBuilder,
      (
        AssignmentEvent,
        BaseReferences<_$AppDatabase, $AssignmentEventsTable, AssignmentEvent>,
      ),
      AssignmentEvent,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SemestersTableTableManager get semesters =>
      $$SemestersTableTableManager(_db, _db.semesters);
  $$CoursesTableTableManager get courses =>
      $$CoursesTableTableManager(_db, _db.courses);
  $$ClassSectionsTableTableManager get classSections =>
      $$ClassSectionsTableTableManager(_db, _db.classSections);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$PeriodsTableTableManager get periods =>
      $$PeriodsTableTableManager(_db, _db.periods);
  $$MediaItemsTableTableManager get mediaItems =>
      $$MediaItemsTableTableManager(_db, _db.mediaItems);
  $$DeadlinesTableTableManager get deadlines =>
      $$DeadlinesTableTableManager(_db, _db.deadlines);
  $$AppKvTableTableManager get appKv =>
      $$AppKvTableTableManager(_db, _db.appKv);
  $$AssignmentEventsTableTableManager get assignmentEvents =>
      $$AssignmentEventsTableTableManager(_db, _db.assignmentEvents);
}
