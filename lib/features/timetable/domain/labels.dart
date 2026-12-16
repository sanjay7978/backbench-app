// Pure Dart: display names shared by the review and home screens.

const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// 1 = Monday .. 7 = Sunday.
String weekdayName(int weekday) => weekdayNames[(weekday - 1) % 7];

String weekdayShort(int weekday) => weekdayName(weekday).substring(0, 3);

/// VTOP session kind code -> readable label.
String kindLabel(String kind) => switch (kind) {
  'TH' || 'ETH' => 'Theory',
  'LO' || 'ELA' => 'Lab',
  'SS' => 'Soft skill',
  _ => kind,
};
