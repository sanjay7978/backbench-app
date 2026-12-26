import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/enums.dart' show DocType;
import '../ingestion/ingestion_providers.dart';
import '../ingestion/ingestion_repository.dart' show GeneralItem;
import '../timetable/data/timetable_providers.dart';
import '../timetable/data/timetable_repository.dart';
import '../timetable/domain/labels.dart';
import '../timetable/domain/schedule.dart';

/// One subject as the student thinks of it: theory + lab of one course.
class SubjectGroup {
  const SubjectGroup({
    required this.key,
    required this.title,
    required this.classIds,
    required this.courseCodes,
  });

  /// Course code without its last letter, e.g. "BCSE301".
  final String key;
  final String title;
  final List<String> classIds;
  final List<String> courseCodes;
}

/// Display info for a single class (one class id).
class ClassInfo {
  const ClassInfo({
    required this.classId,
    required this.courseCode,
    required this.title,
    required this.kind,
    required this.groupKey,
    this.slots = const [],
    this.venue,
  });
  final String classId;
  final String courseCode;
  final String title;

  /// "Theory", "Lab" or "" when unknown.
  final String kind;
  final String groupKey;

  /// All slots of the class, e.g. [F1, TF1]; empty for online courses.
  final List<String> slots;
  final String? venue;

  /// "BCSE301L · Theory"
  String get label => kind.isEmpty ? courseCode : '$courseCode · $kind';
}

/// "BCSE301L" -> "BCSE301" (theory and lab share the stem).
String courseKeyOf(String code) => RegExp(r'[A-Za-z]$').hasMatch(code)
    ? code.substring(0, code.length - 1)
    : code;

/// Pure: groups the active timetable's classes by course stem.
List<SubjectGroup> groupSubjects(ActiveTimetable t) {
  final titles = {for (final c in t.courses) c.code: c.title};
  final byKey = <String, List<String>>{}; // key -> course codes
  for (final c in t.courses) {
    (byKey[courseKeyOf(c.code)] ??= []).add(c.code);
  }
  final groups = [
    for (final e in byKey.entries)
      () {
        final codes = [...e.value]..sort();
        // Prefer the theory course's title (code ends in L) for the row.
        final main = codes.firstWhere(
          (c) => c.endsWith('L'),
          orElse: () => codes.first,
        );
        return SubjectGroup(
          key: e.key,
          title: titles[main] ?? main,
          courseCodes: codes,
          classIds: [
            for (final s in t.classSections)
              if (codes.contains(s.courseCode)) s.classId,
          ],
        );
      }(),
  ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  return groups;
}

/// Pure: the classes of [g], theory before lab.
List<ClassInfo> classesOf(SubjectGroup g, Map<String, ClassInfo> infos) =>
    [for (final id in g.classIds) ?infos[id]]
      ..sort((a, b) => a.courseCode.compareTo(b.courseCode));

/// Pure: per-class display info.
Map<String, ClassInfo> classInfos(ActiveTimetable t) {
  final titles = {for (final c in t.courses) c.code: c.title};
  String kindOf(ClassSection s) {
    for (final x in t.sessions) {
      if (x.classId == s.classId) return kindLabel(x.kind);
    }
    return switch (s.courseCode.substring(s.courseCode.length - 1)) {
      'L' => 'Theory',
      'P' => 'Lab',
      _ => '',
    };
  }

  return {
    for (final s in t.classSections)
      s.classId: ClassInfo(
        classId: s.classId,
        courseCode: s.courseCode,
        title: titles[s.courseCode] ?? s.courseCode,
        kind: kindOf(s),
        groupKey: courseKeyOf(s.courseCode),
        slots: s.slots,
        venue: s.venue,
      ),
  };
}

final subjectGroupsProvider = Provider<List<SubjectGroup>>((ref) {
  final t = ref.watch(activeTimetableProvider).value;
  return t == null ? const [] : groupSubjects(t);
});

final classInfosProvider = Provider<Map<String, ClassInfo>>((ref) {
  final t = ref.watch(activeTimetableProvider).value;
  return t == null ? const {} : classInfos(t);
});

/// Class blocks of the active timetable (used to label photos by session).
final classSlotsProvider = Provider<List<ClassSlot>>(
  (ref) => ref.watch(activeTimetableProvider).value?.classSlots() ?? const [],
);

/// Auto-filed photo count per class id (live).
final photoCountsProvider = StreamProvider<Map<String, int>>(
  (ref) => ref.watch(ingestionRepositoryProvider).watchAutoCountsByClass(),
);

/// Auto-filed photos of one subject (all its classes), newest first (live).
final subjectPhotosProvider = StreamProvider.family<List<MediaItem>, String>((
  ref,
  courseKey,
) {
  final groups = ref.watch(subjectGroupsProvider);
  final group = groups.where((g) => g.key == courseKey).firstOrNull;
  if (group == null) return Stream.value(const []);
  return ref
      .watch(ingestionRepositoryProvider)
      .watchMediaForClasses(group.classIds);
});

/// General items (R-I2) with the classes they are linked to (live).
final generalItemsProvider = StreamProvider<List<GeneralItem>>(
  (ref) => ref.watch(ingestionRepositoryProvider).watchGeneral(),
);

/// General items (R-I2) linked to this subject, newest first (live).
final subjectGeneralProvider = Provider.family<List<GeneralItem>, String>((
  ref,
  courseKey,
) {
  final general = ref.watch(generalItemsProvider).value ?? const [];
  final group = ref
      .watch(subjectGroupsProvider)
      .where((g) => g.key == courseKey)
      .firstOrNull;
  if (group == null) return const [];
  return [
    for (final g in general)
      if (g.classIds.any(group.classIds.contains)) g,
  ];
});

/// Class, time and doc type of every filed photo (live), for the Home banner.
final filedMetaProvider =
    StreamProvider<
      List<({String classId, DateTime? takenAt, DocType? docType})>
    >((ref) => ref.watch(ingestionRepositoryProvider).watchFiledMeta());
