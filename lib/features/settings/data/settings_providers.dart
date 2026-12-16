import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/db_provider.dart';
import '../../ingestion/ingestion_providers.dart';
import '../../ingestion/never_scan.dart';
import '../../timetable/data/timetable_providers.dart';
import '../../timetable/ui/timetable_view_providers.dart';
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
