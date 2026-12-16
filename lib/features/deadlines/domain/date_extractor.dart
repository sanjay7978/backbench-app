// Pure Dart (no Flutter): OCR text -> deadline suggestions (SORTING_RULES
// R-L1..R-L5). Never auto-creates anything; callers show "Add / Edit / Dismiss".

import '../../../core/db/enums.dart';
import '../../timetable/domain/schedule.dart';
import 'nl_deadline_parser.dart';

class DeadlineSuggestion {
  const DeadlineSuggestion({
    required this.kind,
    required this.date,
    required this.minutes,
    required this.title,
    required this.courseCode,
    required this.classId,
    required this.lineIndex,
  });

  final DeadlineKind kind;

  /// IST calendar date (UTC-midnight DateTime).
  final DateTime date;

  /// Minutes of day, null = all-day.
  final int? minutes;

  /// The line holding the date, whitespace-collapsed, at most 60 chars (R-L5).
  final String title;

  /// Course code found on that line (or the nearest earlier line), upper case.
  final String? courseCode;

  /// classId (or course code) of the class that code belongs to, if known.
  final String? classId;
  final int lineIndex;

  /// R-L3 resolves against taken_at, so a suggestion can already be in the
  /// past by the time it is read; callers drop those with this.
  bool isPast(DateTime now) =>
      date.isBefore(DateTime.utc(now.year, now.month, now.day));
}

final _eventRe = RegExp(
  r'\b(?:quiz(?:zes)?|cat\s*-?\s*[12]?|fat|da|assignment|submission|deadline|due|presentation|ppt|review|viva|test|exam|record)\b',
  caseSensitive: false,
);
final _codeRe = RegExp(r'\b[A-Za-z]{4}\d{3}[A-Za-z]\b');
const _generic = ['submission', 'deadline', 'due'];

/// [takenAt] is the photo's IST wall-clock time (R-L2/R-L3 reference).
/// A date needs an event word on the same or the next line (R-L4). Dates
/// before the taken_at day are skipped; dates that are only past relative to
/// "now" are returned and can be dropped with [DeadlineSuggestion.isPast].
/// A bare weekday next to an explicit date ("10 Nov (Mon)") is ignored, and
/// a year-less numeric date needs a '/' ("18/11"), so "Module 3-4" is safe.
List<DeadlineSuggestion> extractDeadlines(
  String ocrText, {
  required DateTime takenAt,
  List<ClassSlot> classSlots = const [],
  ExamDates? examDates,
}) {
  final lines = ocrText.split(RegExp(r'\r?\n'));
  final takenDay = DateTime.utc(takenAt.year, takenAt.month, takenAt.day);
  final out = <DeadlineSuggestion>[];
  final seen = <String>{};

  String? codeFor(int i) {
    for (var j = i; j >= 0; j--) {
      final m = _codeRe.firstMatch(lines[j]);
      if (m != null) return m.group(0)!.toUpperCase();
    }
    return null;
  }

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (line.trim().isEmpty) continue;
    final code = codeFor(i);
    String? ctx;
    if (code != null) {
      for (final s in classSlots) {
        if (s.courseCode.toUpperCase() == code) {
          ctx = s.classId ?? s.courseCode;
          break;
        }
      }
    }
    final sc = scanText(
      line,
      ref: takenAt,
      classSlots: classSlots,
      examDates: examDates,
      classIdContext: ctx,
      strictNumeric: true,
    );
    final hits = sc.dates.where((d) => d.date != null).toList();
    if (hits.isEmpty) continue;

    // Event word on this line, else the next one.
    String? eventLine;
    if (_eventRe.hasMatch(line)) {
      eventLine = line;
    } else if (i + 1 < lines.length && _eventRe.hasMatch(lines[i + 1])) {
      eventLine = lines[i + 1];
    }
    if (eventLine == null) continue;

    final kind = eventLine == line
        ? sc.kind
        : scanText(eventLine, ref: takenAt, strictNumeric: true).kind;
    final byPriority = [...sc.times]
      ..sort((a, b) => b.priority.compareTo(a.priority));
    final minutes = byPriority.isEmpty ? null : byPriority.first.minutes;
    // generic words (due/deadline/submission) alone stay `other`.
    final lowered = eventLine.toLowerCase();
    final k = (kind == DeadlineKind.other && _generic.any(lowered.contains))
        ? DeadlineKind.other
        : kind;

    var title = line.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (title.length > 60) title = title.substring(0, 60).trim();

    for (final h in hits) {
      final d = h.date!;
      if (d.isBefore(takenDay)) continue;
      final id = '${d.toIso8601String()}|${k.name}';
      if (!seen.add(id)) continue;
      out.add(
        DeadlineSuggestion(
          kind: k,
          date: d,
          minutes: minutes,
          title: title,
          courseCode: code,
          // A course code above wins; else the subject the line names
          // ("Data privacy quiz 1 on 23rd dec" -> Data Privacy).
          classId: ctx ?? sc.inferredClassId,
          lineIndex: i,
        ),
      );
    }
  }
  return out;
}
