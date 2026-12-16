import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/db_provider.dart';
import 'timetable_repository.dart';

/// True when an active semester (i.e. an imported timetable) exists.
/// Streams, so the router redirect reacts as soon as an import is saved.
final hasTimetableProvider = StreamProvider<bool>((ref) {
  final db = ref.watch(dbProvider);
  final query = db.select(db.semesters)..where((s) => s.isActive.equals(true));
  return query.watch().map((rows) => rows.isNotEmpty);
});

final timetableRepositoryProvider = Provider<TimetableRepository>(
  (ref) => TimetableRepository(ref.watch(dbProvider)),
);

/// The active semester with its courses, class sections and sessions.
final activeTimetableProvider = StreamProvider<ActiveTimetable?>(
  (ref) => ref.watch(timetableRepositoryProvider).watchActiveTimetable(),
);
