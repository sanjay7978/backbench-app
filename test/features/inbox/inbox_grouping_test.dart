import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/inbox/domain/inbox_grouping.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  DateTime istAt(int d, int h, int m) =>
      tz.TZDateTime(tz.getLocation('Asia/Kolkata'), 2026, 12, d, h, m).toUtc();

  MediaItem item(String id, DateTime? t, String? sug) => MediaItem(
    assetId: id,
    source: MediaSource.camera,
    takenAt: t,
    suggestedClassId: sug,
    isScreenshot: false,
    status: MediaStatus.inbox,
    userCorrected: false,
    pipelineVersion: 0,
    tags: const [],
    lastSeenAt: DateTime.utc(2026, 12, 16),
  );

  test('groups by IST day and class; unsuggested go to Other', () {
    final groups = groupInbox([
      item('a', istAt(1, 16, 30), 'X'),
      item('b', istAt(1, 16, 44), 'X'),
      item('c', istAt(1, 16, 40), 'Y'),
      item('d', istAt(2, 9, 0), 'X'),
      item('e', istAt(1, 10, 0), null),
      item('f', null, 'X'),
    ]);
    expect(
      [
        for (final g in groups)
          '${g.classId}:${[for (final m in g.items) m.assetId].join(',')}',
      ],
      ['X:d', 'X:b,a', 'Y:c', 'null:e,f'],
    );
    expect(groups.last.isOther, isTrue);
  });

  test('day boundary is IST, not UTC', () {
    // 00:30 IST on the 2nd is still the 1st in UTC.
    final groups = groupInbox([
      item('a', istAt(2, 0, 30), 'X'),
      item('b', istAt(1, 23, 50), 'X'),
    ]);
    expect(groups, hasLength(2));
  });

  test('label shows IST date and time range', () {
    final g = groupInbox([
      item('a', istAt(1, 16, 30), 'X'),
      item('b', istAt(1, 16, 44), 'X'),
    ]).single;
    expect(groupWhenLabel(g), 'Tue 1 Dec · 16:30–16:44');
    final one = groupInbox([item('a', istAt(1, 16, 30), 'X')]).single;
    expect(groupWhenLabel(one), 'Tue 1 Dec · 16:30');
  });

  test('empty input gives no groups', () => expect(groupInbox([]), isEmpty));
}
