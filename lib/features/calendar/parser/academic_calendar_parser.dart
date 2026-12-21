// Pure Dart (no Flutter): turns the positioned text of a VIT academic
// calendar PDF into one entry per day.

import '../domain/calendar_day.dart';

/// One piece of text on a PDF page. Coordinates are page points with the
/// origin at the TOP-LEFT (y grows downwards).
class TextRun {
  const TextRun({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.text,
  });
  final double x, y, w, h;
  final String text;
}

class PdfPageText {
  const PdfPageText({
    required this.page,
    required this.width,
    required this.height,
    required this.runs,
  });

  /// 1-based page number.
  final int page;
  final double width, height;
  final List<TextRun> runs;
}

// TODO(A): real parser built against the VIT PDF sample. Until then this only
// fills weekends so the rest of the feature can be built and tested.
ParsedAcademicCalendar parseAcademicCalendar(List<PdfPageText> pages) {
  return const ParsedAcademicCalendar(
    warnings: ['Calendar layout not recognised yet'],
  );
}
