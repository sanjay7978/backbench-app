import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/home/ui/home_screen.dart';
import '../features/onboarding/ui/consent_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import '../features/timetable/data/timetable_providers.dart';
import '../features/timetable/ui/paste_screen.dart';
import '../features/timetable/ui/review_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // go_router wants a Listenable to know when to re-run `redirect`.
  // We bump this notifier whenever the "has timetable" state changes.
  final refresh = ValueNotifier<int>(0);
  ref.listen(hasTimetableProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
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
      GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: '/import',
        builder: (_, _) => const PasteScreen(),
        routes: [
          GoRoute(path: 'review', builder: (_, _) => const ReviewScreen()),
        ],
      ),
      GoRoute(path: '/consent', builder: (_, _) => const ConsentScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
