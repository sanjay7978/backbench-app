import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/db_provider.dart';
import '../../ingestion/ingestion_providers.dart';
import '../../ingestion/never_scan.dart';
import '../../timetable/data/timetable_providers.dart';
import '../../timetable/ui/timetable_view_providers.dart';
import '../../deadlines/domain/nl_deadline_parser.dart' show ExamDates;
import '../../subjects/domain/exam_portion.dart';
import 'schedule_changes_repository.dart';

final scheduleChangesRepositoryProvider = Provider<ScheduleChangesRepository>(
  (ref) => ScheduleChangesRepository(ref.watch(dbProvider)),
);

/// Holidays + personal leave of the active semester (live).
final holidaysAndLeaveProvider = StreamProvider<List<Period>>((ref) {
  final semesterId = ref.watch(
    activeTimetableProvider.select((t) => t.value?.semester.id),
  );
  if (semesterId == null) return Stream.value(const []);
  return ref
      .watch(scheduleChangesRepositoryProvider)
      .watchHolidaysAndLeave(semesterId);
});

/// Class ids cancelled today (IST), live (R-D2.6).
final cancelledTodayProvider = StreamProvider<Set<String>>((ref) {
  // Select only the date so the stream is not rebuilt every minute.
  final today = ref.watch(
    nowProvider.select(
      (n) => n.value == null
          ? null
          : DateTime(n.value!.year, n.value!.month, n.value!.day),
    ),
  );
  if (today == null) return Stream.value(const {});
  return ref.watch(scheduleChangesRepositoryProvider).watchCancelledOn(today);
});

/// The never-scan list (R-C6). Invalidate after saving.
final neverScanFoldersProvider = FutureProvider<List<String>>(
  (ref) => readNeverScanFolders(ref.watch(appKvProvider)),
);

/// Folders found in the user's gallery rows, with photo counts.
final galleryFoldersProvider = FutureProvider<Map<String, int>>(
  (ref) => ref.watch(scheduleChangesRepositoryProvider).galleryFolders(),
);

/// CAT-1 / CAT-2 / FAT periods of the active semester (live).
final examPeriodsProvider = StreamProvider<List<Period>>((ref) {
  final semesterId = ref.watch(
    activeTimetableProvider.select((t) => t.value?.semester.id),
  );
  if (semesterId == null) return Stream.value(const []);
  return ref
      .watch(scheduleChangesRepositoryProvider)
      .watchExamPeriods(semesterId);
});

/// Maps exam periods to the start dates the NL date parser understands.
ExamDates examDatesFromPeriods(List<Period> periods) {
  DateTime? start(String name) {
    for (final p in periods) {
      if (p.name == name) return p.startDate;
    }
    return null;
  }

  return ExamDates(
    cat1Start: start('CAT1'),
    cat2Start: start('CAT2'),
    fatStart: start('FAT'),
  );
}

final examDatesProvider = Provider<ExamDates>(
  (ref) =>
      examDatesFromPeriods(ref.watch(examPeriodsProvider).value ?? const []),
);

/// Maps exam periods to start AND end dates, for the portion logic (R-K1..K3).
ExamSchedule examScheduleFromPeriods(List<Period> periods) {
  ExamSpan? span(String name) {
    for (final p in periods) {
      if (p.name == name) return ExamSpan(p.startDate, p.endDate);
    }
    return null;
  }

  return ExamSchedule(cat1: span('CAT1'), cat2: span('CAT2'), fat: span('FAT'));
}

final examScheduleProvider = Provider<ExamSchedule>(
  (ref) =>
      examScheduleFromPeriods(ref.watch(examPeriodsProvider).value ?? const []),
);
