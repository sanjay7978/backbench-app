import 'dart:convert';
import 'dart:io';

import 'package:backbench/features/calendar/domain/published_calendar.dart';
import 'package:backbench/features/calendar/parser/circular_parser.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tools/calendar/publish_lib.dart';

void main() {
  late PublishedCalendar cal;
  late List<String> warnings;
  setUpAll(() {
    final pages = [
      for (final p in jsonDecode(
        File('test/fixtures/academic_calendar/winter_2026_27_vellore_ocr.json')
            .readAsStringSync(),
      ) as List)
        PdfPageText.fromJson(p as Map<String, dynamic>),
    ];
    final r = parseCircular(pages);
    cal = r.calendar!;
    warnings = r.warnings;
  });

  PublishedCalendar tweak({
    String? semester,
    DateTime? start,
    DateTime? end,
    List<CalendarEvent>? events,
  }) => PublishedCalendar(
    campus: cal.campus,
    semester: semester ?? cal.semester,
    source: cal.source,
    start: start ?? cal.start,
    end: end ?? cal.end,
    events: events ?? cal.events,
  );

  CalendarEvent ev(String exam, DateTime from, DateTime to) => CalendarEvent(
    from: from,
    to: to,
    kind: EventKind.exam,
    label: exam,
    exam: exam,
  );

  test('the real circular validates', () {
    expect(validatePublished(cal), isEmpty);
  });

  test('summary has exams, holidays, per-month counts and warnings', () {
    final s = formatSummary(cal, ['check page 2']);
    expect(s, contains('CAT-1'));
    expect(s, contains('24 Jan – 31 Jan'));
    expect(s, contains(cal.semester));
    expect(s, contains('Instructional days per month'));
    expect(s, contains('holiday'));
    expect(s, contains('WARNINGS'));
    expect(s, contains('check page 2'));
    expect(formatSummary(cal, warnings), contains('Source'));
  });

  test('validation failures', () {
    expect(validatePublished(tweak(semester: ' ')), isNotEmpty);
    expect(validatePublished(tweak(end: cal.start)), isNotEmpty);
    final others = cal.events.where((e) => e.exam == null).toList();
    // CAT-2 before CAT-1.
    expect(
      validatePublished(
        tweak(
          events: [
            ...others,
            ev('CAT1', DateTime(2027, 3, 1), DateTime(2027, 3, 5)),
            ev('CAT2', DateTime(2027, 2, 1), DateTime(2027, 2, 5)),
          ],
        ),
      ).join(),
      contains('CAT-1 must come before CAT-2'),
    );
    // FAT before CAT-2.
    expect(
      validatePublished(
        tweak(
          events: [
            ...others,
            ev('CAT2', DateTime(2027, 3, 1), DateTime(2027, 3, 5)),
            ev('FAT', DateTime(2027, 2, 1), DateTime(2027, 2, 5)),
          ],
        ),
      ).join(),
      contains('FAT must come after'),
    );
    // Event far outside the semester.
    expect(
      validatePublished(
        tweak(
          events: [
            ...others,
            CalendarEvent(
              from: DateTime(2020, 1, 1),
              to: DateTime(2020, 1, 1),
              kind: EventKind.holiday,
              label: 'Old',
            ),
          ],
        ),
      ).join(),
      contains('outside the semester'),
    );
  });

  test('nextVersion', () {
    expect(nextVersion('[]'), 1);
    expect(nextVersion('[{"version":3}]'), 4);
  });

  test('request builders', () {
    final u = versionUri(
      'https://x.supabase.co',
      'vellore',
      'Winter Semester 2026-27',
    );
    expect(u.path, '/rest/v1/academic_calendars');
    expect(u.queryParameters['campus'], 'eq.vellore');
    expect(u.queryParameters['semester'], 'eq.Winter Semester 2026-27');
    expect(u.queryParameters['select'], 'version');
    expect(
      upsertUri('https://x.supabase.co').query,
      'on_conflict=campus,semester',
    );
    final h = authHeaders('k');
    expect(h['apikey'], 'k');
    expect(h['Authorization'], 'Bearer k');
    final body = jsonDecode(upsertBody(cal.copyWith(version: 2))) as Map;
    expect(body['version'], 2);
    expect(body['campus'], cal.campus);
    expect(body['start_date'], isA<String>());
    expect((body['data'] as Map)['events'], isNotEmpty);
  });
}
