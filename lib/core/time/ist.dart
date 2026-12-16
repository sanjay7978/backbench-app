import 'package:timezone/timezone.dart' as tz;

/// All app times are Asia/Kolkata. Requires `tz.initializeTimeZones()` first
/// (done in main.dart and in tests that use [ist]).
tz.Location get ist => tz.getLocation('Asia/Kolkata');

/// Current time in IST. [clock] can be injected in tests.
tz.TZDateTime nowIst({DateTime Function()? clock}) =>
    tz.TZDateTime.from((clock ?? DateTime.now)(), ist);

/// Minutes since midnight of the given wall-clock time.
int minutesOfDay(DateTime t) => t.hour * 60 + t.minute;

/// 480 -> "08:00".
String formatMinutes(int min) =>
    '${(min ~/ 60).toString().padLeft(2, '0')}:${(min % 60).toString().padLeft(2, '0')}';

const _dayCodes = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

/// VTOP day code ("MON".."SUN") -> DateTime.weekday (1..7), or null.
int? weekdayFromCode(String code) {
  final i = _dayCodes.indexOf(code.trim().toUpperCase());
  return i < 0 ? null : i + 1;
}

/// DateTime.weekday (1..7) -> VTOP day code.
String codeFromWeekday(int weekday) {
  if (weekday < 1 || weekday > 7) {
    throw RangeError.range(weekday, 1, 7, 'weekday');
  }
  return _dayCodes[weekday - 1];
}
