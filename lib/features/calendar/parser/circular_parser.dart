// Pure Dart (no Flutter): turns the text of a VIT academic-calendar circular
// (a table of Date | Day | Details rows) into a [PublishedCalendar] draft.
// Input is positioned text lines from OCR (tools/calendar/ocr_pdf.swift on a
// Mac), so the table is rebuilt from positions, not from PDF structure.

import '../domain/published_calendar.dart';

class TextRun {
  const TextRun({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.text,
  });

  /// Page points, origin top-left.
  final double x, y, w, h;
  final String text;

  double get cy => y + h / 2;

  factory TextRun.fromJson(Map<String, dynamic> j) => TextRun(
    x: (j['x'] as num).toDouble(),
    y: (j['y'] as num).toDouble(),
    w: (j['w'] as num).toDouble(),
    h: (j['h'] as num).toDouble(),
    text: j['t'] as String,
  );
}

class PdfPageText {
  const PdfPageText({
    required this.page,
    required this.width,
    required this.height,
    required this.runs,
  });

  final int page;
  final double width, height;
  final List<TextRun> runs;

  factory PdfPageText.fromJson(Map<String, dynamic> j) => PdfPageText(
    page: j['page'] as int,
    width: (j['width'] as num).toDouble(),
    height: (j['height'] as num).toDouble(),
    runs: [
      for (final r in j['runs'] as List)
        TextRun.fromJson(r as Map<String, dynamic>),
    ],
  );
}

/// One table row: the dates it covers and its Details text.
class CircularRow {
  const CircularRow(this.dates, this.details, {this.isRange = false});

  /// Single dates ("05.10.2026 & 06.10.2026") or [from, to] when [isRange].
  final List<DateTime> dates;
  final String details;
  final bool isRange;

  DateTime get from => dates.first;
  DateTime get to => dates.last;
}

class CircularParseResult {
  const CircularParseResult(this.calendar, this.rows, this.warnings);

  /// Null when the circular could not be understood (see [warnings]).
  final PublishedCalendar? calendar;
  final List<CircularRow> rows;
  final List<String> warnings;
}

final _date = r'(\d{1,2})\s*[.\-/]\s*(\d{1,2})\s*[.\-/]\s*(\d{4})';
final _dateRe = RegExp(_date);
// A whole cell of the Date column: one date, a range, or two dates.
final _dateCellRe = RegExp(
  '^$_date(?:\\s*(to|&|and|–|—|-)\\s*$_date)?\$',
  caseSensitive: false,
);
final _titleRe = RegExp(
  r'academic calendar for\s+(.+?semester)\s*(\d{4})\s*[-–]\s*(\d{2,4})',
  caseSensitive: false,
);
final _circularNoRe = RegExp(
  r'VIT/([A-Z]+)/Acad/\d{4}/\d+',
  caseSensitive: false,
);
final _issueDateRe = RegExp(r'^\d{2}-\d{2}-\d{4}$');

const _campusByCode = {
  'VLR': 'vellore',
  'CHN': 'chennai',
  'AP': 'ap',
  'BPL': 'bhopal',
};

// Rows that are notes on an ordinary class day.
const _infoWords = [
  'registration',
  'add/drop',
  'withdrawal',
  'payment',
  'fees',
  'last date',
  'wish list',
  'mock',
  'upload',
];

DateTime? _toDate(String d, String m, String y) {
  final dd = int.parse(d), mm = int.parse(m), yy = int.parse(y);
  if (mm < 1 || mm > 12 || dd < 1 || dd > 31) return null;
  final r = DateTime(yy, mm, dd);
  return r.month == mm ? r : null; // rejects 31.02
}

