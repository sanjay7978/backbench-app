// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class MediaFts extends Table
    with TableInfo<MediaFts, MediaFt>, VirtualTableInfo<MediaFts, MediaFt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MediaFts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _ocrTextMeta = const VerificationMeta(
    'ocrText',
  );
  late final GeneratedColumn<String> ocrText = GeneratedColumn<String>(
    'ocr_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [assetId, ocrText, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_fts';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaFt> instance, {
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
    if (data.containsKey('ocr_text')) {
      context.handle(
        _ocrTextMeta,
        ocrText.isAcceptableOrUnknown(data['ocr_text']!, _ocrTextMeta),
      );
    } else if (isInserting) {
      context.missing(_ocrTextMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  MediaFt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaFt(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      ocrText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ocr_text'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
    );
  }

  @override
  MediaFts createAlias(String alias) {
    return MediaFts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs => 'fts5(asset_id UNINDEXED, ocr_text, note)';
}

class MediaFt extends DataClass implements Insertable<MediaFt> {
  final String assetId;
  final String ocrText;
  final String note;
  const MediaFt({
    required this.assetId,
    required this.ocrText,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<String>(assetId);
    map['ocr_text'] = Variable<String>(ocrText);
    map['note'] = Variable<String>(note);
    return map;
  }

  MediaFtsCompanion toCompanion(bool nullToAbsent) {
    return MediaFtsCompanion(
      assetId: Value(assetId),
      ocrText: Value(ocrText),
      note: Value(note),
    );
  }

  factory MediaFt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaFt(
      assetId: serializer.fromJson<String>(json['asset_id']),
      ocrText: serializer.fromJson<String>(json['ocr_text']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'asset_id': serializer.toJson<String>(assetId),
      'ocr_text': serializer.toJson<String>(ocrText),
      'note': serializer.toJson<String>(note),
    };
  }

  MediaFt copyWith({String? assetId, String? ocrText, String? note}) => MediaFt(
    assetId: assetId ?? this.assetId,
    ocrText: ocrText ?? this.ocrText,
    note: note ?? this.note,
  );
  MediaFt copyWithCompanion(MediaFtsCompanion data) {
    return MediaFt(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      ocrText: data.ocrText.present ? data.ocrText.value : this.ocrText,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaFt(')
          ..write('assetId: $assetId, ')
          ..write('ocrText: $ocrText, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(assetId, ocrText, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaFt &&
          other.assetId == this.assetId &&
          other.ocrText == this.ocrText &&
          other.note == this.note);
}

class MediaFtsCompanion extends UpdateCompanion<MediaFt> {
  final Value<String> assetId;
  final Value<String> ocrText;
  final Value<String> note;
  final Value<int> rowid;
  const MediaFtsCompanion({
    this.assetId = const Value.absent(),
    this.ocrText = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaFtsCompanion.insert({
    required String assetId,
    required String ocrText,
    required String note,
    this.rowid = const Value.absent(),
  }) : assetId = Value(assetId),
       ocrText = Value(ocrText),
       note = Value(note);
  static Insertable<MediaFt> custom({
    Expression<String>? assetId,
    Expression<String>? ocrText,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (ocrText != null) 'ocr_text': ocrText,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaFtsCompanion copyWith({
    Value<String>? assetId,
    Value<String>? ocrText,
    Value<String>? note,
    Value<int>? rowid,
  }) {
    return MediaFtsCompanion(
      assetId: assetId ?? this.assetId,
      ocrText: ocrText ?? this.ocrText,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (ocrText.present) {
      map['ocr_text'] = Variable<String>(ocrText.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaFtsCompanion(')
          ..write('assetId: $assetId, ')
          ..write('ocrText: $ocrText, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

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
  late final GeneratedColumnWithTypeConverter<PeriodScope, String> scope =
      GeneratedColumn<String>(
        'scope',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(PeriodScope.academic.name),
      ).withConverter<PeriodScope>($PeriodsTable.$converterscope);
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    semesterId,
    kind,
    name,
    startDate,
    endDate,
    scope,
    origin,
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
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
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
      scope: $PeriodsTable.$converterscope.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}scope'],
        )!,
      ),
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
    );
  }

  @override
  $PeriodsTable createAlias(String alias) {
    return $PeriodsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PeriodKind, String, String> $converterkind =
      const EnumNameConverter<PeriodKind>(PeriodKind.values);
  static JsonTypeConverter2<PeriodScope, String, String> $converterscope =
      const EnumNameConverter<PeriodScope>(PeriodScope.values);
}

class Period extends DataClass implements Insertable<Period> {
  final int id;
  final int semesterId;
  final PeriodKind kind;
  final String name;
  final DateTime startDate;
  final DateTime endDate;

  /// 'academic' or 'personal' (R-D2.7); added in schema v3.
  final PeriodScope scope;

  /// 'calendar' when derived from an imported academic calendar; null =
  /// entered by hand. Added in schema v6.
  final String? origin;
  const Period({
    required this.id,
    required this.semesterId,
    required this.kind,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.scope,
    this.origin,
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
    {
      map['scope'] = Variable<String>(
        $PeriodsTable.$converterscope.toSql(scope),
      );
    }
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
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
      scope: Value(scope),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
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
      scope: $PeriodsTable.$converterscope.fromJson(
        serializer.fromJson<String>(json['scope']),
      ),
      origin: serializer.fromJson<String?>(json['origin']),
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
      'scope': serializer.toJson<String>(
        $PeriodsTable.$converterscope.toJson(scope),
      ),
      'origin': serializer.toJson<String?>(origin),
    };
  }

  Period copyWith({
    int? id,
    int? semesterId,
    PeriodKind? kind,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    PeriodScope? scope,
    Value<String?> origin = const Value.absent(),
  }) => Period(
    id: id ?? this.id,
    semesterId: semesterId ?? this.semesterId,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    scope: scope ?? this.scope,
    origin: origin.present ? origin.value : this.origin,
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
      scope: data.scope.present ? data.scope.value : this.scope,
      origin: data.origin.present ? data.origin.value : this.origin,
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
          ..write('endDate: $endDate, ')
          ..write('scope: $scope, ')
          ..write('origin: $origin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    semesterId,
    kind,
    name,
    startDate,
    endDate,
    scope,
    origin,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Period &&
          other.id == this.id &&
          other.semesterId == this.semesterId &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.scope == this.scope &&
          other.origin == this.origin);
}

class PeriodsCompanion extends UpdateCompanion<Period> {
  final Value<int> id;
  final Value<int> semesterId;
  final Value<PeriodKind> kind;
  final Value<String> name;
  final Value<DateTime> startDate;
  final Value<DateTime> endDate;
  final Value<PeriodScope> scope;
  final Value<String?> origin;
  const PeriodsCompanion({
    this.id = const Value.absent(),
    this.semesterId = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.scope = const Value.absent(),
    this.origin = const Value.absent(),
  });
  PeriodsCompanion.insert({
    this.id = const Value.absent(),
    required int semesterId,
    required PeriodKind kind,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    this.scope = const Value.absent(),
    this.origin = const Value.absent(),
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
    Expression<String>? scope,
    Expression<String>? origin,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (semesterId != null) 'semester_id': semesterId,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (scope != null) 'scope': scope,
      if (origin != null) 'origin': origin,
    });
  }

  PeriodsCompanion copyWith({
    Value<int>? id,
    Value<int>? semesterId,
    Value<PeriodKind>? kind,
    Value<String>? name,
    Value<DateTime>? startDate,
    Value<DateTime>? endDate,
    Value<PeriodScope>? scope,
    Value<String?>? origin,
  }) {
    return PeriodsCompanion(
      id: id ?? this.id,
      semesterId: semesterId ?? this.semesterId,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      scope: scope ?? this.scope,
      origin: origin ?? this.origin,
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
    if (scope.present) {
      map['scope'] = Variable<String>(
        $PeriodsTable.$converterscope.toSql(scope.value),
      );
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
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
          ..write('endDate: $endDate, ')
          ..write('scope: $scope, ')
          ..write('origin: $origin')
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
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pipelineVersionMeta = const VerificationMeta(
    'pipelineVersion',
  );
  @override
  late final GeneratedColumn<int> pipelineVersion = GeneratedColumn<int>(
    'pipeline_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _assignDebugMeta = const VerificationMeta(
    'assignDebug',
  );
  @override
  late final GeneratedColumn<String> assignDebug = GeneratedColumn<String>(
    'assign_debug',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> tags =
      GeneratedColumn<String>(
        'tags',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($MediaItemsTable.$convertertags);
  static const VerificationMeta _visualTypeMeta = const VerificationMeta(
    'visualType',
  );
  @override
  late final GeneratedColumn<String> visualType = GeneratedColumn<String>(
    'visual_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visualConfMeta = const VerificationMeta(
    'visualConf',
  );
  @override
  late final GeneratedColumn<double> visualConf = GeneratedColumn<double>(
    'visual_conf',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ocrConfMeta = const VerificationMeta(
    'ocrConf',
  );
  @override
  late final GeneratedColumn<double> ocrConf = GeneratedColumn<double>(
    'ocr_conf',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _duplicateOfMeta = const VerificationMeta(
    'duplicateOf',
  );
  @override
  late final GeneratedColumn<String> duplicateOf = GeneratedColumn<String>(
    'duplicate_of',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_items (asset_id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _secondSuggestedClassIdMeta =
      const VerificationMeta('secondSuggestedClassId');
  @override
  late final GeneratedColumn<String> secondSuggestedClassId =
      GeneratedColumn<String>(
        'second_suggested_class_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES class_sections (class_id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _portionMeta = const VerificationMeta(
    'portion',
  );
  @override
  late final GeneratedColumn<String> portion = GeneratedColumn<String>(
    'portion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ocrBlocksMeta = const VerificationMeta(
    'ocrBlocks',
  );
  @override
  late final GeneratedColumn<String> ocrBlocks = GeneratedColumn<String>(
    'ocr_blocks',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelsMeta = const VerificationMeta('labels');
  @override
  late final GeneratedColumn<String> labels = GeneratedColumn<String>(
    'labels',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _faceRatioMeta = const VerificationMeta(
    'faceRatio',
  );
  @override
  late final GeneratedColumn<double> faceRatio = GeneratedColumn<double>(
    'face_ratio',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _textNormMeta = const VerificationMeta(
    'textNorm',
  );
  @override
  late final GeneratedColumn<String> textNorm = GeneratedColumn<String>(
    'text_norm',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
    modifiedAt,
    pipelineVersion,
    assignDebug,
    tags,
    visualType,
    visualConf,
    ocrConf,
    duplicateOf,
    secondSuggestedClassId,
    portion,
    ocrBlocks,
    labels,
    faceRatio,
    textNorm,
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
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    }
    if (data.containsKey('pipeline_version')) {
      context.handle(
        _pipelineVersionMeta,
        pipelineVersion.isAcceptableOrUnknown(
          data['pipeline_version']!,
          _pipelineVersionMeta,
        ),
      );
    }
    if (data.containsKey('assign_debug')) {
      context.handle(
        _assignDebugMeta,
        assignDebug.isAcceptableOrUnknown(
          data['assign_debug']!,
          _assignDebugMeta,
        ),
      );
    }
    if (data.containsKey('visual_type')) {
      context.handle(
        _visualTypeMeta,
        visualType.isAcceptableOrUnknown(data['visual_type']!, _visualTypeMeta),
      );
    }
    if (data.containsKey('visual_conf')) {
      context.handle(
        _visualConfMeta,
        visualConf.isAcceptableOrUnknown(data['visual_conf']!, _visualConfMeta),
      );
    }
    if (data.containsKey('ocr_conf')) {
      context.handle(
        _ocrConfMeta,
        ocrConf.isAcceptableOrUnknown(data['ocr_conf']!, _ocrConfMeta),
      );
    }
    if (data.containsKey('duplicate_of')) {
      context.handle(
        _duplicateOfMeta,
        duplicateOf.isAcceptableOrUnknown(
          data['duplicate_of']!,
          _duplicateOfMeta,
        ),
      );
    }
    if (data.containsKey('second_suggested_class_id')) {
      context.handle(
        _secondSuggestedClassIdMeta,
        secondSuggestedClassId.isAcceptableOrUnknown(
          data['second_suggested_class_id']!,
          _secondSuggestedClassIdMeta,
        ),
      );
    }
    if (data.containsKey('portion')) {
      context.handle(
        _portionMeta,
        portion.isAcceptableOrUnknown(data['portion']!, _portionMeta),
      );
    }
    if (data.containsKey('ocr_blocks')) {
      context.handle(
        _ocrBlocksMeta,
        ocrBlocks.isAcceptableOrUnknown(data['ocr_blocks']!, _ocrBlocksMeta),
      );
    }
    if (data.containsKey('labels')) {
      context.handle(
        _labelsMeta,
        labels.isAcceptableOrUnknown(data['labels']!, _labelsMeta),
      );
    }
    if (data.containsKey('face_ratio')) {
      context.handle(
        _faceRatioMeta,
        faceRatio.isAcceptableOrUnknown(data['face_ratio']!, _faceRatioMeta),
      );
    }
    if (data.containsKey('text_norm')) {
      context.handle(
        _textNormMeta,
        textNorm.isAcceptableOrUnknown(data['text_norm']!, _textNormMeta),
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
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      ),
      pipelineVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pipeline_version'],
      )!,
      assignDebug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assign_debug'],
      ),
      tags: $MediaItemsTable.$convertertags.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tags'],
        )!,
      ),
      visualType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visual_type'],
      ),
      visualConf: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}visual_conf'],
      ),
      ocrConf: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ocr_conf'],
      ),
      duplicateOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}duplicate_of'],
      ),
      secondSuggestedClassId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}second_suggested_class_id'],
      ),
      portion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}portion'],
      ),
      ocrBlocks: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ocr_blocks'],
      ),
      labels: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}labels'],
      ),
      faceRatio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}face_ratio'],
      ),
      textNorm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_norm'],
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
  static TypeConverter<List<String>, String> $convertertags =
      const StringListConverter();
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

  /// Gallery modified time (UTC), for R-C7 "skip unchanged".
  final DateTime? modifiedAt;

  /// Pipeline version that produced this row (section N re-runs).
  final int pipelineVersion;

  /// JSON of every signal behind the decision (R-Q "Why is this here?").
  final String? assignDebug;

  /// JSON list of flags: blurry, clock_suspect, exclude reason...
  final List<String> tags;
  final String? visualType;
  final double? visualConf;
  final double? ocrConf;

  /// The better copy this item duplicates (R-E4/R-E5).
  final String? duplicateOf;
  final String? secondSuggestedClassId;

  /// Exam portion tag (CAT1 / CAT2 / FAT), section K.
  final String? portion;

  /// JSON list of OCR blocks: [{t, c?, l, tp, r, b}] (R-G1).
  final String? ocrBlocks;

  /// JSON list of image labels: [{label, conf}] (R-D3 v1.5).
  final String? labels;

  /// Largest face area / image area (R-D2.2 personal-photo hint).
  final double? faceRatio;

  /// R-G2 normalised copy of [ocrText] used for matching.
  final String? textNorm;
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
    this.modifiedAt,
    required this.pipelineVersion,
    this.assignDebug,
    required this.tags,
    this.visualType,
    this.visualConf,
    this.ocrConf,
    this.duplicateOf,
    this.secondSuggestedClassId,
    this.portion,
    this.ocrBlocks,
    this.labels,
    this.faceRatio,
    this.textNorm,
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
    if (!nullToAbsent || modifiedAt != null) {
      map['modified_at'] = Variable<DateTime>(modifiedAt);
    }
    map['pipeline_version'] = Variable<int>(pipelineVersion);
    if (!nullToAbsent || assignDebug != null) {
      map['assign_debug'] = Variable<String>(assignDebug);
    }
    {
      map['tags'] = Variable<String>(
        $MediaItemsTable.$convertertags.toSql(tags),
      );
    }
    if (!nullToAbsent || visualType != null) {
      map['visual_type'] = Variable<String>(visualType);
    }
    if (!nullToAbsent || visualConf != null) {
      map['visual_conf'] = Variable<double>(visualConf);
    }
    if (!nullToAbsent || ocrConf != null) {
      map['ocr_conf'] = Variable<double>(ocrConf);
    }
    if (!nullToAbsent || duplicateOf != null) {
      map['duplicate_of'] = Variable<String>(duplicateOf);
    }
    if (!nullToAbsent || secondSuggestedClassId != null) {
      map['second_suggested_class_id'] = Variable<String>(
        secondSuggestedClassId,
      );
    }
    if (!nullToAbsent || portion != null) {
      map['portion'] = Variable<String>(portion);
    }
    if (!nullToAbsent || ocrBlocks != null) {
      map['ocr_blocks'] = Variable<String>(ocrBlocks);
    }
    if (!nullToAbsent || labels != null) {
      map['labels'] = Variable<String>(labels);
    }
    if (!nullToAbsent || faceRatio != null) {
      map['face_ratio'] = Variable<double>(faceRatio);
    }
    if (!nullToAbsent || textNorm != null) {
      map['text_norm'] = Variable<String>(textNorm);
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
      modifiedAt: modifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedAt),
      pipelineVersion: Value(pipelineVersion),
      assignDebug: assignDebug == null && nullToAbsent
          ? const Value.absent()
          : Value(assignDebug),
      tags: Value(tags),
      visualType: visualType == null && nullToAbsent
          ? const Value.absent()
          : Value(visualType),
      visualConf: visualConf == null && nullToAbsent
          ? const Value.absent()
          : Value(visualConf),
      ocrConf: ocrConf == null && nullToAbsent
          ? const Value.absent()
          : Value(ocrConf),
      duplicateOf: duplicateOf == null && nullToAbsent
          ? const Value.absent()
          : Value(duplicateOf),
      secondSuggestedClassId: secondSuggestedClassId == null && nullToAbsent
          ? const Value.absent()
          : Value(secondSuggestedClassId),
      portion: portion == null && nullToAbsent
          ? const Value.absent()
          : Value(portion),
      ocrBlocks: ocrBlocks == null && nullToAbsent
          ? const Value.absent()
          : Value(ocrBlocks),
      labels: labels == null && nullToAbsent
          ? const Value.absent()
          : Value(labels),
      faceRatio: faceRatio == null && nullToAbsent
          ? const Value.absent()
          : Value(faceRatio),
      textNorm: textNorm == null && nullToAbsent
          ? const Value.absent()
          : Value(textNorm),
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
      modifiedAt: serializer.fromJson<DateTime?>(json['modifiedAt']),
      pipelineVersion: serializer.fromJson<int>(json['pipelineVersion']),
      assignDebug: serializer.fromJson<String?>(json['assignDebug']),
      tags: serializer.fromJson<List<String>>(json['tags']),
      visualType: serializer.fromJson<String?>(json['visualType']),
      visualConf: serializer.fromJson<double?>(json['visualConf']),
      ocrConf: serializer.fromJson<double?>(json['ocrConf']),
      duplicateOf: serializer.fromJson<String?>(json['duplicateOf']),
      secondSuggestedClassId: serializer.fromJson<String?>(
        json['secondSuggestedClassId'],
      ),
      portion: serializer.fromJson<String?>(json['portion']),
      ocrBlocks: serializer.fromJson<String?>(json['ocrBlocks']),
      labels: serializer.fromJson<String?>(json['labels']),
      faceRatio: serializer.fromJson<double?>(json['faceRatio']),
      textNorm: serializer.fromJson<String?>(json['textNorm']),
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
      'modifiedAt': serializer.toJson<DateTime?>(modifiedAt),
      'pipelineVersion': serializer.toJson<int>(pipelineVersion),
      'assignDebug': serializer.toJson<String?>(assignDebug),
      'tags': serializer.toJson<List<String>>(tags),
      'visualType': serializer.toJson<String?>(visualType),
      'visualConf': serializer.toJson<double?>(visualConf),
      'ocrConf': serializer.toJson<double?>(ocrConf),
      'duplicateOf': serializer.toJson<String?>(duplicateOf),
      'secondSuggestedClassId': serializer.toJson<String?>(
        secondSuggestedClassId,
      ),
      'portion': serializer.toJson<String?>(portion),
      'ocrBlocks': serializer.toJson<String?>(ocrBlocks),
      'labels': serializer.toJson<String?>(labels),
      'faceRatio': serializer.toJson<double?>(faceRatio),
      'textNorm': serializer.toJson<String?>(textNorm),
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
    Value<DateTime?> modifiedAt = const Value.absent(),
    int? pipelineVersion,
    Value<String?> assignDebug = const Value.absent(),
    List<String>? tags,
    Value<String?> visualType = const Value.absent(),
    Value<double?> visualConf = const Value.absent(),
    Value<double?> ocrConf = const Value.absent(),
    Value<String?> duplicateOf = const Value.absent(),
    Value<String?> secondSuggestedClassId = const Value.absent(),
    Value<String?> portion = const Value.absent(),
    Value<String?> ocrBlocks = const Value.absent(),
    Value<String?> labels = const Value.absent(),
    Value<double?> faceRatio = const Value.absent(),
    Value<String?> textNorm = const Value.absent(),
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
    modifiedAt: modifiedAt.present ? modifiedAt.value : this.modifiedAt,
    pipelineVersion: pipelineVersion ?? this.pipelineVersion,
    assignDebug: assignDebug.present ? assignDebug.value : this.assignDebug,
    tags: tags ?? this.tags,
    visualType: visualType.present ? visualType.value : this.visualType,
    visualConf: visualConf.present ? visualConf.value : this.visualConf,
    ocrConf: ocrConf.present ? ocrConf.value : this.ocrConf,
    duplicateOf: duplicateOf.present ? duplicateOf.value : this.duplicateOf,
    secondSuggestedClassId: secondSuggestedClassId.present
        ? secondSuggestedClassId.value
        : this.secondSuggestedClassId,
    portion: portion.present ? portion.value : this.portion,
    ocrBlocks: ocrBlocks.present ? ocrBlocks.value : this.ocrBlocks,
    labels: labels.present ? labels.value : this.labels,
    faceRatio: faceRatio.present ? faceRatio.value : this.faceRatio,
    textNorm: textNorm.present ? textNorm.value : this.textNorm,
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
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      pipelineVersion: data.pipelineVersion.present
          ? data.pipelineVersion.value
          : this.pipelineVersion,
      assignDebug: data.assignDebug.present
          ? data.assignDebug.value
          : this.assignDebug,
      tags: data.tags.present ? data.tags.value : this.tags,
      visualType: data.visualType.present
          ? data.visualType.value
          : this.visualType,
      visualConf: data.visualConf.present
          ? data.visualConf.value
          : this.visualConf,
      ocrConf: data.ocrConf.present ? data.ocrConf.value : this.ocrConf,
      duplicateOf: data.duplicateOf.present
          ? data.duplicateOf.value
          : this.duplicateOf,
      secondSuggestedClassId: data.secondSuggestedClassId.present
          ? data.secondSuggestedClassId.value
          : this.secondSuggestedClassId,
      portion: data.portion.present ? data.portion.value : this.portion,
      ocrBlocks: data.ocrBlocks.present ? data.ocrBlocks.value : this.ocrBlocks,
      labels: data.labels.present ? data.labels.value : this.labels,
      faceRatio: data.faceRatio.present ? data.faceRatio.value : this.faceRatio,
      textNorm: data.textNorm.present ? data.textNorm.value : this.textNorm,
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
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('pipelineVersion: $pipelineVersion, ')
          ..write('assignDebug: $assignDebug, ')
          ..write('tags: $tags, ')
          ..write('visualType: $visualType, ')
          ..write('visualConf: $visualConf, ')
          ..write('ocrConf: $ocrConf, ')
          ..write('duplicateOf: $duplicateOf, ')
          ..write('secondSuggestedClassId: $secondSuggestedClassId, ')
          ..write('portion: $portion, ')
          ..write('ocrBlocks: $ocrBlocks, ')
          ..write('labels: $labels, ')
          ..write('faceRatio: $faceRatio, ')
          ..write('textNorm: $textNorm')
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
    modifiedAt,
    pipelineVersion,
    assignDebug,
    tags,
    visualType,
    visualConf,
    ocrConf,
    duplicateOf,
    secondSuggestedClassId,
    portion,
    ocrBlocks,
    labels,
    faceRatio,
    textNorm,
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
          other.lastSeenAt == this.lastSeenAt &&
          other.modifiedAt == this.modifiedAt &&
          other.pipelineVersion == this.pipelineVersion &&
          other.assignDebug == this.assignDebug &&
          other.tags == this.tags &&
          other.visualType == this.visualType &&
          other.visualConf == this.visualConf &&
          other.ocrConf == this.ocrConf &&
          other.duplicateOf == this.duplicateOf &&
          other.secondSuggestedClassId == this.secondSuggestedClassId &&
          other.portion == this.portion &&
          other.ocrBlocks == this.ocrBlocks &&
          other.labels == this.labels &&
          other.faceRatio == this.faceRatio &&
          other.textNorm == this.textNorm);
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
  final Value<DateTime?> modifiedAt;
  final Value<int> pipelineVersion;
  final Value<String?> assignDebug;
  final Value<List<String>> tags;
  final Value<String?> visualType;
  final Value<double?> visualConf;
  final Value<double?> ocrConf;
  final Value<String?> duplicateOf;
  final Value<String?> secondSuggestedClassId;
  final Value<String?> portion;
  final Value<String?> ocrBlocks;
  final Value<String?> labels;
  final Value<double?> faceRatio;
  final Value<String?> textNorm;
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
    this.modifiedAt = const Value.absent(),
    this.pipelineVersion = const Value.absent(),
    this.assignDebug = const Value.absent(),
    this.tags = const Value.absent(),
    this.visualType = const Value.absent(),
    this.visualConf = const Value.absent(),
    this.ocrConf = const Value.absent(),
    this.duplicateOf = const Value.absent(),
    this.secondSuggestedClassId = const Value.absent(),
    this.portion = const Value.absent(),
    this.ocrBlocks = const Value.absent(),
    this.labels = const Value.absent(),
    this.faceRatio = const Value.absent(),
    this.textNorm = const Value.absent(),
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
    this.modifiedAt = const Value.absent(),
    this.pipelineVersion = const Value.absent(),
    this.assignDebug = const Value.absent(),
    this.tags = const Value.absent(),
    this.visualType = const Value.absent(),
    this.visualConf = const Value.absent(),
    this.ocrConf = const Value.absent(),
    this.duplicateOf = const Value.absent(),
    this.secondSuggestedClassId = const Value.absent(),
    this.portion = const Value.absent(),
    this.ocrBlocks = const Value.absent(),
    this.labels = const Value.absent(),
    this.faceRatio = const Value.absent(),
    this.textNorm = const Value.absent(),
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
    Expression<DateTime>? modifiedAt,
    Expression<int>? pipelineVersion,
    Expression<String>? assignDebug,
    Expression<String>? tags,
    Expression<String>? visualType,
    Expression<double>? visualConf,
    Expression<double>? ocrConf,
    Expression<String>? duplicateOf,
    Expression<String>? secondSuggestedClassId,
    Expression<String>? portion,
    Expression<String>? ocrBlocks,
    Expression<String>? labels,
    Expression<double>? faceRatio,
    Expression<String>? textNorm,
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
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (pipelineVersion != null) 'pipeline_version': pipelineVersion,
      if (assignDebug != null) 'assign_debug': assignDebug,
      if (tags != null) 'tags': tags,
      if (visualType != null) 'visual_type': visualType,
      if (visualConf != null) 'visual_conf': visualConf,
      if (ocrConf != null) 'ocr_conf': ocrConf,
      if (duplicateOf != null) 'duplicate_of': duplicateOf,
      if (secondSuggestedClassId != null)
        'second_suggested_class_id': secondSuggestedClassId,
      if (portion != null) 'portion': portion,
      if (ocrBlocks != null) 'ocr_blocks': ocrBlocks,
      if (labels != null) 'labels': labels,
      if (faceRatio != null) 'face_ratio': faceRatio,
      if (textNorm != null) 'text_norm': textNorm,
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
    Value<DateTime?>? modifiedAt,
    Value<int>? pipelineVersion,
    Value<String?>? assignDebug,
    Value<List<String>>? tags,
    Value<String?>? visualType,
    Value<double?>? visualConf,
    Value<double?>? ocrConf,
    Value<String?>? duplicateOf,
    Value<String?>? secondSuggestedClassId,
    Value<String?>? portion,
    Value<String?>? ocrBlocks,
    Value<String?>? labels,
    Value<double?>? faceRatio,
    Value<String?>? textNorm,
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
      modifiedAt: modifiedAt ?? this.modifiedAt,
      pipelineVersion: pipelineVersion ?? this.pipelineVersion,
      assignDebug: assignDebug ?? this.assignDebug,
      tags: tags ?? this.tags,
      visualType: visualType ?? this.visualType,
      visualConf: visualConf ?? this.visualConf,
      ocrConf: ocrConf ?? this.ocrConf,
      duplicateOf: duplicateOf ?? this.duplicateOf,
      secondSuggestedClassId:
          secondSuggestedClassId ?? this.secondSuggestedClassId,
      portion: portion ?? this.portion,
      ocrBlocks: ocrBlocks ?? this.ocrBlocks,
      labels: labels ?? this.labels,
      faceRatio: faceRatio ?? this.faceRatio,
      textNorm: textNorm ?? this.textNorm,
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
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (pipelineVersion.present) {
      map['pipeline_version'] = Variable<int>(pipelineVersion.value);
    }
    if (assignDebug.present) {
      map['assign_debug'] = Variable<String>(assignDebug.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(
        $MediaItemsTable.$convertertags.toSql(tags.value),
      );
    }
    if (visualType.present) {
      map['visual_type'] = Variable<String>(visualType.value);
    }
    if (visualConf.present) {
      map['visual_conf'] = Variable<double>(visualConf.value);
    }
    if (ocrConf.present) {
      map['ocr_conf'] = Variable<double>(ocrConf.value);
    }
    if (duplicateOf.present) {
      map['duplicate_of'] = Variable<String>(duplicateOf.value);
    }
    if (secondSuggestedClassId.present) {
      map['second_suggested_class_id'] = Variable<String>(
        secondSuggestedClassId.value,
      );
    }
    if (portion.present) {
      map['portion'] = Variable<String>(portion.value);
    }
    if (ocrBlocks.present) {
      map['ocr_blocks'] = Variable<String>(ocrBlocks.value);
    }
    if (labels.present) {
      map['labels'] = Variable<String>(labels.value);
    }
    if (faceRatio.present) {
      map['face_ratio'] = Variable<double>(faceRatio.value);
    }
    if (textNorm.present) {
      map['text_norm'] = Variable<String>(textNorm.value);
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
          ..write('modifiedAt: $modifiedAt, ')
          ..write('pipelineVersion: $pipelineVersion, ')
          ..write('assignDebug: $assignDebug, ')
          ..write('tags: $tags, ')
          ..write('visualType: $visualType, ')
          ..write('visualConf: $visualConf, ')
          ..write('ocrConf: $ocrConf, ')
          ..write('duplicateOf: $duplicateOf, ')
          ..write('secondSuggestedClassId: $secondSuggestedClassId, ')
          ..write('portion: $portion, ')
          ..write('ocrBlocks: $ocrBlocks, ')
          ..write('labels: $labels, ')
          ..write('faceRatio: $faceRatio, ')
          ..write('textNorm: $textNorm, ')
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
  static const VerificationMeta _allDayMeta = const VerificationMeta('allDay');
  @override
  late final GeneratedColumn<bool> allDay = GeneratedColumn<bool>(
    'all_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("all_day" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    allDay,
    updatedAt,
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
    if (data.containsKey('all_day')) {
      context.handle(
        _allDayMeta,
        allDay.isAcceptableOrUnknown(data['all_day']!, _allDayMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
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
      allDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}all_day'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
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

  /// True when only the day matters (a quiz "on 18 Nov"); dueAt is then
  /// midnight of that day. Added in schema v5.
  final bool allDay;

  /// Set on every edit; null until then. Added in schema v5.
  final DateTime? updatedAt;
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
    required this.allDay,
    this.updatedAt,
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
    map['all_day'] = Variable<bool>(allDay);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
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
      allDay: Value(allDay),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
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
      allDay: serializer.fromJson<bool>(json['allDay']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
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
      'allDay': serializer.toJson<bool>(allDay),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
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
    bool? allDay,
    Value<DateTime?> updatedAt = const Value.absent(),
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
    allDay: allDay ?? this.allDay,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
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
      allDay: data.allDay.present ? data.allDay.value : this.allDay,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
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
          ..write('createdAt: $createdAt, ')
          ..write('allDay: $allDay, ')
          ..write('updatedAt: $updatedAt')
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
    allDay,
    updatedAt,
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
          other.createdAt == this.createdAt &&
          other.allDay == this.allDay &&
          other.updatedAt == this.updatedAt);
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
  final Value<bool> allDay;
  final Value<DateTime?> updatedAt;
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
    this.allDay = const Value.absent(),
    this.updatedAt = const Value.absent(),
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
    this.allDay = const Value.absent(),
    this.updatedAt = const Value.absent(),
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
    Expression<bool>? allDay,
    Expression<DateTime>? updatedAt,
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
      if (allDay != null) 'all_day': allDay,
      if (updatedAt != null) 'updated_at': updatedAt,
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
    Value<bool>? allDay,
    Value<DateTime?>? updatedAt,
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
      allDay: allDay ?? this.allDay,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (allDay.present) {
      map['all_day'] = Variable<bool>(allDay.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
          ..write('createdAt: $createdAt, ')
          ..write('allDay: $allDay, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DeadlineMediaTable extends DeadlineMedia
    with TableInfo<$DeadlineMediaTable, DeadlineMediaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeadlineMediaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deadlineIdMeta = const VerificationMeta(
    'deadlineId',
  );
  @override
  late final GeneratedColumn<int> deadlineId = GeneratedColumn<int>(
    'deadline_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES deadlines (id) ON DELETE CASCADE',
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_items (asset_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [deadlineId, assetId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deadline_media';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeadlineMediaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('deadline_id')) {
      context.handle(
        _deadlineIdMeta,
        deadlineId.isAcceptableOrUnknown(data['deadline_id']!, _deadlineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deadlineIdMeta);
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deadlineId, assetId};
  @override
  DeadlineMediaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeadlineMediaData(
      deadlineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deadline_id'],
      )!,
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
    );
  }

  @override
  $DeadlineMediaTable createAlias(String alias) {
    return $DeadlineMediaTable(attachedDatabase, alias);
  }
}

class DeadlineMediaData extends DataClass
    implements Insertable<DeadlineMediaData> {
  final int deadlineId;
  final String assetId;
  const DeadlineMediaData({required this.deadlineId, required this.assetId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['deadline_id'] = Variable<int>(deadlineId);
    map['asset_id'] = Variable<String>(assetId);
    return map;
  }

  DeadlineMediaCompanion toCompanion(bool nullToAbsent) {
    return DeadlineMediaCompanion(
      deadlineId: Value(deadlineId),
      assetId: Value(assetId),
    );
  }

  factory DeadlineMediaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeadlineMediaData(
      deadlineId: serializer.fromJson<int>(json['deadlineId']),
      assetId: serializer.fromJson<String>(json['assetId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deadlineId': serializer.toJson<int>(deadlineId),
      'assetId': serializer.toJson<String>(assetId),
    };
  }

  DeadlineMediaData copyWith({int? deadlineId, String? assetId}) =>
      DeadlineMediaData(
        deadlineId: deadlineId ?? this.deadlineId,
        assetId: assetId ?? this.assetId,
      );
  DeadlineMediaData copyWithCompanion(DeadlineMediaCompanion data) {
    return DeadlineMediaData(
      deadlineId: data.deadlineId.present
          ? data.deadlineId.value
          : this.deadlineId,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeadlineMediaData(')
          ..write('deadlineId: $deadlineId, ')
          ..write('assetId: $assetId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(deadlineId, assetId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeadlineMediaData &&
          other.deadlineId == this.deadlineId &&
          other.assetId == this.assetId);
}

class DeadlineMediaCompanion extends UpdateCompanion<DeadlineMediaData> {
  final Value<int> deadlineId;
  final Value<String> assetId;
  final Value<int> rowid;
  const DeadlineMediaCompanion({
    this.deadlineId = const Value.absent(),
    this.assetId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeadlineMediaCompanion.insert({
    required int deadlineId,
    required String assetId,
    this.rowid = const Value.absent(),
  }) : deadlineId = Value(deadlineId),
       assetId = Value(assetId);
  static Insertable<DeadlineMediaData> custom({
    Expression<int>? deadlineId,
    Expression<String>? assetId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deadlineId != null) 'deadline_id': deadlineId,
      if (assetId != null) 'asset_id': assetId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeadlineMediaCompanion copyWith({
    Value<int>? deadlineId,
    Value<String>? assetId,
    Value<int>? rowid,
  }) {
    return DeadlineMediaCompanion(
      deadlineId: deadlineId ?? this.deadlineId,
      assetId: assetId ?? this.assetId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deadlineId.present) {
      map['deadline_id'] = Variable<int>(deadlineId.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeadlineMediaCompanion(')
          ..write('deadlineId: $deadlineId, ')
          ..write('assetId: $assetId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DismissedSuggestionsTable extends DismissedSuggestions
    with TableInfo<$DismissedSuggestionsTable, DismissedSuggestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DismissedSuggestionsTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_items (asset_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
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
  @override
  List<GeneratedColumn> get $columns => [assetId, date, kind];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dismissed_suggestions';
  @override
  VerificationContext validateIntegrity(
    Insertable<DismissedSuggestion> instance, {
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
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId, date, kind};
  @override
  DismissedSuggestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DismissedSuggestion(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $DismissedSuggestionsTable createAlias(String alias) {
    return $DismissedSuggestionsTable(attachedDatabase, alias);
  }
}

class DismissedSuggestion extends DataClass
    implements Insertable<DismissedSuggestion> {
  final String assetId;

  /// 'YYYY-MM-DD'
  final String date;

  /// DeadlineKind name.
  final String kind;
  const DismissedSuggestion({
    required this.assetId,
    required this.date,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<String>(assetId);
    map['date'] = Variable<String>(date);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  DismissedSuggestionsCompanion toCompanion(bool nullToAbsent) {
    return DismissedSuggestionsCompanion(
      assetId: Value(assetId),
      date: Value(date),
      kind: Value(kind),
    );
  }

  factory DismissedSuggestion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DismissedSuggestion(
      assetId: serializer.fromJson<String>(json['assetId']),
      date: serializer.fromJson<String>(json['date']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<String>(assetId),
      'date': serializer.toJson<String>(date),
      'kind': serializer.toJson<String>(kind),
    };
  }

  DismissedSuggestion copyWith({String? assetId, String? date, String? kind}) =>
      DismissedSuggestion(
        assetId: assetId ?? this.assetId,
        date: date ?? this.date,
        kind: kind ?? this.kind,
      );
  DismissedSuggestion copyWithCompanion(DismissedSuggestionsCompanion data) {
    return DismissedSuggestion(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      date: data.date.present ? data.date.value : this.date,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DismissedSuggestion(')
          ..write('assetId: $assetId, ')
          ..write('date: $date, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(assetId, date, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DismissedSuggestion &&
          other.assetId == this.assetId &&
          other.date == this.date &&
          other.kind == this.kind);
}

class DismissedSuggestionsCompanion
    extends UpdateCompanion<DismissedSuggestion> {
  final Value<String> assetId;
  final Value<String> date;
  final Value<String> kind;
  final Value<int> rowid;
  const DismissedSuggestionsCompanion({
    this.assetId = const Value.absent(),
    this.date = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DismissedSuggestionsCompanion.insert({
    required String assetId,
    required String date,
    required String kind,
    this.rowid = const Value.absent(),
  }) : assetId = Value(assetId),
       date = Value(date),
       kind = Value(kind);
  static Insertable<DismissedSuggestion> custom({
    Expression<String>? assetId,
    Expression<String>? date,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (date != null) 'date': date,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DismissedSuggestionsCompanion copyWith({
    Value<String>? assetId,
    Value<String>? date,
    Value<String>? kind,
    Value<int>? rowid,
  }) {
    return DismissedSuggestionsCompanion(
      assetId: assetId ?? this.assetId,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DismissedSuggestionsCompanion(')
          ..write('assetId: $assetId, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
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
  static const VerificationMeta _signalsJsonMeta = const VerificationMeta(
    'signalsJson',
  );
  @override
  late final GeneratedColumn<String> signalsJson = GeneratedColumn<String>(
    'signals_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    signalsJson,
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
    if (data.containsKey('signals_json')) {
      context.handle(
        _signalsJsonMeta,
        signalsJson.isAcceptableOrUnknown(
          data['signals_json']!,
          _signalsJsonMeta,
        ),
      );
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
      signalsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signals_json'],
      ),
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

  /// JSON of the signal vector (R-M1); rows with source=user are the
  /// corrections dataset. Added in schema v3.
  final String? signalsJson;
  const AssignmentEvent({
    required this.id,
    required this.assetId,
    this.fromClassId,
    this.toClassId,
    required this.source,
    this.confidence,
    required this.at,
    this.signalsJson,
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
    if (!nullToAbsent || signalsJson != null) {
      map['signals_json'] = Variable<String>(signalsJson);
    }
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
      signalsJson: signalsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(signalsJson),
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
      signalsJson: serializer.fromJson<String?>(json['signalsJson']),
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
      'signalsJson': serializer.toJson<String?>(signalsJson),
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
    Value<String?> signalsJson = const Value.absent(),
  }) => AssignmentEvent(
    id: id ?? this.id,
    assetId: assetId ?? this.assetId,
    fromClassId: fromClassId.present ? fromClassId.value : this.fromClassId,
    toClassId: toClassId.present ? toClassId.value : this.toClassId,
    source: source ?? this.source,
    confidence: confidence.present ? confidence.value : this.confidence,
    at: at ?? this.at,
    signalsJson: signalsJson.present ? signalsJson.value : this.signalsJson,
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
      signalsJson: data.signalsJson.present
          ? data.signalsJson.value
          : this.signalsJson,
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
          ..write('at: $at, ')
          ..write('signalsJson: $signalsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    assetId,
    fromClassId,
    toClassId,
    source,
    confidence,
    at,
    signalsJson,
  );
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
          other.at == this.at &&
          other.signalsJson == this.signalsJson);
}

class AssignmentEventsCompanion extends UpdateCompanion<AssignmentEvent> {
  final Value<int> id;
  final Value<String> assetId;
  final Value<String?> fromClassId;
  final Value<String?> toClassId;
  final Value<AssignSource> source;
  final Value<double?> confidence;
  final Value<DateTime> at;
  final Value<String?> signalsJson;
  const AssignmentEventsCompanion({
    this.id = const Value.absent(),
    this.assetId = const Value.absent(),
    this.fromClassId = const Value.absent(),
    this.toClassId = const Value.absent(),
    this.source = const Value.absent(),
    this.confidence = const Value.absent(),
    this.at = const Value.absent(),
    this.signalsJson = const Value.absent(),
  });
  AssignmentEventsCompanion.insert({
    this.id = const Value.absent(),
    required String assetId,
    this.fromClassId = const Value.absent(),
    this.toClassId = const Value.absent(),
    required AssignSource source,
    this.confidence = const Value.absent(),
    required DateTime at,
    this.signalsJson = const Value.absent(),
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
    Expression<String>? signalsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetId != null) 'asset_id': assetId,
      if (fromClassId != null) 'from_class_id': fromClassId,
      if (toClassId != null) 'to_class_id': toClassId,
      if (source != null) 'source': source,
      if (confidence != null) 'confidence': confidence,
      if (at != null) 'at': at,
      if (signalsJson != null) 'signals_json': signalsJson,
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
    Value<String?>? signalsJson,
  }) {
    return AssignmentEventsCompanion(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      fromClassId: fromClassId ?? this.fromClassId,
      toClassId: toClassId ?? this.toClassId,
      source: source ?? this.source,
      confidence: confidence ?? this.confidence,
      at: at ?? this.at,
      signalsJson: signalsJson ?? this.signalsJson,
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
    if (signalsJson.present) {
      map['signals_json'] = Variable<String>(signalsJson.value);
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
          ..write('at: $at, ')
          ..write('signalsJson: $signalsJson')
          ..write(')'))
        .toString();
  }
}

class $MediaLinksTable extends MediaLinks
    with TableInfo<$MediaLinksTable, MediaLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaLinksTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_items (asset_id) ON DELETE CASCADE',
    ),
  );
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES class_sections (class_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [assetId, classId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaLink> instance, {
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
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId, classId};
  @override
  MediaLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaLink(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
    );
  }

  @override
  $MediaLinksTable createAlias(String alias) {
    return $MediaLinksTable(attachedDatabase, alias);
  }
}

class MediaLink extends DataClass implements Insertable<MediaLink> {
  final String assetId;
  final String classId;
  const MediaLink({required this.assetId, required this.classId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<String>(assetId);
    map['class_id'] = Variable<String>(classId);
    return map;
  }

  MediaLinksCompanion toCompanion(bool nullToAbsent) {
    return MediaLinksCompanion(
      assetId: Value(assetId),
      classId: Value(classId),
    );
  }

  factory MediaLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaLink(
      assetId: serializer.fromJson<String>(json['assetId']),
      classId: serializer.fromJson<String>(json['classId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<String>(assetId),
      'classId': serializer.toJson<String>(classId),
    };
  }

  MediaLink copyWith({String? assetId, String? classId}) => MediaLink(
    assetId: assetId ?? this.assetId,
    classId: classId ?? this.classId,
  );
  MediaLink copyWithCompanion(MediaLinksCompanion data) {
    return MediaLink(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      classId: data.classId.present ? data.classId.value : this.classId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaLink(')
          ..write('assetId: $assetId, ')
          ..write('classId: $classId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(assetId, classId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaLink &&
          other.assetId == this.assetId &&
          other.classId == this.classId);
}

class MediaLinksCompanion extends UpdateCompanion<MediaLink> {
  final Value<String> assetId;
  final Value<String> classId;
  final Value<int> rowid;
  const MediaLinksCompanion({
    this.assetId = const Value.absent(),
    this.classId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaLinksCompanion.insert({
    required String assetId,
    required String classId,
    this.rowid = const Value.absent(),
  }) : assetId = Value(assetId),
       classId = Value(classId);
  static Insertable<MediaLink> custom({
    Expression<String>? assetId,
    Expression<String>? classId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (classId != null) 'class_id': classId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaLinksCompanion copyWith({
    Value<String>? assetId,
    Value<String>? classId,
    Value<int>? rowid,
  }) {
    return MediaLinksCompanion(
      assetId: assetId ?? this.assetId,
      classId: classId ?? this.classId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaLinksCompanion(')
          ..write('assetId: $assetId, ')
          ..write('classId: $classId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SlotOverridesTable extends SlotOverrides
    with TableInfo<$SlotOverridesTable, SlotOverride> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SlotOverridesTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES class_sections (class_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    semesterId,
    weekday,
    startMin,
    classId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'slot_overrides';
  @override
  VerificationContext validateIntegrity(
    Insertable<SlotOverride> instance, {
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
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {semesterId, weekday, startMin};
  @override
  SlotOverride map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SlotOverride(
      semesterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}semester_id'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      startMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_min'],
      )!,
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
    );
  }

  @override
  $SlotOverridesTable createAlias(String alias) {
    return $SlotOverridesTable(attachedDatabase, alias);
  }
}

class SlotOverride extends DataClass implements Insertable<SlotOverride> {
  final int semesterId;
  final int weekday;
  final int startMin;
  final String classId;
  const SlotOverride({
    required this.semesterId,
    required this.weekday,
    required this.startMin,
    required this.classId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['semester_id'] = Variable<int>(semesterId);
    map['weekday'] = Variable<int>(weekday);
    map['start_min'] = Variable<int>(startMin);
    map['class_id'] = Variable<String>(classId);
    return map;
  }

  SlotOverridesCompanion toCompanion(bool nullToAbsent) {
    return SlotOverridesCompanion(
      semesterId: Value(semesterId),
      weekday: Value(weekday),
      startMin: Value(startMin),
      classId: Value(classId),
    );
  }

  factory SlotOverride.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SlotOverride(
      semesterId: serializer.fromJson<int>(json['semesterId']),
      weekday: serializer.fromJson<int>(json['weekday']),
      startMin: serializer.fromJson<int>(json['startMin']),
      classId: serializer.fromJson<String>(json['classId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'semesterId': serializer.toJson<int>(semesterId),
      'weekday': serializer.toJson<int>(weekday),
      'startMin': serializer.toJson<int>(startMin),
      'classId': serializer.toJson<String>(classId),
    };
  }

  SlotOverride copyWith({
    int? semesterId,
    int? weekday,
    int? startMin,
    String? classId,
  }) => SlotOverride(
    semesterId: semesterId ?? this.semesterId,
    weekday: weekday ?? this.weekday,
    startMin: startMin ?? this.startMin,
    classId: classId ?? this.classId,
  );
  SlotOverride copyWithCompanion(SlotOverridesCompanion data) {
    return SlotOverride(
      semesterId: data.semesterId.present
          ? data.semesterId.value
          : this.semesterId,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      startMin: data.startMin.present ? data.startMin.value : this.startMin,
      classId: data.classId.present ? data.classId.value : this.classId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SlotOverride(')
          ..write('semesterId: $semesterId, ')
          ..write('weekday: $weekday, ')
          ..write('startMin: $startMin, ')
          ..write('classId: $classId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(semesterId, weekday, startMin, classId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SlotOverride &&
          other.semesterId == this.semesterId &&
          other.weekday == this.weekday &&
          other.startMin == this.startMin &&
          other.classId == this.classId);
}

class SlotOverridesCompanion extends UpdateCompanion<SlotOverride> {
  final Value<int> semesterId;
  final Value<int> weekday;
  final Value<int> startMin;
  final Value<String> classId;
  final Value<int> rowid;
  const SlotOverridesCompanion({
    this.semesterId = const Value.absent(),
    this.weekday = const Value.absent(),
    this.startMin = const Value.absent(),
    this.classId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SlotOverridesCompanion.insert({
    required int semesterId,
    required int weekday,
    required int startMin,
    required String classId,
    this.rowid = const Value.absent(),
  }) : semesterId = Value(semesterId),
       weekday = Value(weekday),
       startMin = Value(startMin),
       classId = Value(classId);
  static Insertable<SlotOverride> custom({
    Expression<int>? semesterId,
    Expression<int>? weekday,
    Expression<int>? startMin,
    Expression<String>? classId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (semesterId != null) 'semester_id': semesterId,
      if (weekday != null) 'weekday': weekday,
      if (startMin != null) 'start_min': startMin,
      if (classId != null) 'class_id': classId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SlotOverridesCompanion copyWith({
    Value<int>? semesterId,
    Value<int>? weekday,
    Value<int>? startMin,
    Value<String>? classId,
    Value<int>? rowid,
  }) {
    return SlotOverridesCompanion(
      semesterId: semesterId ?? this.semesterId,
      weekday: weekday ?? this.weekday,
      startMin: startMin ?? this.startMin,
      classId: classId ?? this.classId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (semesterId.present) {
      map['semester_id'] = Variable<int>(semesterId.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (startMin.present) {
      map['start_min'] = Variable<int>(startMin.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SlotOverridesCompanion(')
          ..write('semesterId: $semesterId, ')
          ..write('weekday: $weekday, ')
          ..write('startMin: $startMin, ')
          ..write('classId: $classId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionExceptionsTable extends SessionExceptions
    with TableInfo<$SessionExceptionsTable, SessionException> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionExceptionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES class_sections (class_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('cancelled'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, classId, kind];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_exceptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionException> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionException map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionException(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $SessionExceptionsTable createAlias(String alias) {
    return $SessionExceptionsTable(attachedDatabase, alias);
  }
}

class SessionException extends DataClass
    implements Insertable<SessionException> {
  final int id;

  /// The IST calendar day (stored as midnight, date part only).
  final DateTime date;
  final String classId;
  final String kind;
  const SessionException({
    required this.id,
    required this.date,
    required this.classId,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['class_id'] = Variable<String>(classId);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  SessionExceptionsCompanion toCompanion(bool nullToAbsent) {
    return SessionExceptionsCompanion(
      id: Value(id),
      date: Value(date),
      classId: Value(classId),
      kind: Value(kind),
    );
  }

  factory SessionException.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionException(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      classId: serializer.fromJson<String>(json['classId']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'classId': serializer.toJson<String>(classId),
      'kind': serializer.toJson<String>(kind),
    };
  }

  SessionException copyWith({
    int? id,
    DateTime? date,
    String? classId,
    String? kind,
  }) => SessionException(
    id: id ?? this.id,
    date: date ?? this.date,
    classId: classId ?? this.classId,
    kind: kind ?? this.kind,
  );
  SessionException copyWithCompanion(SessionExceptionsCompanion data) {
    return SessionException(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      classId: data.classId.present ? data.classId.value : this.classId,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionException(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('classId: $classId, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, classId, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionException &&
          other.id == this.id &&
          other.date == this.date &&
          other.classId == this.classId &&
          other.kind == this.kind);
}

class SessionExceptionsCompanion extends UpdateCompanion<SessionException> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<String> classId;
  final Value<String> kind;
  const SessionExceptionsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.classId = const Value.absent(),
    this.kind = const Value.absent(),
  });
  SessionExceptionsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    required String classId,
    this.kind = const Value.absent(),
  }) : date = Value(date),
       classId = Value(classId);
  static Insertable<SessionException> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<String>? classId,
    Expression<String>? kind,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (classId != null) 'class_id': classId,
      if (kind != null) 'kind': kind,
    });
  }

  SessionExceptionsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? date,
    Value<String>? classId,
    Value<String>? kind,
  }) {
    return SessionExceptionsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      classId: classId ?? this.classId,
      kind: kind ?? this.kind,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionExceptionsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('classId: $classId, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }
}

class $ClassKeywordsTable extends ClassKeywords
    with TableInfo<$ClassKeywordsTable, ClassKeyword> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClassKeywordsTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES class_sections (class_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  @override
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nItemsMeta = const VerificationMeta('nItems');
  @override
  late final GeneratedColumn<int> nItems = GeneratedColumn<int>(
    'n_items',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [classId, term, weight, nItems];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'class_keywords';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClassKeyword> instance, {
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
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    } else if (isInserting) {
      context.missing(_termMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    } else if (isInserting) {
      context.missing(_weightMeta);
    }
    if (data.containsKey('n_items')) {
      context.handle(
        _nItemsMeta,
        nItems.isAcceptableOrUnknown(data['n_items']!, _nItemsMeta),
      );
    } else if (isInserting) {
      context.missing(_nItemsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {classId, term};
  @override
  ClassKeyword map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClassKeyword(
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      )!,
      nItems: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n_items'],
      )!,
    );
  }

  @override
  $ClassKeywordsTable createAlias(String alias) {
    return $ClassKeywordsTable(attachedDatabase, alias);
  }
}

class ClassKeyword extends DataClass implements Insertable<ClassKeyword> {
  final String classId;
  final String term;
  final double weight;
  final int nItems;
  const ClassKeyword({
    required this.classId,
    required this.term,
    required this.weight,
    required this.nItems,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['class_id'] = Variable<String>(classId);
    map['term'] = Variable<String>(term);
    map['weight'] = Variable<double>(weight);
    map['n_items'] = Variable<int>(nItems);
    return map;
  }

  ClassKeywordsCompanion toCompanion(bool nullToAbsent) {
    return ClassKeywordsCompanion(
      classId: Value(classId),
      term: Value(term),
      weight: Value(weight),
      nItems: Value(nItems),
    );
  }

  factory ClassKeyword.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClassKeyword(
      classId: serializer.fromJson<String>(json['classId']),
      term: serializer.fromJson<String>(json['term']),
      weight: serializer.fromJson<double>(json['weight']),
      nItems: serializer.fromJson<int>(json['nItems']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'classId': serializer.toJson<String>(classId),
      'term': serializer.toJson<String>(term),
      'weight': serializer.toJson<double>(weight),
      'nItems': serializer.toJson<int>(nItems),
    };
  }

  ClassKeyword copyWith({
    String? classId,
    String? term,
    double? weight,
    int? nItems,
  }) => ClassKeyword(
    classId: classId ?? this.classId,
    term: term ?? this.term,
    weight: weight ?? this.weight,
    nItems: nItems ?? this.nItems,
  );
  ClassKeyword copyWithCompanion(ClassKeywordsCompanion data) {
    return ClassKeyword(
      classId: data.classId.present ? data.classId.value : this.classId,
      term: data.term.present ? data.term.value : this.term,
      weight: data.weight.present ? data.weight.value : this.weight,
      nItems: data.nItems.present ? data.nItems.value : this.nItems,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClassKeyword(')
          ..write('classId: $classId, ')
          ..write('term: $term, ')
          ..write('weight: $weight, ')
          ..write('nItems: $nItems')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(classId, term, weight, nItems);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClassKeyword &&
          other.classId == this.classId &&
          other.term == this.term &&
          other.weight == this.weight &&
          other.nItems == this.nItems);
}

class ClassKeywordsCompanion extends UpdateCompanion<ClassKeyword> {
  final Value<String> classId;
  final Value<String> term;
  final Value<double> weight;
  final Value<int> nItems;
  final Value<int> rowid;
  const ClassKeywordsCompanion({
    this.classId = const Value.absent(),
    this.term = const Value.absent(),
    this.weight = const Value.absent(),
    this.nItems = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClassKeywordsCompanion.insert({
    required String classId,
    required String term,
    required double weight,
    required int nItems,
    this.rowid = const Value.absent(),
  }) : classId = Value(classId),
       term = Value(term),
       weight = Value(weight),
       nItems = Value(nItems);
  static Insertable<ClassKeyword> custom({
    Expression<String>? classId,
    Expression<String>? term,
    Expression<double>? weight,
    Expression<int>? nItems,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (classId != null) 'class_id': classId,
      if (term != null) 'term': term,
      if (weight != null) 'weight': weight,
      if (nItems != null) 'n_items': nItems,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClassKeywordsCompanion copyWith({
    Value<String>? classId,
    Value<String>? term,
    Value<double>? weight,
    Value<int>? nItems,
    Value<int>? rowid,
  }) {
    return ClassKeywordsCompanion(
      classId: classId ?? this.classId,
      term: term ?? this.term,
      weight: weight ?? this.weight,
      nItems: nItems ?? this.nItems,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (nItems.present) {
      map['n_items'] = Variable<int>(nItems.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClassKeywordsCompanion(')
          ..write('classId: $classId, ')
          ..write('term: $term, ')
          ..write('weight: $weight, ')
          ..write('nItems: $nItems, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AcademicDaysTable extends AcademicDays
    with TableInfo<$AcademicDaysTable, AcademicDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AcademicDaysTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DayKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DayKind>($AcademicDaysTable.$converterkind);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _examNameMeta = const VerificationMeta(
    'examName',
  );
  @override
  late final GeneratedColumn<String> examName = GeneratedColumn<String>(
    'exam_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    semesterId,
    date,
    kind,
    label,
    examName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'academic_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<AcademicDay> instance, {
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
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('exam_name')) {
      context.handle(
        _examNameMeta,
        examName.isAcceptableOrUnknown(data['exam_name']!, _examNameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {semesterId, date};
  @override
  AcademicDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AcademicDay(
      semesterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}semester_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      kind: $AcademicDaysTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      examName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_name'],
      ),
    );
  }

  @override
  $AcademicDaysTable createAlias(String alias) {
    return $AcademicDaysTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DayKind, String, String> $converterkind =
      const EnumNameConverter<DayKind>(DayKind.values);
}

class AcademicDay extends DataClass implements Insertable<AcademicDay> {
  final int semesterId;

  /// Date-only (midnight), like `periods`.
  final DateTime date;
  final DayKind kind;
  final String? label;

  /// CAT1 / CAT2 / FAT on exam days.
  final String? examName;
  const AcademicDay({
    required this.semesterId,
    required this.date,
    required this.kind,
    this.label,
    this.examName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['semester_id'] = Variable<int>(semesterId);
    map['date'] = Variable<DateTime>(date);
    {
      map['kind'] = Variable<String>(
        $AcademicDaysTable.$converterkind.toSql(kind),
      );
    }
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    if (!nullToAbsent || examName != null) {
      map['exam_name'] = Variable<String>(examName);
    }
    return map;
  }

  AcademicDaysCompanion toCompanion(bool nullToAbsent) {
    return AcademicDaysCompanion(
      semesterId: Value(semesterId),
      date: Value(date),
      kind: Value(kind),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      examName: examName == null && nullToAbsent
          ? const Value.absent()
          : Value(examName),
    );
  }

  factory AcademicDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AcademicDay(
      semesterId: serializer.fromJson<int>(json['semesterId']),
      date: serializer.fromJson<DateTime>(json['date']),
      kind: $AcademicDaysTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      label: serializer.fromJson<String?>(json['label']),
      examName: serializer.fromJson<String?>(json['examName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'semesterId': serializer.toJson<int>(semesterId),
      'date': serializer.toJson<DateTime>(date),
      'kind': serializer.toJson<String>(
        $AcademicDaysTable.$converterkind.toJson(kind),
      ),
      'label': serializer.toJson<String?>(label),
      'examName': serializer.toJson<String?>(examName),
    };
  }

  AcademicDay copyWith({
    int? semesterId,
    DateTime? date,
    DayKind? kind,
    Value<String?> label = const Value.absent(),
    Value<String?> examName = const Value.absent(),
  }) => AcademicDay(
    semesterId: semesterId ?? this.semesterId,
    date: date ?? this.date,
    kind: kind ?? this.kind,
    label: label.present ? label.value : this.label,
    examName: examName.present ? examName.value : this.examName,
  );
  AcademicDay copyWithCompanion(AcademicDaysCompanion data) {
    return AcademicDay(
      semesterId: data.semesterId.present
          ? data.semesterId.value
          : this.semesterId,
      date: data.date.present ? data.date.value : this.date,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      examName: data.examName.present ? data.examName.value : this.examName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AcademicDay(')
          ..write('semesterId: $semesterId, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('examName: $examName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(semesterId, date, kind, label, examName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AcademicDay &&
          other.semesterId == this.semesterId &&
          other.date == this.date &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.examName == this.examName);
}

class AcademicDaysCompanion extends UpdateCompanion<AcademicDay> {
  final Value<int> semesterId;
  final Value<DateTime> date;
  final Value<DayKind> kind;
  final Value<String?> label;
  final Value<String?> examName;
  final Value<int> rowid;
  const AcademicDaysCompanion({
    this.semesterId = const Value.absent(),
    this.date = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.examName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AcademicDaysCompanion.insert({
    required int semesterId,
    required DateTime date,
    required DayKind kind,
    this.label = const Value.absent(),
    this.examName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : semesterId = Value(semesterId),
       date = Value(date),
       kind = Value(kind);
  static Insertable<AcademicDay> custom({
    Expression<int>? semesterId,
    Expression<DateTime>? date,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<String>? examName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (semesterId != null) 'semester_id': semesterId,
      if (date != null) 'date': date,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (examName != null) 'exam_name': examName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AcademicDaysCompanion copyWith({
    Value<int>? semesterId,
    Value<DateTime>? date,
    Value<DayKind>? kind,
    Value<String?>? label,
    Value<String?>? examName,
    Value<int>? rowid,
  }) {
    return AcademicDaysCompanion(
      semesterId: semesterId ?? this.semesterId,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      examName: examName ?? this.examName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (semesterId.present) {
      map['semester_id'] = Variable<int>(semesterId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $AcademicDaysTable.$converterkind.toSql(kind.value),
      );
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (examName.present) {
      map['exam_name'] = Variable<String>(examName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AcademicDaysCompanion(')
          ..write('semesterId: $semesterId, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('examName: $examName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhotoEvidenceTable extends PhotoEvidence
    with TableInfo<$PhotoEvidenceTable, PhotoEvidenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotoEvidenceTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_items (asset_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pipelineVersionMeta = const VerificationMeta(
    'pipelineVersion',
  );
  @override
  late final GeneratedColumn<int> pipelineVersion = GeneratedColumn<int>(
    'pipeline_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tauMeta = const VerificationMeta('tau');
  @override
  late final GeneratedColumn<double> tau = GeneratedColumn<double>(
    'tau',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _onHolidayMeta = const VerificationMeta(
    'onHoliday',
  );
  @override
  late final GeneratedColumn<bool> onHoliday = GeneratedColumn<bool>(
    'on_holiday',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("on_holiday" IN (0, 1))',
    ),
  );
  static const VerificationMeta _inSlotMeta = const VerificationMeta('inSlot');
  @override
  late final GeneratedColumn<double> inSlot = GeneratedColumn<double>(
    'in_slot',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _slotClassIdMeta = const VerificationMeta(
    'slotClassId',
  );
  @override
  late final GeneratedColumn<String> slotClassId = GeneratedColumn<String>(
    'slot_class_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _slotCandidatesMeta = const VerificationMeta(
    'slotCandidates',
  );
  @override
  late final GeneratedColumn<String> slotCandidates = GeneratedColumn<String>(
    'slot_candidates',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sceneAcademicMeta = const VerificationMeta(
    'sceneAcademic',
  );
  @override
  late final GeneratedColumn<double> sceneAcademic = GeneratedColumn<double>(
    'scene_academic',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scenePersonalMeta = const VerificationMeta(
    'scenePersonal',
  );
  @override
  late final GeneratedColumn<double> scenePersonal = GeneratedColumn<double>(
    'scene_personal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visualTypeMeta = const VerificationMeta(
    'visualType',
  );
  @override
  late final GeneratedColumn<String> visualType = GeneratedColumn<String>(
    'visual_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _blurMeta = const VerificationMeta('blur');
  @override
  late final GeneratedColumn<double> blur = GeneratedColumn<double>(
    'blur',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _brightnessMeta = const VerificationMeta(
    'brightness',
  );
  @override
  late final GeneratedColumn<double> brightness = GeneratedColumn<double>(
    'brightness',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ocrCharsMeta = const VerificationMeta(
    'ocrChars',
  );
  @override
  late final GeneratedColumn<int> ocrChars = GeneratedColumn<int>(
    'ocr_chars',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ocrLinesMeta = const VerificationMeta(
    'ocrLines',
  );
  @override
  late final GeneratedColumn<int> ocrLines = GeneratedColumn<int>(
    'ocr_lines',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ocrConfMeta = const VerificationMeta(
    'ocrConf',
  );
  @override
  late final GeneratedColumn<double> ocrConf = GeneratedColumn<double>(
    'ocr_conf',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _faceRatioMeta = const VerificationMeta(
    'faceRatio',
  );
  @override
  late final GeneratedColumn<double> faceRatio = GeneratedColumn<double>(
    'face_ratio',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _selfieMeta = const VerificationMeta('selfie');
  @override
  late final GeneratedColumn<double> selfie = GeneratedColumn<double>(
    'selfie',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _academicKwHitsMeta = const VerificationMeta(
    'academicKwHits',
  );
  @override
  late final GeneratedColumn<int> academicKwHits = GeneratedColumn<int>(
    'academic_kw_hits',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _specificTitleHitsMeta = const VerificationMeta(
    'specificTitleHits',
  );
  @override
  late final GeneratedColumn<int> specificTitleHits = GeneratedColumn<int>(
    'specific_title_hits',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userCodeHitsMeta = const VerificationMeta(
    'userCodeHits',
  );
  @override
  late final GeneratedColumn<int> userCodeHits = GeneratedColumn<int>(
    'user_code_hits',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _foreignCodeHitsMeta = const VerificationMeta(
    'foreignCodeHits',
  );
  @override
  late final GeneratedColumn<int> foreignCodeHits = GeneratedColumn<int>(
    'foreign_code_hits',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _classIdHitMeta = const VerificationMeta(
    'classIdHit',
  );
  @override
  late final GeneratedColumn<bool> classIdHit = GeneratedColumn<bool>(
    'class_id_hit',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("class_id_hit" IN (0, 1))',
    ),
  );
  static const VerificationMeta _chatCueMeta = const VerificationMeta(
    'chatCue',
  );
  @override
  late final GeneratedColumn<bool> chatCue = GeneratedColumn<bool>(
    'chat_cue',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("chat_cue" IN (0, 1))',
    ),
  );
  static const VerificationMeta _memeCueMeta = const VerificationMeta(
    'memeCue',
  );
  @override
  late final GeneratedColumn<bool> memeCue = GeneratedColumn<bool>(
    'meme_cue',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("meme_cue" IN (0, 1))',
    ),
  );
  static const VerificationMeta _socialCueMeta = const VerificationMeta(
    'socialCue',
  );
  @override
  late final GeneratedColumn<bool> socialCue = GeneratedColumn<bool>(
    'social_cue',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("social_cue" IN (0, 1))',
    ),
  );
  static const VerificationMeta _registrationCueMeta = const VerificationMeta(
    'registrationCue',
  );
  @override
  late final GeneratedColumn<bool> registrationCue = GeneratedColumn<bool>(
    'registration_cue',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("registration_cue" IN (0, 1))',
    ),
  );
  static const VerificationMeta _dayLikelyAbsentMeta = const VerificationMeta(
    'dayLikelyAbsent',
  );
  @override
  late final GeneratedColumn<bool> dayLikelyAbsent = GeneratedColumn<bool>(
    'day_likely_absent',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("day_likely_absent" IN (0, 1))',
    ),
  );
  static const VerificationMeta _clusterConfirmedMeta = const VerificationMeta(
    'clusterConfirmed',
  );
  @override
  late final GeneratedColumn<bool> clusterConfirmed = GeneratedColumn<bool>(
    'cluster_confirmed',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("cluster_confirmed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _sessionKeyMeta = const VerificationMeta(
    'sessionKey',
  );
  @override
  late final GeneratedColumn<String> sessionKey = GeneratedColumn<String>(
    'session_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pStudyMeta = const VerificationMeta('pStudy');
  @override
  late final GeneratedColumn<double> pStudy = GeneratedColumn<double>(
    'p_study',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courseProbsMeta = const VerificationMeta(
    'courseProbs',
  );
  @override
  late final GeneratedColumn<String> courseProbs = GeneratedColumn<String>(
    'course_probs',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _topClassIdMeta = const VerificationMeta(
    'topClassId',
  );
  @override
  late final GeneratedColumn<String> topClassId = GeneratedColumn<String>(
    'top_class_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _topPMeta = const VerificationMeta('topP');
  @override
  late final GeneratedColumn<double> topP = GeneratedColumn<double>(
    'top_p',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondClassIdMeta = const VerificationMeta(
    'secondClassId',
  );
  @override
  late final GeneratedColumn<String> secondClassId = GeneratedColumn<String>(
    'second_class_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bucketMeta = const VerificationMeta('bucket');
  @override
  late final GeneratedColumn<String> bucket = GeneratedColumn<String>(
    'bucket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _featuresMeta = const VerificationMeta(
    'features',
  );
  @override
  late final GeneratedColumn<String> features = GeneratedColumn<String>(
    'features',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    assetId,
    pipelineVersion,
    updatedAt,
    source,
    tau,
    onHoliday,
    inSlot,
    slotClassId,
    slotCandidates,
    sceneAcademic,
    scenePersonal,
    visualType,
    blur,
    brightness,
    ocrChars,
    ocrLines,
    ocrConf,
    faceRatio,
    selfie,
    academicKwHits,
    specificTitleHits,
    userCodeHits,
    foreignCodeHits,
    classIdHit,
    chatCue,
    memeCue,
    socialCue,
    registrationCue,
    dayLikelyAbsent,
    clusterConfirmed,
    sessionKey,
    pStudy,
    courseProbs,
    topClassId,
    topP,
    secondClassId,
    bucket,
    features,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photo_evidence';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhotoEvidenceRow> instance, {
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
    if (data.containsKey('pipeline_version')) {
      context.handle(
        _pipelineVersionMeta,
        pipelineVersion.isAcceptableOrUnknown(
          data['pipeline_version']!,
          _pipelineVersionMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('tau')) {
      context.handle(
        _tauMeta,
        tau.isAcceptableOrUnknown(data['tau']!, _tauMeta),
      );
    }
    if (data.containsKey('on_holiday')) {
      context.handle(
        _onHolidayMeta,
        onHoliday.isAcceptableOrUnknown(data['on_holiday']!, _onHolidayMeta),
      );
    }
    if (data.containsKey('in_slot')) {
      context.handle(
        _inSlotMeta,
        inSlot.isAcceptableOrUnknown(data['in_slot']!, _inSlotMeta),
      );
    }
    if (data.containsKey('slot_class_id')) {
      context.handle(
        _slotClassIdMeta,
        slotClassId.isAcceptableOrUnknown(
          data['slot_class_id']!,
          _slotClassIdMeta,
        ),
      );
    }
    if (data.containsKey('slot_candidates')) {
      context.handle(
        _slotCandidatesMeta,
        slotCandidates.isAcceptableOrUnknown(
          data['slot_candidates']!,
          _slotCandidatesMeta,
        ),
      );
    }
    if (data.containsKey('scene_academic')) {
      context.handle(
        _sceneAcademicMeta,
        sceneAcademic.isAcceptableOrUnknown(
          data['scene_academic']!,
          _sceneAcademicMeta,
        ),
      );
    }
    if (data.containsKey('scene_personal')) {
      context.handle(
        _scenePersonalMeta,
        scenePersonal.isAcceptableOrUnknown(
          data['scene_personal']!,
          _scenePersonalMeta,
        ),
      );
    }
    if (data.containsKey('visual_type')) {
      context.handle(
        _visualTypeMeta,
        visualType.isAcceptableOrUnknown(data['visual_type']!, _visualTypeMeta),
      );
    }
    if (data.containsKey('blur')) {
      context.handle(
        _blurMeta,
        blur.isAcceptableOrUnknown(data['blur']!, _blurMeta),
      );
    }
    if (data.containsKey('brightness')) {
      context.handle(
        _brightnessMeta,
        brightness.isAcceptableOrUnknown(data['brightness']!, _brightnessMeta),
      );
    }
    if (data.containsKey('ocr_chars')) {
      context.handle(
        _ocrCharsMeta,
        ocrChars.isAcceptableOrUnknown(data['ocr_chars']!, _ocrCharsMeta),
      );
    }
    if (data.containsKey('ocr_lines')) {
      context.handle(
        _ocrLinesMeta,
        ocrLines.isAcceptableOrUnknown(data['ocr_lines']!, _ocrLinesMeta),
      );
    }
    if (data.containsKey('ocr_conf')) {
      context.handle(
        _ocrConfMeta,
        ocrConf.isAcceptableOrUnknown(data['ocr_conf']!, _ocrConfMeta),
      );
    }
    if (data.containsKey('face_ratio')) {
      context.handle(
        _faceRatioMeta,
        faceRatio.isAcceptableOrUnknown(data['face_ratio']!, _faceRatioMeta),
      );
    }
    if (data.containsKey('selfie')) {
      context.handle(
        _selfieMeta,
        selfie.isAcceptableOrUnknown(data['selfie']!, _selfieMeta),
      );
    }
    if (data.containsKey('academic_kw_hits')) {
      context.handle(
        _academicKwHitsMeta,
        academicKwHits.isAcceptableOrUnknown(
          data['academic_kw_hits']!,
          _academicKwHitsMeta,
        ),
      );
    }
    if (data.containsKey('specific_title_hits')) {
      context.handle(
        _specificTitleHitsMeta,
        specificTitleHits.isAcceptableOrUnknown(
          data['specific_title_hits']!,
          _specificTitleHitsMeta,
        ),
      );
    }
    if (data.containsKey('user_code_hits')) {
      context.handle(
        _userCodeHitsMeta,
        userCodeHits.isAcceptableOrUnknown(
          data['user_code_hits']!,
          _userCodeHitsMeta,
        ),
      );
    }
    if (data.containsKey('foreign_code_hits')) {
      context.handle(
        _foreignCodeHitsMeta,
        foreignCodeHits.isAcceptableOrUnknown(
          data['foreign_code_hits']!,
          _foreignCodeHitsMeta,
        ),
      );
    }
    if (data.containsKey('class_id_hit')) {
      context.handle(
        _classIdHitMeta,
        classIdHit.isAcceptableOrUnknown(
          data['class_id_hit']!,
          _classIdHitMeta,
        ),
      );
    }
    if (data.containsKey('chat_cue')) {
      context.handle(
        _chatCueMeta,
        chatCue.isAcceptableOrUnknown(data['chat_cue']!, _chatCueMeta),
      );
    }
    if (data.containsKey('meme_cue')) {
      context.handle(
        _memeCueMeta,
        memeCue.isAcceptableOrUnknown(data['meme_cue']!, _memeCueMeta),
      );
    }
    if (data.containsKey('social_cue')) {
      context.handle(
        _socialCueMeta,
        socialCue.isAcceptableOrUnknown(data['social_cue']!, _socialCueMeta),
      );
    }
    if (data.containsKey('registration_cue')) {
      context.handle(
        _registrationCueMeta,
        registrationCue.isAcceptableOrUnknown(
          data['registration_cue']!,
          _registrationCueMeta,
        ),
      );
    }
    if (data.containsKey('day_likely_absent')) {
      context.handle(
        _dayLikelyAbsentMeta,
        dayLikelyAbsent.isAcceptableOrUnknown(
          data['day_likely_absent']!,
          _dayLikelyAbsentMeta,
        ),
      );
    }
    if (data.containsKey('cluster_confirmed')) {
      context.handle(
        _clusterConfirmedMeta,
        clusterConfirmed.isAcceptableOrUnknown(
          data['cluster_confirmed']!,
          _clusterConfirmedMeta,
        ),
      );
    }
    if (data.containsKey('session_key')) {
      context.handle(
        _sessionKeyMeta,
        sessionKey.isAcceptableOrUnknown(data['session_key']!, _sessionKeyMeta),
      );
    }
    if (data.containsKey('p_study')) {
      context.handle(
        _pStudyMeta,
        pStudy.isAcceptableOrUnknown(data['p_study']!, _pStudyMeta),
      );
    }
    if (data.containsKey('course_probs')) {
      context.handle(
        _courseProbsMeta,
        courseProbs.isAcceptableOrUnknown(
          data['course_probs']!,
          _courseProbsMeta,
        ),
      );
    }
    if (data.containsKey('top_class_id')) {
      context.handle(
        _topClassIdMeta,
        topClassId.isAcceptableOrUnknown(
          data['top_class_id']!,
          _topClassIdMeta,
        ),
      );
    }
    if (data.containsKey('top_p')) {
      context.handle(
        _topPMeta,
        topP.isAcceptableOrUnknown(data['top_p']!, _topPMeta),
      );
    }
    if (data.containsKey('second_class_id')) {
      context.handle(
        _secondClassIdMeta,
        secondClassId.isAcceptableOrUnknown(
          data['second_class_id']!,
          _secondClassIdMeta,
        ),
      );
    }
    if (data.containsKey('bucket')) {
      context.handle(
        _bucketMeta,
        bucket.isAcceptableOrUnknown(data['bucket']!, _bucketMeta),
      );
    }
    if (data.containsKey('features')) {
      context.handle(
        _featuresMeta,
        features.isAcceptableOrUnknown(data['features']!, _featuresMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId};
  @override
  PhotoEvidenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhotoEvidenceRow(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      pipelineVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pipeline_version'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      tau: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tau'],
      ),
      onHoliday: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}on_holiday'],
      ),
      inSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}in_slot'],
      ),
      slotClassId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot_class_id'],
      ),
      slotCandidates: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot_candidates'],
      ),
      sceneAcademic: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}scene_academic'],
      ),
      scenePersonal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}scene_personal'],
      ),
      visualType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visual_type'],
      ),
      blur: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}blur'],
      ),
      brightness: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}brightness'],
      ),
      ocrChars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ocr_chars'],
      ),
      ocrLines: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ocr_lines'],
      ),
      ocrConf: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ocr_conf'],
      ),
      faceRatio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}face_ratio'],
      ),
      selfie: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}selfie'],
      ),
      academicKwHits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}academic_kw_hits'],
      ),
      specificTitleHits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}specific_title_hits'],
      ),
      userCodeHits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_code_hits'],
      ),
      foreignCodeHits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}foreign_code_hits'],
      ),
      classIdHit: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}class_id_hit'],
      ),
      chatCue: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}chat_cue'],
      ),
      memeCue: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}meme_cue'],
      ),
      socialCue: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}social_cue'],
      ),
      registrationCue: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}registration_cue'],
      ),
      dayLikelyAbsent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}day_likely_absent'],
      ),
      clusterConfirmed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}cluster_confirmed'],
      ),
      sessionKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_key'],
      ),
      pStudy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}p_study'],
      ),
      courseProbs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_probs'],
      ),
      topClassId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}top_class_id'],
      ),
      topP: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}top_p'],
      ),
      secondClassId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}second_class_id'],
      ),
      bucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bucket'],
      ),
      features: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}features'],
      ),
    );
  }

  @override
  $PhotoEvidenceTable createAlias(String alias) {
    return $PhotoEvidenceTable(attachedDatabase, alias);
  }
}

class PhotoEvidenceRow extends DataClass
    implements Insertable<PhotoEvidenceRow> {
  final String assetId;
  final int? pipelineVersion;
  final DateTime? updatedAt;
  final String? source;
  final double? tau;
  final bool? onHoliday;
  final double? inSlot;
  final String? slotClassId;

  /// JSON `[{classId, score, zone}]`.
  final String? slotCandidates;
  final double? sceneAcademic;
  final double? scenePersonal;
  final String? visualType;
  final double? blur;
  final double? brightness;
  final int? ocrChars;
  final int? ocrLines;
  final double? ocrConf;
  final double? faceRatio;
  final double? selfie;
  final int? academicKwHits;
  final int? specificTitleHits;
  final int? userCodeHits;
  final int? foreignCodeHits;
  final bool? classIdHit;
  final bool? chatCue;
  final bool? memeCue;
  final bool? socialCue;
  final bool? registrationCue;
  final bool? dayLikelyAbsent;
  final bool? clusterConfirmed;
  final String? sessionKey;
  final double? pStudy;

  /// JSON `[{classId, score, p}]`, top 5 plus `other_study`.
  final String? courseProbs;
  final String? topClassId;
  final double? topP;
  final String? secondClassId;

  /// auto, review_course, review_keep, ignore, general, excluded, duplicate.
  final String? bucket;

  /// JSON of every feature value fed to the two models.
  final String? features;
  const PhotoEvidenceRow({
    required this.assetId,
    this.pipelineVersion,
    this.updatedAt,
    this.source,
    this.tau,
    this.onHoliday,
    this.inSlot,
    this.slotClassId,
    this.slotCandidates,
    this.sceneAcademic,
    this.scenePersonal,
    this.visualType,
    this.blur,
    this.brightness,
    this.ocrChars,
    this.ocrLines,
    this.ocrConf,
    this.faceRatio,
    this.selfie,
    this.academicKwHits,
    this.specificTitleHits,
    this.userCodeHits,
    this.foreignCodeHits,
    this.classIdHit,
    this.chatCue,
    this.memeCue,
    this.socialCue,
    this.registrationCue,
    this.dayLikelyAbsent,
    this.clusterConfirmed,
    this.sessionKey,
    this.pStudy,
    this.courseProbs,
    this.topClassId,
    this.topP,
    this.secondClassId,
    this.bucket,
    this.features,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<String>(assetId);
    if (!nullToAbsent || pipelineVersion != null) {
      map['pipeline_version'] = Variable<int>(pipelineVersion);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    if (!nullToAbsent || tau != null) {
      map['tau'] = Variable<double>(tau);
    }
    if (!nullToAbsent || onHoliday != null) {
      map['on_holiday'] = Variable<bool>(onHoliday);
    }
    if (!nullToAbsent || inSlot != null) {
      map['in_slot'] = Variable<double>(inSlot);
    }
    if (!nullToAbsent || slotClassId != null) {
      map['slot_class_id'] = Variable<String>(slotClassId);
    }
    if (!nullToAbsent || slotCandidates != null) {
      map['slot_candidates'] = Variable<String>(slotCandidates);
    }
    if (!nullToAbsent || sceneAcademic != null) {
      map['scene_academic'] = Variable<double>(sceneAcademic);
    }
    if (!nullToAbsent || scenePersonal != null) {
      map['scene_personal'] = Variable<double>(scenePersonal);
    }
    if (!nullToAbsent || visualType != null) {
      map['visual_type'] = Variable<String>(visualType);
    }
    if (!nullToAbsent || blur != null) {
      map['blur'] = Variable<double>(blur);
    }
    if (!nullToAbsent || brightness != null) {
      map['brightness'] = Variable<double>(brightness);
    }
    if (!nullToAbsent || ocrChars != null) {
      map['ocr_chars'] = Variable<int>(ocrChars);
    }
    if (!nullToAbsent || ocrLines != null) {
      map['ocr_lines'] = Variable<int>(ocrLines);
    }
    if (!nullToAbsent || ocrConf != null) {
      map['ocr_conf'] = Variable<double>(ocrConf);
    }
    if (!nullToAbsent || faceRatio != null) {
      map['face_ratio'] = Variable<double>(faceRatio);
    }
    if (!nullToAbsent || selfie != null) {
      map['selfie'] = Variable<double>(selfie);
    }
    if (!nullToAbsent || academicKwHits != null) {
      map['academic_kw_hits'] = Variable<int>(academicKwHits);
    }
    if (!nullToAbsent || specificTitleHits != null) {
      map['specific_title_hits'] = Variable<int>(specificTitleHits);
    }
    if (!nullToAbsent || userCodeHits != null) {
      map['user_code_hits'] = Variable<int>(userCodeHits);
    }
    if (!nullToAbsent || foreignCodeHits != null) {
      map['foreign_code_hits'] = Variable<int>(foreignCodeHits);
    }
    if (!nullToAbsent || classIdHit != null) {
      map['class_id_hit'] = Variable<bool>(classIdHit);
    }
    if (!nullToAbsent || chatCue != null) {
      map['chat_cue'] = Variable<bool>(chatCue);
    }
    if (!nullToAbsent || memeCue != null) {
      map['meme_cue'] = Variable<bool>(memeCue);
    }
    if (!nullToAbsent || socialCue != null) {
      map['social_cue'] = Variable<bool>(socialCue);
    }
    if (!nullToAbsent || registrationCue != null) {
      map['registration_cue'] = Variable<bool>(registrationCue);
    }
    if (!nullToAbsent || dayLikelyAbsent != null) {
      map['day_likely_absent'] = Variable<bool>(dayLikelyAbsent);
    }
    if (!nullToAbsent || clusterConfirmed != null) {
      map['cluster_confirmed'] = Variable<bool>(clusterConfirmed);
    }
    if (!nullToAbsent || sessionKey != null) {
      map['session_key'] = Variable<String>(sessionKey);
    }
    if (!nullToAbsent || pStudy != null) {
      map['p_study'] = Variable<double>(pStudy);
    }
    if (!nullToAbsent || courseProbs != null) {
      map['course_probs'] = Variable<String>(courseProbs);
    }
    if (!nullToAbsent || topClassId != null) {
      map['top_class_id'] = Variable<String>(topClassId);
    }
    if (!nullToAbsent || topP != null) {
      map['top_p'] = Variable<double>(topP);
    }
    if (!nullToAbsent || secondClassId != null) {
      map['second_class_id'] = Variable<String>(secondClassId);
    }
    if (!nullToAbsent || bucket != null) {
      map['bucket'] = Variable<String>(bucket);
    }
    if (!nullToAbsent || features != null) {
      map['features'] = Variable<String>(features);
    }
    return map;
  }

  PhotoEvidenceCompanion toCompanion(bool nullToAbsent) {
    return PhotoEvidenceCompanion(
      assetId: Value(assetId),
      pipelineVersion: pipelineVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(pipelineVersion),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      tau: tau == null && nullToAbsent ? const Value.absent() : Value(tau),
      onHoliday: onHoliday == null && nullToAbsent
          ? const Value.absent()
          : Value(onHoliday),
      inSlot: inSlot == null && nullToAbsent
          ? const Value.absent()
          : Value(inSlot),
      slotClassId: slotClassId == null && nullToAbsent
          ? const Value.absent()
          : Value(slotClassId),
      slotCandidates: slotCandidates == null && nullToAbsent
          ? const Value.absent()
          : Value(slotCandidates),
      sceneAcademic: sceneAcademic == null && nullToAbsent
          ? const Value.absent()
          : Value(sceneAcademic),
      scenePersonal: scenePersonal == null && nullToAbsent
          ? const Value.absent()
          : Value(scenePersonal),
      visualType: visualType == null && nullToAbsent
          ? const Value.absent()
          : Value(visualType),
      blur: blur == null && nullToAbsent ? const Value.absent() : Value(blur),
      brightness: brightness == null && nullToAbsent
          ? const Value.absent()
          : Value(brightness),
      ocrChars: ocrChars == null && nullToAbsent
          ? const Value.absent()
          : Value(ocrChars),
      ocrLines: ocrLines == null && nullToAbsent
          ? const Value.absent()
          : Value(ocrLines),
      ocrConf: ocrConf == null && nullToAbsent
          ? const Value.absent()
          : Value(ocrConf),
      faceRatio: faceRatio == null && nullToAbsent
          ? const Value.absent()
          : Value(faceRatio),
      selfie: selfie == null && nullToAbsent
          ? const Value.absent()
          : Value(selfie),
      academicKwHits: academicKwHits == null && nullToAbsent
          ? const Value.absent()
          : Value(academicKwHits),
      specificTitleHits: specificTitleHits == null && nullToAbsent
          ? const Value.absent()
          : Value(specificTitleHits),
      userCodeHits: userCodeHits == null && nullToAbsent
          ? const Value.absent()
          : Value(userCodeHits),
      foreignCodeHits: foreignCodeHits == null && nullToAbsent
          ? const Value.absent()
          : Value(foreignCodeHits),
      classIdHit: classIdHit == null && nullToAbsent
          ? const Value.absent()
          : Value(classIdHit),
      chatCue: chatCue == null && nullToAbsent
          ? const Value.absent()
          : Value(chatCue),
      memeCue: memeCue == null && nullToAbsent
          ? const Value.absent()
          : Value(memeCue),
      socialCue: socialCue == null && nullToAbsent
          ? const Value.absent()
          : Value(socialCue),
      registrationCue: registrationCue == null && nullToAbsent
          ? const Value.absent()
          : Value(registrationCue),
      dayLikelyAbsent: dayLikelyAbsent == null && nullToAbsent
          ? const Value.absent()
          : Value(dayLikelyAbsent),
      clusterConfirmed: clusterConfirmed == null && nullToAbsent
          ? const Value.absent()
          : Value(clusterConfirmed),
      sessionKey: sessionKey == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionKey),
      pStudy: pStudy == null && nullToAbsent
          ? const Value.absent()
          : Value(pStudy),
      courseProbs: courseProbs == null && nullToAbsent
          ? const Value.absent()
          : Value(courseProbs),
      topClassId: topClassId == null && nullToAbsent
          ? const Value.absent()
          : Value(topClassId),
      topP: topP == null && nullToAbsent ? const Value.absent() : Value(topP),
      secondClassId: secondClassId == null && nullToAbsent
          ? const Value.absent()
          : Value(secondClassId),
      bucket: bucket == null && nullToAbsent
          ? const Value.absent()
          : Value(bucket),
      features: features == null && nullToAbsent
          ? const Value.absent()
          : Value(features),
    );
  }

  factory PhotoEvidenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhotoEvidenceRow(
      assetId: serializer.fromJson<String>(json['assetId']),
      pipelineVersion: serializer.fromJson<int?>(json['pipelineVersion']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      source: serializer.fromJson<String?>(json['source']),
      tau: serializer.fromJson<double?>(json['tau']),
      onHoliday: serializer.fromJson<bool?>(json['onHoliday']),
      inSlot: serializer.fromJson<double?>(json['inSlot']),
      slotClassId: serializer.fromJson<String?>(json['slotClassId']),
      slotCandidates: serializer.fromJson<String?>(json['slotCandidates']),
      sceneAcademic: serializer.fromJson<double?>(json['sceneAcademic']),
      scenePersonal: serializer.fromJson<double?>(json['scenePersonal']),
      visualType: serializer.fromJson<String?>(json['visualType']),
      blur: serializer.fromJson<double?>(json['blur']),
      brightness: serializer.fromJson<double?>(json['brightness']),
      ocrChars: serializer.fromJson<int?>(json['ocrChars']),
      ocrLines: serializer.fromJson<int?>(json['ocrLines']),
      ocrConf: serializer.fromJson<double?>(json['ocrConf']),
      faceRatio: serializer.fromJson<double?>(json['faceRatio']),
      selfie: serializer.fromJson<double?>(json['selfie']),
      academicKwHits: serializer.fromJson<int?>(json['academicKwHits']),
      specificTitleHits: serializer.fromJson<int?>(json['specificTitleHits']),
      userCodeHits: serializer.fromJson<int?>(json['userCodeHits']),
      foreignCodeHits: serializer.fromJson<int?>(json['foreignCodeHits']),
      classIdHit: serializer.fromJson<bool?>(json['classIdHit']),
      chatCue: serializer.fromJson<bool?>(json['chatCue']),
      memeCue: serializer.fromJson<bool?>(json['memeCue']),
      socialCue: serializer.fromJson<bool?>(json['socialCue']),
      registrationCue: serializer.fromJson<bool?>(json['registrationCue']),
      dayLikelyAbsent: serializer.fromJson<bool?>(json['dayLikelyAbsent']),
      clusterConfirmed: serializer.fromJson<bool?>(json['clusterConfirmed']),
      sessionKey: serializer.fromJson<String?>(json['sessionKey']),
      pStudy: serializer.fromJson<double?>(json['pStudy']),
      courseProbs: serializer.fromJson<String?>(json['courseProbs']),
      topClassId: serializer.fromJson<String?>(json['topClassId']),
      topP: serializer.fromJson<double?>(json['topP']),
      secondClassId: serializer.fromJson<String?>(json['secondClassId']),
      bucket: serializer.fromJson<String?>(json['bucket']),
      features: serializer.fromJson<String?>(json['features']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<String>(assetId),
      'pipelineVersion': serializer.toJson<int?>(pipelineVersion),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'source': serializer.toJson<String?>(source),
      'tau': serializer.toJson<double?>(tau),
      'onHoliday': serializer.toJson<bool?>(onHoliday),
      'inSlot': serializer.toJson<double?>(inSlot),
      'slotClassId': serializer.toJson<String?>(slotClassId),
      'slotCandidates': serializer.toJson<String?>(slotCandidates),
      'sceneAcademic': serializer.toJson<double?>(sceneAcademic),
      'scenePersonal': serializer.toJson<double?>(scenePersonal),
      'visualType': serializer.toJson<String?>(visualType),
      'blur': serializer.toJson<double?>(blur),
      'brightness': serializer.toJson<double?>(brightness),
      'ocrChars': serializer.toJson<int?>(ocrChars),
      'ocrLines': serializer.toJson<int?>(ocrLines),
      'ocrConf': serializer.toJson<double?>(ocrConf),
      'faceRatio': serializer.toJson<double?>(faceRatio),
      'selfie': serializer.toJson<double?>(selfie),
      'academicKwHits': serializer.toJson<int?>(academicKwHits),
      'specificTitleHits': serializer.toJson<int?>(specificTitleHits),
      'userCodeHits': serializer.toJson<int?>(userCodeHits),
      'foreignCodeHits': serializer.toJson<int?>(foreignCodeHits),
      'classIdHit': serializer.toJson<bool?>(classIdHit),
      'chatCue': serializer.toJson<bool?>(chatCue),
      'memeCue': serializer.toJson<bool?>(memeCue),
      'socialCue': serializer.toJson<bool?>(socialCue),
      'registrationCue': serializer.toJson<bool?>(registrationCue),
      'dayLikelyAbsent': serializer.toJson<bool?>(dayLikelyAbsent),
      'clusterConfirmed': serializer.toJson<bool?>(clusterConfirmed),
      'sessionKey': serializer.toJson<String?>(sessionKey),
      'pStudy': serializer.toJson<double?>(pStudy),
      'courseProbs': serializer.toJson<String?>(courseProbs),
      'topClassId': serializer.toJson<String?>(topClassId),
      'topP': serializer.toJson<double?>(topP),
      'secondClassId': serializer.toJson<String?>(secondClassId),
      'bucket': serializer.toJson<String?>(bucket),
      'features': serializer.toJson<String?>(features),
    };
  }

  PhotoEvidenceRow copyWith({
    String? assetId,
    Value<int?> pipelineVersion = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<String?> source = const Value.absent(),
    Value<double?> tau = const Value.absent(),
    Value<bool?> onHoliday = const Value.absent(),
    Value<double?> inSlot = const Value.absent(),
    Value<String?> slotClassId = const Value.absent(),
    Value<String?> slotCandidates = const Value.absent(),
    Value<double?> sceneAcademic = const Value.absent(),
    Value<double?> scenePersonal = const Value.absent(),
    Value<String?> visualType = const Value.absent(),
    Value<double?> blur = const Value.absent(),
    Value<double?> brightness = const Value.absent(),
    Value<int?> ocrChars = const Value.absent(),
    Value<int?> ocrLines = const Value.absent(),
    Value<double?> ocrConf = const Value.absent(),
    Value<double?> faceRatio = const Value.absent(),
    Value<double?> selfie = const Value.absent(),
    Value<int?> academicKwHits = const Value.absent(),
    Value<int?> specificTitleHits = const Value.absent(),
    Value<int?> userCodeHits = const Value.absent(),
    Value<int?> foreignCodeHits = const Value.absent(),
    Value<bool?> classIdHit = const Value.absent(),
    Value<bool?> chatCue = const Value.absent(),
    Value<bool?> memeCue = const Value.absent(),
    Value<bool?> socialCue = const Value.absent(),
    Value<bool?> registrationCue = const Value.absent(),
    Value<bool?> dayLikelyAbsent = const Value.absent(),
    Value<bool?> clusterConfirmed = const Value.absent(),
    Value<String?> sessionKey = const Value.absent(),
    Value<double?> pStudy = const Value.absent(),
    Value<String?> courseProbs = const Value.absent(),
    Value<String?> topClassId = const Value.absent(),
    Value<double?> topP = const Value.absent(),
    Value<String?> secondClassId = const Value.absent(),
    Value<String?> bucket = const Value.absent(),
    Value<String?> features = const Value.absent(),
  }) => PhotoEvidenceRow(
    assetId: assetId ?? this.assetId,
    pipelineVersion: pipelineVersion.present
        ? pipelineVersion.value
        : this.pipelineVersion,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    source: source.present ? source.value : this.source,
    tau: tau.present ? tau.value : this.tau,
    onHoliday: onHoliday.present ? onHoliday.value : this.onHoliday,
    inSlot: inSlot.present ? inSlot.value : this.inSlot,
    slotClassId: slotClassId.present ? slotClassId.value : this.slotClassId,
    slotCandidates: slotCandidates.present
        ? slotCandidates.value
        : this.slotCandidates,
    sceneAcademic: sceneAcademic.present
        ? sceneAcademic.value
        : this.sceneAcademic,
    scenePersonal: scenePersonal.present
        ? scenePersonal.value
        : this.scenePersonal,
    visualType: visualType.present ? visualType.value : this.visualType,
    blur: blur.present ? blur.value : this.blur,
    brightness: brightness.present ? brightness.value : this.brightness,
    ocrChars: ocrChars.present ? ocrChars.value : this.ocrChars,
    ocrLines: ocrLines.present ? ocrLines.value : this.ocrLines,
    ocrConf: ocrConf.present ? ocrConf.value : this.ocrConf,
    faceRatio: faceRatio.present ? faceRatio.value : this.faceRatio,
    selfie: selfie.present ? selfie.value : this.selfie,
    academicKwHits: academicKwHits.present
        ? academicKwHits.value
        : this.academicKwHits,
    specificTitleHits: specificTitleHits.present
        ? specificTitleHits.value
        : this.specificTitleHits,
    userCodeHits: userCodeHits.present ? userCodeHits.value : this.userCodeHits,
    foreignCodeHits: foreignCodeHits.present
        ? foreignCodeHits.value
        : this.foreignCodeHits,
    classIdHit: classIdHit.present ? classIdHit.value : this.classIdHit,
    chatCue: chatCue.present ? chatCue.value : this.chatCue,
    memeCue: memeCue.present ? memeCue.value : this.memeCue,
    socialCue: socialCue.present ? socialCue.value : this.socialCue,
    registrationCue: registrationCue.present
        ? registrationCue.value
        : this.registrationCue,
    dayLikelyAbsent: dayLikelyAbsent.present
        ? dayLikelyAbsent.value
        : this.dayLikelyAbsent,
    clusterConfirmed: clusterConfirmed.present
        ? clusterConfirmed.value
        : this.clusterConfirmed,
    sessionKey: sessionKey.present ? sessionKey.value : this.sessionKey,
    pStudy: pStudy.present ? pStudy.value : this.pStudy,
    courseProbs: courseProbs.present ? courseProbs.value : this.courseProbs,
    topClassId: topClassId.present ? topClassId.value : this.topClassId,
    topP: topP.present ? topP.value : this.topP,
    secondClassId: secondClassId.present
        ? secondClassId.value
        : this.secondClassId,
    bucket: bucket.present ? bucket.value : this.bucket,
    features: features.present ? features.value : this.features,
  );
  PhotoEvidenceRow copyWithCompanion(PhotoEvidenceCompanion data) {
    return PhotoEvidenceRow(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      pipelineVersion: data.pipelineVersion.present
          ? data.pipelineVersion.value
          : this.pipelineVersion,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      source: data.source.present ? data.source.value : this.source,
      tau: data.tau.present ? data.tau.value : this.tau,
      onHoliday: data.onHoliday.present ? data.onHoliday.value : this.onHoliday,
      inSlot: data.inSlot.present ? data.inSlot.value : this.inSlot,
      slotClassId: data.slotClassId.present
          ? data.slotClassId.value
          : this.slotClassId,
      slotCandidates: data.slotCandidates.present
          ? data.slotCandidates.value
          : this.slotCandidates,
      sceneAcademic: data.sceneAcademic.present
          ? data.sceneAcademic.value
          : this.sceneAcademic,
      scenePersonal: data.scenePersonal.present
          ? data.scenePersonal.value
          : this.scenePersonal,
      visualType: data.visualType.present
          ? data.visualType.value
          : this.visualType,
      blur: data.blur.present ? data.blur.value : this.blur,
      brightness: data.brightness.present
          ? data.brightness.value
          : this.brightness,
      ocrChars: data.ocrChars.present ? data.ocrChars.value : this.ocrChars,
      ocrLines: data.ocrLines.present ? data.ocrLines.value : this.ocrLines,
      ocrConf: data.ocrConf.present ? data.ocrConf.value : this.ocrConf,
      faceRatio: data.faceRatio.present ? data.faceRatio.value : this.faceRatio,
      selfie: data.selfie.present ? data.selfie.value : this.selfie,
      academicKwHits: data.academicKwHits.present
          ? data.academicKwHits.value
          : this.academicKwHits,
      specificTitleHits: data.specificTitleHits.present
          ? data.specificTitleHits.value
          : this.specificTitleHits,
      userCodeHits: data.userCodeHits.present
          ? data.userCodeHits.value
          : this.userCodeHits,
      foreignCodeHits: data.foreignCodeHits.present
          ? data.foreignCodeHits.value
          : this.foreignCodeHits,
      classIdHit: data.classIdHit.present
          ? data.classIdHit.value
          : this.classIdHit,
      chatCue: data.chatCue.present ? data.chatCue.value : this.chatCue,
      memeCue: data.memeCue.present ? data.memeCue.value : this.memeCue,
      socialCue: data.socialCue.present ? data.socialCue.value : this.socialCue,
      registrationCue: data.registrationCue.present
          ? data.registrationCue.value
          : this.registrationCue,
      dayLikelyAbsent: data.dayLikelyAbsent.present
          ? data.dayLikelyAbsent.value
          : this.dayLikelyAbsent,
      clusterConfirmed: data.clusterConfirmed.present
          ? data.clusterConfirmed.value
          : this.clusterConfirmed,
      sessionKey: data.sessionKey.present
          ? data.sessionKey.value
          : this.sessionKey,
      pStudy: data.pStudy.present ? data.pStudy.value : this.pStudy,
      courseProbs: data.courseProbs.present
          ? data.courseProbs.value
          : this.courseProbs,
      topClassId: data.topClassId.present
          ? data.topClassId.value
          : this.topClassId,
      topP: data.topP.present ? data.topP.value : this.topP,
      secondClassId: data.secondClassId.present
          ? data.secondClassId.value
          : this.secondClassId,
      bucket: data.bucket.present ? data.bucket.value : this.bucket,
      features: data.features.present ? data.features.value : this.features,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhotoEvidenceRow(')
          ..write('assetId: $assetId, ')
          ..write('pipelineVersion: $pipelineVersion, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('source: $source, ')
          ..write('tau: $tau, ')
          ..write('onHoliday: $onHoliday, ')
          ..write('inSlot: $inSlot, ')
          ..write('slotClassId: $slotClassId, ')
          ..write('slotCandidates: $slotCandidates, ')
          ..write('sceneAcademic: $sceneAcademic, ')
          ..write('scenePersonal: $scenePersonal, ')
          ..write('visualType: $visualType, ')
          ..write('blur: $blur, ')
          ..write('brightness: $brightness, ')
          ..write('ocrChars: $ocrChars, ')
          ..write('ocrLines: $ocrLines, ')
          ..write('ocrConf: $ocrConf, ')
          ..write('faceRatio: $faceRatio, ')
          ..write('selfie: $selfie, ')
          ..write('academicKwHits: $academicKwHits, ')
          ..write('specificTitleHits: $specificTitleHits, ')
          ..write('userCodeHits: $userCodeHits, ')
          ..write('foreignCodeHits: $foreignCodeHits, ')
          ..write('classIdHit: $classIdHit, ')
          ..write('chatCue: $chatCue, ')
          ..write('memeCue: $memeCue, ')
          ..write('socialCue: $socialCue, ')
          ..write('registrationCue: $registrationCue, ')
          ..write('dayLikelyAbsent: $dayLikelyAbsent, ')
          ..write('clusterConfirmed: $clusterConfirmed, ')
          ..write('sessionKey: $sessionKey, ')
          ..write('pStudy: $pStudy, ')
          ..write('courseProbs: $courseProbs, ')
          ..write('topClassId: $topClassId, ')
          ..write('topP: $topP, ')
          ..write('secondClassId: $secondClassId, ')
          ..write('bucket: $bucket, ')
          ..write('features: $features')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    assetId,
    pipelineVersion,
    updatedAt,
    source,
    tau,
    onHoliday,
    inSlot,
    slotClassId,
    slotCandidates,
    sceneAcademic,
    scenePersonal,
    visualType,
    blur,
    brightness,
    ocrChars,
    ocrLines,
    ocrConf,
    faceRatio,
    selfie,
    academicKwHits,
    specificTitleHits,
    userCodeHits,
    foreignCodeHits,
    classIdHit,
    chatCue,
    memeCue,
    socialCue,
    registrationCue,
    dayLikelyAbsent,
    clusterConfirmed,
    sessionKey,
    pStudy,
    courseProbs,
    topClassId,
    topP,
    secondClassId,
    bucket,
    features,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhotoEvidenceRow &&
          other.assetId == this.assetId &&
          other.pipelineVersion == this.pipelineVersion &&
          other.updatedAt == this.updatedAt &&
          other.source == this.source &&
          other.tau == this.tau &&
          other.onHoliday == this.onHoliday &&
          other.inSlot == this.inSlot &&
          other.slotClassId == this.slotClassId &&
          other.slotCandidates == this.slotCandidates &&
          other.sceneAcademic == this.sceneAcademic &&
          other.scenePersonal == this.scenePersonal &&
          other.visualType == this.visualType &&
          other.blur == this.blur &&
          other.brightness == this.brightness &&
          other.ocrChars == this.ocrChars &&
          other.ocrLines == this.ocrLines &&
          other.ocrConf == this.ocrConf &&
          other.faceRatio == this.faceRatio &&
          other.selfie == this.selfie &&
          other.academicKwHits == this.academicKwHits &&
          other.specificTitleHits == this.specificTitleHits &&
          other.userCodeHits == this.userCodeHits &&
          other.foreignCodeHits == this.foreignCodeHits &&
          other.classIdHit == this.classIdHit &&
          other.chatCue == this.chatCue &&
          other.memeCue == this.memeCue &&
          other.socialCue == this.socialCue &&
          other.registrationCue == this.registrationCue &&
          other.dayLikelyAbsent == this.dayLikelyAbsent &&
          other.clusterConfirmed == this.clusterConfirmed &&
          other.sessionKey == this.sessionKey &&
          other.pStudy == this.pStudy &&
          other.courseProbs == this.courseProbs &&
          other.topClassId == this.topClassId &&
          other.topP == this.topP &&
          other.secondClassId == this.secondClassId &&
          other.bucket == this.bucket &&
          other.features == this.features);
}

class PhotoEvidenceCompanion extends UpdateCompanion<PhotoEvidenceRow> {
  final Value<String> assetId;
  final Value<int?> pipelineVersion;
  final Value<DateTime?> updatedAt;
  final Value<String?> source;
  final Value<double?> tau;
  final Value<bool?> onHoliday;
  final Value<double?> inSlot;
  final Value<String?> slotClassId;
  final Value<String?> slotCandidates;
  final Value<double?> sceneAcademic;
  final Value<double?> scenePersonal;
  final Value<String?> visualType;
  final Value<double?> blur;
  final Value<double?> brightness;
  final Value<int?> ocrChars;
  final Value<int?> ocrLines;
  final Value<double?> ocrConf;
  final Value<double?> faceRatio;
  final Value<double?> selfie;
  final Value<int?> academicKwHits;
  final Value<int?> specificTitleHits;
  final Value<int?> userCodeHits;
  final Value<int?> foreignCodeHits;
  final Value<bool?> classIdHit;
  final Value<bool?> chatCue;
  final Value<bool?> memeCue;
  final Value<bool?> socialCue;
  final Value<bool?> registrationCue;
  final Value<bool?> dayLikelyAbsent;
  final Value<bool?> clusterConfirmed;
  final Value<String?> sessionKey;
  final Value<double?> pStudy;
  final Value<String?> courseProbs;
  final Value<String?> topClassId;
  final Value<double?> topP;
  final Value<String?> secondClassId;
  final Value<String?> bucket;
  final Value<String?> features;
  final Value<int> rowid;
  const PhotoEvidenceCompanion({
    this.assetId = const Value.absent(),
    this.pipelineVersion = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.tau = const Value.absent(),
    this.onHoliday = const Value.absent(),
    this.inSlot = const Value.absent(),
    this.slotClassId = const Value.absent(),
    this.slotCandidates = const Value.absent(),
    this.sceneAcademic = const Value.absent(),
    this.scenePersonal = const Value.absent(),
    this.visualType = const Value.absent(),
    this.blur = const Value.absent(),
    this.brightness = const Value.absent(),
    this.ocrChars = const Value.absent(),
    this.ocrLines = const Value.absent(),
    this.ocrConf = const Value.absent(),
    this.faceRatio = const Value.absent(),
    this.selfie = const Value.absent(),
    this.academicKwHits = const Value.absent(),
    this.specificTitleHits = const Value.absent(),
    this.userCodeHits = const Value.absent(),
    this.foreignCodeHits = const Value.absent(),
    this.classIdHit = const Value.absent(),
    this.chatCue = const Value.absent(),
    this.memeCue = const Value.absent(),
    this.socialCue = const Value.absent(),
    this.registrationCue = const Value.absent(),
    this.dayLikelyAbsent = const Value.absent(),
    this.clusterConfirmed = const Value.absent(),
    this.sessionKey = const Value.absent(),
    this.pStudy = const Value.absent(),
    this.courseProbs = const Value.absent(),
    this.topClassId = const Value.absent(),
    this.topP = const Value.absent(),
    this.secondClassId = const Value.absent(),
    this.bucket = const Value.absent(),
    this.features = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhotoEvidenceCompanion.insert({
    required String assetId,
    this.pipelineVersion = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.tau = const Value.absent(),
    this.onHoliday = const Value.absent(),
    this.inSlot = const Value.absent(),
    this.slotClassId = const Value.absent(),
    this.slotCandidates = const Value.absent(),
    this.sceneAcademic = const Value.absent(),
    this.scenePersonal = const Value.absent(),
    this.visualType = const Value.absent(),
    this.blur = const Value.absent(),
    this.brightness = const Value.absent(),
    this.ocrChars = const Value.absent(),
    this.ocrLines = const Value.absent(),
    this.ocrConf = const Value.absent(),
    this.faceRatio = const Value.absent(),
    this.selfie = const Value.absent(),
    this.academicKwHits = const Value.absent(),
    this.specificTitleHits = const Value.absent(),
    this.userCodeHits = const Value.absent(),
    this.foreignCodeHits = const Value.absent(),
    this.classIdHit = const Value.absent(),
    this.chatCue = const Value.absent(),
    this.memeCue = const Value.absent(),
    this.socialCue = const Value.absent(),
    this.registrationCue = const Value.absent(),
    this.dayLikelyAbsent = const Value.absent(),
    this.clusterConfirmed = const Value.absent(),
    this.sessionKey = const Value.absent(),
    this.pStudy = const Value.absent(),
    this.courseProbs = const Value.absent(),
    this.topClassId = const Value.absent(),
    this.topP = const Value.absent(),
    this.secondClassId = const Value.absent(),
    this.bucket = const Value.absent(),
    this.features = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : assetId = Value(assetId);
  static Insertable<PhotoEvidenceRow> custom({
    Expression<String>? assetId,
    Expression<int>? pipelineVersion,
    Expression<DateTime>? updatedAt,
    Expression<String>? source,
    Expression<double>? tau,
    Expression<bool>? onHoliday,
    Expression<double>? inSlot,
    Expression<String>? slotClassId,
    Expression<String>? slotCandidates,
    Expression<double>? sceneAcademic,
    Expression<double>? scenePersonal,
    Expression<String>? visualType,
    Expression<double>? blur,
    Expression<double>? brightness,
    Expression<int>? ocrChars,
    Expression<int>? ocrLines,
    Expression<double>? ocrConf,
    Expression<double>? faceRatio,
    Expression<double>? selfie,
    Expression<int>? academicKwHits,
    Expression<int>? specificTitleHits,
    Expression<int>? userCodeHits,
    Expression<int>? foreignCodeHits,
    Expression<bool>? classIdHit,
    Expression<bool>? chatCue,
    Expression<bool>? memeCue,
    Expression<bool>? socialCue,
    Expression<bool>? registrationCue,
    Expression<bool>? dayLikelyAbsent,
    Expression<bool>? clusterConfirmed,
    Expression<String>? sessionKey,
    Expression<double>? pStudy,
    Expression<String>? courseProbs,
    Expression<String>? topClassId,
    Expression<double>? topP,
    Expression<String>? secondClassId,
    Expression<String>? bucket,
    Expression<String>? features,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (pipelineVersion != null) 'pipeline_version': pipelineVersion,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (source != null) 'source': source,
      if (tau != null) 'tau': tau,
      if (onHoliday != null) 'on_holiday': onHoliday,
      if (inSlot != null) 'in_slot': inSlot,
      if (slotClassId != null) 'slot_class_id': slotClassId,
      if (slotCandidates != null) 'slot_candidates': slotCandidates,
      if (sceneAcademic != null) 'scene_academic': sceneAcademic,
      if (scenePersonal != null) 'scene_personal': scenePersonal,
      if (visualType != null) 'visual_type': visualType,
      if (blur != null) 'blur': blur,
      if (brightness != null) 'brightness': brightness,
      if (ocrChars != null) 'ocr_chars': ocrChars,
      if (ocrLines != null) 'ocr_lines': ocrLines,
      if (ocrConf != null) 'ocr_conf': ocrConf,
      if (faceRatio != null) 'face_ratio': faceRatio,
      if (selfie != null) 'selfie': selfie,
      if (academicKwHits != null) 'academic_kw_hits': academicKwHits,
      if (specificTitleHits != null) 'specific_title_hits': specificTitleHits,
      if (userCodeHits != null) 'user_code_hits': userCodeHits,
      if (foreignCodeHits != null) 'foreign_code_hits': foreignCodeHits,
      if (classIdHit != null) 'class_id_hit': classIdHit,
      if (chatCue != null) 'chat_cue': chatCue,
      if (memeCue != null) 'meme_cue': memeCue,
      if (socialCue != null) 'social_cue': socialCue,
      if (registrationCue != null) 'registration_cue': registrationCue,
      if (dayLikelyAbsent != null) 'day_likely_absent': dayLikelyAbsent,
      if (clusterConfirmed != null) 'cluster_confirmed': clusterConfirmed,
      if (sessionKey != null) 'session_key': sessionKey,
      if (pStudy != null) 'p_study': pStudy,
      if (courseProbs != null) 'course_probs': courseProbs,
      if (topClassId != null) 'top_class_id': topClassId,
      if (topP != null) 'top_p': topP,
      if (secondClassId != null) 'second_class_id': secondClassId,
      if (bucket != null) 'bucket': bucket,
      if (features != null) 'features': features,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhotoEvidenceCompanion copyWith({
    Value<String>? assetId,
    Value<int?>? pipelineVersion,
    Value<DateTime?>? updatedAt,
    Value<String?>? source,
    Value<double?>? tau,
    Value<bool?>? onHoliday,
    Value<double?>? inSlot,
    Value<String?>? slotClassId,
    Value<String?>? slotCandidates,
    Value<double?>? sceneAcademic,
    Value<double?>? scenePersonal,
    Value<String?>? visualType,
    Value<double?>? blur,
    Value<double?>? brightness,
    Value<int?>? ocrChars,
    Value<int?>? ocrLines,
    Value<double?>? ocrConf,
    Value<double?>? faceRatio,
    Value<double?>? selfie,
    Value<int?>? academicKwHits,
    Value<int?>? specificTitleHits,
    Value<int?>? userCodeHits,
    Value<int?>? foreignCodeHits,
    Value<bool?>? classIdHit,
    Value<bool?>? chatCue,
    Value<bool?>? memeCue,
    Value<bool?>? socialCue,
    Value<bool?>? registrationCue,
    Value<bool?>? dayLikelyAbsent,
    Value<bool?>? clusterConfirmed,
    Value<String?>? sessionKey,
    Value<double?>? pStudy,
    Value<String?>? courseProbs,
    Value<String?>? topClassId,
    Value<double?>? topP,
    Value<String?>? secondClassId,
    Value<String?>? bucket,
    Value<String?>? features,
    Value<int>? rowid,
  }) {
    return PhotoEvidenceCompanion(
      assetId: assetId ?? this.assetId,
      pipelineVersion: pipelineVersion ?? this.pipelineVersion,
      updatedAt: updatedAt ?? this.updatedAt,
      source: source ?? this.source,
      tau: tau ?? this.tau,
      onHoliday: onHoliday ?? this.onHoliday,
      inSlot: inSlot ?? this.inSlot,
      slotClassId: slotClassId ?? this.slotClassId,
      slotCandidates: slotCandidates ?? this.slotCandidates,
      sceneAcademic: sceneAcademic ?? this.sceneAcademic,
      scenePersonal: scenePersonal ?? this.scenePersonal,
      visualType: visualType ?? this.visualType,
      blur: blur ?? this.blur,
      brightness: brightness ?? this.brightness,
      ocrChars: ocrChars ?? this.ocrChars,
      ocrLines: ocrLines ?? this.ocrLines,
      ocrConf: ocrConf ?? this.ocrConf,
      faceRatio: faceRatio ?? this.faceRatio,
      selfie: selfie ?? this.selfie,
      academicKwHits: academicKwHits ?? this.academicKwHits,
      specificTitleHits: specificTitleHits ?? this.specificTitleHits,
      userCodeHits: userCodeHits ?? this.userCodeHits,
      foreignCodeHits: foreignCodeHits ?? this.foreignCodeHits,
      classIdHit: classIdHit ?? this.classIdHit,
      chatCue: chatCue ?? this.chatCue,
      memeCue: memeCue ?? this.memeCue,
      socialCue: socialCue ?? this.socialCue,
      registrationCue: registrationCue ?? this.registrationCue,
      dayLikelyAbsent: dayLikelyAbsent ?? this.dayLikelyAbsent,
      clusterConfirmed: clusterConfirmed ?? this.clusterConfirmed,
      sessionKey: sessionKey ?? this.sessionKey,
      pStudy: pStudy ?? this.pStudy,
      courseProbs: courseProbs ?? this.courseProbs,
      topClassId: topClassId ?? this.topClassId,
      topP: topP ?? this.topP,
      secondClassId: secondClassId ?? this.secondClassId,
      bucket: bucket ?? this.bucket,
      features: features ?? this.features,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (pipelineVersion.present) {
      map['pipeline_version'] = Variable<int>(pipelineVersion.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (tau.present) {
      map['tau'] = Variable<double>(tau.value);
    }
    if (onHoliday.present) {
      map['on_holiday'] = Variable<bool>(onHoliday.value);
    }
    if (inSlot.present) {
      map['in_slot'] = Variable<double>(inSlot.value);
    }
    if (slotClassId.present) {
      map['slot_class_id'] = Variable<String>(slotClassId.value);
    }
    if (slotCandidates.present) {
      map['slot_candidates'] = Variable<String>(slotCandidates.value);
    }
    if (sceneAcademic.present) {
      map['scene_academic'] = Variable<double>(sceneAcademic.value);
    }
    if (scenePersonal.present) {
      map['scene_personal'] = Variable<double>(scenePersonal.value);
    }
    if (visualType.present) {
      map['visual_type'] = Variable<String>(visualType.value);
    }
    if (blur.present) {
      map['blur'] = Variable<double>(blur.value);
    }
    if (brightness.present) {
      map['brightness'] = Variable<double>(brightness.value);
    }
    if (ocrChars.present) {
      map['ocr_chars'] = Variable<int>(ocrChars.value);
    }
    if (ocrLines.present) {
      map['ocr_lines'] = Variable<int>(ocrLines.value);
    }
    if (ocrConf.present) {
      map['ocr_conf'] = Variable<double>(ocrConf.value);
    }
    if (faceRatio.present) {
      map['face_ratio'] = Variable<double>(faceRatio.value);
    }
    if (selfie.present) {
      map['selfie'] = Variable<double>(selfie.value);
    }
    if (academicKwHits.present) {
      map['academic_kw_hits'] = Variable<int>(academicKwHits.value);
    }
    if (specificTitleHits.present) {
      map['specific_title_hits'] = Variable<int>(specificTitleHits.value);
    }
    if (userCodeHits.present) {
      map['user_code_hits'] = Variable<int>(userCodeHits.value);
    }
    if (foreignCodeHits.present) {
      map['foreign_code_hits'] = Variable<int>(foreignCodeHits.value);
    }
    if (classIdHit.present) {
      map['class_id_hit'] = Variable<bool>(classIdHit.value);
    }
    if (chatCue.present) {
      map['chat_cue'] = Variable<bool>(chatCue.value);
    }
    if (memeCue.present) {
      map['meme_cue'] = Variable<bool>(memeCue.value);
    }
    if (socialCue.present) {
      map['social_cue'] = Variable<bool>(socialCue.value);
    }
    if (registrationCue.present) {
      map['registration_cue'] = Variable<bool>(registrationCue.value);
    }
    if (dayLikelyAbsent.present) {
      map['day_likely_absent'] = Variable<bool>(dayLikelyAbsent.value);
    }
    if (clusterConfirmed.present) {
      map['cluster_confirmed'] = Variable<bool>(clusterConfirmed.value);
    }
    if (sessionKey.present) {
      map['session_key'] = Variable<String>(sessionKey.value);
    }
    if (pStudy.present) {
      map['p_study'] = Variable<double>(pStudy.value);
    }
    if (courseProbs.present) {
      map['course_probs'] = Variable<String>(courseProbs.value);
    }
    if (topClassId.present) {
      map['top_class_id'] = Variable<String>(topClassId.value);
    }
    if (topP.present) {
      map['top_p'] = Variable<double>(topP.value);
    }
    if (secondClassId.present) {
      map['second_class_id'] = Variable<String>(secondClassId.value);
    }
    if (bucket.present) {
      map['bucket'] = Variable<String>(bucket.value);
    }
    if (features.present) {
      map['features'] = Variable<String>(features.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhotoEvidenceCompanion(')
          ..write('assetId: $assetId, ')
          ..write('pipelineVersion: $pipelineVersion, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('source: $source, ')
          ..write('tau: $tau, ')
          ..write('onHoliday: $onHoliday, ')
          ..write('inSlot: $inSlot, ')
          ..write('slotClassId: $slotClassId, ')
          ..write('slotCandidates: $slotCandidates, ')
          ..write('sceneAcademic: $sceneAcademic, ')
          ..write('scenePersonal: $scenePersonal, ')
          ..write('visualType: $visualType, ')
          ..write('blur: $blur, ')
          ..write('brightness: $brightness, ')
          ..write('ocrChars: $ocrChars, ')
          ..write('ocrLines: $ocrLines, ')
          ..write('ocrConf: $ocrConf, ')
          ..write('faceRatio: $faceRatio, ')
          ..write('selfie: $selfie, ')
          ..write('academicKwHits: $academicKwHits, ')
          ..write('specificTitleHits: $specificTitleHits, ')
          ..write('userCodeHits: $userCodeHits, ')
          ..write('foreignCodeHits: $foreignCodeHits, ')
          ..write('classIdHit: $classIdHit, ')
          ..write('chatCue: $chatCue, ')
          ..write('memeCue: $memeCue, ')
          ..write('socialCue: $socialCue, ')
          ..write('registrationCue: $registrationCue, ')
          ..write('dayLikelyAbsent: $dayLikelyAbsent, ')
          ..write('clusterConfirmed: $clusterConfirmed, ')
          ..write('sessionKey: $sessionKey, ')
          ..write('pStudy: $pStudy, ')
          ..write('courseProbs: $courseProbs, ')
          ..write('topClassId: $topClassId, ')
          ..write('topP: $topP, ')
          ..write('secondClassId: $secondClassId, ')
          ..write('bucket: $bucket, ')
          ..write('features: $features, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CourseProfilesTable extends CourseProfiles
    with TableInfo<$CourseProfilesTable, CourseProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CourseProfilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _componentMeta = const VerificationMeta(
    'component',
  );
  @override
  late final GeneratedColumn<String> component = GeneratedColumn<String>(
    'component',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _venueMeta = const VerificationMeta('venue');
  @override
  late final GeneratedColumn<String> venue = GeneratedColumn<String>(
    'venue',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _facultySharedMeta = const VerificationMeta(
    'facultyShared',
  );
  @override
  late final GeneratedColumn<bool> facultyShared = GeneratedColumn<bool>(
    'faculty_shared',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("faculty_shared" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syllabusRawMeta = const VerificationMeta(
    'syllabusRaw',
  );
  @override
  late final GeneratedColumn<String> syllabusRaw = GeneratedColumn<String>(
    'syllabus_raw',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modulesMeta = const VerificationMeta(
    'modules',
  );
  @override
  late final GeneratedColumn<String> modules = GeneratedColumn<String>(
    'modules',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _learnedTermsMeta = const VerificationMeta(
    'learnedTerms',
  );
  @override
  late final GeneratedColumn<String> learnedTerms = GeneratedColumn<String>(
    'learned_terms',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    classId,
    courseCode,
    title,
    component,
    faculty,
    venue,
    facultyShared,
    syllabusRaw,
    modules,
    learnedTerms,
    updatedAt,
    version,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'course_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<CourseProfile> instance, {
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
    if (data.containsKey('course_code')) {
      context.handle(
        _courseCodeMeta,
        courseCode.isAcceptableOrUnknown(data['course_code']!, _courseCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_courseCodeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('component')) {
      context.handle(
        _componentMeta,
        component.isAcceptableOrUnknown(data['component']!, _componentMeta),
      );
    } else if (isInserting) {
      context.missing(_componentMeta);
    }
    if (data.containsKey('faculty')) {
      context.handle(
        _facultyMeta,
        faculty.isAcceptableOrUnknown(data['faculty']!, _facultyMeta),
      );
    }
    if (data.containsKey('venue')) {
      context.handle(
        _venueMeta,
        venue.isAcceptableOrUnknown(data['venue']!, _venueMeta),
      );
    }
    if (data.containsKey('faculty_shared')) {
      context.handle(
        _facultySharedMeta,
        facultyShared.isAcceptableOrUnknown(
          data['faculty_shared']!,
          _facultySharedMeta,
        ),
      );
    }
    if (data.containsKey('syllabus_raw')) {
      context.handle(
        _syllabusRawMeta,
        syllabusRaw.isAcceptableOrUnknown(
          data['syllabus_raw']!,
          _syllabusRawMeta,
        ),
      );
    }
    if (data.containsKey('modules')) {
      context.handle(
        _modulesMeta,
        modules.isAcceptableOrUnknown(data['modules']!, _modulesMeta),
      );
    }
    if (data.containsKey('learned_terms')) {
      context.handle(
        _learnedTermsMeta,
        learnedTerms.isAcceptableOrUnknown(
          data['learned_terms']!,
          _learnedTermsMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {classId};
  @override
  CourseProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CourseProfile(
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      courseCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_code'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      component: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}component'],
      )!,
      faculty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}faculty'],
      ),
      venue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}venue'],
      ),
      facultyShared: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}faculty_shared'],
      )!,
      syllabusRaw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}syllabus_raw'],
      ),
      modules: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modules'],
      )!,
      learnedTerms: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learned_terms'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $CourseProfilesTable createAlias(String alias) {
    return $CourseProfilesTable(attachedDatabase, alias);
  }
}

class CourseProfile extends DataClass implements Insertable<CourseProfile> {
  final String classId;
  final String courseCode;
  final String title;

  /// 'theory', 'lab', 'soft_skill' or 'other' (from the course type).
  final String component;
  final String? faculty;
  final String? venue;

  /// The faculty teaches 2+ of the user's courses (a name then narrows less).
  final bool facultyShared;

  /// The pasted syllabus text, kept so it can be re-parsed later.
  final String? syllabusRaw;

  /// JSON `[{n, title, topics: [phrase...]}]`; a lab's experiments are the
  /// topics of one module "Experiments".
  final String modules;

  /// JSON `{term: weight}`, at most 60 terms, copied from `class_keywords`.
  final String learnedTerms;
  final DateTime updatedAt;
  final int version;
  const CourseProfile({
    required this.classId,
    required this.courseCode,
    required this.title,
    required this.component,
    this.faculty,
    this.venue,
    required this.facultyShared,
    this.syllabusRaw,
    required this.modules,
    required this.learnedTerms,
    required this.updatedAt,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['class_id'] = Variable<String>(classId);
    map['course_code'] = Variable<String>(courseCode);
    map['title'] = Variable<String>(title);
    map['component'] = Variable<String>(component);
    if (!nullToAbsent || faculty != null) {
      map['faculty'] = Variable<String>(faculty);
    }
    if (!nullToAbsent || venue != null) {
      map['venue'] = Variable<String>(venue);
    }
    map['faculty_shared'] = Variable<bool>(facultyShared);
    if (!nullToAbsent || syllabusRaw != null) {
      map['syllabus_raw'] = Variable<String>(syllabusRaw);
    }
    map['modules'] = Variable<String>(modules);
    map['learned_terms'] = Variable<String>(learnedTerms);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['version'] = Variable<int>(version);
    return map;
  }

  CourseProfilesCompanion toCompanion(bool nullToAbsent) {
    return CourseProfilesCompanion(
      classId: Value(classId),
      courseCode: Value(courseCode),
      title: Value(title),
      component: Value(component),
      faculty: faculty == null && nullToAbsent
          ? const Value.absent()
          : Value(faculty),
      venue: venue == null && nullToAbsent
          ? const Value.absent()
          : Value(venue),
      facultyShared: Value(facultyShared),
      syllabusRaw: syllabusRaw == null && nullToAbsent
          ? const Value.absent()
          : Value(syllabusRaw),
      modules: Value(modules),
      learnedTerms: Value(learnedTerms),
      updatedAt: Value(updatedAt),
      version: Value(version),
    );
  }

  factory CourseProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CourseProfile(
      classId: serializer.fromJson<String>(json['classId']),
      courseCode: serializer.fromJson<String>(json['courseCode']),
      title: serializer.fromJson<String>(json['title']),
      component: serializer.fromJson<String>(json['component']),
      faculty: serializer.fromJson<String?>(json['faculty']),
      venue: serializer.fromJson<String?>(json['venue']),
      facultyShared: serializer.fromJson<bool>(json['facultyShared']),
      syllabusRaw: serializer.fromJson<String?>(json['syllabusRaw']),
      modules: serializer.fromJson<String>(json['modules']),
      learnedTerms: serializer.fromJson<String>(json['learnedTerms']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'classId': serializer.toJson<String>(classId),
      'courseCode': serializer.toJson<String>(courseCode),
      'title': serializer.toJson<String>(title),
      'component': serializer.toJson<String>(component),
      'faculty': serializer.toJson<String?>(faculty),
      'venue': serializer.toJson<String?>(venue),
      'facultyShared': serializer.toJson<bool>(facultyShared),
      'syllabusRaw': serializer.toJson<String?>(syllabusRaw),
      'modules': serializer.toJson<String>(modules),
      'learnedTerms': serializer.toJson<String>(learnedTerms),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'version': serializer.toJson<int>(version),
    };
  }

  CourseProfile copyWith({
    String? classId,
    String? courseCode,
    String? title,
    String? component,
    Value<String?> faculty = const Value.absent(),
    Value<String?> venue = const Value.absent(),
    bool? facultyShared,
    Value<String?> syllabusRaw = const Value.absent(),
    String? modules,
    String? learnedTerms,
    DateTime? updatedAt,
    int? version,
  }) => CourseProfile(
    classId: classId ?? this.classId,
    courseCode: courseCode ?? this.courseCode,
    title: title ?? this.title,
    component: component ?? this.component,
    faculty: faculty.present ? faculty.value : this.faculty,
    venue: venue.present ? venue.value : this.venue,
    facultyShared: facultyShared ?? this.facultyShared,
    syllabusRaw: syllabusRaw.present ? syllabusRaw.value : this.syllabusRaw,
    modules: modules ?? this.modules,
    learnedTerms: learnedTerms ?? this.learnedTerms,
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
  );
  CourseProfile copyWithCompanion(CourseProfilesCompanion data) {
    return CourseProfile(
      classId: data.classId.present ? data.classId.value : this.classId,
      courseCode: data.courseCode.present
          ? data.courseCode.value
          : this.courseCode,
      title: data.title.present ? data.title.value : this.title,
      component: data.component.present ? data.component.value : this.component,
      faculty: data.faculty.present ? data.faculty.value : this.faculty,
      venue: data.venue.present ? data.venue.value : this.venue,
      facultyShared: data.facultyShared.present
          ? data.facultyShared.value
          : this.facultyShared,
      syllabusRaw: data.syllabusRaw.present
          ? data.syllabusRaw.value
          : this.syllabusRaw,
      modules: data.modules.present ? data.modules.value : this.modules,
      learnedTerms: data.learnedTerms.present
          ? data.learnedTerms.value
          : this.learnedTerms,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CourseProfile(')
          ..write('classId: $classId, ')
          ..write('courseCode: $courseCode, ')
          ..write('title: $title, ')
          ..write('component: $component, ')
          ..write('faculty: $faculty, ')
          ..write('venue: $venue, ')
          ..write('facultyShared: $facultyShared, ')
          ..write('syllabusRaw: $syllabusRaw, ')
          ..write('modules: $modules, ')
          ..write('learnedTerms: $learnedTerms, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    classId,
    courseCode,
    title,
    component,
    faculty,
    venue,
    facultyShared,
    syllabusRaw,
    modules,
    learnedTerms,
    updatedAt,
    version,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CourseProfile &&
          other.classId == this.classId &&
          other.courseCode == this.courseCode &&
          other.title == this.title &&
          other.component == this.component &&
          other.faculty == this.faculty &&
          other.venue == this.venue &&
          other.facultyShared == this.facultyShared &&
          other.syllabusRaw == this.syllabusRaw &&
          other.modules == this.modules &&
          other.learnedTerms == this.learnedTerms &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version);
}

class CourseProfilesCompanion extends UpdateCompanion<CourseProfile> {
  final Value<String> classId;
  final Value<String> courseCode;
  final Value<String> title;
  final Value<String> component;
  final Value<String?> faculty;
  final Value<String?> venue;
  final Value<bool> facultyShared;
  final Value<String?> syllabusRaw;
  final Value<String> modules;
  final Value<String> learnedTerms;
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<int> rowid;
  const CourseProfilesCompanion({
    this.classId = const Value.absent(),
    this.courseCode = const Value.absent(),
    this.title = const Value.absent(),
    this.component = const Value.absent(),
    this.faculty = const Value.absent(),
    this.venue = const Value.absent(),
    this.facultyShared = const Value.absent(),
    this.syllabusRaw = const Value.absent(),
    this.modules = const Value.absent(),
    this.learnedTerms = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CourseProfilesCompanion.insert({
    required String classId,
    required String courseCode,
    required String title,
    required String component,
    this.faculty = const Value.absent(),
    this.venue = const Value.absent(),
    this.facultyShared = const Value.absent(),
    this.syllabusRaw = const Value.absent(),
    this.modules = const Value.absent(),
    this.learnedTerms = const Value.absent(),
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : classId = Value(classId),
       courseCode = Value(courseCode),
       title = Value(title),
       component = Value(component),
       updatedAt = Value(updatedAt);
  static Insertable<CourseProfile> custom({
    Expression<String>? classId,
    Expression<String>? courseCode,
    Expression<String>? title,
    Expression<String>? component,
    Expression<String>? faculty,
    Expression<String>? venue,
    Expression<bool>? facultyShared,
    Expression<String>? syllabusRaw,
    Expression<String>? modules,
    Expression<String>? learnedTerms,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (classId != null) 'class_id': classId,
      if (courseCode != null) 'course_code': courseCode,
      if (title != null) 'title': title,
      if (component != null) 'component': component,
      if (faculty != null) 'faculty': faculty,
      if (venue != null) 'venue': venue,
      if (facultyShared != null) 'faculty_shared': facultyShared,
      if (syllabusRaw != null) 'syllabus_raw': syllabusRaw,
      if (modules != null) 'modules': modules,
      if (learnedTerms != null) 'learned_terms': learnedTerms,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CourseProfilesCompanion copyWith({
    Value<String>? classId,
    Value<String>? courseCode,
    Value<String>? title,
    Value<String>? component,
    Value<String?>? faculty,
    Value<String?>? venue,
    Value<bool>? facultyShared,
    Value<String?>? syllabusRaw,
    Value<String>? modules,
    Value<String>? learnedTerms,
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<int>? rowid,
  }) {
    return CourseProfilesCompanion(
      classId: classId ?? this.classId,
      courseCode: courseCode ?? this.courseCode,
      title: title ?? this.title,
      component: component ?? this.component,
      faculty: faculty ?? this.faculty,
      venue: venue ?? this.venue,
      facultyShared: facultyShared ?? this.facultyShared,
      syllabusRaw: syllabusRaw ?? this.syllabusRaw,
      modules: modules ?? this.modules,
      learnedTerms: learnedTerms ?? this.learnedTerms,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (courseCode.present) {
      map['course_code'] = Variable<String>(courseCode.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (component.present) {
      map['component'] = Variable<String>(component.value);
    }
    if (faculty.present) {
      map['faculty'] = Variable<String>(faculty.value);
    }
    if (venue.present) {
      map['venue'] = Variable<String>(venue.value);
    }
    if (facultyShared.present) {
      map['faculty_shared'] = Variable<bool>(facultyShared.value);
    }
    if (syllabusRaw.present) {
      map['syllabus_raw'] = Variable<String>(syllabusRaw.value);
    }
    if (modules.present) {
      map['modules'] = Variable<String>(modules.value);
    }
    if (learnedTerms.present) {
      map['learned_terms'] = Variable<String>(learnedTerms.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CourseProfilesCompanion(')
          ..write('classId: $classId, ')
          ..write('courseCode: $courseCode, ')
          ..write('title: $title, ')
          ..write('component: $component, ')
          ..write('faculty: $faculty, ')
          ..write('venue: $venue, ')
          ..write('facultyShared: $facultyShared, ')
          ..write('syllabusRaw: $syllabusRaw, ')
          ..write('modules: $modules, ')
          ..write('learnedTerms: $learnedTerms, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final MediaFts mediaFts = MediaFts(this);
  late final $SemestersTable semesters = $SemestersTable(this);
  late final $CoursesTable courses = $CoursesTable(this);
  late final $ClassSectionsTable classSections = $ClassSectionsTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $PeriodsTable periods = $PeriodsTable(this);
  late final $MediaItemsTable mediaItems = $MediaItemsTable(this);
  late final $DeadlinesTable deadlines = $DeadlinesTable(this);
  late final $DeadlineMediaTable deadlineMedia = $DeadlineMediaTable(this);
  late final $DismissedSuggestionsTable dismissedSuggestions =
      $DismissedSuggestionsTable(this);
  late final $AppKvTable appKv = $AppKvTable(this);
  late final $AssignmentEventsTable assignmentEvents = $AssignmentEventsTable(
    this,
  );
  late final $MediaLinksTable mediaLinks = $MediaLinksTable(this);
  late final $SlotOverridesTable slotOverrides = $SlotOverridesTable(this);
  late final $SessionExceptionsTable sessionExceptions =
      $SessionExceptionsTable(this);
  late final $ClassKeywordsTable classKeywords = $ClassKeywordsTable(this);
  late final $AcademicDaysTable academicDays = $AcademicDaysTable(this);
  late final $PhotoEvidenceTable photoEvidence = $PhotoEvidenceTable(this);
  late final $CourseProfilesTable courseProfiles = $CourseProfilesTable(this);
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
    mediaFts,
    semesters,
    courses,
    classSections,
    sessions,
    periods,
    mediaItems,
    deadlines,
    deadlineMedia,
    dismissedSuggestions,
    appKv,
    assignmentEvents,
    mediaLinks,
    slotOverrides,
    sessionExceptions,
    classKeywords,
    academicDays,
    photoEvidence,
    courseProfiles,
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
        'media_items',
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
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'deadlines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deadline_media', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deadline_media', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dismissed_suggestions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('media_links', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'class_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('media_links', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'semesters',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('slot_overrides', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'class_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('slot_overrides', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'class_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_exceptions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'class_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('class_keywords', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'semesters',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('academic_days', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('photo_evidence', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'class_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('course_profiles', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $MediaFtsCreateCompanionBuilder = MediaFtsCompanion Function({
  required String assetId,
  required String ocrText,
  required String note,
  Value<int> rowid,
});
typedef $MediaFtsUpdateCompanionBuilder = MediaFtsCompanion Function({
  Value<String> assetId,
  Value<String> ocrText,
  Value<String> note,
  Value<int> rowid,
});

class $MediaFtsFilterComposer extends Composer<_$AppDatabase, MediaFts> {
  $MediaFtsFilterComposer({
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

  ColumnFilters<String> get ocrText => $composableBuilder(
    column: $table.ocrText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $MediaFtsOrderingComposer extends Composer<_$AppDatabase, MediaFts> {
  $MediaFtsOrderingComposer({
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

  ColumnOrderings<String> get ocrText => $composableBuilder(
    column: $table.ocrText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MediaFtsAnnotationComposer extends Composer<_$AppDatabase, MediaFts> {
  $MediaFtsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<String> get ocrText =>
      $composableBuilder(column: $table.ocrText, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $MediaFtsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          MediaFts,
          MediaFt,
          $MediaFtsFilterComposer,
          $MediaFtsOrderingComposer,
          $MediaFtsAnnotationComposer,
          $MediaFtsCreateCompanionBuilder,
          $MediaFtsUpdateCompanionBuilder,
          (MediaFt, BaseReferences<_$AppDatabase, MediaFts, MediaFt>),
          MediaFt,
          PrefetchHooks Function()
        > {
  $MediaFtsTableManager(_$AppDatabase db, MediaFts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MediaFtsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MediaFtsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MediaFtsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> assetId = const Value.absent(),
                Value<String> ocrText = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaFtsCompanion(
                assetId: assetId,
                ocrText: ocrText,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String assetId,
                required String ocrText,
                required String note,
                Value<int> rowid = const Value.absent(),
              }) => MediaFtsCompanion.insert(
                assetId: assetId,
                ocrText: ocrText,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<MediaFts, MediaFt>(table),
                  BaseReferences<_$AppDatabase, MediaFts, MediaFt>(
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

typedef $MediaFtsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      MediaFts,
      MediaFt,
      $MediaFtsFilterComposer,
      $MediaFtsOrderingComposer,
      $MediaFtsAnnotationComposer,
      $MediaFtsCreateCompanionBuilder,
      $MediaFtsUpdateCompanionBuilder,
      (MediaFt, BaseReferences<_$AppDatabase, MediaFts, MediaFt>),
      MediaFt,
      PrefetchHooks Function()
    >;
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

  static MultiTypedResultKey<$SlotOverridesTable, List<SlotOverride>>
  _slotOverridesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.slotOverrides,
    aliasName: 'semesters__id__slot_overrides__semester_id',
  );

  $$SlotOverridesTableProcessedTableManager get slotOverridesRefs {
    final manager = $$SlotOverridesTableTableManager(
      $_db,
      $_db.slotOverrides,
    ).filter((f) => f.semesterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_slotOverridesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AcademicDaysTable, List<AcademicDay>>
  _academicDaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.academicDays,
    aliasName: 'semesters__id__academic_days__semester_id',
  );

  $$AcademicDaysTableProcessedTableManager get academicDaysRefs {
    final manager = $$AcademicDaysTableTableManager(
      $_db,
      $_db.academicDays,
    ).filter((f) => f.semesterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_academicDaysRefsTable($_db));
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

  Expression<bool> slotOverridesRefs(
    Expression<bool> Function($$SlotOverridesTableFilterComposer f) f,
  ) {
    final $$SlotOverridesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.slotOverrides,
      getReferencedColumn: (t) => t.semesterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SlotOverridesTableFilterComposer(
            $db: $db,
            $table: $db.slotOverrides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> academicDaysRefs(
    Expression<bool> Function($$AcademicDaysTableFilterComposer f) f,
  ) {
    final $$AcademicDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.academicDays,
      getReferencedColumn: (t) => t.semesterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcademicDaysTableFilterComposer(
            $db: $db,
            $table: $db.academicDays,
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

  Expression<T> slotOverridesRefs<T extends Object>(
    Expression<T> Function($$SlotOverridesTableAnnotationComposer a) f,
  ) {
    final $$SlotOverridesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.slotOverrides,
      getReferencedColumn: (t) => t.semesterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SlotOverridesTableAnnotationComposer(
            $db: $db,
            $table: $db.slotOverrides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> academicDaysRefs<T extends Object>(
    Expression<T> Function($$AcademicDaysTableAnnotationComposer a) f,
  ) {
    final $$AcademicDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.academicDays,
      getReferencedColumn: (t) => t.semesterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcademicDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.academicDays,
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
            bool slotOverridesRefs,
            bool academicDaysRefs,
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
                slotOverridesRefs = false,
                academicDaysRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (coursesRefs) db.courses,
                    if (classSectionsRefs) db.classSections,
                    if (sessionsRefs) db.sessions,
                    if (periodsRefs) db.periods,
                    if (slotOverridesRefs) db.slotOverrides,
                    if (academicDaysRefs) db.academicDays,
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
                      if (slotOverridesRefs)
                        await $_getPrefetchedDataByColumns<
                          Semester,
                          $SemestersTable,
                          SlotOverride,
                          $SlotOverridesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SemestersTableReferences
                              ._slotOverridesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SemestersTableReferences(
                                db,
                                table,
                                p0,
                              ).slotOverridesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'semester_id',
                          typedResults: items,
                        ),
                      if (academicDaysRefs)
                        await $_getPrefetchedDataByColumns<
                          Semester,
                          $SemestersTable,
                          AcademicDay,
                          $AcademicDaysTable
                        >(
                          currentTable: table,
                          referencedTable: $$SemestersTableReferences
                              ._academicDaysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SemestersTableReferences(
                                db,
                                table,
                                p0,
                              ).academicDaysRefs,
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
        bool slotOverridesRefs,
        bool academicDaysRefs,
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

  static MultiTypedResultKey<$MediaLinksTable, List<MediaLink>>
  _mediaLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mediaLinks,
    aliasName: 'class_sections__class_id__media_links__class_id',
  );

  $$MediaLinksTableProcessedTableManager get mediaLinksRefs {
    final manager = $$MediaLinksTableTableManager($_db, $_db.mediaLinks).filter(
      (f) => f.classId.classId.sqlEquals($_itemColumn<String>('class_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_mediaLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SlotOverridesTable, List<SlotOverride>>
  _slotOverridesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.slotOverrides,
    aliasName: 'class_sections__class_id__slot_overrides__class_id',
  );

  $$SlotOverridesTableProcessedTableManager get slotOverridesRefs {
    final manager = $$SlotOverridesTableTableManager($_db, $_db.slotOverrides)
        .filter(
          (f) => f.classId.classId.sqlEquals($_itemColumn<String>('class_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_slotOverridesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionExceptionsTable, List<SessionException>>
  _sessionExceptionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionExceptions,
        aliasName: 'class_sections__class_id__session_exceptions__class_id',
      );

  $$SessionExceptionsTableProcessedTableManager get sessionExceptionsRefs {
    final manager =
        $$SessionExceptionsTableTableManager(
          $_db,
          $_db.sessionExceptions,
        ).filter(
          (f) => f.classId.classId.sqlEquals($_itemColumn<String>('class_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _sessionExceptionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ClassKeywordsTable, List<ClassKeyword>>
  _classKeywordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.classKeywords,
    aliasName: 'class_sections__class_id__class_keywords__class_id',
  );

  $$ClassKeywordsTableProcessedTableManager get classKeywordsRefs {
    final manager = $$ClassKeywordsTableTableManager($_db, $_db.classKeywords)
        .filter(
          (f) => f.classId.classId.sqlEquals($_itemColumn<String>('class_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_classKeywordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CourseProfilesTable, List<CourseProfile>>
  _courseProfilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.courseProfiles,
    aliasName: 'class_sections__class_id__course_profiles__class_id',
  );

  $$CourseProfilesTableProcessedTableManager get courseProfilesRefs {
    final manager = $$CourseProfilesTableTableManager($_db, $_db.courseProfiles)
        .filter(
          (f) => f.classId.classId.sqlEquals($_itemColumn<String>('class_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_courseProfilesRefsTable($_db));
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

  Expression<bool> mediaLinksRefs(
    Expression<bool> Function($$MediaLinksTableFilterComposer f) f,
  ) {
    final $$MediaLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.mediaLinks,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaLinksTableFilterComposer(
            $db: $db,
            $table: $db.mediaLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> slotOverridesRefs(
    Expression<bool> Function($$SlotOverridesTableFilterComposer f) f,
  ) {
    final $$SlotOverridesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.slotOverrides,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SlotOverridesTableFilterComposer(
            $db: $db,
            $table: $db.slotOverrides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionExceptionsRefs(
    Expression<bool> Function($$SessionExceptionsTableFilterComposer f) f,
  ) {
    final $$SessionExceptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.sessionExceptions,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExceptionsTableFilterComposer(
            $db: $db,
            $table: $db.sessionExceptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> classKeywordsRefs(
    Expression<bool> Function($$ClassKeywordsTableFilterComposer f) f,
  ) {
    final $$ClassKeywordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.classKeywords,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassKeywordsTableFilterComposer(
            $db: $db,
            $table: $db.classKeywords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> courseProfilesRefs(
    Expression<bool> Function($$CourseProfilesTableFilterComposer f) f,
  ) {
    final $$CourseProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.courseProfiles,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CourseProfilesTableFilterComposer(
            $db: $db,
            $table: $db.courseProfiles,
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

  Expression<T> mediaLinksRefs<T extends Object>(
    Expression<T> Function($$MediaLinksTableAnnotationComposer a) f,
  ) {
    final $$MediaLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.mediaLinks,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> slotOverridesRefs<T extends Object>(
    Expression<T> Function($$SlotOverridesTableAnnotationComposer a) f,
  ) {
    final $$SlotOverridesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.slotOverrides,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SlotOverridesTableAnnotationComposer(
            $db: $db,
            $table: $db.slotOverrides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionExceptionsRefs<T extends Object>(
    Expression<T> Function($$SessionExceptionsTableAnnotationComposer a) f,
  ) {
    final $$SessionExceptionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.classId,
          referencedTable: $db.sessionExceptions,
          getReferencedColumn: (t) => t.classId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SessionExceptionsTableAnnotationComposer(
                $db: $db,
                $table: $db.sessionExceptions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> classKeywordsRefs<T extends Object>(
    Expression<T> Function($$ClassKeywordsTableAnnotationComposer a) f,
  ) {
    final $$ClassKeywordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.classKeywords,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClassKeywordsTableAnnotationComposer(
            $db: $db,
            $table: $db.classKeywords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> courseProfilesRefs<T extends Object>(
    Expression<T> Function($$CourseProfilesTableAnnotationComposer a) f,
  ) {
    final $$CourseProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.courseProfiles,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CourseProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.courseProfiles,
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
            bool mediaLinksRefs,
            bool slotOverridesRefs,
            bool sessionExceptionsRefs,
            bool classKeywordsRefs,
            bool courseProfilesRefs,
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
                mediaLinksRefs = false,
                slotOverridesRefs = false,
                sessionExceptionsRefs = false,
                classKeywordsRefs = false,
                courseProfilesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionsRefs) db.sessions,
                    if (deadlinesRefs) db.deadlines,
                    if (mediaLinksRefs) db.mediaLinks,
                    if (slotOverridesRefs) db.slotOverrides,
                    if (sessionExceptionsRefs) db.sessionExceptions,
                    if (classKeywordsRefs) db.classKeywords,
                    if (courseProfilesRefs) db.courseProfiles,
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
                      if (mediaLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          ClassSection,
                          $ClassSectionsTable,
                          MediaLink,
                          $MediaLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClassSectionsTableReferences
                              ._mediaLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClassSectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).mediaLinksRefs,
                          currentColumn: 'class_id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                      if (slotOverridesRefs)
                        await $_getPrefetchedDataByColumns<
                          ClassSection,
                          $ClassSectionsTable,
                          SlotOverride,
                          $SlotOverridesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClassSectionsTableReferences
                              ._slotOverridesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClassSectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).slotOverridesRefs,
                          currentColumn: 'class_id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                      if (sessionExceptionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ClassSection,
                          $ClassSectionsTable,
                          SessionException,
                          $SessionExceptionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClassSectionsTableReferences
                              ._sessionExceptionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClassSectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionExceptionsRefs,
                          currentColumn: 'class_id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                      if (classKeywordsRefs)
                        await $_getPrefetchedDataByColumns<
                          ClassSection,
                          $ClassSectionsTable,
                          ClassKeyword,
                          $ClassKeywordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClassSectionsTableReferences
                              ._classKeywordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClassSectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).classKeywordsRefs,
                          currentColumn: 'class_id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                      if (courseProfilesRefs)
                        await $_getPrefetchedDataByColumns<
                          ClassSection,
                          $ClassSectionsTable,
                          CourseProfile,
                          $CourseProfilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClassSectionsTableReferences
                              ._courseProfilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClassSectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).courseProfilesRefs,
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
        bool mediaLinksRefs,
        bool slotOverridesRefs,
        bool sessionExceptionsRefs,
        bool classKeywordsRefs,
        bool courseProfilesRefs,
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
  Value<PeriodScope> scope,
  Value<String?> origin,
});
typedef $$PeriodsTableUpdateCompanionBuilder = PeriodsCompanion Function({
  Value<int> id,
  Value<int> semesterId,
  Value<PeriodKind> kind,
  Value<String> name,
  Value<DateTime> startDate,
  Value<DateTime> endDate,
  Value<PeriodScope> scope,
  Value<String?> origin,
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

  ColumnWithTypeConverterFilters<PeriodScope, PeriodScope, String> get scope =>
      $composableBuilder(
        column: $table.scope,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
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

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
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

  GeneratedColumnWithTypeConverter<PeriodScope, String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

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
                Value<PeriodScope> scope = const Value.absent(),
                Value<String?> origin = const Value.absent(),
              }) => PeriodsCompanion(
                id: id,
                semesterId: semesterId,
                kind: kind,
                name: name,
                startDate: startDate,
                endDate: endDate,
                scope: scope,
                origin: origin,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int semesterId,
                required PeriodKind kind,
                required String name,
                required DateTime startDate,
                required DateTime endDate,
                Value<PeriodScope> scope = const Value.absent(),
                Value<String?> origin = const Value.absent(),
              }) => PeriodsCompanion.insert(
                id: id,
                semesterId: semesterId,
                kind: kind,
                name: name,
                startDate: startDate,
                endDate: endDate,
                scope: scope,
                origin: origin,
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
  Value<DateTime?> modifiedAt,
  Value<int> pipelineVersion,
  Value<String?> assignDebug,
  Value<List<String>> tags,
  Value<String?> visualType,
  Value<double?> visualConf,
  Value<double?> ocrConf,
  Value<String?> duplicateOf,
  Value<String?> secondSuggestedClassId,
  Value<String?> portion,
  Value<String?> ocrBlocks,
  Value<String?> labels,
  Value<double?> faceRatio,
  Value<String?> textNorm,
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
  Value<DateTime?> modifiedAt,
  Value<int> pipelineVersion,
  Value<String?> assignDebug,
  Value<List<String>> tags,
  Value<String?> visualType,
  Value<double?> visualConf,
  Value<double?> ocrConf,
  Value<String?> duplicateOf,
  Value<String?> secondSuggestedClassId,
  Value<String?> portion,
  Value<String?> ocrBlocks,
  Value<String?> labels,
  Value<double?> faceRatio,
  Value<String?> textNorm,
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

  static $MediaItemsTable _duplicateOfTable(_$AppDatabase db) => db.mediaItems
      .createAlias('media_items__duplicate_of__media_items__asset_id');

  $$MediaItemsTableProcessedTableManager? get duplicateOf {
    final $_column = $_itemColumn<String>('duplicate_of');
    if ($_column == null) return null;
    final manager = $$MediaItemsTableTableManager(
      $_db,
      $_db.mediaItems,
    ).filter((f) => f.assetId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_duplicateOfTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ClassSectionsTable _secondSuggestedClassIdTable(_$AppDatabase db) =>
      db.classSections.createAlias(
        'media_items__second_suggested_class_id__class_sections__class_id',
      );

  $$ClassSectionsTableProcessedTableManager? get secondSuggestedClassId {
    final $_column = $_itemColumn<String>('second_suggested_class_id');
    if ($_column == null) return null;
    final manager = $$ClassSectionsTableTableManager(
      $_db,
      $_db.classSections,
    ).filter((f) => f.classId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _secondSuggestedClassIdTable($_db),
    );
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

  static MultiTypedResultKey<$DeadlineMediaTable, List<DeadlineMediaData>>
  _deadlineMediaRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.deadlineMedia,
    aliasName: 'media_items__asset_id__deadline_media__asset_id',
  );

  $$DeadlineMediaTableProcessedTableManager get deadlineMediaRefs {
    final manager = $$DeadlineMediaTableTableManager($_db, $_db.deadlineMedia)
        .filter(
          (f) => f.assetId.assetId.sqlEquals($_itemColumn<String>('asset_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_deadlineMediaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DismissedSuggestionsTable,
    List<DismissedSuggestion>
  >
  _dismissedSuggestionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.dismissedSuggestions,
        aliasName: 'media_items__asset_id__dismissed_suggestions__asset_id',
      );

  $$DismissedSuggestionsTableProcessedTableManager
  get dismissedSuggestionsRefs {
    final manager =
        $$DismissedSuggestionsTableTableManager(
          $_db,
          $_db.dismissedSuggestions,
        ).filter(
          (f) => f.assetId.assetId.sqlEquals($_itemColumn<String>('asset_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _dismissedSuggestionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MediaLinksTable, List<MediaLink>>
  _mediaLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mediaLinks,
    aliasName: 'media_items__asset_id__media_links__asset_id',
  );

  $$MediaLinksTableProcessedTableManager get mediaLinksRefs {
    final manager = $$MediaLinksTableTableManager($_db, $_db.mediaLinks).filter(
      (f) => f.assetId.assetId.sqlEquals($_itemColumn<String>('asset_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_mediaLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PhotoEvidenceTable, List<PhotoEvidenceRow>>
  _photoEvidenceRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.photoEvidence,
    aliasName: 'media_items__asset_id__photo_evidence__asset_id',
  );

  $$PhotoEvidenceTableProcessedTableManager get photoEvidenceRefs {
    final manager = $$PhotoEvidenceTableTableManager($_db, $_db.photoEvidence)
        .filter(
          (f) => f.assetId.assetId.sqlEquals($_itemColumn<String>('asset_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_photoEvidenceRefsTable($_db));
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

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pipelineVersion => $composableBuilder(
    column: $table.pipelineVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assignDebug => $composableBuilder(
    column: $table.assignDebug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get tags =>
      $composableBuilder(
        column: $table.tags,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get visualType => $composableBuilder(
    column: $table.visualType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get visualConf => $composableBuilder(
    column: $table.visualConf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ocrConf => $composableBuilder(
    column: $table.ocrConf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get portion => $composableBuilder(
    column: $table.portion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ocrBlocks => $composableBuilder(
    column: $table.ocrBlocks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labels => $composableBuilder(
    column: $table.labels,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get faceRatio => $composableBuilder(
    column: $table.faceRatio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textNorm => $composableBuilder(
    column: $table.textNorm,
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

  $$MediaItemsTableFilterComposer get duplicateOf {
    final $$MediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.duplicateOf,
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

  $$ClassSectionsTableFilterComposer get secondSuggestedClassId {
    final $$ClassSectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.secondSuggestedClassId,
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

  Expression<bool> deadlineMediaRefs(
    Expression<bool> Function($$DeadlineMediaTableFilterComposer f) f,
  ) {
    final $$DeadlineMediaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.deadlineMedia,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlineMediaTableFilterComposer(
            $db: $db,
            $table: $db.deadlineMedia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dismissedSuggestionsRefs(
    Expression<bool> Function($$DismissedSuggestionsTableFilterComposer f) f,
  ) {
    final $$DismissedSuggestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.dismissedSuggestions,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DismissedSuggestionsTableFilterComposer(
            $db: $db,
            $table: $db.dismissedSuggestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mediaLinksRefs(
    Expression<bool> Function($$MediaLinksTableFilterComposer f) f,
  ) {
    final $$MediaLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.mediaLinks,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaLinksTableFilterComposer(
            $db: $db,
            $table: $db.mediaLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> photoEvidenceRefs(
    Expression<bool> Function($$PhotoEvidenceTableFilterComposer f) f,
  ) {
    final $$PhotoEvidenceTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.photoEvidence,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotoEvidenceTableFilterComposer(
            $db: $db,
            $table: $db.photoEvidence,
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

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pipelineVersion => $composableBuilder(
    column: $table.pipelineVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assignDebug => $composableBuilder(
    column: $table.assignDebug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visualType => $composableBuilder(
    column: $table.visualType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get visualConf => $composableBuilder(
    column: $table.visualConf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ocrConf => $composableBuilder(
    column: $table.ocrConf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get portion => $composableBuilder(
    column: $table.portion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ocrBlocks => $composableBuilder(
    column: $table.ocrBlocks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labels => $composableBuilder(
    column: $table.labels,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get faceRatio => $composableBuilder(
    column: $table.faceRatio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textNorm => $composableBuilder(
    column: $table.textNorm,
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

  $$MediaItemsTableOrderingComposer get duplicateOf {
    final $$MediaItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.duplicateOf,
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

  $$ClassSectionsTableOrderingComposer get secondSuggestedClassId {
    final $$ClassSectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.secondSuggestedClassId,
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

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pipelineVersion => $composableBuilder(
    column: $table.pipelineVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get assignDebug => $composableBuilder(
    column: $table.assignDebug,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<String>, String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get visualType => $composableBuilder(
    column: $table.visualType,
    builder: (column) => column,
  );

  GeneratedColumn<double> get visualConf => $composableBuilder(
    column: $table.visualConf,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ocrConf =>
      $composableBuilder(column: $table.ocrConf, builder: (column) => column);

  GeneratedColumn<String> get portion =>
      $composableBuilder(column: $table.portion, builder: (column) => column);

  GeneratedColumn<String> get ocrBlocks =>
      $composableBuilder(column: $table.ocrBlocks, builder: (column) => column);

  GeneratedColumn<String> get labels =>
      $composableBuilder(column: $table.labels, builder: (column) => column);

  GeneratedColumn<double> get faceRatio =>
      $composableBuilder(column: $table.faceRatio, builder: (column) => column);

  GeneratedColumn<String> get textNorm =>
      $composableBuilder(column: $table.textNorm, builder: (column) => column);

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

  $$MediaItemsTableAnnotationComposer get duplicateOf {
    final $$MediaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.duplicateOf,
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

  $$ClassSectionsTableAnnotationComposer get secondSuggestedClassId {
    final $$ClassSectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.secondSuggestedClassId,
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

  Expression<T> deadlineMediaRefs<T extends Object>(
    Expression<T> Function($$DeadlineMediaTableAnnotationComposer a) f,
  ) {
    final $$DeadlineMediaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.deadlineMedia,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlineMediaTableAnnotationComposer(
            $db: $db,
            $table: $db.deadlineMedia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dismissedSuggestionsRefs<T extends Object>(
    Expression<T> Function($$DismissedSuggestionsTableAnnotationComposer a) f,
  ) {
    final $$DismissedSuggestionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.assetId,
          referencedTable: $db.dismissedSuggestions,
          getReferencedColumn: (t) => t.assetId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DismissedSuggestionsTableAnnotationComposer(
                $db: $db,
                $table: $db.dismissedSuggestions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> mediaLinksRefs<T extends Object>(
    Expression<T> Function($$MediaLinksTableAnnotationComposer a) f,
  ) {
    final $$MediaLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.mediaLinks,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> photoEvidenceRefs<T extends Object>(
    Expression<T> Function($$PhotoEvidenceTableAnnotationComposer a) f,
  ) {
    final $$PhotoEvidenceTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.photoEvidence,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotoEvidenceTableAnnotationComposer(
            $db: $db,
            $table: $db.photoEvidence,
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
            bool duplicateOf,
            bool secondSuggestedClassId,
            bool deadlinesRefs,
            bool deadlineMediaRefs,
            bool dismissedSuggestionsRefs,
            bool mediaLinksRefs,
            bool photoEvidenceRefs,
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
                Value<DateTime?> modifiedAt = const Value.absent(),
                Value<int> pipelineVersion = const Value.absent(),
                Value<String?> assignDebug = const Value.absent(),
                Value<List<String>> tags = const Value.absent(),
                Value<String?> visualType = const Value.absent(),
                Value<double?> visualConf = const Value.absent(),
                Value<double?> ocrConf = const Value.absent(),
                Value<String?> duplicateOf = const Value.absent(),
                Value<String?> secondSuggestedClassId = const Value.absent(),
                Value<String?> portion = const Value.absent(),
                Value<String?> ocrBlocks = const Value.absent(),
                Value<String?> labels = const Value.absent(),
                Value<double?> faceRatio = const Value.absent(),
                Value<String?> textNorm = const Value.absent(),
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
                modifiedAt: modifiedAt,
                pipelineVersion: pipelineVersion,
                assignDebug: assignDebug,
                tags: tags,
                visualType: visualType,
                visualConf: visualConf,
                ocrConf: ocrConf,
                duplicateOf: duplicateOf,
                secondSuggestedClassId: secondSuggestedClassId,
                portion: portion,
                ocrBlocks: ocrBlocks,
                labels: labels,
                faceRatio: faceRatio,
                textNorm: textNorm,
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
                Value<DateTime?> modifiedAt = const Value.absent(),
                Value<int> pipelineVersion = const Value.absent(),
                Value<String?> assignDebug = const Value.absent(),
                Value<List<String>> tags = const Value.absent(),
                Value<String?> visualType = const Value.absent(),
                Value<double?> visualConf = const Value.absent(),
                Value<double?> ocrConf = const Value.absent(),
                Value<String?> duplicateOf = const Value.absent(),
                Value<String?> secondSuggestedClassId = const Value.absent(),
                Value<String?> portion = const Value.absent(),
                Value<String?> ocrBlocks = const Value.absent(),
                Value<String?> labels = const Value.absent(),
                Value<double?> faceRatio = const Value.absent(),
                Value<String?> textNorm = const Value.absent(),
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
                modifiedAt: modifiedAt,
                pipelineVersion: pipelineVersion,
                assignDebug: assignDebug,
                tags: tags,
                visualType: visualType,
                visualConf: visualConf,
                ocrConf: ocrConf,
                duplicateOf: duplicateOf,
                secondSuggestedClassId: secondSuggestedClassId,
                portion: portion,
                ocrBlocks: ocrBlocks,
                labels: labels,
                faceRatio: faceRatio,
                textNorm: textNorm,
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
                duplicateOf = false,
                secondSuggestedClassId = false,
                deadlinesRefs = false,
                deadlineMediaRefs = false,
                dismissedSuggestionsRefs = false,
                mediaLinksRefs = false,
                photoEvidenceRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (deadlinesRefs) db.deadlines,
                    if (deadlineMediaRefs) db.deadlineMedia,
                    if (dismissedSuggestionsRefs) db.dismissedSuggestions,
                    if (mediaLinksRefs) db.mediaLinks,
                    if (photoEvidenceRefs) db.photoEvidence,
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
                        if (duplicateOf) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.duplicateOf,
                            referencedTable: $$MediaItemsTableReferences
                                ._duplicateOfTable(db),
                            referencedColumn: $$MediaItemsTableReferences
                                ._duplicateOfTable(db)
                                .assetId,
                          ) as T;
                        }
                        if (secondSuggestedClassId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.secondSuggestedClassId,
                            referencedTable: $$MediaItemsTableReferences
                                ._secondSuggestedClassIdTable(db),
                            referencedColumn: $$MediaItemsTableReferences
                                ._secondSuggestedClassIdTable(db)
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
                      if (deadlineMediaRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaItem,
                          $MediaItemsTable,
                          DeadlineMediaData,
                          $DeadlineMediaTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaItemsTableReferences
                              ._deadlineMediaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).deadlineMediaRefs,
                          currentColumn: 'asset_id',
                          referencedColumn: 'asset_id',
                          typedResults: items,
                        ),
                      if (dismissedSuggestionsRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaItem,
                          $MediaItemsTable,
                          DismissedSuggestion,
                          $DismissedSuggestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaItemsTableReferences
                              ._dismissedSuggestionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).dismissedSuggestionsRefs,
                          currentColumn: 'asset_id',
                          referencedColumn: 'asset_id',
                          typedResults: items,
                        ),
                      if (mediaLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaItem,
                          $MediaItemsTable,
                          MediaLink,
                          $MediaLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaItemsTableReferences
                              ._mediaLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).mediaLinksRefs,
                          currentColumn: 'asset_id',
                          referencedColumn: 'asset_id',
                          typedResults: items,
                        ),
                      if (photoEvidenceRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaItem,
                          $MediaItemsTable,
                          PhotoEvidenceRow,
                          $PhotoEvidenceTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaItemsTableReferences
                              ._photoEvidenceRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).photoEvidenceRefs,
                          currentColumn: 'asset_id',
                          referencedColumn: 'asset_id',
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
        bool duplicateOf,
        bool secondSuggestedClassId,
        bool deadlinesRefs,
        bool deadlineMediaRefs,
        bool dismissedSuggestionsRefs,
        bool mediaLinksRefs,
        bool photoEvidenceRefs,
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
  Value<bool> allDay,
  Value<DateTime?> updatedAt,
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
  Value<bool> allDay,
  Value<DateTime?> updatedAt,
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

  static MultiTypedResultKey<$DeadlineMediaTable, List<DeadlineMediaData>>
  _deadlineMediaRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.deadlineMedia,
    aliasName: 'deadlines__id__deadline_media__deadline_id',
  );

  $$DeadlineMediaTableProcessedTableManager get deadlineMediaRefs {
    final manager = $$DeadlineMediaTableTableManager(
      $_db,
      $_db.deadlineMedia,
    ).filter((f) => f.deadlineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_deadlineMediaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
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

  ColumnFilters<bool> get allDay => $composableBuilder(
    column: $table.allDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  Expression<bool> deadlineMediaRefs(
    Expression<bool> Function($$DeadlineMediaTableFilterComposer f) f,
  ) {
    final $$DeadlineMediaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deadlineMedia,
      getReferencedColumn: (t) => t.deadlineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlineMediaTableFilterComposer(
            $db: $db,
            $table: $db.deadlineMedia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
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

  ColumnOrderings<bool> get allDay => $composableBuilder(
    column: $table.allDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  GeneratedColumn<bool> get allDay =>
      $composableBuilder(column: $table.allDay, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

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

  Expression<T> deadlineMediaRefs<T extends Object>(
    Expression<T> Function($$DeadlineMediaTableAnnotationComposer a) f,
  ) {
    final $$DeadlineMediaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deadlineMedia,
      getReferencedColumn: (t) => t.deadlineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlineMediaTableAnnotationComposer(
            $db: $db,
            $table: $db.deadlineMedia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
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
          PrefetchHooks Function({
            bool classId,
            bool sourceMediaId,
            bool deadlineMediaRefs,
          })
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
                Value<bool> allDay = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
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
                allDay: allDay,
                updatedAt: updatedAt,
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
                Value<bool> allDay = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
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
                allDay: allDay,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeadlinesTable, Deadline>(table),
                  $$DeadlinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                classId = false,
                sourceMediaId = false,
                deadlineMediaRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (deadlineMediaRefs) db.deadlineMedia,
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
                    return [
                      if (deadlineMediaRefs)
                        await $_getPrefetchedDataByColumns<
                          Deadline,
                          $DeadlinesTable,
                          DeadlineMediaData,
                          $DeadlineMediaTable
                        >(
                          currentTable: table,
                          referencedTable: $$DeadlinesTableReferences
                              ._deadlineMediaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DeadlinesTableReferences(
                                db,
                                table,
                                p0,
                              ).deadlineMediaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deadline_id',
                          typedResults: items,
                        ),
                    ];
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
      PrefetchHooks Function({
        bool classId,
        bool sourceMediaId,
        bool deadlineMediaRefs,
      })
    >;
typedef $$DeadlineMediaTableCreateCompanionBuilder =
    DeadlineMediaCompanion Function({
      required int deadlineId,
      required String assetId,
      Value<int> rowid,
    });
typedef $$DeadlineMediaTableUpdateCompanionBuilder =
    DeadlineMediaCompanion Function({
      Value<int> deadlineId,
      Value<String> assetId,
      Value<int> rowid,
    });

final class $$DeadlineMediaTableReferences
    extends
        BaseReferences<_$AppDatabase, $DeadlineMediaTable, DeadlineMediaData> {
  $$DeadlineMediaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DeadlinesTable _deadlineIdTable(_$AppDatabase db) =>
      db.deadlines.createAlias('deadline_media__deadline_id__deadlines__id');

  $$DeadlinesTableProcessedTableManager get deadlineId {
    final $_column = $_itemColumn<int>('deadline_id')!;

    final manager = $$DeadlinesTableTableManager(
      $_db,
      $_db.deadlines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deadlineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MediaItemsTable _assetIdTable(_$AppDatabase db) => db.mediaItems
      .createAlias('deadline_media__asset_id__media_items__asset_id');

  $$MediaItemsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<String>('asset_id')!;

    final manager = $$MediaItemsTableTableManager(
      $_db,
      $_db.mediaItems,
    ).filter((f) => f.assetId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DeadlineMediaTableFilterComposer
    extends Composer<_$AppDatabase, $DeadlineMediaTable> {
  $$DeadlineMediaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$DeadlinesTableFilterComposer get deadlineId {
    final $$DeadlinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deadlineId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }

  $$MediaItemsTableFilterComposer get assetId {
    final $$MediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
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

class $$DeadlineMediaTableOrderingComposer
    extends Composer<_$AppDatabase, $DeadlineMediaTable> {
  $$DeadlineMediaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$DeadlinesTableOrderingComposer get deadlineId {
    final $$DeadlinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deadlineId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableOrderingComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaItemsTableOrderingComposer get assetId {
    final $$MediaItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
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

class $$DeadlineMediaTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeadlineMediaTable> {
  $$DeadlineMediaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$DeadlinesTableAnnotationComposer get deadlineId {
    final $$DeadlinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deadlineId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }

  $$MediaItemsTableAnnotationComposer get assetId {
    final $$MediaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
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

class $$DeadlineMediaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeadlineMediaTable,
          DeadlineMediaData,
          $$DeadlineMediaTableFilterComposer,
          $$DeadlineMediaTableOrderingComposer,
          $$DeadlineMediaTableAnnotationComposer,
          $$DeadlineMediaTableCreateCompanionBuilder,
          $$DeadlineMediaTableUpdateCompanionBuilder,
          (DeadlineMediaData, $$DeadlineMediaTableReferences),
          DeadlineMediaData,
          PrefetchHooks Function({bool deadlineId, bool assetId})
        > {
  $$DeadlineMediaTableTableManager(_$AppDatabase db, $DeadlineMediaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeadlineMediaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeadlineMediaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeadlineMediaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> deadlineId = const Value.absent(),
                Value<String> assetId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeadlineMediaCompanion(
                deadlineId: deadlineId,
                assetId: assetId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int deadlineId,
                required String assetId,
                Value<int> rowid = const Value.absent(),
              }) => DeadlineMediaCompanion.insert(
                deadlineId: deadlineId,
                assetId: assetId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeadlineMediaTable, DeadlineMediaData>(table),
                  $$DeadlineMediaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({deadlineId = false, assetId = false}) {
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
                    if (deadlineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.deadlineId,
                        referencedTable: $$DeadlineMediaTableReferences
                            ._deadlineIdTable(db),
                        referencedColumn: $$DeadlineMediaTableReferences
                            ._deadlineIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (assetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.assetId,
                        referencedTable: $$DeadlineMediaTableReferences
                            ._assetIdTable(db),
                        referencedColumn: $$DeadlineMediaTableReferences
                            ._assetIdTable(db)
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

typedef $$DeadlineMediaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeadlineMediaTable,
      DeadlineMediaData,
      $$DeadlineMediaTableFilterComposer,
      $$DeadlineMediaTableOrderingComposer,
      $$DeadlineMediaTableAnnotationComposer,
      $$DeadlineMediaTableCreateCompanionBuilder,
      $$DeadlineMediaTableUpdateCompanionBuilder,
      (DeadlineMediaData, $$DeadlineMediaTableReferences),
      DeadlineMediaData,
      PrefetchHooks Function({bool deadlineId, bool assetId})
    >;
typedef $$DismissedSuggestionsTableCreateCompanionBuilder =
    DismissedSuggestionsCompanion Function({
      required String assetId,
      required String date,
      required String kind,
      Value<int> rowid,
    });
typedef $$DismissedSuggestionsTableUpdateCompanionBuilder =
    DismissedSuggestionsCompanion Function({
      Value<String> assetId,
      Value<String> date,
      Value<String> kind,
      Value<int> rowid,
    });

final class $$DismissedSuggestionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DismissedSuggestionsTable,
          DismissedSuggestion
        > {
  $$DismissedSuggestionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MediaItemsTable _assetIdTable(_$AppDatabase db) => db.mediaItems
      .createAlias('dismissed_suggestions__asset_id__media_items__asset_id');

  $$MediaItemsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<String>('asset_id')!;

    final manager = $$MediaItemsTableTableManager(
      $_db,
      $_db.mediaItems,
    ).filter((f) => f.assetId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DismissedSuggestionsTableFilterComposer
    extends Composer<_$AppDatabase, $DismissedSuggestionsTable> {
  $$DismissedSuggestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaItemsTableFilterComposer get assetId {
    final $$MediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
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

class $$DismissedSuggestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DismissedSuggestionsTable> {
  $$DismissedSuggestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaItemsTableOrderingComposer get assetId {
    final $$MediaItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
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

class $$DismissedSuggestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DismissedSuggestionsTable> {
  $$DismissedSuggestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  $$MediaItemsTableAnnotationComposer get assetId {
    final $$MediaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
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

class $$DismissedSuggestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DismissedSuggestionsTable,
          DismissedSuggestion,
          $$DismissedSuggestionsTableFilterComposer,
          $$DismissedSuggestionsTableOrderingComposer,
          $$DismissedSuggestionsTableAnnotationComposer,
          $$DismissedSuggestionsTableCreateCompanionBuilder,
          $$DismissedSuggestionsTableUpdateCompanionBuilder,
          (DismissedSuggestion, $$DismissedSuggestionsTableReferences),
          DismissedSuggestion,
          PrefetchHooks Function({bool assetId})
        > {
  $$DismissedSuggestionsTableTableManager(
    _$AppDatabase db,
    $DismissedSuggestionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DismissedSuggestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DismissedSuggestionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DismissedSuggestionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> assetId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DismissedSuggestionsCompanion(
                assetId: assetId,
                date: date,
                kind: kind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String assetId,
                required String date,
                required String kind,
                Value<int> rowid = const Value.absent(),
              }) => DismissedSuggestionsCompanion.insert(
                assetId: assetId,
                date: date,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DismissedSuggestionsTable, DismissedSuggestion>(
                    table,
                  ),
                  $$DismissedSuggestionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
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
                    if (assetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.assetId,
                        referencedTable: $$DismissedSuggestionsTableReferences
                            ._assetIdTable(db),
                        referencedColumn: $$DismissedSuggestionsTableReferences
                            ._assetIdTable(db)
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

typedef $$DismissedSuggestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DismissedSuggestionsTable,
      DismissedSuggestion,
      $$DismissedSuggestionsTableFilterComposer,
      $$DismissedSuggestionsTableOrderingComposer,
      $$DismissedSuggestionsTableAnnotationComposer,
      $$DismissedSuggestionsTableCreateCompanionBuilder,
      $$DismissedSuggestionsTableUpdateCompanionBuilder,
      (DismissedSuggestion, $$DismissedSuggestionsTableReferences),
      DismissedSuggestion,
      PrefetchHooks Function({bool assetId})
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
      Value<String?> signalsJson,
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
      Value<String?> signalsJson,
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

  ColumnFilters<String> get signalsJson => $composableBuilder(
    column: $table.signalsJson,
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

  ColumnOrderings<String> get signalsJson => $composableBuilder(
    column: $table.signalsJson,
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

  GeneratedColumn<String> get signalsJson => $composableBuilder(
    column: $table.signalsJson,
    builder: (column) => column,
  );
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
                Value<String?> signalsJson = const Value.absent(),
              }) => AssignmentEventsCompanion(
                id: id,
                assetId: assetId,
                fromClassId: fromClassId,
                toClassId: toClassId,
                source: source,
                confidence: confidence,
                at: at,
                signalsJson: signalsJson,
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
                Value<String?> signalsJson = const Value.absent(),
              }) => AssignmentEventsCompanion.insert(
                id: id,
                assetId: assetId,
                fromClassId: fromClassId,
                toClassId: toClassId,
                source: source,
                confidence: confidence,
                at: at,
                signalsJson: signalsJson,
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
typedef $$MediaLinksTableCreateCompanionBuilder = MediaLinksCompanion Function({
  required String assetId,
  required String classId,
  Value<int> rowid,
});
typedef $$MediaLinksTableUpdateCompanionBuilder = MediaLinksCompanion Function({
  Value<String> assetId,
  Value<String> classId,
  Value<int> rowid,
});

final class $$MediaLinksTableReferences
    extends BaseReferences<_$AppDatabase, $MediaLinksTable, MediaLink> {
  $$MediaLinksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MediaItemsTable _assetIdTable(_$AppDatabase db) =>
      db.mediaItems.createAlias('media_links__asset_id__media_items__asset_id');

  $$MediaItemsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<String>('asset_id')!;

    final manager = $$MediaItemsTableTableManager(
      $_db,
      $_db.mediaItems,
    ).filter((f) => f.assetId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ClassSectionsTable _classIdTable(_$AppDatabase db) => db.classSections
      .createAlias('media_links__class_id__class_sections__class_id');

  $$ClassSectionsTableProcessedTableManager get classId {
    final $_column = $_itemColumn<String>('class_id')!;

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

class $$MediaLinksTableFilterComposer
    extends Composer<_$AppDatabase, $MediaLinksTable> {
  $$MediaLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MediaItemsTableFilterComposer get assetId {
    final $$MediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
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

class $$MediaLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaLinksTable> {
  $$MediaLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MediaItemsTableOrderingComposer get assetId {
    final $$MediaItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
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

class $$MediaLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaLinksTable> {
  $$MediaLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MediaItemsTableAnnotationComposer get assetId {
    final $$MediaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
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

class $$MediaLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaLinksTable,
          MediaLink,
          $$MediaLinksTableFilterComposer,
          $$MediaLinksTableOrderingComposer,
          $$MediaLinksTableAnnotationComposer,
          $$MediaLinksTableCreateCompanionBuilder,
          $$MediaLinksTableUpdateCompanionBuilder,
          (MediaLink, $$MediaLinksTableReferences),
          MediaLink,
          PrefetchHooks Function({bool assetId, bool classId})
        > {
  $$MediaLinksTableTableManager(_$AppDatabase db, $MediaLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> assetId = const Value.absent(),
                Value<String> classId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaLinksCompanion(
                assetId: assetId,
                classId: classId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String assetId,
                required String classId,
                Value<int> rowid = const Value.absent(),
              }) => MediaLinksCompanion.insert(
                assetId: assetId,
                classId: classId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaLinksTable, MediaLink>(table),
                  $$MediaLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false, classId = false}) {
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
                    if (assetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.assetId,
                        referencedTable: $$MediaLinksTableReferences
                            ._assetIdTable(db),
                        referencedColumn: $$MediaLinksTableReferences
                            ._assetIdTable(db)
                            .assetId,
                      ) as T;
                    }
                    if (classId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.classId,
                        referencedTable: $$MediaLinksTableReferences
                            ._classIdTable(db),
                        referencedColumn: $$MediaLinksTableReferences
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

typedef $$MediaLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaLinksTable,
      MediaLink,
      $$MediaLinksTableFilterComposer,
      $$MediaLinksTableOrderingComposer,
      $$MediaLinksTableAnnotationComposer,
      $$MediaLinksTableCreateCompanionBuilder,
      $$MediaLinksTableUpdateCompanionBuilder,
      (MediaLink, $$MediaLinksTableReferences),
      MediaLink,
      PrefetchHooks Function({bool assetId, bool classId})
    >;
typedef $$SlotOverridesTableCreateCompanionBuilder =
    SlotOverridesCompanion Function({
      required int semesterId,
      required int weekday,
      required int startMin,
      required String classId,
      Value<int> rowid,
    });
typedef $$SlotOverridesTableUpdateCompanionBuilder =
    SlotOverridesCompanion Function({
      Value<int> semesterId,
      Value<int> weekday,
      Value<int> startMin,
      Value<String> classId,
      Value<int> rowid,
    });

final class $$SlotOverridesTableReferences
    extends BaseReferences<_$AppDatabase, $SlotOverridesTable, SlotOverride> {
  $$SlotOverridesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SemestersTable _semesterIdTable(_$AppDatabase db) =>
      db.semesters.createAlias('slot_overrides__semester_id__semesters__id');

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
      .createAlias('slot_overrides__class_id__class_sections__class_id');

  $$ClassSectionsTableProcessedTableManager get classId {
    final $_column = $_itemColumn<String>('class_id')!;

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

class $$SlotOverridesTableFilterComposer
    extends Composer<_$AppDatabase, $SlotOverridesTable> {
  $$SlotOverridesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMin => $composableBuilder(
    column: $table.startMin,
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

class $$SlotOverridesTableOrderingComposer
    extends Composer<_$AppDatabase, $SlotOverridesTable> {
  $$SlotOverridesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMin => $composableBuilder(
    column: $table.startMin,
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

class $$SlotOverridesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SlotOverridesTable> {
  $$SlotOverridesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<int> get startMin =>
      $composableBuilder(column: $table.startMin, builder: (column) => column);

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

class $$SlotOverridesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SlotOverridesTable,
          SlotOverride,
          $$SlotOverridesTableFilterComposer,
          $$SlotOverridesTableOrderingComposer,
          $$SlotOverridesTableAnnotationComposer,
          $$SlotOverridesTableCreateCompanionBuilder,
          $$SlotOverridesTableUpdateCompanionBuilder,
          (SlotOverride, $$SlotOverridesTableReferences),
          SlotOverride,
          PrefetchHooks Function({bool semesterId, bool classId})
        > {
  $$SlotOverridesTableTableManager(_$AppDatabase db, $SlotOverridesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SlotOverridesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SlotOverridesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SlotOverridesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> semesterId = const Value.absent(),
                Value<int> weekday = const Value.absent(),
                Value<int> startMin = const Value.absent(),
                Value<String> classId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SlotOverridesCompanion(
                semesterId: semesterId,
                weekday: weekday,
                startMin: startMin,
                classId: classId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int semesterId,
                required int weekday,
                required int startMin,
                required String classId,
                Value<int> rowid = const Value.absent(),
              }) => SlotOverridesCompanion.insert(
                semesterId: semesterId,
                weekday: weekday,
                startMin: startMin,
                classId: classId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SlotOverridesTable, SlotOverride>(table),
                  $$SlotOverridesTableReferences(db, table, e),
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
                        referencedTable: $$SlotOverridesTableReferences
                            ._semesterIdTable(db),
                        referencedColumn: $$SlotOverridesTableReferences
                            ._semesterIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (classId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.classId,
                        referencedTable: $$SlotOverridesTableReferences
                            ._classIdTable(db),
                        referencedColumn: $$SlotOverridesTableReferences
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

typedef $$SlotOverridesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SlotOverridesTable,
      SlotOverride,
      $$SlotOverridesTableFilterComposer,
      $$SlotOverridesTableOrderingComposer,
      $$SlotOverridesTableAnnotationComposer,
      $$SlotOverridesTableCreateCompanionBuilder,
      $$SlotOverridesTableUpdateCompanionBuilder,
      (SlotOverride, $$SlotOverridesTableReferences),
      SlotOverride,
      PrefetchHooks Function({bool semesterId, bool classId})
    >;
typedef $$SessionExceptionsTableCreateCompanionBuilder =
    SessionExceptionsCompanion Function({
      Value<int> id,
      required DateTime date,
      required String classId,
      Value<String> kind,
    });
typedef $$SessionExceptionsTableUpdateCompanionBuilder =
    SessionExceptionsCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<String> classId,
      Value<String> kind,
    });

final class $$SessionExceptionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SessionExceptionsTable,
          SessionException
        > {
  $$SessionExceptionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ClassSectionsTable _classIdTable(_$AppDatabase db) => db.classSections
      .createAlias('session_exceptions__class_id__class_sections__class_id');

  $$ClassSectionsTableProcessedTableManager get classId {
    final $_column = $_itemColumn<String>('class_id')!;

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

class $$SessionExceptionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionExceptionsTable> {
  $$SessionExceptionsTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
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
}

class $$SessionExceptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionExceptionsTable> {
  $$SessionExceptionsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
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
}

class $$SessionExceptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionExceptionsTable> {
  $$SessionExceptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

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

class $$SessionExceptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionExceptionsTable,
          SessionException,
          $$SessionExceptionsTableFilterComposer,
          $$SessionExceptionsTableOrderingComposer,
          $$SessionExceptionsTableAnnotationComposer,
          $$SessionExceptionsTableCreateCompanionBuilder,
          $$SessionExceptionsTableUpdateCompanionBuilder,
          (SessionException, $$SessionExceptionsTableReferences),
          SessionException,
          PrefetchHooks Function({bool classId})
        > {
  $$SessionExceptionsTableTableManager(
    _$AppDatabase db,
    $SessionExceptionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionExceptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionExceptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionExceptionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> classId = const Value.absent(),
                Value<String> kind = const Value.absent(),
              }) => SessionExceptionsCompanion(
                id: id,
                date: date,
                classId: classId,
                kind: kind,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime date,
                required String classId,
                Value<String> kind = const Value.absent(),
              }) => SessionExceptionsCompanion.insert(
                id: id,
                date: date,
                classId: classId,
                kind: kind,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionExceptionsTable, SessionException>(table),
                  $$SessionExceptionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({classId = false}) {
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
                        referencedTable: $$SessionExceptionsTableReferences
                            ._classIdTable(db),
                        referencedColumn: $$SessionExceptionsTableReferences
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

typedef $$SessionExceptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionExceptionsTable,
      SessionException,
      $$SessionExceptionsTableFilterComposer,
      $$SessionExceptionsTableOrderingComposer,
      $$SessionExceptionsTableAnnotationComposer,
      $$SessionExceptionsTableCreateCompanionBuilder,
      $$SessionExceptionsTableUpdateCompanionBuilder,
      (SessionException, $$SessionExceptionsTableReferences),
      SessionException,
      PrefetchHooks Function({bool classId})
    >;
typedef $$ClassKeywordsTableCreateCompanionBuilder =
    ClassKeywordsCompanion Function({
      required String classId,
      required String term,
      required double weight,
      required int nItems,
      Value<int> rowid,
    });
typedef $$ClassKeywordsTableUpdateCompanionBuilder =
    ClassKeywordsCompanion Function({
      Value<String> classId,
      Value<String> term,
      Value<double> weight,
      Value<int> nItems,
      Value<int> rowid,
    });

final class $$ClassKeywordsTableReferences
    extends BaseReferences<_$AppDatabase, $ClassKeywordsTable, ClassKeyword> {
  $$ClassKeywordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ClassSectionsTable _classIdTable(_$AppDatabase db) => db.classSections
      .createAlias('class_keywords__class_id__class_sections__class_id');

  $$ClassSectionsTableProcessedTableManager get classId {
    final $_column = $_itemColumn<String>('class_id')!;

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

class $$ClassKeywordsTableFilterComposer
    extends Composer<_$AppDatabase, $ClassKeywordsTable> {
  $$ClassKeywordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nItems => $composableBuilder(
    column: $table.nItems,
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
}

class $$ClassKeywordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClassKeywordsTable> {
  $$ClassKeywordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nItems => $composableBuilder(
    column: $table.nItems,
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
}

class $$ClassKeywordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClassKeywordsTable> {
  $$ClassKeywordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<int> get nItems =>
      $composableBuilder(column: $table.nItems, builder: (column) => column);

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

class $$ClassKeywordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClassKeywordsTable,
          ClassKeyword,
          $$ClassKeywordsTableFilterComposer,
          $$ClassKeywordsTableOrderingComposer,
          $$ClassKeywordsTableAnnotationComposer,
          $$ClassKeywordsTableCreateCompanionBuilder,
          $$ClassKeywordsTableUpdateCompanionBuilder,
          (ClassKeyword, $$ClassKeywordsTableReferences),
          ClassKeyword,
          PrefetchHooks Function({bool classId})
        > {
  $$ClassKeywordsTableTableManager(_$AppDatabase db, $ClassKeywordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClassKeywordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClassKeywordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClassKeywordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> classId = const Value.absent(),
                Value<String> term = const Value.absent(),
                Value<double> weight = const Value.absent(),
                Value<int> nItems = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClassKeywordsCompanion(
                classId: classId,
                term: term,
                weight: weight,
                nItems: nItems,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String classId,
                required String term,
                required double weight,
                required int nItems,
                Value<int> rowid = const Value.absent(),
              }) => ClassKeywordsCompanion.insert(
                classId: classId,
                term: term,
                weight: weight,
                nItems: nItems,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClassKeywordsTable, ClassKeyword>(table),
                  $$ClassKeywordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({classId = false}) {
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
                        referencedTable: $$ClassKeywordsTableReferences
                            ._classIdTable(db),
                        referencedColumn: $$ClassKeywordsTableReferences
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

typedef $$ClassKeywordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClassKeywordsTable,
      ClassKeyword,
      $$ClassKeywordsTableFilterComposer,
      $$ClassKeywordsTableOrderingComposer,
      $$ClassKeywordsTableAnnotationComposer,
      $$ClassKeywordsTableCreateCompanionBuilder,
      $$ClassKeywordsTableUpdateCompanionBuilder,
      (ClassKeyword, $$ClassKeywordsTableReferences),
      ClassKeyword,
      PrefetchHooks Function({bool classId})
    >;
typedef $$AcademicDaysTableCreateCompanionBuilder =
    AcademicDaysCompanion Function({
      required int semesterId,
      required DateTime date,
      required DayKind kind,
      Value<String?> label,
      Value<String?> examName,
      Value<int> rowid,
    });
typedef $$AcademicDaysTableUpdateCompanionBuilder =
    AcademicDaysCompanion Function({
      Value<int> semesterId,
      Value<DateTime> date,
      Value<DayKind> kind,
      Value<String?> label,
      Value<String?> examName,
      Value<int> rowid,
    });

final class $$AcademicDaysTableReferences
    extends BaseReferences<_$AppDatabase, $AcademicDaysTable, AcademicDay> {
  $$AcademicDaysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SemestersTable _semesterIdTable(_$AppDatabase db) =>
      db.semesters.createAlias('academic_days__semester_id__semesters__id');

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

class $$AcademicDaysTableFilterComposer
    extends Composer<_$AppDatabase, $AcademicDaysTable> {
  $$AcademicDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DayKind, DayKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examName => $composableBuilder(
    column: $table.examName,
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

class $$AcademicDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $AcademicDaysTable> {
  $$AcademicDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examName => $composableBuilder(
    column: $table.examName,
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

class $$AcademicDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $AcademicDaysTable> {
  $$AcademicDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DayKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get examName =>
      $composableBuilder(column: $table.examName, builder: (column) => column);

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

class $$AcademicDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AcademicDaysTable,
          AcademicDay,
          $$AcademicDaysTableFilterComposer,
          $$AcademicDaysTableOrderingComposer,
          $$AcademicDaysTableAnnotationComposer,
          $$AcademicDaysTableCreateCompanionBuilder,
          $$AcademicDaysTableUpdateCompanionBuilder,
          (AcademicDay, $$AcademicDaysTableReferences),
          AcademicDay,
          PrefetchHooks Function({bool semesterId})
        > {
  $$AcademicDaysTableTableManager(_$AppDatabase db, $AcademicDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AcademicDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AcademicDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AcademicDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> semesterId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DayKind> kind = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String?> examName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AcademicDaysCompanion(
                semesterId: semesterId,
                date: date,
                kind: kind,
                label: label,
                examName: examName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int semesterId,
                required DateTime date,
                required DayKind kind,
                Value<String?> label = const Value.absent(),
                Value<String?> examName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AcademicDaysCompanion.insert(
                semesterId: semesterId,
                date: date,
                kind: kind,
                label: label,
                examName: examName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AcademicDaysTable, AcademicDay>(table),
                  $$AcademicDaysTableReferences(db, table, e),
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
                        referencedTable: $$AcademicDaysTableReferences
                            ._semesterIdTable(db),
                        referencedColumn: $$AcademicDaysTableReferences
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

typedef $$AcademicDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AcademicDaysTable,
      AcademicDay,
      $$AcademicDaysTableFilterComposer,
      $$AcademicDaysTableOrderingComposer,
      $$AcademicDaysTableAnnotationComposer,
      $$AcademicDaysTableCreateCompanionBuilder,
      $$AcademicDaysTableUpdateCompanionBuilder,
      (AcademicDay, $$AcademicDaysTableReferences),
      AcademicDay,
      PrefetchHooks Function({bool semesterId})
    >;
typedef $$PhotoEvidenceTableCreateCompanionBuilder =
    PhotoEvidenceCompanion Function({
      required String assetId,
      Value<int?> pipelineVersion,
      Value<DateTime?> updatedAt,
      Value<String?> source,
      Value<double?> tau,
      Value<bool?> onHoliday,
      Value<double?> inSlot,
      Value<String?> slotClassId,
      Value<String?> slotCandidates,
      Value<double?> sceneAcademic,
      Value<double?> scenePersonal,
      Value<String?> visualType,
      Value<double?> blur,
      Value<double?> brightness,
      Value<int?> ocrChars,
      Value<int?> ocrLines,
      Value<double?> ocrConf,
      Value<double?> faceRatio,
      Value<double?> selfie,
      Value<int?> academicKwHits,
      Value<int?> specificTitleHits,
      Value<int?> userCodeHits,
      Value<int?> foreignCodeHits,
      Value<bool?> classIdHit,
      Value<bool?> chatCue,
      Value<bool?> memeCue,
      Value<bool?> socialCue,
      Value<bool?> registrationCue,
      Value<bool?> dayLikelyAbsent,
      Value<bool?> clusterConfirmed,
      Value<String?> sessionKey,
      Value<double?> pStudy,
      Value<String?> courseProbs,
      Value<String?> topClassId,
      Value<double?> topP,
      Value<String?> secondClassId,
      Value<String?> bucket,
      Value<String?> features,
      Value<int> rowid,
    });
typedef $$PhotoEvidenceTableUpdateCompanionBuilder =
    PhotoEvidenceCompanion Function({
      Value<String> assetId,
      Value<int?> pipelineVersion,
      Value<DateTime?> updatedAt,
      Value<String?> source,
      Value<double?> tau,
      Value<bool?> onHoliday,
      Value<double?> inSlot,
      Value<String?> slotClassId,
      Value<String?> slotCandidates,
      Value<double?> sceneAcademic,
      Value<double?> scenePersonal,
      Value<String?> visualType,
      Value<double?> blur,
      Value<double?> brightness,
      Value<int?> ocrChars,
      Value<int?> ocrLines,
      Value<double?> ocrConf,
      Value<double?> faceRatio,
      Value<double?> selfie,
      Value<int?> academicKwHits,
      Value<int?> specificTitleHits,
      Value<int?> userCodeHits,
      Value<int?> foreignCodeHits,
      Value<bool?> classIdHit,
      Value<bool?> chatCue,
      Value<bool?> memeCue,
      Value<bool?> socialCue,
      Value<bool?> registrationCue,
      Value<bool?> dayLikelyAbsent,
      Value<bool?> clusterConfirmed,
      Value<String?> sessionKey,
      Value<double?> pStudy,
      Value<String?> courseProbs,
      Value<String?> topClassId,
      Value<double?> topP,
      Value<String?> secondClassId,
      Value<String?> bucket,
      Value<String?> features,
      Value<int> rowid,
    });

final class $$PhotoEvidenceTableReferences
    extends
        BaseReferences<_$AppDatabase, $PhotoEvidenceTable, PhotoEvidenceRow> {
  $$PhotoEvidenceTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MediaItemsTable _assetIdTable(_$AppDatabase db) => db.mediaItems
      .createAlias('photo_evidence__asset_id__media_items__asset_id');

  $$MediaItemsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<String>('asset_id')!;

    final manager = $$MediaItemsTableTableManager(
      $_db,
      $_db.mediaItems,
    ).filter((f) => f.assetId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PhotoEvidenceTableFilterComposer
    extends Composer<_$AppDatabase, $PhotoEvidenceTable> {
  $$PhotoEvidenceTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get pipelineVersion => $composableBuilder(
    column: $table.pipelineVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tau => $composableBuilder(
    column: $table.tau,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onHoliday => $composableBuilder(
    column: $table.onHoliday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get inSlot => $composableBuilder(
    column: $table.inSlot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slotClassId => $composableBuilder(
    column: $table.slotClassId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slotCandidates => $composableBuilder(
    column: $table.slotCandidates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sceneAcademic => $composableBuilder(
    column: $table.sceneAcademic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scenePersonal => $composableBuilder(
    column: $table.scenePersonal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visualType => $composableBuilder(
    column: $table.visualType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get blur => $composableBuilder(
    column: $table.blur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get brightness => $composableBuilder(
    column: $table.brightness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ocrChars => $composableBuilder(
    column: $table.ocrChars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ocrLines => $composableBuilder(
    column: $table.ocrLines,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ocrConf => $composableBuilder(
    column: $table.ocrConf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get faceRatio => $composableBuilder(
    column: $table.faceRatio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get selfie => $composableBuilder(
    column: $table.selfie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get academicKwHits => $composableBuilder(
    column: $table.academicKwHits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get specificTitleHits => $composableBuilder(
    column: $table.specificTitleHits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userCodeHits => $composableBuilder(
    column: $table.userCodeHits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get foreignCodeHits => $composableBuilder(
    column: $table.foreignCodeHits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get classIdHit => $composableBuilder(
    column: $table.classIdHit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get chatCue => $composableBuilder(
    column: $table.chatCue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get memeCue => $composableBuilder(
    column: $table.memeCue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get socialCue => $composableBuilder(
    column: $table.socialCue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get registrationCue => $composableBuilder(
    column: $table.registrationCue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dayLikelyAbsent => $composableBuilder(
    column: $table.dayLikelyAbsent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get clusterConfirmed => $composableBuilder(
    column: $table.clusterConfirmed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionKey => $composableBuilder(
    column: $table.sessionKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pStudy => $composableBuilder(
    column: $table.pStudy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseProbs => $composableBuilder(
    column: $table.courseProbs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topClassId => $composableBuilder(
    column: $table.topClassId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get topP => $composableBuilder(
    column: $table.topP,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secondClassId => $composableBuilder(
    column: $table.secondClassId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bucket => $composableBuilder(
    column: $table.bucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get features => $composableBuilder(
    column: $table.features,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaItemsTableFilterComposer get assetId {
    final $$MediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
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

class $$PhotoEvidenceTableOrderingComposer
    extends Composer<_$AppDatabase, $PhotoEvidenceTable> {
  $$PhotoEvidenceTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get pipelineVersion => $composableBuilder(
    column: $table.pipelineVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tau => $composableBuilder(
    column: $table.tau,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onHoliday => $composableBuilder(
    column: $table.onHoliday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get inSlot => $composableBuilder(
    column: $table.inSlot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slotClassId => $composableBuilder(
    column: $table.slotClassId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slotCandidates => $composableBuilder(
    column: $table.slotCandidates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sceneAcademic => $composableBuilder(
    column: $table.sceneAcademic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scenePersonal => $composableBuilder(
    column: $table.scenePersonal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visualType => $composableBuilder(
    column: $table.visualType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get blur => $composableBuilder(
    column: $table.blur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get brightness => $composableBuilder(
    column: $table.brightness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ocrChars => $composableBuilder(
    column: $table.ocrChars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ocrLines => $composableBuilder(
    column: $table.ocrLines,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ocrConf => $composableBuilder(
    column: $table.ocrConf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get faceRatio => $composableBuilder(
    column: $table.faceRatio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get selfie => $composableBuilder(
    column: $table.selfie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get academicKwHits => $composableBuilder(
    column: $table.academicKwHits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get specificTitleHits => $composableBuilder(
    column: $table.specificTitleHits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userCodeHits => $composableBuilder(
    column: $table.userCodeHits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get foreignCodeHits => $composableBuilder(
    column: $table.foreignCodeHits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get classIdHit => $composableBuilder(
    column: $table.classIdHit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get chatCue => $composableBuilder(
    column: $table.chatCue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get memeCue => $composableBuilder(
    column: $table.memeCue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get socialCue => $composableBuilder(
    column: $table.socialCue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get registrationCue => $composableBuilder(
    column: $table.registrationCue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dayLikelyAbsent => $composableBuilder(
    column: $table.dayLikelyAbsent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get clusterConfirmed => $composableBuilder(
    column: $table.clusterConfirmed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionKey => $composableBuilder(
    column: $table.sessionKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pStudy => $composableBuilder(
    column: $table.pStudy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseProbs => $composableBuilder(
    column: $table.courseProbs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topClassId => $composableBuilder(
    column: $table.topClassId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get topP => $composableBuilder(
    column: $table.topP,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondClassId => $composableBuilder(
    column: $table.secondClassId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bucket => $composableBuilder(
    column: $table.bucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get features => $composableBuilder(
    column: $table.features,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaItemsTableOrderingComposer get assetId {
    final $$MediaItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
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

class $$PhotoEvidenceTableAnnotationComposer
    extends Composer<_$AppDatabase, $PhotoEvidenceTable> {
  $$PhotoEvidenceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get pipelineVersion => $composableBuilder(
    column: $table.pipelineVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<double> get tau =>
      $composableBuilder(column: $table.tau, builder: (column) => column);

  GeneratedColumn<bool> get onHoliday =>
      $composableBuilder(column: $table.onHoliday, builder: (column) => column);

  GeneratedColumn<double> get inSlot =>
      $composableBuilder(column: $table.inSlot, builder: (column) => column);

  GeneratedColumn<String> get slotClassId => $composableBuilder(
    column: $table.slotClassId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slotCandidates => $composableBuilder(
    column: $table.slotCandidates,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sceneAcademic => $composableBuilder(
    column: $table.sceneAcademic,
    builder: (column) => column,
  );

  GeneratedColumn<double> get scenePersonal => $composableBuilder(
    column: $table.scenePersonal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visualType => $composableBuilder(
    column: $table.visualType,
    builder: (column) => column,
  );

  GeneratedColumn<double> get blur =>
      $composableBuilder(column: $table.blur, builder: (column) => column);

  GeneratedColumn<double> get brightness => $composableBuilder(
    column: $table.brightness,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ocrChars =>
      $composableBuilder(column: $table.ocrChars, builder: (column) => column);

  GeneratedColumn<int> get ocrLines =>
      $composableBuilder(column: $table.ocrLines, builder: (column) => column);

  GeneratedColumn<double> get ocrConf =>
      $composableBuilder(column: $table.ocrConf, builder: (column) => column);

  GeneratedColumn<double> get faceRatio =>
      $composableBuilder(column: $table.faceRatio, builder: (column) => column);

  GeneratedColumn<double> get selfie =>
      $composableBuilder(column: $table.selfie, builder: (column) => column);

  GeneratedColumn<int> get academicKwHits => $composableBuilder(
    column: $table.academicKwHits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get specificTitleHits => $composableBuilder(
    column: $table.specificTitleHits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get userCodeHits => $composableBuilder(
    column: $table.userCodeHits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get foreignCodeHits => $composableBuilder(
    column: $table.foreignCodeHits,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get classIdHit => $composableBuilder(
    column: $table.classIdHit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get chatCue =>
      $composableBuilder(column: $table.chatCue, builder: (column) => column);

  GeneratedColumn<bool> get memeCue =>
      $composableBuilder(column: $table.memeCue, builder: (column) => column);

  GeneratedColumn<bool> get socialCue =>
      $composableBuilder(column: $table.socialCue, builder: (column) => column);

  GeneratedColumn<bool> get registrationCue => $composableBuilder(
    column: $table.registrationCue,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get dayLikelyAbsent => $composableBuilder(
    column: $table.dayLikelyAbsent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get clusterConfirmed => $composableBuilder(
    column: $table.clusterConfirmed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionKey => $composableBuilder(
    column: $table.sessionKey,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pStudy =>
      $composableBuilder(column: $table.pStudy, builder: (column) => column);

  GeneratedColumn<String> get courseProbs => $composableBuilder(
    column: $table.courseProbs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get topClassId => $composableBuilder(
    column: $table.topClassId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get topP =>
      $composableBuilder(column: $table.topP, builder: (column) => column);

  GeneratedColumn<String> get secondClassId => $composableBuilder(
    column: $table.secondClassId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bucket =>
      $composableBuilder(column: $table.bucket, builder: (column) => column);

  GeneratedColumn<String> get features =>
      $composableBuilder(column: $table.features, builder: (column) => column);

  $$MediaItemsTableAnnotationComposer get assetId {
    final $$MediaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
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

class $$PhotoEvidenceTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PhotoEvidenceTable,
          PhotoEvidenceRow,
          $$PhotoEvidenceTableFilterComposer,
          $$PhotoEvidenceTableOrderingComposer,
          $$PhotoEvidenceTableAnnotationComposer,
          $$PhotoEvidenceTableCreateCompanionBuilder,
          $$PhotoEvidenceTableUpdateCompanionBuilder,
          (PhotoEvidenceRow, $$PhotoEvidenceTableReferences),
          PhotoEvidenceRow,
          PrefetchHooks Function({bool assetId})
        > {
  $$PhotoEvidenceTableTableManager(_$AppDatabase db, $PhotoEvidenceTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhotoEvidenceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhotoEvidenceTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhotoEvidenceTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> assetId = const Value.absent(),
                Value<int?> pipelineVersion = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<double?> tau = const Value.absent(),
                Value<bool?> onHoliday = const Value.absent(),
                Value<double?> inSlot = const Value.absent(),
                Value<String?> slotClassId = const Value.absent(),
                Value<String?> slotCandidates = const Value.absent(),
                Value<double?> sceneAcademic = const Value.absent(),
                Value<double?> scenePersonal = const Value.absent(),
                Value<String?> visualType = const Value.absent(),
                Value<double?> blur = const Value.absent(),
                Value<double?> brightness = const Value.absent(),
                Value<int?> ocrChars = const Value.absent(),
                Value<int?> ocrLines = const Value.absent(),
                Value<double?> ocrConf = const Value.absent(),
                Value<double?> faceRatio = const Value.absent(),
                Value<double?> selfie = const Value.absent(),
                Value<int?> academicKwHits = const Value.absent(),
                Value<int?> specificTitleHits = const Value.absent(),
                Value<int?> userCodeHits = const Value.absent(),
                Value<int?> foreignCodeHits = const Value.absent(),
                Value<bool?> classIdHit = const Value.absent(),
                Value<bool?> chatCue = const Value.absent(),
                Value<bool?> memeCue = const Value.absent(),
                Value<bool?> socialCue = const Value.absent(),
                Value<bool?> registrationCue = const Value.absent(),
                Value<bool?> dayLikelyAbsent = const Value.absent(),
                Value<bool?> clusterConfirmed = const Value.absent(),
                Value<String?> sessionKey = const Value.absent(),
                Value<double?> pStudy = const Value.absent(),
                Value<String?> courseProbs = const Value.absent(),
                Value<String?> topClassId = const Value.absent(),
                Value<double?> topP = const Value.absent(),
                Value<String?> secondClassId = const Value.absent(),
                Value<String?> bucket = const Value.absent(),
                Value<String?> features = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhotoEvidenceCompanion(
                assetId: assetId,
                pipelineVersion: pipelineVersion,
                updatedAt: updatedAt,
                source: source,
                tau: tau,
                onHoliday: onHoliday,
                inSlot: inSlot,
                slotClassId: slotClassId,
                slotCandidates: slotCandidates,
                sceneAcademic: sceneAcademic,
                scenePersonal: scenePersonal,
                visualType: visualType,
                blur: blur,
                brightness: brightness,
                ocrChars: ocrChars,
                ocrLines: ocrLines,
                ocrConf: ocrConf,
                faceRatio: faceRatio,
                selfie: selfie,
                academicKwHits: academicKwHits,
                specificTitleHits: specificTitleHits,
                userCodeHits: userCodeHits,
                foreignCodeHits: foreignCodeHits,
                classIdHit: classIdHit,
                chatCue: chatCue,
                memeCue: memeCue,
                socialCue: socialCue,
                registrationCue: registrationCue,
                dayLikelyAbsent: dayLikelyAbsent,
                clusterConfirmed: clusterConfirmed,
                sessionKey: sessionKey,
                pStudy: pStudy,
                courseProbs: courseProbs,
                topClassId: topClassId,
                topP: topP,
                secondClassId: secondClassId,
                bucket: bucket,
                features: features,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String assetId,
                Value<int?> pipelineVersion = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<double?> tau = const Value.absent(),
                Value<bool?> onHoliday = const Value.absent(),
                Value<double?> inSlot = const Value.absent(),
                Value<String?> slotClassId = const Value.absent(),
                Value<String?> slotCandidates = const Value.absent(),
                Value<double?> sceneAcademic = const Value.absent(),
                Value<double?> scenePersonal = const Value.absent(),
                Value<String?> visualType = const Value.absent(),
                Value<double?> blur = const Value.absent(),
                Value<double?> brightness = const Value.absent(),
                Value<int?> ocrChars = const Value.absent(),
                Value<int?> ocrLines = const Value.absent(),
                Value<double?> ocrConf = const Value.absent(),
                Value<double?> faceRatio = const Value.absent(),
                Value<double?> selfie = const Value.absent(),
                Value<int?> academicKwHits = const Value.absent(),
                Value<int?> specificTitleHits = const Value.absent(),
                Value<int?> userCodeHits = const Value.absent(),
                Value<int?> foreignCodeHits = const Value.absent(),
                Value<bool?> classIdHit = const Value.absent(),
                Value<bool?> chatCue = const Value.absent(),
                Value<bool?> memeCue = const Value.absent(),
                Value<bool?> socialCue = const Value.absent(),
                Value<bool?> registrationCue = const Value.absent(),
                Value<bool?> dayLikelyAbsent = const Value.absent(),
                Value<bool?> clusterConfirmed = const Value.absent(),
                Value<String?> sessionKey = const Value.absent(),
                Value<double?> pStudy = const Value.absent(),
                Value<String?> courseProbs = const Value.absent(),
                Value<String?> topClassId = const Value.absent(),
                Value<double?> topP = const Value.absent(),
                Value<String?> secondClassId = const Value.absent(),
                Value<String?> bucket = const Value.absent(),
                Value<String?> features = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhotoEvidenceCompanion.insert(
                assetId: assetId,
                pipelineVersion: pipelineVersion,
                updatedAt: updatedAt,
                source: source,
                tau: tau,
                onHoliday: onHoliday,
                inSlot: inSlot,
                slotClassId: slotClassId,
                slotCandidates: slotCandidates,
                sceneAcademic: sceneAcademic,
                scenePersonal: scenePersonal,
                visualType: visualType,
                blur: blur,
                brightness: brightness,
                ocrChars: ocrChars,
                ocrLines: ocrLines,
                ocrConf: ocrConf,
                faceRatio: faceRatio,
                selfie: selfie,
                academicKwHits: academicKwHits,
                specificTitleHits: specificTitleHits,
                userCodeHits: userCodeHits,
                foreignCodeHits: foreignCodeHits,
                classIdHit: classIdHit,
                chatCue: chatCue,
                memeCue: memeCue,
                socialCue: socialCue,
                registrationCue: registrationCue,
                dayLikelyAbsent: dayLikelyAbsent,
                clusterConfirmed: clusterConfirmed,
                sessionKey: sessionKey,
                pStudy: pStudy,
                courseProbs: courseProbs,
                topClassId: topClassId,
                topP: topP,
                secondClassId: secondClassId,
                bucket: bucket,
                features: features,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhotoEvidenceTable, PhotoEvidenceRow>(table),
                  $$PhotoEvidenceTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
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
                    if (assetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.assetId,
                        referencedTable: $$PhotoEvidenceTableReferences
                            ._assetIdTable(db),
                        referencedColumn: $$PhotoEvidenceTableReferences
                            ._assetIdTable(db)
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

typedef $$PhotoEvidenceTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PhotoEvidenceTable,
      PhotoEvidenceRow,
      $$PhotoEvidenceTableFilterComposer,
      $$PhotoEvidenceTableOrderingComposer,
      $$PhotoEvidenceTableAnnotationComposer,
      $$PhotoEvidenceTableCreateCompanionBuilder,
      $$PhotoEvidenceTableUpdateCompanionBuilder,
      (PhotoEvidenceRow, $$PhotoEvidenceTableReferences),
      PhotoEvidenceRow,
      PrefetchHooks Function({bool assetId})
    >;
typedef $$CourseProfilesTableCreateCompanionBuilder =
    CourseProfilesCompanion Function({
      required String classId,
      required String courseCode,
      required String title,
      required String component,
      Value<String?> faculty,
      Value<String?> venue,
      Value<bool> facultyShared,
      Value<String?> syllabusRaw,
      Value<String> modules,
      Value<String> learnedTerms,
      required DateTime updatedAt,
      Value<int> version,
      Value<int> rowid,
    });
typedef $$CourseProfilesTableUpdateCompanionBuilder =
    CourseProfilesCompanion Function({
      Value<String> classId,
      Value<String> courseCode,
      Value<String> title,
      Value<String> component,
      Value<String?> faculty,
      Value<String?> venue,
      Value<bool> facultyShared,
      Value<String?> syllabusRaw,
      Value<String> modules,
      Value<String> learnedTerms,
      Value<DateTime> updatedAt,
      Value<int> version,
      Value<int> rowid,
    });

final class $$CourseProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $CourseProfilesTable, CourseProfile> {
  $$CourseProfilesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ClassSectionsTable _classIdTable(_$AppDatabase db) => db.classSections
      .createAlias('course_profiles__class_id__class_sections__class_id');

  $$ClassSectionsTableProcessedTableManager get classId {
    final $_column = $_itemColumn<String>('class_id')!;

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

class $$CourseProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $CourseProfilesTable> {
  $$CourseProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get component => $composableBuilder(
    column: $table.component,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get faculty => $composableBuilder(
    column: $table.faculty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get facultyShared => $composableBuilder(
    column: $table.facultyShared,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syllabusRaw => $composableBuilder(
    column: $table.syllabusRaw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modules => $composableBuilder(
    column: $table.modules,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get learnedTerms => $composableBuilder(
    column: $table.learnedTerms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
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
}

class $$CourseProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $CourseProfilesTable> {
  $$CourseProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get component => $composableBuilder(
    column: $table.component,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get faculty => $composableBuilder(
    column: $table.faculty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get facultyShared => $composableBuilder(
    column: $table.facultyShared,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syllabusRaw => $composableBuilder(
    column: $table.syllabusRaw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modules => $composableBuilder(
    column: $table.modules,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get learnedTerms => $composableBuilder(
    column: $table.learnedTerms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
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
}

class $$CourseProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CourseProfilesTable> {
  $$CourseProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get component =>
      $composableBuilder(column: $table.component, builder: (column) => column);

  GeneratedColumn<String> get faculty =>
      $composableBuilder(column: $table.faculty, builder: (column) => column);

  GeneratedColumn<String> get venue =>
      $composableBuilder(column: $table.venue, builder: (column) => column);

  GeneratedColumn<bool> get facultyShared => $composableBuilder(
    column: $table.facultyShared,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syllabusRaw => $composableBuilder(
    column: $table.syllabusRaw,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modules =>
      $composableBuilder(column: $table.modules, builder: (column) => column);

  GeneratedColumn<String> get learnedTerms => $composableBuilder(
    column: $table.learnedTerms,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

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

class $$CourseProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CourseProfilesTable,
          CourseProfile,
          $$CourseProfilesTableFilterComposer,
          $$CourseProfilesTableOrderingComposer,
          $$CourseProfilesTableAnnotationComposer,
          $$CourseProfilesTableCreateCompanionBuilder,
          $$CourseProfilesTableUpdateCompanionBuilder,
          (CourseProfile, $$CourseProfilesTableReferences),
          CourseProfile,
          PrefetchHooks Function({bool classId})
        > {
  $$CourseProfilesTableTableManager(
    _$AppDatabase db,
    $CourseProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CourseProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CourseProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CourseProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> classId = const Value.absent(),
                Value<String> courseCode = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> component = const Value.absent(),
                Value<String?> faculty = const Value.absent(),
                Value<String?> venue = const Value.absent(),
                Value<bool> facultyShared = const Value.absent(),
                Value<String?> syllabusRaw = const Value.absent(),
                Value<String> modules = const Value.absent(),
                Value<String> learnedTerms = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CourseProfilesCompanion(
                classId: classId,
                courseCode: courseCode,
                title: title,
                component: component,
                faculty: faculty,
                venue: venue,
                facultyShared: facultyShared,
                syllabusRaw: syllabusRaw,
                modules: modules,
                learnedTerms: learnedTerms,
                updatedAt: updatedAt,
                version: version,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String classId,
                required String courseCode,
                required String title,
                required String component,
                Value<String?> faculty = const Value.absent(),
                Value<String?> venue = const Value.absent(),
                Value<bool> facultyShared = const Value.absent(),
                Value<String?> syllabusRaw = const Value.absent(),
                Value<String> modules = const Value.absent(),
                Value<String> learnedTerms = const Value.absent(),
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CourseProfilesCompanion.insert(
                classId: classId,
                courseCode: courseCode,
                title: title,
                component: component,
                faculty: faculty,
                venue: venue,
                facultyShared: facultyShared,
                syllabusRaw: syllabusRaw,
                modules: modules,
                learnedTerms: learnedTerms,
                updatedAt: updatedAt,
                version: version,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CourseProfilesTable, CourseProfile>(table),
                  $$CourseProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({classId = false}) {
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
                        referencedTable: $$CourseProfilesTableReferences
                            ._classIdTable(db),
                        referencedColumn: $$CourseProfilesTableReferences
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

typedef $$CourseProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CourseProfilesTable,
      CourseProfile,
      $$CourseProfilesTableFilterComposer,
      $$CourseProfilesTableOrderingComposer,
      $$CourseProfilesTableAnnotationComposer,
      $$CourseProfilesTableCreateCompanionBuilder,
      $$CourseProfilesTableUpdateCompanionBuilder,
      (CourseProfile, $$CourseProfilesTableReferences),
      CourseProfile,
      PrefetchHooks Function({bool classId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $MediaFtsTableManager get mediaFts =>
      $MediaFtsTableManager(_db, _db.mediaFts);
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
  $$DeadlineMediaTableTableManager get deadlineMedia =>
      $$DeadlineMediaTableTableManager(_db, _db.deadlineMedia);
  $$DismissedSuggestionsTableTableManager get dismissedSuggestions =>
      $$DismissedSuggestionsTableTableManager(_db, _db.dismissedSuggestions);
  $$AppKvTableTableManager get appKv =>
      $$AppKvTableTableManager(_db, _db.appKv);
  $$AssignmentEventsTableTableManager get assignmentEvents =>
      $$AssignmentEventsTableTableManager(_db, _db.assignmentEvents);
  $$MediaLinksTableTableManager get mediaLinks =>
      $$MediaLinksTableTableManager(_db, _db.mediaLinks);
  $$SlotOverridesTableTableManager get slotOverrides =>
      $$SlotOverridesTableTableManager(_db, _db.slotOverrides);
  $$SessionExceptionsTableTableManager get sessionExceptions =>
      $$SessionExceptionsTableTableManager(_db, _db.sessionExceptions);
  $$ClassKeywordsTableTableManager get classKeywords =>
      $$ClassKeywordsTableTableManager(_db, _db.classKeywords);
  $$AcademicDaysTableTableManager get academicDays =>
      $$AcademicDaysTableTableManager(_db, _db.academicDays);
  $$PhotoEvidenceTableTableManager get photoEvidence =>
      $$PhotoEvidenceTableTableManager(_db, _db.photoEvidence);
  $$CourseProfilesTableTableManager get courseProfiles =>
      $$CourseProfilesTableTableManager(_db, _db.courseProfiles);
}
