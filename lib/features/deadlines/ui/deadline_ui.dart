import 'package:material_ui/material_ui.dart';

import '../../../core/db/enums.dart';

/// One icon per deadline kind, shared by lists, cards and the detail page.
IconData deadlineKindIcon(DeadlineKind k) => switch (k) {
  DeadlineKind.quiz => Icons.quiz_outlined,
  DeadlineKind.da => Icons.assignment_outlined,
  DeadlineKind.presentation => Icons.slideshow_outlined,
  DeadlineKind.lab => Icons.science_outlined,
  DeadlineKind.exam => Icons.school_outlined,
  DeadlineKind.review => Icons.rate_review_outlined,
  DeadlineKind.other => Icons.event_outlined,
};
