import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/export/export_plan.dart';
import 'package:backbench/features/subjects/domain/exam_portion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'export_test_utils.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  final schedule = ExamSchedule(
    cat1: ExamSpan(DateTime(2026, 12, 28), DateTime(2026, 12, 30)),
  );
  // 7 and 8 Dec (CAT-1 portion), 5 Jan (CAT-2 portion). Newest first, like
  // the repository returns them.
  final jan5 = media('jan5', DateTime.utc(2027, 1, 5, 3));
  final dec8 = media('dec8', DateTime.utc(2026, 12, 8, 3));
  final dec7b = media('dec7b', DateTime.utc(2026, 12, 7, 5));
  final dec7a = media('dec7a', DateTime.utc(2026, 12, 7, 3));
  final topics = media(
    'topics',
    DateTime.utc(2026, 12, 20, 3),
    doc: DocType.importantTopics,
  );
  final syllabus = media(
    'syl',
    DateTime.utc(2027, 1, 6, 3),
    doc: DocType.syllabus,
  );
  final all = [syllabus, jan5, topics, dec8, dec7b, dec7a];

  List<String> ids(ExamView v, {List<dynamic> general = const []}) =>
      buildExportPlan(
        subjectItems: all,
        generalItems: const [],
        view: v,
        schedule: schedule,
        slots: const [],
      ).map((e) => e.item.assetId).toList();

  test('important first, then class photos oldest day first', () {
    expect(ids(ExamView.all), [
      'topics', // important topics lead the Important order
      'syl',
      'dec7a', 'dec7b', 'dec8', 'jan5',
    ]);
  });

  test('R-K1 CAT-1 view keeps the CAT-1 portion and pinned syllabus', () {
    // topics is dated 20 Dec (CAT-1 portion); the syllabus is pinned (R-K5).
    expect(ids(ExamView.cat1), ['topics', 'syl', 'dec7a', 'dec7b', 'dec8']);
  });

  test('R-K2 CAT-2 view holds the later photo and the pinned syllabus', () {
    expect(ids(ExamView.cat2), ['syl', 'jan5']);
  });

  test('R-K4 FAT view is everything', () {
    expect(ids(ExamView.fat), ids(ExamView.all));
  });

  test('duplicate copies are left out', () {
    final copy = media(
      'copy',
      DateTime.utc(2026, 12, 7, 3, 0, 5),
      status: MediaStatus.duplicate,
    );
    final plan = buildExportPlan(
      subjectItems: [copy, dec7a],
      generalItems: const [],
      view: ExamView.all,
      schedule: schedule,
      slots: const [],
    );
    expect(plan.map((e) => e.item.assetId), ['dec7a']);
  });

  test('General items are listed under Important with their title', () {
    final g = media(
      'g',
      DateTime.utc(2026, 12, 9, 3),
      doc: DocType.schedule,
      status: MediaStatus.general,
    );
    final plan = buildExportPlan(
      subjectItems: [dec7a],
      generalItems: [g],
      view: ExamView.all,
      schedule: schedule,
      slots: const [],
    );
    expect(plan.map((e) => e.item.assetId), ['g', 'dec7a']);
    expect(plan.first.important, isTrue);
    expect(plan.first.caption, startsWith('Schedule'));
  });

  test('captions: date, then doc type', () {
    final plan = buildExportPlan(
      subjectItems: [dec7a],
      generalItems: const [],
      view: ExamView.all,
      schedule: schedule,
      slots: const [],
    );
    // 3:00 UTC = 08:30 IST, Monday 7 Dec 2026.
    expect(plan.single.caption, 'Mon, 7 Dec 2026 · 08:30 · Board');
    expect(plan.single.important, isFalse);
  });

  test('undated photos come last under "Unknown date"', () {
    final plan = buildExportPlan(
      subjectItems: [dec7a, media('nodate', null)],
      generalItems: const [],
      view: ExamView.all,
      schedule: schedule,
      slots: const [],
    );
    expect(plan.map((e) => e.item.assetId), ['dec7a', 'nodate']);
    expect(plan.last.caption, startsWith('Unknown date'));
  });
}
