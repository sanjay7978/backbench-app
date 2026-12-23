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

  group('splitInbox', () {
    tz.TZDateTime now() => tz.TZDateTime(loc, 2026, 12, 20, 18);
    List<String> ids(List<ReviewEntry> es) => [for (final e in es) e.assetId];
    // d1 = 1 December ... d10: one card per day, newest first as the DB gives.
    List<MediaItem> days(int from, int to) => [
      for (var d = to; d >= from; d--) item('d$d', ist(d, 9, 0)),
    ];

    test('a short Inbox is shown whole', () {
      final s = splitInbox(buildEntries(days(1, 3), {}), now(), maxCards: 3);
      expect(ids(s.shown), ['d3', 'd2', 'd1']);
      expect(s.older, isEmpty);
    });

    test('newest cards first; the rest wait, nothing is lost', () {
      final all = buildEntries(days(1, 10), {});
      final s = splitInbox(all, now(), maxCards: 3);
      expect(ids(s.shown), ['d10', 'd9', 'd8']);
      expect(s.older, hasLength(7));
      expect({...ids(s.shown), ...ids(s.older)}, ids(all).toSet());
      // d10 answered: d7 moves up.
      final next = splitInbox(all.sublist(1), now(), maxCards: 3);
      expect(ids(next.shown), ['d9', 'd8', 'd7']);
    });

    test('photos taken together are one card and stay together', () {
      final s = splitInbox(
        buildEntries([
          item('c', ist(19, 9, 0)),
          item('b3', ist(18, 9, 6)),
          item('b2', ist(18, 9, 3)),
          item('b1', ist(18, 9, 0)),
          item('a', ist(17, 9, 0)),
        ], {}),
        now(),
        maxCards: 2,
      );
      expect(ids(s.shown), ['c', 'b3', 'b2', 'b1']);
      expect(s.cards, hasLength(2));
      expect(ids(s.older), ['a']);
    });

    test('a notice of the last 7 days goes first, an old one does not', () {
      final s = splitInbox(
        buildEntries([
          item('new2', ist(20, 9, 0)),
          item('new1', ist(19, 9, 0)),
          item('quiz', ist(15, 9, 0), tags: ['has_date']),
          item('oldquiz', ist(2, 9, 0), tags: ['has_date']),
        ], {}),
        now(),
        maxCards: 2,
      );
      expect(ids(s.shown), ['new2', 'quiz']);
      expect(ids(s.older), ['new1', 'oldquiz']);
    });

    test('undated photos wait until the dated ones are done', () {
      final s = splitInbox(
        buildEntries([item('d', ist(1, 9, 0)), item('u', null)], {}),
        now(),
        maxCards: 1,
      );
      expect(ids(s.shown), ['d']);
      expect(ids(s.older), ['u']);
    });
  });
}