/// Removes "(Holiday)", "(No Instructional Day)", "(15 Days)" and the like.
String _cleanLabel(String s) => s
    .replaceAll(RegExp(r'\([^)]*\)'), '')
    .replaceAll(RegExp(r'\bfor the students\b', caseSensitive: false), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAll(RegExp(r'[\s/,-]+$'), '')
    .trim();

/// CAT1 / CAT2 from "Continuous Assessment Test -1", "... – II", "CAT-I".
String? _catName(String lower) {
  final m = RegExp(
    r'(?:continuous assessment test|\bcat)\s*[-–—]?\s*(ii|i|2|1)\b',
  ).firstMatch(lower);
  if (m == null) return null;
  return switch (m.group(1)) {
    'i' || '1' => 'CAT1',
    _ => 'CAT2',
  };
}

CircularParseResult parseCircular(List<PdfPageText> pages) {
  final warnings = <String>[];
  final runs = [for (final p in pages) ...p.runs];
  // Pages stack vertically so rows of later pages sort after earlier ones.
  final all = <TextRun>[];
  var offset = 0.0;
  for (final p in pages) {
    for (final r in p.runs) {
      all.add(
        TextRun(x: r.x, y: r.y + offset, w: r.w, h: r.h, text: r.text.trim()),
      );
    }
    offset += p.height;
  }

  // Header facts.
  String? semester, circularNo, issued, campus;
  for (final r in runs) {
    final t = r.text.trim();
    final tm = _titleRe.firstMatch(t);
    if (tm != null && semester == null) {
      final name = tm.group(1)!.replaceAll(RegExp(r'\s+'), ' ').trim();
      final words = name.split(' ');
      final titled = [
        for (final w in words)
          w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase(),
      ].join(' ');
      semester = '$titled ${tm.group(2)}-${tm.group(3)}';
    }
    final cm = _circularNoRe.firstMatch(t);
    if (cm != null && circularNo == null) {
      circularNo = cm.group(0);
      campus = _campusByCode[cm.group(1)!.toUpperCase()];
    }
    if (_issueDateRe.hasMatch(t) && issued == null) issued = t;
  }
  if (semester == null) warnings.add('Semester title not found.');
  campus ??= 'vellore';

  // Date-column cells are the row anchors.
  final anchors = <(TextRun, CircularRow)>[];
  for (final r in all) {
    final m = _dateCellRe.firstMatch(r.text);
    if (m == null) continue;
    final a = _toDate(m.group(1)!, m.group(2)!, m.group(3)!);
    final sep = m.group(4)?.toLowerCase();
    final b = sep == null
        ? null
        : _toDate(m.group(5)!, m.group(6)!, m.group(7)!);
    if (a == null || (sep != null && b == null)) {
      warnings.add('Unreadable date: "${r.text}"');
      continue;
    }
    final isRange = sep != null && sep != '&' && sep != 'and';
    anchors.add((r, CircularRow([a, ?b], '', isRange: isRange)));
  }
  if (anchors.isEmpty) {
    return CircularParseResult(null, const [], [
      ...warnings,
      'No dated rows found: is this an academic calendar circular?',
    ]);
  }
  // Real rows share the Date column's left edge; a lone date elsewhere
  // (the circular's issue date, top right) is not a row.
  final xs = anchors.map((a) => a.$1.x).toList()..sort();
  final colX = xs[xs.length ~/ 2];
  anchors.removeWhere((a) => (a.$1.x - colX).abs() > 40);
  anchors.sort((p, q) => p.$1.cy.compareTo(q.$1.cy));

  // Rows are ~15 pt apart; a Details line belongs to the nearest anchor if
  // it is within 3/4 of the typical gap (wrapped 2-line cells fit, the notes
  // under the table don't).
  final gaps = <double>[
    for (var i = 1; i < anchors.length; i++)
      anchors[i].$1.cy - anchors[i - 1].$1.cy,
  ]..sort();
  final gap = gaps.isEmpty ? 16.0 : gaps[gaps.length ~/ 2];
  final dateX = anchors.map((a) => a.$1.x).reduce((a, b) => a < b ? a : b);
  // Details is the right-most column: its lines start well right of the
  // Day column. Find its left edge from lines on anchor rows.
  final rightXs = <double>[];
  for (final r in all) {
    if (r.x <= dateX + 60 || _dateRe.hasMatch(r.text)) continue;
    for (final a in anchors) {
      if ((r.cy - a.$1.cy).abs() < gap / 2) rightXs.add(r.x);
    }
  }
  rightXs.sort();
  final detailsX = rightXs.isEmpty ? dateX + 200 : rightXs.last - 40;

  final parts = <int, List<TextRun>>{};
  for (final r in all) {
    if (r.x < detailsX || _dateCellRe.hasMatch(r.text)) continue;
    var best = -1;
    var bestD = double.infinity;
    for (var i = 0; i < anchors.length; i++) {
      final d = (r.cy - anchors[i].$1.cy).abs();
      if (d < bestD) {
        bestD = d;
        best = i;
      }
    }
    if (best >= 0 && bestD <= gap * 0.75) {
      parts.putIfAbsent(best, () => []).add(r);
    }
  }

  final rows = <CircularRow>[];
  for (var i = 0; i < anchors.length; i++) {
    final lines = (parts[i] ?? [])..sort((a, b) => a.y.compareTo(b.y));
    final details = lines.map((l) => l.text).join(' ').trim();
    if (details.isEmpty) {
      warnings.add('No details for ${anchors[i].$1.text}');
      continue;
    }
    final a = anchors[i].$2;
    rows.add(CircularRow(a.dates, details, isRange: a.isRange));
  }

  // Classify rows into events.
  DateTime? start, end, fatStart, nextTerm;
  final events = <CalendarEvent>[];
  final unknown = <String>[];
  void addEvent(CircularRow row, EventKind kind, String label, {String? exam}) {
    if (row.isRange) {
      events.add(
        CalendarEvent(
          from: row.from,
          to: row.to,
          kind: kind,
          label: label,
          exam: exam,
        ),
      );
    } else {
      for (final d in row.dates) {
        events.add(
          CalendarEvent(from: d, to: d, kind: kind, label: label, exam: exam),
        );
      }
    }
  }

  for (final row in rows) {
    final lower = row.details.toLowerCase();
    final label = _cleanLabel(row.details);
    if (lower.contains('commencement') && lower.contains('semester')) {
      if (lower.contains('tentative')) continue; // next semester
      start ??= row.from;
      addEvent(row, EventKind.info, label);
    } else if (lower.contains('commencement') && lower.contains('term')) {
      // Summer term etc. after this semester: marks where FAT must end.
      nextTerm ??= row.from;
    } else if (lower.contains('last instructional day')) {
      end = row.to;
      addEvent(row, EventKind.info, label);
    } else if (lower.contains('final assessment test') ||
        RegExp(r'\bfat\b').hasMatch(lower)) {
      fatStart = row.from;
      if (row.isRange) {
        addEvent(row, EventKind.exam, 'FAT', exam: 'FAT');
        fatStart = null; // range given: nothing to guess
      }
    } else if (_catName(lower) case final cat?) {
      addEvent(
        row,
        EventKind.exam,
        cat == 'CAT1' ? 'CAT-1' : 'CAT-2',
        exam: cat,
      );
    } else if (lower.contains('no instructional day')) {
      addEvent(row, EventKind.noInstruction, label);
    } else if (lower.contains('holiday') || lower.contains('vacation')) {
      addEvent(row, EventKind.holiday, label);
    } else if (_infoWords.any(lower.contains)) {
      addEvent(row, EventKind.info, label);
    } else {
      // e.g. "Ramzan", "Riviera 2027": no classes, but not marked as such.
      unknown.add(label);
      addEvent(row, EventKind.noInstruction, label);
    }
  }

  if (fatStart != null) {
    // The circular gives only FAT's first day ("schedule by CoE"): assume it
    // runs until the day before the next term, else three weeks.
    final until = nextTerm != null
        ? DateTime(nextTerm.year, nextTerm.month, nextTerm.day - 1)
        : DateTime(fatStart.year, fatStart.month, fatStart.day + 20);
    events.add(
      CalendarEvent(
        from: fatStart,
        to: until,
        kind: EventKind.exam,
        label: 'FAT',
        exam: 'FAT',
      ),
    );
    warnings.add(
      'FAT end date is not in the circular; using ${_dmy(until)} '
      '(day before the next term). Fix it when CoE announces the schedule.',
    );
  }
  if (unknown.isNotEmpty) {
    warnings.add(
      'Not marked as holiday or instructional, treated as no-instruction '
      'days: ${unknown.join('; ')}. Check these.',
    );
  }
  if (start == null) warnings.add('"Commencement of ... Semester" not found.');
  if (end == null) warnings.add('"Last instructional day" not found.');
  if (start == null || end == null || semester == null) {
    return CircularParseResult(null, rows, warnings);
  }
  if (!end.isAfter(start)) {
    warnings.add('Last instructional day is before the semester starts.');
    return CircularParseResult(null, rows, warnings);
  }

  // Events before the semester (registration) don't affect any class day.
  final kept = [
    for (final e in events)
      if (!e.to.isBefore(start)) e,
  ]..sort((a, b) => a.from.compareTo(b.from));

  final source = [
    'VIT circular',
    ?circularNo,
    if (issued != null) '($issued)',
  ].join(' ');

  return CircularParseResult(
    PublishedCalendar(
      campus: campus,
      semester: semester,
      source: source,
      start: start,
      end: end,
      events: kept,
    ),
    rows,
    warnings,
  );
}

String _dmy(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
