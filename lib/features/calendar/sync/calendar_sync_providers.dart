import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/backend_config.dart';
import '../../ingestion/ingestion_providers.dart';
import '../../ingestion/scan_controller.dart';
import '../../timetable/data/timetable_providers.dart';
import '../../timetable/ui/timetable_view_providers.dart';
import '../calendar_providers.dart';
import 'calendar_feed.dart';
import 'calendar_sync_service.dart';

/// Null when the build has no backend settings; tests override it.
final calendarFeedProvider = Provider<CalendarFeed?>(
  (ref) => backendConfigured
      ? SupabaseCalendarFeed(url: supabaseUrl, anonKey: supabaseAnonKey)
      : null,
);

final calendarSyncServiceProvider = Provider<CalendarSyncService>(
  (ref) => CalendarSyncService(
    feed: ref.watch(calendarFeedProvider),
    repository: ref.watch(academicCalendarRepositoryProvider),
    kv: ref.watch(appKvProvider),
    activeSemester: () async {
      final t = await ref
          .read(timetableRepositoryProvider)
          .watchActiveTimetable()
          .first;
      return t == null ? null : (id: t.semester.id, name: t.semester.name);
    },
    rescan: () => ref.read(scanControllerProvider.notifier).rescanSoon(),
    now: ref.watch(clockProvider),
  ),
);
