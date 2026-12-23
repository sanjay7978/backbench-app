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
    String folder = 'DCIM/Camera/',
    MediaSource source = MediaSource.camera,
  }) => MediaItem(
    assetId: id,
    source: source,
    relativePath: folder,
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
    String? slot,
  }) => PhotoEvidenceRow(
    assetId: id,
    slotClassId: slot,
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

  test('similarTo: same session only, never itself or other sessions', () {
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
    // 'e' has no session key, so it is not joined to a photo that has one.
    expect(similarTo(entries[4], entries), isEmpty);
  });

  group('groupTakenTogether', () {
    List<List<String>> ids(
      List<MediaItem> items, [
      Map<String, PhotoEvidenceRow> evidence = const {},
    ]) => [
      for (final g in groupTakenTogether(buildEntries(items, evidence)))
        [for (final e in g.entries) e.assetId],
    ];

    test('same folder, each less than 12 minutes after the last', () {
      expect(
        ids([
          item('d', ist(16, 23, 12)), // exactly 12 min after c: new card
          item('c', ist(16, 23, 0)),
          item('b', ist(16, 22, 49)),
          item('a', ist(16, 22, 41)),
        ]),
        [
          ['d'],
          ['c', 'b', 'a'],
        ],
      );
    });

    test('other folders, days and undated photos stay apart', () {
      expect(
        ids([
          item('next', ist(17, 0, 1)),
          item('late', ist(16, 23, 58)),
          item('shot', ist(16, 23, 57), folder: 'Pictures/Screenshots/'),
          item('u1', null),
          item('u2', null),
        ]),
        [
          ['next'],
          ['late'],
          ['shot'],
          ['u1'],
          ['u2'],
        ],
      );
    });

    test('a dated notice keeps its own card', () {
      expect(
        ids([
          item('a', ist(14, 9, 0)),
          item('n', ist(14, 9, 1), tags: ['has_date']),
          item('b', ist(14, 9, 2)),
        ]),
        [
          ['a', 'b'],
          ['n'],
        ],
      );
    });

    test('forwards received together keep their own cards', () {
      expect(
        ids([
          item('w2', ist(2, 9, 37), source: MediaSource.whatsapp),
          item('w1', ist(2, 9, 36), source: MediaSource.whatsapp),
        ]),
        [
          ['w2'],
          ['w1'],
        ],
      );
    });

    test('two class slots are never joined, even in one session', () {
      expect(
        ids(
          [
            item('b2', ist(14, 9, 4)),
            item('b1', ist(14, 9, 1)),
            item('gap', ist(14, 8, 55)),
            item('a1', ist(14, 8, 49)),
          ],
          {
            'a1': ev('a1', session: 's', slot: 'A'),
            'gap': ev('gap', session: 's'),
            'b1': ev('b1', session: 's', slot: 'B'),
            'b2': ev('b2', session: 's', slot: 'B'),
          },
        ),
        [
          ['b2', 'b1'],
          ['gap', 'a1'],
        ],
      );
    });

    test('the group asks Keep if any photo does; chips are voted', () {
      final g = groupTakenTogether(
        buildEntries(
          [
            item('a', ist(14, 9, 0)),
            item('b', ist(14, 9, 1)),
            item('c', ist(14, 9, 2)),
          ],
          {
            'a': ev('a', bucket: 'review_course', top: 'X', second: 'Y'),
            'b': ev('b', bucket: 'review_keep', top: 'Z', second: 'Y'),
            'c': ev('c', bucket: 'review_course', top: 'Z'),
          },
        ),
      ).single;
      expect(g.kind, ReviewKind.keep);
      expect(g.chips, ['Z', 'X']); // Z 4, X 2, Y 2 (X was seen first)
    });
  });
}
