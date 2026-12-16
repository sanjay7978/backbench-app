// Pure Dart: which photos belong on a subject's Class Photos tab and which
// on the Important tab, and how Important is grouped (project brief section 6).

import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';

/// Doc types that stay on Class Photos. Items without a doc type do too.
const classPhotoDocTypes = {DocType.board, DocType.slide, DocType.notes};

/// Important tab groups, in display order (important topics pinned on top).
const importantOrder = [
  DocType.importantTopics,
  DocType.syllabus,
  DocType.rubric,
  DocType.schedule,
  DocType.question,
  DocType.announcement,
  DocType.document,
  DocType.other,
];

const _groupTitles = {
  DocType.importantTopics: 'Important topics',
  DocType.syllabus: 'Syllabus',
  DocType.rubric: 'Rubric',
  DocType.schedule: 'Schedule',
  DocType.question: 'Questions',
  DocType.announcement: 'Announcements',
  DocType.document: 'Documents',
  DocType.other: 'Other',
};

String docGroupTitle(DocType t) => _groupTitles[t] ?? 'Other';

/// A duplicate follows its primary (`duplicateOf`) so a copy never lands on
/// the other tab than the photo it hides behind.
DocType? _effectiveDoc(MediaItem m, Map<String, MediaItem> byId) {
  final primary = m.duplicateOf == null ? null : byId[m.duplicateOf];
  return (primary ?? m).docType;
}

bool _isImportant(DocType? t) => t != null && !classPhotoDocTypes.contains(t);

/// [items] minus everything that belongs on the Important tab.
List<MediaItem> classPhotoItems(List<MediaItem> items) {
  final byId = {for (final m in items) m.assetId: m};
  return [
    for (final m in items)
      if (!_isImportant(_effectiveDoc(m, byId))) m,
  ];
}

class ImportantGroup {
  const ImportantGroup(this.docType, this.items);
  final DocType docType;
  final List<MediaItem> items;
  String get title => docGroupTitle(docType);
}

/// Important tab content: filed items whose doc type is not board / slide /
/// notes, plus [general] items linked to the course (any doc type). Copies
/// (`duplicate` status) are not listed. Empty groups are left out.
List<ImportantGroup> importantGroups(
  List<MediaItem> filed,
  List<MediaItem> general,
) {
  final byType = <DocType, List<MediaItem>>{};
  for (final m in filed) {
    if (m.status == MediaStatus.duplicate || !_isImportant(m.docType)) continue;
    (byType[m.docType!] ??= []).add(m);
  }
  for (final m in general) {
    final t = _isImportant(m.docType) ? m.docType! : DocType.other;
    (byType[t] ??= []).add(m);
  }
  int newestFirst(MediaItem a, MediaItem b) =>
      (b.takenAt ?? DateTime(0)).compareTo(a.takenAt ?? DateTime(0));
  return [
    for (final t in importantOrder)
      if (byType[t] != null) ImportantGroup(t, byType[t]!..sort(newestFirst)),
  ];
}
