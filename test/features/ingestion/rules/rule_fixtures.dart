// Shared helpers for the sorting-rule tests (Winter 2026-27 fixture).

import 'dart:io';

import 'package:backbench/core/time/ist.dart';
import 'package:backbench/features/ingestion/model/gallery_asset.dart';
import 'package:backbench/features/timetable/domain/schedule.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:timezone/timezone.dart' as tz;

class Fixture {
  Fixture(this.slots, this.idByCode);
  final List<ClassSlot> slots;
  final Map<String, String> idByCode;

  String id(String code) => idByCode[code]!;
}

Fixture loadFixture() {
  final r = parseVtopTimetable(
    File('test/fixtures/timetables/vtop_sample_anon.txt').readAsStringSync(),
  );
  return Fixture(buildClassSlots(sessions: r.sessions, courses: r.courses), {
    for (final c in r.courses) c.code: c.classId!,
  });
}

/// A fixed "now" after every date the tests use, so R-D6 (future) is stable.
final testNow = DateTime.utc(2027, 3, 1);

/// 2026-12-14 is a Monday. UTC instant for an IST wall time.
DateTime istTime(int day, int h, int m, [int s = 0, int month = 12]) =>
    tz.TZDateTime(ist, 2026, month, day, h, m, s).toUtc();

GalleryAsset asset({
  String id = 'x',
  String? path = 'DCIM/Camera/',
  String? title,
  int w = 3000,
  int h = 4000,
  bool video = false,
  String? mime,
  DateTime? at,
  DateTime? modifiedAt,
}) => GalleryAsset(
  id: id,
  createdAt: at ?? DateTime.utc(2026, 12, 14, 2, 50), // Mon 08:20 IST
  width: w,
  height: h,
  relativePath: path,
  title: title,
  mimeType: mime,
  isVideo: video,
  modifiedAt: modifiedAt,
);
