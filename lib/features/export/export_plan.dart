// Pure Dart: which photos go into a subject's PDF, in what order, with what
// caption. Uses the same filters as the subject page so the PDF matches what
// the student sees on screen (M5c).

import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';
import '../subjects/domain/exam_portion.dart';
import '../subjects/domain/important_grouping.dart';
import '../subjects/domain/photo_grouping.dart';
import '../subjects/domain/view_items.dart';
import '../timetable/domain/schedule.dart';

/// One PDF page: the gallery asset and the caption printed with it.
class ExportEntry {
  const ExportEntry(this.item, this.caption, {required this.important});
  final MediaItem item;
  final String caption;

  /// True for rubric / syllabus / important topics etc. (printed first).
  final bool important;
}

const _classDocLabels = {
  DocType.board: 'Board',
  DocType.slide: 'Slide',
  DocType.notes: 'Notes',
};

/// Important items first (important topics, syllabus, rubric, ... in the
/// order of the Important tab), then class photos from the oldest day to the
/// newest, one session after the other, so the PDF reads like the semester.
///
/// [subjectItems] / [generalItems] are what the subject page holds; [view]
/// and [schedule] pick the portion (R-K1..K5).
List<ExportEntry> buildExportPlan({
  required List<MediaItem> subjectItems,
  required List<MediaItem> generalItems,
  required ExamView view,
  required ExamSchedule schedule,
  required List<ClassSlot> slots,
}) {
  final shown = itemsInView(subjectItems, generalItems, view, schedule);
  final generalIds = {for (final g in generalItems) g.assetId};
  final filed = [
    for (final m in shown)
      if (!generalIds.contains(m.assetId)) m,
  ];
  final general = [
    for (final m in shown)
      if (generalIds.contains(m.assetId)) m,
  ];

  final out = <ExportEntry>[];
  for (final g in importantGroups(filed, general)) {
    for (final m in g.items) {
      out.add(ExportEntry(m, [g.title, _when(m)].join(' · '), important: true));
    }
  }

  // groupPhotos wants newest first (itemsInView keeps the repo order, which
  // is newest first) and returns days newest first, sessions latest first.
  final photos = classPhotoItems(filed);
  // Oldest day first; photos without a date (sort key 0) go last.
  final days = [...groupPhotos(photos, slots).reversed]
    ..sort((a, b) => (a.sortKey == 0 ? 1 : 0) - (b.sortKey == 0 ? 1 : 0));
  for (final d in days) {
    // "Other" (startMin -1) goes after the timed sessions of that day.
    final sessions = [...d.sessions.reversed]
      ..sort((a, b) {
        if (a.startMin < 0 != b.startMin < 0) return a.startMin < 0 ? 1 : -1;
        return 0;
      });
    for (final s in sessions) {
      // The sharpest photo of each cluster (copies are not exported), oldest
      // first within the session.
      final bests = [for (final c in s.clusters) c.best]
        ..sort(
          (a, b) =>
              (a.takenAt ?? DateTime(0)).compareTo(b.takenAt ?? DateTime(0)),
        );
      for (final m in bests) {
        final doc = _classDocLabels[m.docType];
        out.add(
          ExportEntry(
            m,
            [_when(m), if (s.startMin >= 0) s.label, ?doc].join(' · '),
            important: false,
          ),
        );
      }
    }
  }
  return out;
}

String _when(MediaItem m) =>
    m.takenAt == null ? 'Unknown date' : formatPhotoTime(m.takenAt!);
