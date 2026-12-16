import 'package:backbench/core/time/ist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  test('minutesOfDay and formatMinutes', () {
    expect(minutesOfDay(DateTime(2026, 1, 1, 9, 5)), 545);
    expect(formatMinutes(480), '08:00');
    expect(formatMinutes(545), '09:05');
    expect(formatMinutes(0), '00:00');
  });

  test('day code mapping', () {
    expect(weekdayFromCode('MON'), DateTime.monday);
    expect(weekdayFromCode('sun'), DateTime.sunday);
    expect(weekdayFromCode('XYZ'), isNull);
    expect(codeFromWeekday(3), 'WED');
    for (var d = 1; d <= 7; d++) {
      expect(weekdayFromCode(codeFromWeekday(d)), d);
    }
    expect(() => codeFromWeekday(8), throwsRangeError);
  });

  test('nowIst converts a UTC clock to IST', () {
    final t = nowIst(clock: () => DateTime.utc(2026, 12, 16, 3, 30));
    expect(t.hour, 9);
    expect(t.minute, 0);
    expect(t.timeZoneOffset, const Duration(hours: 5, minutes: 30));
  });
}
