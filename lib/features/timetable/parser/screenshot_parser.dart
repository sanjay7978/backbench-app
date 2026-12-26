// Pure Dart: puts the readings of one or more VTOP screenshots together.
//
// Every screenshot is read more than once at different sizes, and pages
// overlap, so most facts are seen several times. The most supported value
// wins; what stays unclear becomes a warning for the review screen.

import '../domain/venue.dart';
import '../domain/vit_slots.dart';
import 'models.dart';
import 'vtop_screen_reader.dart';

export 'vtop_screen_reader.dart' show OcrWord;

/// Title of a course whose name was not in the screenshots; the paste parser
/// uses the same word.
const unknownTitle = 'Unknown';

/// Weighted votes for the value of one field.
class _Votes<T> {
  final _count = <T, int>{};

  void add(T? value, [int weight = 1]) {
    if (value != null) _count[value] = (_count[value] ?? 0) + weight;
  }

  int of(T value) => _count[value] ?? 0;
  Iterable<T> get values => _count.keys;

  /// The value with the most votes; [prefer] decides between equal ones
  /// (higher is better), then the first one seen.
  T? best([int Function(T)? prefer]) {
    T? out;
    for (final v in _count.keys) {
      if (out == null) {
        out = v;
        continue;
      }
      final d = of(v) - of(out);
      if (d > 0 || (d == 0 && prefer != null && prefer(v) > prefer(out))) {
        out = v;
      }
    }
    return out;
  }
}

/// All readings about one course.
class _Course {
  final title = _Votes<String>();
  final type = _Votes<String>();
  final classId = _Votes<String>();
  final faculty = _Votes<String>();
  final school = _Votes<String>();
  final venue = _Votes<String>();

  /// Slots as written in the list, e.g. "F1+TF1"; '' for NIL.
  final slots = _Votes<String>();
  final serial = _Votes<int>();
  var slotsUnclear = false;
}

