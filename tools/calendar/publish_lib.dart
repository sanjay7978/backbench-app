// Pure helpers for tools/calendar/publish.dart (no dart:io, so they are unit
// tested in test/tools/publish_lib_test.dart).

import 'dart:convert';

import 'package:backbench/features/calendar/domain/published_calendar.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
];

String _d(DateTime d) => '${d.day} ${_months[d.month - 1]}';
String _dy(DateTime d) => '${_d(d)} ${d.year}';
DateTime _date(DateTime d) => DateTime(d.year, d.month, d.day);

String _range(CalendarEvent e) =>
    e.from == e.to ? _d(e.from) : '${_d(e.from)} – ${_d(e.to)}';

CalendarEvent? _exam(PublishedCalendar c, String name) {
  for (final e in c.events) {
    if (e.kind == EventKind.exam && e.exam == name) return e;
  }
  return null;
}

/// Problems that must stop a publish. Empty list = fine.
List<String> validatePublished(PublishedCalendar c) {
  final errors = <String>[];
  final start = _date(c.start), end = _date(c.end), last = _date(c.lastDay);
  if (c.semester.trim().isEmpty) errors.add('Semester name is empty.');
  if (c.campus.trim().isEmpty) errors.add('Campus is empty.');
  if (!start.isBefore(end)) {
    errors.add('Start (${_dy(start)}) must be before end (${_dy(end)}).');
  }
  final cat1 = _exam(c, 'CAT1'), cat2 = _exam(c, 'CAT2');
  final fat = _exam(c, 'FAT');
  for (final e in [cat1, cat2, fat].whereType<CalendarEvent>()) {
    if (_date(e.from).isBefore(start) || _date(e.to).isAfter(last)) {
      errors.add('${e.exam} (${_range(e)}) is outside the semester.');
    }
  }
  if (cat1 != null && cat2 != null && !cat1.from.isBefore(cat2.from)) {
    errors.add('CAT-1 must come before CAT-2.');
  }
  if (fat != null) {
    final prev = cat2 ?? cat1;
    if (prev != null && !fat.from.isAfter(prev.to)) {
      errors.add(
        'FAT must come after ${prev.exam == 'CAT2' ? 'CAT-2' : 'CAT-1'}.',
      );
    }
  }
  final earliest = start.subtract(const Duration(days: 7));
  for (final e in c.events) {
    if (_date(e.from).isBefore(earliest) || _date(e.to).isAfter(last)) {
      errors.add('Event "${e.label}" (${_range(e)}) is outside the semester.');
    }
  }
  return errors;
}

/// Human-readable summary the admin checks before confirming.
String formatSummary(PublishedCalendar c, List<String> warnings) {
  final b = StringBuffer()
    ..writeln('Semester : ${c.semester}')
    ..writeln('Campus   : ${c.campus}')
    ..writeln('Source   : ${c.source}')
    ..writeln('Classes  : ${_dy(c.start)} to ${_dy(c.end)}');
  for (final (name, label) in [
    ('CAT1', 'CAT-1'),
    ('CAT2', 'CAT-2'),
    ('FAT', 'FAT'),
  ]) {
    final e = _exam(c, name);
    b.writeln(
      '$label${' ' * (9 - label.length)}: ${e == null ? 'NOT FOUND' : _range(e)}',
    );
  }
  b.writeln('\nHolidays and no-instruction days:');
  final off = c.events.where(
    (e) => e.kind == EventKind.holiday || e.kind == EventKind.noInstruction,
  );
  for (final e in off) {
    final tag = e.kind == EventKind.holiday ? 'holiday' : 'no classes';
    b.writeln('  ${_range(e).padRight(16)} $tag: ${e.label}');
  }
  if (off.isEmpty) b.writeln('  (none)');

  final perMonth = <String, int>{};
  for (final day in c.expand().days) {
    if (day.kind.name != 'instructional') continue;
    final key = '${_months[day.date.month - 1]} ${day.date.year}';
    perMonth[key] = (perMonth[key] ?? 0) + 1;
  }
  b.writeln('\nInstructional days per month:');
  perMonth.forEach((m, n) => b.writeln('  $m: $n'));

  if (warnings.isNotEmpty) {
    b.writeln('\n!!! WARNINGS (check the PDF and the draft JSON) !!!');
    for (final w in warnings) {
      b.writeln('  !! $w');
    }
  }
  return b.toString();
}

/// Version to publish: one more than the stored one, else 1.
/// [responseBody] is the JSON of the "select=version" GET.
int nextVersion(String responseBody) {
  final rows = jsonDecode(responseBody) as List;
  if (rows.isEmpty) return 1;
  return ((rows.first as Map)['version'] as int) + 1;
}

/// Query string (after the URL) for the version lookup.
String versionQuery(String campus, String semester) =>
    'campus=eq.${Uri.encodeQueryComponent(campus)}'
    '&semester=eq.${Uri.encodeQueryComponent(semester)}&select=version';

Uri versionUri(String baseUrl, String campus, String semester) => Uri.parse(
  '$baseUrl/rest/v1/academic_calendars?${versionQuery(campus, semester)}',
);

Uri upsertUri(String baseUrl) => Uri.parse(
  '$baseUrl/rest/v1/academic_calendars?on_conflict=campus,semester',
);

/// Headers for every request; the key is the service-role key.
Map<String, String> authHeaders(String key) => {
  'apikey': key,
  'Authorization': 'Bearer $key',
};

const upsertPreferHeader = 'resolution=merge-duplicates,return=minimal';

/// JSON body of the upsert.
String upsertBody(PublishedCalendar c) {
  String ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  return jsonEncode({
    'campus': c.campus,
    'semester': c.semester,
    'version': c.version,
    'start_date': ymd(c.start),
    'end_date': ymd(c.end),
    'data': c.toJson(),
  });
}
