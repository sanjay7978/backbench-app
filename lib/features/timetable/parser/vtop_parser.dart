// Pure Dart (no Flutter). Parses text copied from VTOP's Time Table page.
import 'models.dart';
import 'regexes.dart';

const _days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

/// Never throws: bad input yields an empty/partial result plus warnings.
ParseResult parseVtopTimetable(String raw) {
  // Normalise line endings and non-breaking spaces (U+00A0) copied from HTML.
  final text = raw
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll(' ', ' ');
  final rawLines = text.split('\n');
  final lines = [
    for (final l in rawLines)
      if (l.trim().isNotEmpty) l.trim(),
  ];

  final warnings = <String>[];
  String? semester;
  for (final l in lines) {
    if (semesterRe.hasMatch(l)) {
      semester = l;
      break;
    }
  }

  final semesterStart = _earliestDate(lines);

  var courses = _parseCourses(lines, warnings);
  final grid = _parseGrid(rawLines, warnings);

  if (grid.found) {
    if (courses.isEmpty) {
      courses = _synthesizeCourses(grid.sessions);
      if (courses.isNotEmpty) {
        warnings.add('Course list not found; course details need review');
      }
    }
  } else if (courses.isNotEmpty) {
    warnings.add('Timetable grid not found');
  }

  // Attach classId by course code, only when the code is unambiguous.
  final idsByCode = <String, Set<String>>{};
  for (final c in courses) {
    if (c.classId != null) {
      (idsByCode[c.code] ??= {}).add(c.classId!);
    }
  }
  final sessions = [
    for (final s in grid.sessions)
      ParsedSession(
        weekday: s.weekday,
        startMin: s.startMin,
        endMin: s.endMin,
        slot: s.slot,
        courseCode: s.courseCode,
        kind: s.kind,
        venue: s.venue,
        classId: idsByCode[s.courseCode]?.length == 1
            ? idsByCode[s.courseCode]!.first
            : null,
      ),
  ];

  if (courses.isEmpty && sessions.isEmpty) {
    warnings.add('No timetable data recognised');
  }
  return ParseResult(
    semesterName: semester,
    semesterStart: semesterStart,
    courses: courses,
    sessions: sessions,
    warnings: warnings,
  );
}

const _months = {
  'Jan': 1,
  'Feb': 2,
  'Mar': 3,
  'Apr': 4,
  'May': 5,
  'Jun': 6,
  'Jul': 7,
  'Aug': 8,
  'Sep': 9,
  'Oct': 10,
  'Nov': 11,
  'Dec': 12,
};

/// Earliest date-only line like `02-Nov-2026` (date-times such as
/// `01-Nov-2026 12:04` don't match the anchored regex).
DateTime? _earliestDate(List<String> lines) {
  DateTime? best;
  for (final l in lines) {
    if (!dateOnlyRe.hasMatch(l)) continue;
    final month = _months[l.substring(3, 6)];
    if (month == null) continue;
    final d = DateTime(
      int.parse(l.substring(7)),
      month,
      int.parse(l.substring(0, 2)),
    );
    // DateTime normalises impossible dates (31-Feb); reject those.
    if (d.day != int.parse(l.substring(0, 2))) continue;
    if (best == null || d.isBefore(best)) best = d;
  }
  return best;
}

bool _isCourseOrClassId(String l) =>
    courseRe.hasMatch(l) || classIdRe.hasMatch(l);