/// [readings] holds the words of each reading. Never throws on odd input; an
/// unsupported picture gives an empty result.
ParseResult parseVtopScreenshots(List<List<OcrWord>> readings) {
  final read = [for (final words in readings) readVtopScreen(words)];
  final warnings = <String>[];

  // A row cut off at the top can lack its course: the class number tells.
  final codeOfId = <String, _Votes<String>>{};
  for (final r in read) {
    for (final row in r.rows) {
      if (row.classId != null) {
        (codeOfId[row.classId!] ??= _Votes()).add(row.code, row.weight);
      }
    }
  }
  final courses = <String, _Course>{};
  final nameless = <String>{};
  for (final r in read) {
    for (final row in r.rows) {
      final code = codeOfId[row.classId]?.best() ?? row.code;
      if (code == null) {
        nameless.add(row.classId!);
        continue;
      }
      final c = courses[code] ??= _Course();
      final w = row.weight;
      c.title.add(row.title, w);
      c.type.add(row.type, w);
      c.classId.add(row.classId, w);
      c.faculty.add(row.faculty, w);
      c.school.add(row.school, w);
      c.venue.add(row.venue, w);
      c.slots.add(row.slots?.join('+'), w);
      c.serial.add(row.serial);
      if (row.slotsUnclear) c.slotsUnclear = true;
    }
  }
  final hasList = courses.isNotEmpty;

  // A slot belongs to one course, and each cell of it is a vote.
  final codeOfSlot = <String, _Votes<String>>{};
  final kindOfSlot = <String, _Votes<String>>{};
  final roomOfSlot = <String, _Votes<String>>{};

  /// Most cells of a course seen in one reading, readable or not.
  final cellsSeen = <String, int>{};
  for (final r in read) {
    final seen = <String, int>{};
    for (final cell in r.cells) {
      final n = seen[cell.code] = (seen[cell.code] ?? 0) + 1;
      if (n > (cellsSeen[cell.code] ?? 0)) cellsSeen[cell.code] = n;
      final slot = cell.slot;
      if (slot == null) continue;
      (codeOfSlot[slot] ??= _Votes()).add(cell.code);
      (kindOfSlot[slot] ??= _Votes()).add(cell.kind);
      (roomOfSlot[slot] ??= _Votes()).add(cell.venue);
    }
  }
  final cellsOfCode = <String, int>{};
  for (final votes in codeOfSlot.values) {
    for (final code in votes.values) {
      cellsOfCode[code] = (cellsOfCode[code] ?? 0) + votes.of(code);
    }
  }
  final gridSlots = <String, List<String>>{};
  final owner = <String, String>{};
  for (final MapEntry(key: slot, value: votes) in codeOfSlot.entries) {
    final code = votes.best(
      (c) => (courses.containsKey(c) ? 1000 : 0) + cellsOfCode[c]!,
    )!;
    owner[slot] = code;
    (gridSlots[code] ??= []).add(slot);
  }
  for (final MapEntry(key: code, value: slots) in gridSlots.entries) {
    final c = courses[code] ??= _Course();
    for (final s in slots) {
      for (final room in roomOfSlot[s]!.values) {
        c.venue.add(room, roomOfSlot[s]!.of(room));
      }
    }
  }

  // The space before an initial is easily lost. The same teacher often has
  // more than one course, so the best spelling is shared.
  final spelling = <String, String>{};
  for (final c in courses.values) {
    for (final name in c.faculty.values) {
      final key = name.replaceAll(' ', '');
      if (name.length > (spelling[key]?.length ?? 0)) spelling[key] = name;
    }
  }

  final outCourses = <ParsedCourse>[];
  final sessions = <ParsedSession>[];
  for (final MapEntry(key: code, value: c) in courses.entries) {
    final grid = gridSlots[code] ?? const <String>[];
    final (slots, clear) = _slots(c, grid, owner, code);
    if (slots == null) {
      warnings.add('$code: slots not readable');
    } else if (!clear) {
      warnings.add('$code: check the slots (${slots.join('+')})');
    }

    final room = _room(c.venue);
    if (room == null && (slots?.isNotEmpty ?? false)) {
      warnings.add('$code: room not readable');
    }

    final rawTitle = c.title.best((t) => t.length);
    final title = rawTitle?.replaceAll(RegExp(r'[\s:-]+$'), '') ?? '';
    if (title.isEmpty) {
      if (hasList) warnings.add('$code: title not readable');
    } else if (rawTitle!.endsWith('-')) {
      // A last line such as "I" is often too small to be read.
      warnings.add('$code: the title may be cut off');
    }
    final course = ParsedCourse(
      code: code,
      title: title.isEmpty ? unknownTitle : title,
      type: c.type.best((t) => t.length),
      classId: c.classId.best(),
      slots: slots ?? const [],
      venue: room == 'NIL' ? null : room,
      faculty: spelling[_letters(c.faculty)],
      school: c.school.best(),
    );
    outCourses.add(course);

    final week = sessionsForSlots(course, course.slots);
    if ((cellsSeen[code] ?? 0) > week.length) {
      warnings.add('$code: a class in the weekly grid could not be read');
    }
    for (final s in week) {
      final kind = owner[s.slot] == code ? kindOfSlot[s.slot]?.best() : null;
      sessions.add(
        ParsedSession(
          weekday: s.weekday,
          startMin: s.startMin,
          endMin: s.endMin,
          slot: s.slot,
          courseCode: s.courseCode,
          kind: kind ?? s.kind,
          venue: owner[s.slot] == code
              ? _roomInSlot(roomOfSlot[s.slot]!, s.venue)
              : s.venue,
          classId: s.classId,
        ),
      );
    }
  }
  sessions.sort(compareSessions);

  for (final code in cellsSeen.keys) {
    if (!courses.containsKey(code)) {
      warnings.add('$code: a class in the weekly grid could not be read');
    }
  }
  final missing = _missingRows(read, courses);
  if (missing > 0) {
    warnings.add(
      '$missing course${missing == 1 ? ' is' : 's are'} not in the '
      'screenshots. Add one that shows the whole list.',
    );
  } else if (nameless.isNotEmpty) {
    warnings.add('The course name is cut off for ${nameless.join(', ')}');
  } else if (hasList && !read.any((r) => r.showsListEnd)) {
    warnings.add(
      'The end of the course list is not in the screenshots. Check that no '
      'course is missing.',
    );
  }

  return ParseResult(
    semesterStart: _start(read),
    courses: outCourses,
    sessions: sessions,
    warnings: warnings,
  );
}

