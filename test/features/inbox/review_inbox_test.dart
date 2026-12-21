import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/inbox/domain/review_inbox.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  late final tz.Location loc;
  setUpAll(() {
    tzdata.initializeTimeZones();
    loc = tz.getLocation('Asia/Kolkata');
  });

  DateTime ist(int d, int h, int m) =>
      tz.TZDateTime(loc, 2026, 12, d, h, m).toUtc();

  MediaItem item(
    String id,
    DateTime? t, {
    String? sug,
    String? sug2,
    DocType? doc,
    List<String> tags = const [],
  }) => MediaItem(
    assetId: id,
    source: MediaSource.camera,
    takenAt: t,
    suggestedClassId: sug,
    secondSuggestedClassId: sug2,
    docType: doc,
    isScreenshot: false,
    status: MediaStatus.inbox,
    userCorrected: false,
    pipelineVersion: 0,
    tags: tags,
    lastSeenAt: DateTime.utc(2026, 12, 16),
  );

  PhotoEvidenceRow ev(
    String id, {
    String? bucket,
    String? top,
    String? second,
    String? session,
  }) => PhotoEvidenceRow(
    assetId: id,
    bucket: bucket,
    topClassId: top,
    secondClassId: second,
    sessionKey: session,
  );

  test('rows without evidence behave like review_course with media chips', () {
    final e = buildEntries([item('a', ist(14, 9, 0), sug: 'X', sug2: 'Y')], {});
    expect(e.single.kind, ReviewKind.course);
    expect(e.single.chips, ['X', 'Y']);
    expect(e.single.sessionKey, isNull);
  });

  test(
    'evidence picks the kind and the chips; chips are distinct, max two',
    () {
      final items = [
        item('k', ist(14, 9, 0), sug: 'X'),
        item('c', ist(14, 9, 5), sug: 'Z'),
      ];
      final e = buildEntries(items, {
        'k': ev('k', bucket: 'review_keep', top: 'A', second: 'A'),
        'c': ev(
          'c',
          bucket: 'review_course',
          top: 'A',
          second: 'B',
          session: 's',
        ),
      });
      expect(e[0].kind, ReviewKind.keep);
      expect(e[0].chips, ['A', 'X']); // duplicate dropped, falls back to media
      expect(e[1].kind, ReviewKind.course);
      expect(e[1].chips, ['A', 'B']);
      expect(e[1].sessionKey, 's');
    },
  );

  test('days newest first, announcements first, then newest time first', () {
    final entries = buildEntries([
      item('old', ist(13, 10, 0)),
      item('a', ist(14, 9, 0)),
      item('b', ist(14, 11, 0)),
      item('n', ist(14, 8, 0), doc: DocType.announcement),
      item('d', ist(14, 7, 0), tags: ['has_date']),
      item('late', ist(13, 23, 50)),
      item('none', null),
    ], {});
    final days = groupByDay(entries);
    expect(days.map((d) => d.day?.day).toList(), [14, 13, null]);
    expect([for (final e in days[0].entries) e.assetId], ['n', 'd', 'b', 'a']);
    expect([for (final e in days[1].entries) e.assetId], ['late', 'old']);
  });

  test('IST day boundary, not UTC', () {
    // 00:30 IST on the 14th is still the 13th in UTC.
    final days = groupByDay(
      buildEntries([item('a', ist(14, 0, 30)), item('b', ist(13, 23, 50))], {}),
    );
    expect(days.map((d) => d.day!.day).toList(), [14, 13]);
  });

  test('day header: Today and weekday labels', () {
    final now = tz.TZDateTime(loc, 2026, 12, 14, 15);
    final days = groupByDay(
      buildEntries([
        item('a', ist(14, 9, 0)),
        item('b', ist(14, 10, 0)),
        item('c', ist(11, 10, 0)),
        item('u', null),
      ], {}),
    );
    expect(dayHeader(days[0], now), 'Today · 2 to review');
    expect(dayHeader(days[1], now), 'Fri 11 Dec · 1 to review');
    expect(dayHeader(days[2], now), 'Undated · 1 to review');
  });

  test('similarTo: same session key only, never itself or other sessions', () {
    final entries = buildEntries(
      [
        item('a', ist(14, 9, 0)),
        item('b', ist(14, 9, 3)),
        item('c', ist(14, 9, 6)),
        item('d', ist(14, 13, 0)),
        item('e', ist(14, 13, 5)),
      ],
      {
        'a': ev('a', session: 's1'),
        'b': ev('b', session: 's1'),
        'c': ev('c', session: 's1'),
        'd': ev('d', session: 's2'),
        'e': ev('e'),
      },
    );
    expect(similarTo(entries[0], entries).map((e) => e.assetId), ['b', 'c']);
    expect(similarTo(entries[3], entries), isEmpty);
    expect(similarTo(entries[4], entries), isEmpty); // no key, no similar
  });
}
