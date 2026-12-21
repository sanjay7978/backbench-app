import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_provider.dart';
import '../timetable/data/timetable_providers.dart';
import 'data/academic_calendar_repository.dart';
import 'domain/day_kind_rules.dart';

final academicCalendarRepositoryProvider = Provider<AcademicCalendarRepository>(
  (ref) => AcademicCalendarRepository(ref.watch(dbProvider)),
);

int? _activeSemesterId(Ref ref) =>
    ref.watch(activeTimetableProvider.select((t) => t.value?.semester.id));

/// Imported calendar days of the active semester (live).
final academicDaysProvider = StreamProvider<List<AcademicDay>>((ref) {
  final id = _activeSemesterId(ref);
  if (id == null) return Stream.value(const []);
  return ref.watch(academicCalendarRepositoryProvider).watchAll(id);
});

/// Every period (holiday, exam, leave) of the active semester (live).
final semesterPeriodsProvider = StreamProvider<List<Period>>((ref) {
  final id = _activeSemesterId(ref);
  if (id == null) return Stream.value(const []);
  return ref.watch(academicCalendarRepositoryProvider).watchPeriods(id);
});

/// "What kind of day is this date?" for the whole semester. Pure and
/// synchronous, so widgets can call it for any date while building.
final dayResolverProvider = Provider<DayResolver>(
  (ref) => buildDayResolver(
    ref.watch(academicDaysProvider).value ?? const [],
    ref.watch(semesterPeriodsProvider).value ?? const [],
  ),
);

/// True once a calendar PDF has been imported for the active semester.
final hasAcademicCalendarProvider = Provider<bool>(
  (ref) => (ref.watch(academicDaysProvider).value ?? const []).isNotEmpty,
);
