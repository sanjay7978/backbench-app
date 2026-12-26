import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/calendar/ui/calendar_screen.dart';
import '../features/home/ui/home_screen.dart';
import '../features/inbox/ui/inbox_screen.dart';
import '../features/ingestion/ui/scanning_screen.dart';
import '../features/media/ui/photo_viewer.dart';
import '../features/search/ui/search_screen.dart';
import '../features/subjects/ui/course_topics_screen.dart';
import '../features/subjects/ui/general_screen.dart';
import '../features/subjects/ui/subject_screen.dart';
import '../features/subjects/ui/subjects_screen.dart';
import '../features/onboarding/ui/consent_screen.dart';
import '../features/calendar/ui/calendar_updates_screen.dart';
import '../features/settings/ui/folders_screen.dart';
import '../features/deadlines/ui/deadline_detail_screen.dart';
import '../features/deadlines/ui/deadlines_screen.dart';
import '../features/deadlines/ui/reminders_screen.dart';
import '../features/settings/ui/exam_dates_screen.dart';
import '../features/settings/ui/holidays_screen.dart';
import '../features/settings/ui/ignored_photos_screen.dart';
import '../features/settings/ui/privacy_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import '../features/timetable/data/timetable_providers.dart';
import '../features/timetable/ui/paste_screen.dart';
import '../features/timetable/ui/review_screen.dart';
import '../features/timetable/ui/timetable_screen.dart';
import 'app_shell.dart';

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  // go_router wants a Listenable to know when to re-run `redirect`.
  // We bump this notifier whenever the "has timetable" state changes.
  final refresh = ValueNotifier<int>(0);
  ref.listen(hasTimetableProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    // Full-screen routes (viewer, import...) hide the bottom bar by pushing
    // onto this root navigator instead of the shell's.
    navigatorKey: _rootKey,
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final has = ref.read(hasTimetableProvider);
      if (has.isLoading) return null; // wait for the first DB answer
      final loc = state.matchedLocation;
      final onImport = loc.startsWith('/import');
      if (has.value == false && !onImport) return '/import';
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/subjects',
                builder: (_, _) => const SubjectsScreen(),
                routes: [
                  GoRoute(
                    path: ':courseKey',
                    builder: (_, state) => SubjectScreen(
                      courseKey: state.pathParameters['courseKey']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'topics',
                        builder: (_, state) => CourseTopicsScreen(
                          courseKey: state.pathParameters['courseKey']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calendar',
                builder: (_, _) => const CalendarScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inbox',
                builder: (_, _) => const InboxScreen(),
                routes: [
                  GoRoute(
                    path: 'older',
                    builder: (_, _) => const InboxScreen(older: true),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/photo/:assetId',
        parentNavigatorKey: _rootKey,
        builder: (_, state) => PhotoViewer(
          initialId: state.pathParameters['assetId']!,
          // `extra` carries the list the viewer was opened from.
          assetIds: state.extra is List<String>
              ? state.extra! as List<String>
              : null,
        ),
      ),
      GoRoute(
        path: '/deadlines',
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const DeadlinesScreen(),
      ),
      GoRoute(
        path: '/deadline/:id',
        parentNavigatorKey: _rootKey,
        builder: (_, state) =>
            DeadlineDetailScreen(id: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/timetable',
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const TimetableScreen(),
        routes: [
          GoRoute(
            path: 'edit',
            parentNavigatorKey: _rootKey,
            builder: (_, _) => const ReviewScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/search',
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const SearchScreen(),
      ),
      GoRoute(
        path: '/general',
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const GeneralScreen(),
      ),
      GoRoute(
        path: '/import',
        builder: (_, _) => const PasteScreen(),
        routes: [
          GoRoute(path: 'review', builder: (_, _) => const ReviewScreen()),
        ],
      ),
      GoRoute(path: '/consent', builder: (_, _) => const ConsentScreen()),
      GoRoute(path: '/scanning', builder: (_, _) => const ScanningScreen()),
      GoRoute(
        path: '/settings',
        builder: (_, _) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'ignored',
            builder: (_, _) => const IgnoredPhotosScreen(),
          ),
          GoRoute(path: 'folders', builder: (_, _) => const FoldersScreen()),
          GoRoute(path: 'holidays', builder: (_, _) => const HolidaysScreen()),
          GoRoute(
            path: 'calendar',
            builder: (_, _) => const CalendarUpdatesScreen(),
          ),
          GoRoute(path: 'privacy', builder: (_, _) => const PrivacyScreen()),
          GoRoute(path: 'exams', builder: (_, _) => const ExamDatesScreen()),
          GoRoute(
            path: 'reminders',
            builder: (_, _) => const RemindersScreen(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
