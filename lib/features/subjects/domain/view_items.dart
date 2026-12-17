// Pure Dart: what a subject page shows for one exam view (M5b), reused by the
// PDF export (M5c) so the export always matches the screen.

import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import 'exam_portion.dart';

/// Filed photos of the subject plus its General items, minus duplicate
/// copies (they hide behind their primary), limited to [view].
List<MediaItem> itemsInView(
  List<MediaItem> subjectItems,
  List<MediaItem> generalItems,
  ExamView view,
  ExamSchedule schedule,
) => [
  for (final m in [...subjectItems, ...generalItems])
    if (m.status != MediaStatus.duplicate &&
        inView((takenAt: m.takenAt, docType: m.docType), view, schedule))
      m,
];

/// How many subjects (by group key) have at least one photo in [view], for
/// the Home banner. Unlike [inView] this does not count pinned syllabus /
/// rubric items (R-K5): "subjects with photos in that portion" means photos
/// of that portion. FAT counts every subject that has any photo.
/// [subjectOf] maps a class id to its subject key.
int subjectsWithPhotosIn(
  Iterable<({String classId, DateTime? takenAt, DocType? docType})> filed,
  String? Function(String classId) subjectOf,
  ExamView view,
  ExamSchedule schedule,
) {
  final keys = <String>{};
  for (final f in filed) {
    final key = subjectOf(f.classId);
    if (key == null) continue;
    final p = portionOf(f.takenAt, schedule);
    final match = switch (view) {
      ExamView.cat1 => p == Portion.cat1,
      ExamView.cat2 => p == Portion.cat2,
      ExamView.all || ExamView.fat => true,
    };
    if (match) keys.add(key);
  }
  return keys.length;
}