List<ParsedCourse> _parseCourses(List<String> lines, List<String> warnings) {
  final courses = <ParsedCourse>[];
  var i = 0;
  while (i < lines.length) {
    final m = courseRe.firstMatch(lines[i]);
    if (m == null) {
      i++;
      continue;
    }
    final code = m.group(1)!;
    // Collapse runs of spaces (copy/paste often doubles them).
    final title = m.group(2)!.trim().replaceAll(RegExp(r'\s+'), ' ');
    var j = i + 1;
    String? type;
    if (j < lines.length && lines[j].startsWith('(')) {
      type = lines[j].replaceAll(RegExp(r'^[()\s]+|[()\s]+$'), '');
      j++;
    }
    // Skip credits/category/option lines up to the class id, but never run
    // into the next course.
    while (j < lines.length && !_isCourseOrClassId(lines[j])) {
      j++;
    }
    if (j >= lines.length || !classIdRe.hasMatch(lines[j])) {
      warnings.add('$code: class id not found');
      courses.add(ParsedCourse(code: code, title: title, type: type));
      i = j;
      continue;
    }
    final classId = lines[j];
    j++;

    // Each field is validated; on failure it stays null and the line is NOT
    // consumed, so one missing field can't shift all the later ones.
    String? next() => j < lines.length ? lines[j] : null;

    var slots = <String>[];
    final slotLine = next()?.replaceAll(RegExp(r'\s*-\s*$'), '').trim();
    // Internships and online courses have "NIL -" for the slot and "NIL" for
    // the room: no weekly class, and nothing missing.
    if (slotLine == 'NIL') {
      j++;
    } else if (slotLine != null && slotListRe.hasMatch(slotLine)) {
      slots = slotLine.split('+');
      j++;
    } else {
      warnings.add('$code: slots not found');
    }

    String? venue;
    final v = next();
    if (v == 'NIL') {
      j++;
    } else if (v != null && !_isCourseOrClassId(v) && venueRe.hasMatch(v)) {
      venue = v;
      j++;
    } else {
      warnings.add('$code: venue not found');
    }

    String? faculty;
    final f = next();
    if (f != null && !_isCourseOrClassId(f)) {
      final cleaned = f
          .replaceAll(RegExp(r'\s*-\s*$'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (cleaned.isNotEmpty) {
        faculty = cleaned;
        j++;
      }
    }
    if (faculty == null) warnings.add('$code: faculty not found');

    String? school;
    final s = next();
    // A school is a short uppercase word; a date/status line is not.
    if (s != null &&
        !_isCourseOrClassId(s) &&
        RegExp(r'^[A-Z]{2,}$').hasMatch(s)) {
      school = s;
      j++;
    } else {
      warnings.add('$code: school not found');
    }

    courses.add(
      ParsedCourse(
        code: code,
        title: title,
        type: type,
        classId: classId,
        slots: slots,
        venue: venue,
        faculty: faculty,
        school: school,
      ),
    );
    i = j;
  }
  return courses;
}

class _Grid {
  _Grid(this.sessions, this.found);
  final List<ParsedSession> sessions;
  final bool found;
}

int? _toMin(String s) {
  final m = timeRe.firstMatch(s);
  if (m == null) return null;
  final h = int.parse(m.group(1)!), min = int.parse(m.group(2)!);
  return h * 60 + min;
}

_Grid _parseGrid(List<String> rawLines, List<String> warnings) {
  // Only tab-separated lines belong to the grid.
  final rows = [
    for (final l in rawLines)
      if (l.contains('\t')) [for (final c in l.split('\t')) c.trim()],
  ];
  // kind ("THEORY"/"LAB") -> per-column (start, end) minutes, null = no class.
  final times = <String, List<(int, int)?>>{};
  final sessions = <ParsedSession>[];
  var found = false;
  int? day;

  for (var idx = 0; idx < rows.length; idx++) {
    final r = rows[idx];
    if (r.length < 2) continue;
    if ((r[0] == 'THEORY' || r[0] == 'LAB') && r[1] == 'Start') {
      found = true;
      if (idx + 1 >= rows.length || rows[idx + 1][0] != 'End') {
        warnings.add('${r[0]} end times not found');
        continue;
      }
      final starts = r.sublist(2);
      final ends = rows[idx + 1].sublist(1);
      times[r[0]] = [
        for (var c = 0; c < starts.length; c++)
          if (c < ends.length &&
              _toMin(starts[c]) != null &&
              _toMin(ends[c]) != null)
            (_toMin(starts[c])!, _toMin(ends[c])!)
          else
            null, // '-' / 'Lunch' columns
      ];
    } else if (_days.contains(r[0])) {
      found = true;
      day = _days.indexOf(r[0]) + 1;
      sessions.addAll(_collect(day, r[1], r.sublist(2), times));
    } else if (r[0] == 'LAB' && day != null) {
      // The LAB row under a day has no day/kind prefix: cells start at r[1].
      sessions.addAll(_collect(day, 'LAB', r.sublist(1), times));
    }
  }
  return _Grid(sessions, found);
}

List<ParsedSession> _collect(
  int day,
  String kind,
  List<String> cells,
  Map<String, List<(int, int)?>> times,
) {
  final cols = times[kind];
  if (cols == null) return const [];
  final out = <ParsedSession>[];
  for (var c = 0; c < cells.length && c < cols.length; c++) {
    final m = cellRe.firstMatch(cells[c]);
    final t = cols[c];
    if (m == null || t == null) continue;
    out.add(
      ParsedSession(
        weekday: day,
        startMin: t.$1,
        endMin: t.$2,
        slot: m.group(1)!,
        courseCode: m.group(2)!,
        kind: m.group(3)!,
        venue: m.group(4)!,
      ),
    );
  }
  return out;
}

/// Grid-only paste: build a placeholder course per distinct code so the
/// review screen has something to edit.
List<ParsedCourse> _synthesizeCourses(List<ParsedSession> sessions) {
  final order = <String>[];
  final slots = <String, List<String>>{};
  final venues = <String, String>{};
  for (final s in sessions) {
    if (!slots.containsKey(s.courseCode)) order.add(s.courseCode);
    final list = slots.putIfAbsent(s.courseCode, () => []);
    if (!list.contains(s.slot)) list.add(s.slot);
    venues.putIfAbsent(s.courseCode, () => s.venue);
  }
  return [
    for (final code in order)
      ParsedCourse(
        code: code,
        title: 'Unknown',
        // No class id: the repository assigns a per-semester local one on save.
        slots: slots[code]!,
        venue: venues[code],
      ),
  ];
}
