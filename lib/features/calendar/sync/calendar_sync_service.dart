import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../core/db/app_kv.dart';
import '../data/academic_calendar_repository.dart';
import '../domain/published_calendar.dart';
import 'calendar_feed.dart';
import 'choose_published.dart';

enum SyncResult { updated, upToDate, noneAvailable, disabled, offline, error }

/// AppKv keys.
const kvSyncLast = 'calendar_sync_last';
const kvApplied = 'calendar_applied'; // "<semester>@<version>"
const kvSource = 'calendar_source'; // published | manual
const kvAppliedFrom = 'calendar_applied_from'; // circular text, for display

/// Downloads the shared academic calendar and applies it to the active
/// semester. Never throws: failures come back as a [SyncResult].
class CalendarSyncService {
  CalendarSyncService({
    required this.feed,
    required this.repository,
    required this.kv,
    required this.activeSemester,
    required this.rescan,
    required this.now,
  });

  /// Null when the build has no backend configured (no network calls then).
  final CalendarFeed? feed;
  final AcademicCalendarRepository repository;
  final AppKvStore kv;
  final Future<({int id, String name})?> Function() activeSemester;
  final Future<void> Function() rescan;
  final DateTime Function() now;

  Future<SyncResult> syncIfDue({bool force = false}) async {
    final feed = this.feed;
    if (feed == null) return SyncResult.disabled;
    try {
      final last = await kv.getDateTime(kvSyncLast);
      if (!force &&
          last != null &&
          now().toUtc().difference(last) < const Duration(hours: 24)) {
        return SyncResult.upToDate;
      }
      final semester = await activeSemester();
      final list = await feed.fetch();
      await kv.setDateTime(kvSyncLast, now());
      if (semester == null) return SyncResult.noneAvailable;
      final chosen = choosePublished(
        list,
        activeSemesterName: semester.name,
        today: now(),
      );
      if (chosen == null) return SyncResult.noneAvailable;

      final applied = await kv.getString(kvApplied);
      final key = '${chosen.semester}@${chosen.version}';
      final manual = await kv.getString(kvSource) == 'manual';
      if (applied != null && !_isNewer(chosen, applied)) {
        return SyncResult.upToDate;
      }
      if (manual) return SyncResult.upToDate; // never overwrite hand edits
      await repository.replaceSemester(semester.id, chosen.expand());
      await kv.setString(kvApplied, key);
      await kv.setString(kvSource, 'published');
      await kv.setString(kvAppliedFrom, chosen.source);
      await rescan(); // exam days changed, so re-sort camera photos
      return SyncResult.updated;
    } on Exception catch (e) {
      debugPrint('Calendar sync failed: $e');
      return _isNetwork(e) ? SyncResult.offline : SyncResult.error;
    } catch (e, st) {
      debugPrint('Calendar sync failed: $e\n$st');
      return SyncResult.error;
    }
  }

  /// Semester name of the applied calendar, or null.
  Future<String?> appliedSemester() async {
    final a = await kv.getString(kvApplied);
    if (a == null) return null;
    return a.substring(0, a.lastIndexOf('@'));
  }

  /// Newer = a different semester, or the same one at a higher version.
  bool _isNewer(PublishedCalendar chosen, String applied) {
    final at = applied.lastIndexOf('@');
    if (at < 0) return true;
    final sem = applied.substring(0, at);
    final ver = int.tryParse(applied.substring(at + 1)) ?? 0;
    return sem != chosen.semester || chosen.version > ver;
  }

  bool _isNetwork(Exception e) =>
      e is SocketException || e is TimeoutException || e is HttpException;
}
