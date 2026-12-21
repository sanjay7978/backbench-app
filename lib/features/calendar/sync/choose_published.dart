import '../domain/published_calendar.dart';

/// "Winter  Semester 2026–27" and "winter semester 2026-27" compare equal.
String normaliseSemesterName(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'[–—‐-]'), '-')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Picks the calendar for this student: the one named like their imported
/// timetable's semester, otherwise the one running around [today]
/// (from 60 days before it starts until its last day), otherwise null.
PublishedCalendar? choosePublished(
  List<PublishedCalendar> list, {
  String? activeSemesterName,
  required DateTime today,
}) {
  if (activeSemesterName != null) {
    final want = normaliseSemesterName(activeSemesterName);
    for (final c in list) {
      if (normaliseSemesterName(c.semester) == want) return c;
    }
  }
  final day = DateTime(today.year, today.month, today.day);
  for (final c in list) {
    final from = c.start.subtract(const Duration(days: 60));
    if (!day.isBefore(from) && !day.isAfter(c.lastDay)) return c;
  }
  return null;
}
