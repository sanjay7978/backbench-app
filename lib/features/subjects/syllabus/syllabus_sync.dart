// Fills the course profiles with the syllabi published online, so nobody has
// to paste them ("Course topics" still works, and wins).

import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend_config.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/app_kv.dart';
import '../../../core/db/db_provider.dart';
import '../../ingestion/ingestion_providers.dart' show appKvProvider;
import '../../ingestion/scan_controller.dart';
import '../../timetable/data/timetable_providers.dart';
import '../../timetable/ui/timetable_view_providers.dart' show clockProvider;
import 'course_profile_store.dart';
import 'syllabus_feed.dart';
import 'syllabus_parser.dart';

/// AppKv keys.
const kvSyllabusLast = 'syllabus_sync_last';
const kvSyllabusCodes = 'syllabus_sync_codes'; // the courses asked about then
const kvSyllabusOnline = 'syllabus_online'; // {code: {v, text}} as downloaded

class SyllabusSyncService {
  SyllabusSyncService({
    required this.feed,
    required this.db,
    required this.kv,
    required this.now,
  });

  /// Null when the build has no backend configured (no network calls then).
  final SyllabusFeed? feed;
  final AppDatabase db;
  final AppKvStore kv;
  final DateTime Function() now;

  /// Downloads what is new for the courses of [semesterId]: at most once a
  /// day, and right away when the courses changed. A syllabus the user pasted
  /// or edited is never touched. Returns the course codes that changed; never
  /// throws (offline = tried again at the next start).
  Future<Set<String>> syncIfDue(int semesterId) async {
    final feed = this.feed;
    if (feed == null) return const {};
    try {
      await ensureCourseProfiles(db, semesterId, now: now());
      final profiles = await profilesByCode(db, semesterId);
      final codes = (profiles.keys.toList()..sort()).join(',');
      final last = await kv.getDateTime(kvSyllabusLast);
      final age = last == null ? null : now().toUtc().difference(last);
      if (age != null &&
          !age.isNegative &&
          age < const Duration(hours: 24) &&
          await kv.getString(kvSyllabusCodes) == codes) {
        return const {};
      }

      final known = _decode(await kv.getString(kvSyllabusOnline));
      bool ours(CourseProfile p) =>
          p.syllabusRaw == null ||
          p.syllabusRaw == known[p.courseCode]?.text.trim();
      final wanted = {
        for (final p in profiles.values)
          if (_code.hasMatch(p.courseCode) && ours(p)) p.courseCode,
      };
      final changed = <String>{};
      for (final s in await feed.fetch(wanted)) {
        final p = profiles[s.courseCode];
        if (p == null || !wanted.contains(s.courseCode)) continue;
        if (parseSyllabus(s.text).isEmpty) {
          debugPrint('Syllabus ${s.courseCode} v${s.version}: no topics found');
          continue;
        }
        known[s.courseCode] = s;
        if (p.syllabusRaw == s.text.trim()) continue; // already have it
        await saveSyllabus(db, p.classId, s.text, now: now());
        changed.add(s.courseCode);
      }
      await kv.setString(kvSyllabusOnline, _encode(known));
      await kv.setString(kvSyllabusCodes, codes);
      await kv.setDateTime(kvSyllabusLast, now());
      return changed;
    } catch (e) {
      debugPrint('Syllabus sync failed: $e');
      return const {};
    }
  }

  static final _code = RegExp(r'^[A-Z]{4}\d{3}[A-Z]$');

  static Map<String, OnlineSyllabus> _decode(String? json) {
    try {
      return {
        for (final e in (jsonDecode(json ?? '{}') as Map).entries)
          '${e.key}': OnlineSyllabus(
            '${e.key}',
            (e.value as Map)['v'] as int,
            (e.value as Map)['text'] as String,
          ),
      };
    } catch (_) {
      return {};
    }
  }

  static String _encode(Map<String, OnlineSyllabus> m) => jsonEncode({
    for (final e in m.entries)
      e.key: {'v': e.value.version, 'text': e.value.text},
  });
}

/// Null when the build has no backend settings; tests override it.
final syllabusFeedProvider = Provider<SyllabusFeed?>(
  (ref) => backendConfigured
      ? SupabaseSyllabusFeed(url: supabaseUrl, anonKey: supabaseAnonKey)
      : null,
);

final syllabusSyncServiceProvider = Provider<SyllabusSyncService>(
  (ref) => SyllabusSyncService(
    feed: ref.watch(syllabusFeedProvider),
    db: ref.watch(dbProvider),
    kv: ref.watch(appKvProvider),
    now: ref.watch(clockProvider),
  ),
);

/// Runs the sync at app start and again whenever a timetable is imported, then
/// re-checks the photos if topics arrived. Wraps the app like CalendarSyncHook.
class SyllabusSyncHook extends ConsumerStatefulWidget {
  const SyllabusSyncHook({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SyllabusSyncHook> createState() => _SyllabusSyncHookState();
}

class _SyllabusSyncHookState extends ConsumerState<SyllabusSyncHook> {
  /// Runs one after another, so two never write at once.
  Future<void> _running = Future.value();

  @override
  void initState() {
    super.initState();
    if (ref.read(syllabusFeedProvider) == null) return;
    ref.listenManual(activeTimetableProvider, (_, next) {
      final id = next.value?.semester.id;
      if (id != null) _running = _running.then((_) => _sync(id));
    }, fireImmediately: true);
  }

  Future<void> _sync(int semesterId) async {
    if (!mounted) return;
    final changed = await ref
        .read(syllabusSyncServiceProvider)
        .syncIfDue(semesterId);
    if (changed.isEmpty || !mounted) return;
    await ref.read(scanControllerProvider.notifier).rescanSoon();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
