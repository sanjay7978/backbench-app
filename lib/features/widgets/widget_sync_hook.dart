import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../calendar/calendar_providers.dart';
import '../deadlines/deadlines_providers.dart';
import '../deadlines/domain/deadline_labels.dart';
import '../settings/data/settings_providers.dart';
import '../subjects/subjects_providers.dart';
import '../subjects/ui/subject_color.dart';
import '../timetable/data/timetable_providers.dart';
import '../timetable/ui/timetable_view_providers.dart';
import 'home_widgets.dart';
import 'widget_snapshot.dart';

/// The widgets' snapshot as JSON; null until everything it needs has loaded
/// (a half-loaded one would show holidays as class days for a moment).
final widgetSnapshotProvider = Provider<String?>((ref) {
  final today = ref.watch(todayProvider);
  final hasTimetable = ref.watch(hasTimetableProvider).value;
  final schedule = ref.watch(scheduleProvider).value;
  final deadlines = ref.watch(upcomingDeadlinesProvider(null)).value;
  final cancelled = ref.watch(cancelledTodayProvider).value;
  final calendarLoaded =
      ref.watch(academicDaysProvider).hasValue &&
      ref.watch(semesterPeriodsProvider).hasValue;
  if (today == null ||
      hasTimetable == null ||
      schedule == null ||
      deadlines == null ||
      cancelled == null ||
      !calendarLoaded) {
    return null;
  }
  final classes = ref.watch(classInfosProvider);
  return jsonEncode(
    buildWidgetSnapshot(
      today: today,
      hasTimetable: hasTimetable,
      schedule: schedule,
      infoOn: ref.watch(dayResolverProvider).infoOn,
      cancelledToday: cancelled,
      colorOf: (s) =>
          ref.watch(subjectColorProvider(courseKeyOf(s.courseCode))).toARGB32(),
      courseKeyOf: (s) => courseKeyOf(s.courseCode),
      deadlines: [
        for (final d in deadlines)
          WidgetDeadline(
            id: d.id,
            title: d.title,
            subtitle: [
              // "Quiz · module 3" already says it.
              if (!d.title.startsWith(deadlineKindLabel(d.kind)))
                deadlineKindLabel(d.kind),
              ?classes[d.classId]?.title,
            ].join(' · '),
            color: ref.watch(classColorProvider(d.classId)).toARGB32(),
            due: d.dueAt,
            allDay: d.allDay,
          ),
      ],
    ),
  );
});

/// Keeps the home-screen widgets up to date while the app runs, and opens the
/// page of a tapped widget. Wraps the app like ReminderBootstrap.
class WidgetSyncHook extends ConsumerStatefulWidget {
  const WidgetSyncHook({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<WidgetSyncHook> createState() => _WidgetSyncHookState();
}

class _WidgetSyncHookState extends ConsumerState<WidgetSyncHook> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    ref.listenManual(widgetSnapshotProvider, (_, snapshot) {
      if (snapshot == null) return;
      // Saving a timetable changes several tables: send only the last state.
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 300), () => _save(snapshot));
    }, fireImmediately: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _listen());
  }

  Future<void> _save(String snapshot) async {
    if (!mounted) return;
    try {
      await ref.read(homeWidgetsProvider).save(snapshot);
    } catch (e, st) {
      // Widgets are optional; never crash the app over them.
      debugPrint('Updating the home-screen widgets failed: $e\n$st');
    }
  }

  Future<void> _listen() async {
    if (!mounted) return;
    try {
      await ref.read(homeWidgetsProvider).listenForTaps((route) {
        if (!mounted || !isWidgetRoute(route)) return;
        final router = ref.read(routerProvider);
        // Home first, so Back leads there and pages don't pile up.
        router.go('/');
        if (route != '/') router.push(route);
      });
    } catch (e, st) {
      debugPrint('Listening for widget taps failed: $e\n$st');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