List<String> _split(String slots) =>
    slots.isEmpty ? const [] : slots.split('+');

/// The slots of a course, and whether list and grid leave no doubt.
(List<String>?, bool) _slots(
  _Course c,
  List<String> grid,
  Map<String, String> owner,
  String code,
) {
  final listed = c.slots.best(
    (s) =>
        _split(s).where(grid.contains).length * 10 +
        (_pairsFit(_split(s)) ? 1 : 0),
  );
  if (listed == null) {
    if (grid.isEmpty) return (null, false);
    final sorted = [...grid]
      ..sort((a, b) {
        final d = a.length.compareTo(b.length);
        return d != 0 ? d : a.compareTo(b);
      });
    return (sorted, _pairsFit(sorted) && !c.slotsUnclear);
  }
  final fromList = [
    for (final s in {..._split(listed)})
      // The grid shows this slot with another course: misread in the list.
      if (owner[s] == null || owner[s] == code) s,
  ];
  final extra = [
    for (final s in grid)
      if (!fromList.contains(s)) s,
  ];
  final slots = [...fromList, ...extra];
  final unseen = fromList.any((s) => !grid.contains(s));
  return (slots, _pairsFit(slots) && !(extra.isNotEmpty && unseen));
}

/// VIT gives a tutorial slot with its main slot (F1+TF1, A1+TA1+TAA1) and labs
/// in pairs. Anything else is possible but worth a look.
bool _pairsFit(List<String> slots) {
  final labs = slots.where(isLabSlot).length;
  if (labs.isOdd) return false;
  for (final s in slots) {
    final m = RegExp(r'^T([A-G])\1?(\d)$').firstMatch(s);
    if (m != null && !slots.contains('${m.group(1)}${m.group(2)}')) {
      return false;
    }
  }
  return true;
}

String? _room(_Votes<String> votes) {
  final best = votes.best((r) => r == 'NIL' || isKnownRoom(r) ? 1 : 0);
  if (best == null || best == 'NIL' || isKnownRoom(best)) return best;
  // An unknown block is a misread if a letter more makes it a known one.
  return repairRoom(best) ?? best;
}

/// A class can be in another room than the rest of its course, but only when
/// no reading of that slot says otherwise.
String _roomInSlot(_Votes<String> seen, String courseRoom) {
  if (seen.of(courseRoom) > 0) return courseRoom;
  final best = seen.best();
  if (best == null || !isKnownRoom(best) || seen.of(best) < 2) {
    return courseRoom;
  }
  return best;
}

/// The most supported name, without its spaces.
String? _letters(_Votes<String> names) {
  final letters = _Votes<String>();
  for (final n in names.values) {
    letters.add(n.replaceAll(' ', ''), names.of(n));
  }
  return letters.best((s) => s.length);
}

/// Courses the row numbers say exist but no screenshot shows. A number counts
/// only next to its neighbour, so one misread digit cannot raise an alarm.
int _missingRows(List<ScreenReading> read, Map<String, _Course> courses) {
  var last = 0;
  for (final r in read) {
    for (var i = 1; i < r.rows.length; i++) {
      final a = r.rows[i - 1].serial, b = r.rows[i].serial;
      if (a != null && b == a + 1 && b! > last) last = b;
    }
  }
  return last - courses.length;
}

/// First day of classes: the earliest attendance date that was read twice.
DateTime? _start(List<ScreenReading> read) {
  final count = <DateTime, int>{};
  for (final r in read) {
    for (final d in r.startDates) {
      count[d] = (count[d] ?? 0) + 1;
    }
  }
  if (count.isEmpty) return null;
  final twice = [
    for (final e in count.entries)
      if (e.value > 1) e.key,
  ];
  return (twice.isEmpty ? count.keys : twice).reduce(
    (a, b) => a.isBefore(b) ? a : b,
  );
}
