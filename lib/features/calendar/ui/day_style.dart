import 'package:material_ui/material_ui.dart';

import '../domain/calendar_day.dart';

/// Background colour of a day, taken from the theme so dark mode works.
Color dayKindColor(ColorScheme s, DayKind k) => switch (k) {
  DayKind.instructional => s.surface,
  DayKind.holiday => s.tertiaryContainer,
  DayKind.noInstruction => s.secondaryContainer,
  DayKind.exam => s.errorContainer,
  DayKind.weekend => s.surfaceContainerHighest,
};

String dayKindName(DayKind k) => switch (k) {
  DayKind.instructional => 'Instructional',
  DayKind.holiday => 'Holiday',
  DayKind.noInstruction => 'No instruction',
  DayKind.exam => 'Exam',
  DayKind.weekend => 'Weekend',
};

const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];
