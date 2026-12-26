import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../domain/calendar_day.dart';

/// Background colour of a day.
Color dayKindColor(AppColors c, DayKind k) => switch (k) {
  DayKind.instructional => c.card,
  DayKind.weekend => c.soft,
  _ => dayKindColorOrNull(k)!,
};

/// The accent of a special day; null for class days and weekends.
Color? dayKindColorOrNull(DayKind k) => switch (k) {
  DayKind.holiday => Accents.lilac,
  DayKind.noInstruction => Accents.sky,
  DayKind.exam => Accents.coral,
  DayKind.instructional || DayKind.weekend => null,
};

/// Text colour on [dayKindColor].
Color onDayKindColor(AppColors c, DayKind k) => switch (k) {
  DayKind.instructional || DayKind.weekend => c.ink,
  _ => Accents.ink,
};

String dayKindName(DayKind k) => switch (k) {
  DayKind.instructional => 'Class day',
  DayKind.holiday => 'Holiday',
  DayKind.noInstruction => 'No classes',
  DayKind.exam => 'Exam',
  DayKind.weekend => 'Weekend',
};
