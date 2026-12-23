// Shared helpers for the M3b decision tests (Winter 2026-27 fixture).

import 'package:backbench/features/ingestion/scene/scene_classifier.dart';

import 'dart:io';

import 'package:backbench/features/ingestion/content/content_analyzer.dart';
import 'package:backbench/features/ingestion/decide/class_scoring.dart';
import 'package:backbench/features/ingestion/decide/course_match.dart';
import 'package:backbench/features/ingestion/decide/keyword_profile.dart';
import 'package:backbench/features/subjects/syllabus/course_profile_store.dart';
import 'package:backbench/features/ingestion/decide/sorting_pipeline.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:backbench/features/timetable/domain/schedule.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';

import '../rules/rule_fixtures.dart';

class DecideFix {
  DecideFix._(this.classes, this.slots, this.idByCode);

  final List<ClassInfo> classes;
  final List<ClassSlot> slots;
  final Map<String, String> idByCode;

  factory DecideFix.load() {
    final r = parseVtopTimetable(
      File('test/fixtures/timetables/vtop_sample_anon.txt').readAsStringSync(),
    );
    return DecideFix._(
      [
        for (final c in r.courses)
          ClassInfo(
            classId: c.classId!,
            courseCode: c.code,
            title: c.title,
            faculty: c.faculty,
            slots: c.slots,
            venue: c.venue,
          ),
      ],
      buildClassSlots(sessions: r.sessions, courses: r.courses),
      {for (final c in r.courses) c.code: c.classId!},
    );
  }

  String id(String code) => idByCode[code]!;

  SortContext ctx({
    Map<String, KeywordProfile> profiles = const {},
    Map<String, CourseProfileData> extra = const {},
  }) => SortContext(
    classes: classes,
    slots: slots,
    profiles: {
      for (final e in profiles.entries)
        e.key: CourseProfileData(learned: learnedFrom(e.value)),
      ...extra,
    },
    now: testNow,
  );
}

ImageLabelResult lbl(String name, double conf) => ImageLabelResult(name, conf);

/// A camera photo (R-B2 folder), read (ocrText '' = no text).
SortItem cam(
  String id,
  DateTime t, {
  String text = '',
  List<ImageLabelResult> labels = const [],
  double face = 0,
  double? conf,
  bool locked = false,
  String? lockedClassId,
  bool byUser = false,
  SceneResult? clip,
}) => SortItem(
  id: id,
  takenAt: t,
  clip: clip,
  source: IngestSource.camera,
  ocrText: text,
  ocrConf: conf,
  faceRatio: face,
  labels: labels,
  width: 3000,
  height: 4000,
  locked: locked,
  lockedClassId: lockedClassId,
  lockedByUser: byUser,
);

SortItem shot(
  String id,
  DateTime t,
  String text, {
  IngestSource source = IngestSource.screenshot,
  double? conf = 0.95,
}) => SortItem(
  id: id,
  takenAt: t,
  source: source,
  ocrText: text,
  ocrConf: conf,
  width: 1080,
  height: 2400,
);
