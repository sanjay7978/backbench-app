import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../../core/time/ist.dart';
import '../../timetable/domain/schedule.dart';
import '../domain/date_extractor.dart';
import '../domain/nl_deadline_parser.dart' show ExamDates;
import 'deadlines_repository.dart';

/// A deadline we could create from a screenshot's text: the extractor's
/// result tied to the photo it came from. Nothing is created until the user
/// taps Add (R-L6).
class MediaSuggestion {
  const MediaSuggestion({
    required this.kind,
    required this.date,
    required this.minutes,
    required this.title,
    required this.assetId,
    required this.classId,
  });

  final DeadlineKind kind;

  /// The calendar day (a plain local midnight, like stored deadlines).
  final DateTime date;

  /// Minutes of day; null = all-day.
  final int? minutes;
  final String title;
  final String assetId;

  /// The photo's class, else the class its text names; may be null.
  final String? classId;

  DateTime get dueAt => DateTime(
    date.year,
    date.month,
    date.day,
    (minutes ?? 0) ~/ 60,
    (minutes ?? 0) % 60,
  );

  /// Prefill for the quick-add sheet / the Add button.
  DeadlineDraft toDraft({List<int> reminders = const []}) => DeadlineDraft(
    classId: classId,
    kind: kind,
    title: title,
    dueAt: dueAt,
    allDay: minutes == null,
    source: DeadlineSource.screenshot,
    sourceMediaId: assetId,
    reminders: reminders,
  );
}

/// Turns stored OCR text into deadline suggestions on the fly (nothing is
/// persisted, so photos scanned before M4 get suggestions without a rescan).
class SuggestionService {
  SuggestionService(
    this._db,
    this._repo, {
    required this.classSlots,
    required this.examDates,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DeadlinesRepository _repo;
  final List<ClassSlot> Function() classSlots;
  final ExamDates Function() examDates;
  final DateTime Function() _clock;

  /// How many newest has_date items [forClasses] looks at.
  static const maxItemsScanned = 50;

  DateTime _now(DateTime? now) =>
      nowIst(clock: now == null ? _clock : () => now);

  /// Suggestions for one photo.
  ///  * R-L3: relative dates resolve against the photo's taken_at.
  ///  * R-L4: only today or later.
  ///  * R-L6: dismissed ones are hidden.
  ///  * R-L7: if the photo's class already has that deadline, the photo is
  ///    linked to it as an extra source and nothing is suggested.
  Future<List<MediaSuggestion>> forMedia(MediaItem m, {DateTime? now}) async {
    final text = m.ocrText;
    if (text == null || text.trim().isEmpty) return const [];
    final nowI = _now(now);
    final taken = m.takenAt == null
        ? nowI
        : nowIst(clock: () => m.takenAt!); // R-L3 reference
    final slots = classSlots();
    final found = extractDeadlines(
      text,
      takenAt: taken,
      classSlots: slots,
      examDates: examDates(),
    );
    if (found.isEmpty) return const [];

    final dismissed = await _repo.dismissedKeysFor(m.assetId);
    final knownIds = {for (final s in slots) ?s.classId};
    final out = <MediaSuggestion>[];
    for (final s in found) {
      if (s.isPast(nowI)) continue;
      final day = DateTime(s.date.year, s.date.month, s.date.day);
      if (dismissed.contains('${dayKey(day)}|${s.kind.name}')) continue;
      final classId =
          m.classId ?? (knownIds.contains(s.classId) ? s.classId : null);
      // R-L7: also when the class was only inferred from the text.
      if (classId != null) {
        final dup = await _repo.findDuplicate(classId, s.kind, day);
        if (dup != null) {
          await _repo.linkMedia(dup.id, m.assetId);
          continue;
        }
      }
      out.add(
        MediaSuggestion(
          kind: s.kind,
          date: day,
          minutes: s.minutes,
          title: s.title,
          assetId: m.assetId,
          classId: classId,
        ),
      );
    }
    return out;
  }

  /// Suggestions from the newest filed photos of [classIds] that carry the
  /// has_date tag (set by the scanner). Ignored, excluded and duplicate items
  /// are not filed, so they never come up.
  Future<List<MediaSuggestion>> forClasses(
    Set<String> classIds, {
    DateTime? now,
  }) async {
    if (classIds.isEmpty) return const [];
    // `tags` is stored as JSON text, e.g. ["has_date","blurry"], so a LIKE on
    // the quoted tag is exact enough and avoids loading every row.
    final rows =
        await (_db.select(_db.mediaItems)
              ..where(
                (m) =>
                    m.classId.isIn(classIds) &
                    m.status.isIn([
                      MediaStatus.auto.name,
                      MediaStatus.user.name,
                    ]) &
                    m.tags.like('%"has_date"%'),
              )
              ..orderBy([(m) => OrderingTerm.desc(m.takenAt)])
              ..limit(maxItemsScanned))
            .get();
    return [for (final m in rows) ...await forMedia(m, now: now)];
  }
}
