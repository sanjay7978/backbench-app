import 'dart:ui' show PlatformDispatcher, Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_kv.dart';
import '../../core/db/db_provider.dart';
import '../timetable/data/timetable_providers.dart';
import '../timetable/ui/timetable_view_providers.dart';
import 'content/mlkit_content_analyzer.dart';
import 'gallery/gallery_source.dart';
import 'gallery/photo_manager_source.dart';
import 'ingestion_repository.dart';
import 'rules/learning_rules.dart';
import 'scanner.dart';

export 'content/mlkit_content_analyzer.dart' show contentAnalyzerProvider;
export 'gallery/photo_manager_source.dart' show gallerySourceProvider;

final appKvProvider = Provider<AppKvStore>(
  (ref) => AppKvStore(ref.watch(dbProvider)),
);

final ingestionRepositoryProvider = Provider<IngestionRepository>(
  (ref) => IngestionRepository(
    ref.watch(dbProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Number of photos waiting in the Inbox (live).
/// R-M5: items older than 30 days stay in the Inbox but are not counted.
final inboxCountProvider = StreamProvider<int>((ref) {
  final clock = ref.watch(clockProvider);
  return ref
      .watch(ingestionRepositoryProvider)
      .watchInbox()
      .map(
        (rows) => inboxBadgeCount([for (final r in rows) r.takenAt], clock()),
      );
});

/// The phone's screen size in pixels. Overridable in tests.
final deviceSizeProvider = Provider<Size?>((_) {
  final views = PlatformDispatcher.instance.views;
  return views.isEmpty ? null : views.first.physicalSize;
});

final scannerProvider = Provider<Scanner>(
  (ref) => Scanner(
    gallery: ref.watch(gallerySourceProvider),
    db: ref.watch(dbProvider),
    repo: ref.watch(ingestionRepositoryProvider),
    timetable: ref.watch(timetableRepositoryProvider),
    clock: ref.watch(clockProvider),
    deviceSize: ref.watch(deviceSizeProvider),
    analyzer: ref.watch(contentAnalyzerProvider),
  ),
);

/// Has the user accepted the consent screen? (null = not yet). Invalidate
/// after changing it.
final consentVersionProvider = FutureProvider<String?>(
  (ref) => ref.watch(appKvProvider).getString(kvConsentVersion),
);

/// Current photo permission. Invalidate on app resume and after requesting.
/// Only call this once consent is given (it talks to the plugin).
final galleryPermissionProvider = FutureProvider<GalleryPermission>(
  (ref) => ref.watch(gallerySourceProvider).permission(),
);
