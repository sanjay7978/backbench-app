// Pure Dart: finds VTOP's course list and weekly grid in the words that text
// recognition read from one screenshot. It works from the position of the
// words, because recognition gives no table structure.

import '../domain/vit_slots.dart';

/// A word and its box, in pixels of the screenshot.
class OcrWord {
  const OcrWord(this.text, this.left, this.top, this.right, this.bottom);

  final String text;
  final double left, top, right, bottom;

  double get cx => (left + right) / 2;
  double get cy => (top + bottom) / 2;
  double get height => bottom - top;
}

/// An occupied cell of the weekly grid. [slot] is null when neither its text
/// nor its place in the grid tells which one it is.
class GridCell {
  const GridCell({this.slot, required this.code, this.kind, this.venue});
  final String? slot;
  final String code;
  final String? kind;
  final String? venue;
}

/// A row of the course list. Anything can be missing: rows are cut off where
/// the page was scrolled.
class ListRow {
  ListRow({
    this.serial,
    this.code,
    this.title,
    this.type,
    this.classId,
    this.slots,
    this.slotsUnclear = false,
    this.venue,
    this.faculty,
    this.school,
  });
  final int? serial;
  final String? code, title, type, classId;

  /// Empty when VTOP says NIL; null when not read.
  final List<String>? slots;

  /// Slots are there, but not all of them were readable.
  final bool slotsUnclear;

  /// "NIL" when VTOP says so.
  final String? venue;
  final String? faculty, school;

  /// How much of the row was readable; fuller rows are trusted more.
  int get weight =>
      1 +
      [
        code,
        title,
        type,
        classId,
        slots,
        venue,
        faculty,
        school,
      ].where((v) => v != null).length;
}

/// What one reading of one screenshot contains.
class ScreenReading {
  const ScreenReading(
    this.cells,
    this.rows,
    this.startDates, {
    this.showsListEnd = false,
  });
  final List<GridCell> cells;
  final List<ListRow> rows;

  /// The attendance dates, one per readable row.
  final List<DateTime> startDates;

  /// The line below the last course, "Total Number Of Credits", is visible.
  final bool showsListEnd;
}

// Characters text recognition mixes up, by what the position allows.
const _toDigit = {
  'O': '0', 'Q': '0', 'D': '0', 'I': '1', 'L': '1', '|': '1', 'J': '1', //
  'Z': '2', 'S': '5', 'G': '6', 'B': '8', 'T': '1',
};
const _toLetter = {
  '0': 'O', '1': 'I', '|': 'I', '2': 'Z', '5': 'S', '6': 'G', '8': 'B', //
};

/// Last letter of a course code; no VIT code ends in I.
const _toSuffix = {
  ')': 'J', ']': 'J', '1': 'L', 'I': 'L', '|': 'L', '0': 'O', '8': 'B', //
};

String _map(String s, Map<String, String> m) =>
    s.split('').map((c) => m[c] ?? c).join();

/// "BCSE3O2l" -> "BCSE302L"; null when it cannot be a course code.
String? fixCourseCode(String text) {
  final t = text.toUpperCase();
  if (t.length != 8) return null;
  final code =
      _map(t.substring(0, 4), _toLetter) +
      _map(t.substring(4, 7), _toDigit) +
      _map(t.substring(7), _toSuffix);
  return RegExp(r'^[A-Z]{4}\d{3}[A-Z]$').hasMatch(code) ? code : null;
}

/// "Fl" -> "F1", "|41" -> "L41"; null when VIT has no such slot.
String? fixSlot(String text) {
  final t = text.toUpperCase();
  if (vitSlots.containsKey(t)) return t;
  if (t.length < 2 || t.length > 4) return null;
  for (var i = 1; i < t.length; i++) {
    final letters = t.substring(0, i);
    final digits = _map(t.substring(i), _toDigit);
    // A lone upright stroke in front of a number is the L of a lab slot.
    for (final l in [
      _map(letters, _toLetter),
      if (const {'1', 'I', '|'}.contains(letters)) 'L',
    ]) {
      if (vitSlots.containsKey('$l$digits')) return '$l$digits';
    }
  }
  return null;
}

/// "sJT4O3" -> "SJT403"; null when it does not look like a room.
String? fixRoom(String text) {
  final m = RegExp(r'^([A-Z]{1,5}?)([0-9OQISBZ|]{2,4})([A-Z]?)$')
      .firstMatch(text.toUpperCase());
  if (m == null) return null;
  final digits = m.group(2)!;
  // At least one real digit, so that a plain word is never a room.
  if (!digits.contains(RegExp(r'\d'))) return null;
  // The shortest block name may have given letters away to the number.
  final lead = RegExp(r'^[A-Z]*').stringMatch(digits)!;
  return m.group(1)! +
      lead +
      _map(digits.substring(lead.length), _toDigit) +
      m.group(3)!;
}

/// "VL2O26…" -> "VL2026…"; the number always has 13 digits.
String? _classIdIn(String text) {
  final m = RegExp(
    r'V[L1I|]([0-9OQDISBZGL|]{13})(?![0-9A-Z])',
    caseSensitive: false,
  ).firstMatch(text.replaceAll(' ', ''));
  return m == null ? null : 'VL${_map(m.group(1)!.toUpperCase(), _toDigit)}';
}

const _months = [
  'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', //
  'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
];
final _dateRe = RegExp(r'^(\d{1,2})-(\S{3})-(20\d{2})');

/// Text without the slips that do not depend on the position.
String _clean(String s) =>
    s.replaceAll(RegExp('[‐-―−_]'), '-').replaceAll(RegExp(r'\s+'), ' ').trim();

/// Words that belong together on one line, e.g. "BSTS301" + "P-".
OcrWord _join(List<OcrWord> words) {
  final b = StringBuffer(words.first.text);
  for (var i = 1; i < words.length; i++) {
    b.write(' ${words[i].text}');
  }
  double min(Iterable<double> v) => v.reduce((a, b) => a < b ? a : b);
  double max(Iterable<double> v) => v.reduce((a, b) => a > b ? a : b);
  return OcrWord(
    _clean(b.toString()),
    min(words.map((w) => w.left)),
    min(words.map((w) => w.top)),
    max(words.map((w) => w.right)),
    max(words.map((w) => w.bottom)),
  );
}

/// True when [b] begins another grid cell than [a], however close they are.
bool _newCell(String a, String b) =>
    a.toUpperCase().endsWith('ALL') ||
    RegExp(r'^[A-Z]{1,3}\d{1,2}-').hasMatch(b.toUpperCase());

/// Reading order: line by line, each from left to right.
List<OcrWord> _inOrder(Iterable<OcrWord> pieces) {
  final sorted = [...pieces]..sort((a, b) => a.cy.compareTo(b.cy));
  final lines = <List<OcrWord>>[];
  for (final p in sorted) {
    if (lines.isNotEmpty && p.cy - lines.last.first.cy < p.height * 0.5) {
      lines.last.add(p);
    } else {
      lines.add([p]);
    }
  }
  return [
    for (final l in lines) ...l..sort((a, b) => a.left.compareTo(b.left)),
  ];
}

/// Joins neighbours on a line whose gap is a space, not a column border.
List<OcrWord> _pieces(List<OcrWord> words) {
  final rest = [...words]..sort((a, b) => a.left.compareTo(b.left));
  final out = <OcrWord>[];
  while (rest.isNotEmpty) {
    final run = [rest.removeAt(0)];
    for (var i = 0; i < rest.length;) {
      final a = run.last, b = rest[i];
      final h = a.height > b.height ? a.height : b.height;
      if (b.left - a.right > h * _spaceGap) {
        // Sorted by left edge: a taller word later may still fit, but
        // nothing beyond twice the gap can.
        if (b.left - a.right > h * _spaceGap * 4) break;
        i++;
        continue;
      }
      if ((a.cy - b.cy).abs() < h * 0.5 &&
          b.left > a.left &&
          !_newCell(a.text, b.text)) {
        run.add(rest.removeAt(i));
        i = 0;
      } else {
        i++;
      }
    }
    out.add(_join(run));
  }
  return out..sort((a, b) => a.cy.compareTo(b.cy));
}

/// Widest space inside a text, and widest gap between its lines, in line
/// heights. Neighbouring table cells are further apart.
const _spaceGap = 0.7;
const _lineGap = 1.0;

double _median(List<double> v) => ([...v]..sort())[v.length ~/ 2];

ScreenReading readVtopScreen(List<OcrWord> words) {
  if (words.isEmpty) return const ScreenReading([], [], []);
  final pieces = _pieces(words);
  final inGrid = <OcrWord>{};
  final cells = _readGrid(pieces, inGrid);
  final (rows, dates) = _readList([
    for (final p in pieces)
      if (!inGrid.contains(p)) p,
  ]);
  return ScreenReading(
    cells,
    rows,
    dates,
    showsListEnd: pieces.any(
      (p) => RegExp(
        r'total\s*number|of\s*credits',
        caseSensitive: false,
      ).hasMatch(p.text),
    ),
  );
}

// ---------------------------------------------------------------- the grid

const _c = '[A-Z0-9|]';
final _cellStart = RegExp('^($_c{2,4})-($_c{4}$_c{3}[A-Z0-9)\\]|])?(?:-|\$)');
final _orphanStart = RegExp(
  '^$_c{4}$_c{3}[A-Z0-9)\\]|]-?(?:ETH|ELA|EPJ|PJT|TH|LO|L0|SS|S5|5S)(?:-|\$)',
);
final _cell = RegExp(
  '^(?:($_c{2,4})-)?($_c{4}$_c{3}[A-Z0-9)\\]|])-?'
  r'(ETH|ELA|EPJ|PJT|TH|LO|L0|SS|S5|5S)-?'
  '([A-Z]{1,5}$_c{2,5}?)(-?ALL)?\$',
);

String _cellText(String s) => s
    .toUpperCase()
    .replaceAll(' ', '')
    .replaceAll('.', '-')
    .replaceAll(RegExp('-+'), '-');

List<GridCell> _readGrid(List<OcrWord> pieces, Set<OcrWord> used) {
  final found = <(GridCell, double, double)>[];
  bool starts(OcrWord p) {
    final t = _cellText(p.text);
    final m = _cellStart.firstMatch(t);
    if (m != null && fixSlot(m.group(1)!) != null) {
      return m.group(2) == null || fixCourseCode(m.group(2)!) != null;
    }
    return false;
  }

  void read(OcrWord first) {
    final parts = [first];
    var text = _cellText(first.text);
    RegExpMatch? match;
    while (true) {
      match = _cell.firstMatch(text) ?? match;
      if (parts.length == 4 || (match != null && text.endsWith('ALL'))) break;
      final last = parts.last;
      final below = [
        for (final p in pieces)
          if (!used.contains(p) &&
              !parts.contains(p) &&
              p.top > last.cy &&
              p.top - last.bottom < last.height * _lineGap &&
              (p.cx - first.cx).abs() < first.height * 2 &&
              !starts(p))
            p,
      ];
      if (below.isEmpty) break;
      parts.add(below.first);
      text = _cellText(text + below.first.text);
    }
    if (match == null) return;
    final code = fixCourseCode(match.group(2)!);
    if (code == null) return;
    used.addAll(parts);
    final slot = match.group(1);
    final kind = match.group(3)!;
    found.add((
      GridCell(
        slot: slot == null ? null : fixSlot(slot),
        code: code,
        kind: const {'L0': 'LO', 'S5': 'SS', '5S': 'SS'}[kind] ?? kind,
        venue: fixRoom(match.group(4)!),
      ),
      first.cx,
      (first.top + parts.last.bottom) / 2,
    ));
  }

  for (final p in pieces) {
    if (starts(p)) read(p);
  }
  // Cells whose slot was not readable at all.
  for (final p in pieces) {
    if (!used.contains(p) && _orphanStart.hasMatch(_cellText(p.text))) read(p);
  }
  if (found.isEmpty) return const [];

  final place = _GridPlaces(pieces, found);
  return [
    for (final (cell, x, y) in found)
      GridCell(
        slot: _agree(cell.slot, place.slotAt(x, y)),
        code: cell.code,
        kind: cell.kind,
        venue: cell.venue,
      ),
  ];
}

/// The slot that text and place agree on. One wrong character is a misread and
/// the place wins; more than that and neither can be trusted.
String? _agree(String? read, String? place) {
  if (place == null || read == null) return read ?? place;
  return _oneApart(read, place) ? place : null;
}

/// Equal, or one character changed, added or dropped.
bool _oneApart(String a, String b) {
  if (a.length > b.length) return _oneApart(b, a);
  if (b.length - a.length > 1) return false;
  var i = 0;
  while (i < a.length && a[i] == b[i]) {
    i++;
  }
  return a.length == b.length
      ? i == a.length || a.substring(i + 1) == b.substring(i + 1)
      : a.substring(i) == b.substring(i + 1);
}

/// Where the days and times are, learned from the slots that meet only once a
/// week (all labs and most afternoon slots).
class _GridPlaces {
  _GridPlaces(List<OcrWord> pieces, List<(GridCell, double, double)> cells) {
    final xs = <int, List<double>>{};
    final ys = <(int, bool), List<double>>{};
    void add(String? slot, double x, double y) {
      final times = vitSlots[slot];
      if (times == null || times.length != 1) return;
      final lab = isLabSlot(slot!);
      final column = gridColumn(times.single.startMin, lab: lab);
      if (column != null) (xs[column] ??= []).add(x);
      (ys[(times.single.weekday, lab)] ??= []).add(y);
    }

    for (final p in pieces) {
      final t = p.text.toUpperCase();
      if (vitSlots.containsKey(t)) add(t, p.cx, p.cy);
    }
    for (final (cell, x, y) in cells) {
      add(cell.slot, x, y);
    }
    // One word alone could itself be misread.
    for (final MapEntry(:key, :value) in xs.entries) {
      if (value.length > 1) _columns[key] = _median(value);
    }
    for (final MapEntry(:key, :value) in ys.entries) {
      if (value.length > 1) _rows[key] = _median(value);
    }
  }

  final _columns = <int, double>{};
  final _rows = <(int, bool), double>{};

  String? slotAt(double x, double y) {
    final column = _nearest(_columns, x);
    final row = _nearest(_rows, y);
    if (column == null || row == null) return null;
    final (weekday, lab) = row;
    for (final MapEntry(:key, :value) in vitSlots.entries) {
      if (isLabSlot(key) == lab &&
          value.any(
            (t) =>
                t.weekday == weekday &&
                gridColumn(t.startMin, lab: lab) == column,
          )) {
        return key;
      }
    }
    return null;
  }

  /// Null unless [v] is clearly nearer to one line than to any other.
  static K? _nearest<K>(Map<K, double> lines, double v) {
    if (lines.length < 3) return null;
    final sorted = lines.entries.toList()
      ..sort((a, b) => (a.value - v).abs().compareTo((b.value - v).abs()));
    final first = (sorted[0].value - v).abs();
    final second = (sorted[1].value - v).abs();
    return first * 2 < second ? sorted[0].key : null;
  }
}

// --------------------------------------------------------- the course list

final _codeTitle = RegExp(
  r'^([A-Z0-9|]{7}) ?([A-Z0-9)\]|])(?![A-Z0-9])[ .:-]*(.*)$',
  caseSensitive: false,
);

/// Everything read about one row, before it is put together.
class _Row {
  _Row(this.y, {this.classId, this.idRight});
  final double y;
  final String? classId;
  final double? idRight;
  OcrWord? course;
  final pieces = <OcrWord>[];
}

(List<ListRow>, List<DateTime>) _readList(List<OcrWord> all) {
  // Courses the student dropped are listed below this heading.
  final dropped = [
    for (final p in all)
      if (p.text.toLowerCase().startsWith('dropped course')) p.top,
  ];
  final pieces = dropped.isEmpty
      ? all
      : [
          for (final p in all)
            if (p.top < dropped.first) p,
        ];

  final rows = <_Row>[
    for (final p in pieces)
      if (_classIdIn(p.text) case final id?)
        _Row(p.cy, classId: id, idRight: p.right),
  ];
  final courses = <(OcrWord, String)>[
    for (final p in pieces)
      if (_codeTitle.firstMatch(p.text) case final m?)
        if (fixCourseCode('${m.group(1)}${m.group(2)}') case final code?)
          (p, code),
  ];
  if (rows.isEmpty && courses.isEmpty) return (const [], const []);

  final line = _median([for (final p in pieces) p.height]);
  double pitch(List<double> ys) {
    final sorted = [...ys]..sort();
    final gaps = [
      for (var i = 1; i < sorted.length; i++) sorted[i] - sorted[i - 1],
    ];
    return gaps.isEmpty ? line * 4 : _median(gaps);
  }

  // The class number is in the middle of its row, the course just above it.
  final half =
      pitch([
        if (rows.length > 1)
          for (final r in rows) r.y
        else
          for (final (p, _) in courses) p.cy,
      ]) /
      2;
  _Row? rowAt(double y) {
    _Row? best;
    for (final r in rows) {
      final d = (r.y - y).abs();
      if (d <= half && (best == null || d < (best.y - y).abs())) best = r;
    }
    return best;
  }

  final codes = <_Row, String>{};
  for (final (p, code) in courses) {
    // Without a class number the middle is about half a line further down.
    var row = rowAt(p.cy);
    if (row == null || row.course != null) {
      row = _Row(p.cy + p.height * 0.6);
      rows.add(row);
    }
    row.course = p;
    codes[row] = code;
  }
  rows.sort((a, b) => a.y.compareTo(b.y));
  final inRow = <_Row, List<OcrWord>>{};
  for (final p in pieces) {
    if (rowAt(p.cy) case final row?) (inRow[row] ??= []).add(p);
  }
  for (final MapEntry(key: row, value: found) in inRow.entries) {
    row.pieces.addAll(_inOrder(found));
  }

  final dates = <(OcrWord, DateTime)>[];
  double? dateLeft;
  for (final p in pieces) {
    final m = _dateRe.firstMatch(p.text);
    if (m == null || rowAt(p.cy) == null) continue;
    if (dateLeft == null || p.left < dateLeft) dateLeft = p.left;
    if (m.end != p.text.length) continue; // registration date and time
    final date = _date(m);
    if (date != null) dates.add((p, date));
  }
  // The attendance date is the last date column.
  final lastDate = dates.isEmpty
      ? 0.0
      : dates.map((d) => d.$1.cx).reduce((a, b) => a > b ? a : b);

  final idRights = [for (final r in rows) ?r.idRight];
  final idRight = idRights.isEmpty ? null : _median(idRights);
  final details = {
    for (final r in rows)
      r: _slotAndRoom(r, idRight, dateLeft ?? double.infinity),
  };
  // Right edge of the slot column; the teacher is between it and the dates.
  double? slotRight;
  for (final d in details.values) {
    if (d.right != null && (slotRight == null || d.right! > slotRight)) {
      slotRight = d.right;
    }
  }

  return (
    [
      for (final r in rows)
        _finish(
          r,
          codes[r],
          details[r]!,
          slotRight,
          dateLeft ?? double.infinity,
        ),
    ],
    [
      for (final (p, d) in dates)
        if (lastDate - p.cx < line * 3) d,
    ],
  );
}

DateTime? _date(RegExpMatch m) {
  // "]un" and "0ct" are common misreads.
  final name = m
      .group(2)!
      .toUpperCase()
      .replaceAll(RegExp(r'[\])]'), 'J')
      .replaceAll('0', 'O');
  final month = _months.indexOf(name) + 1;
  final day = int.parse(m.group(1)!);
  if (month == 0) return null;
  final d = DateTime(int.parse(m.group(3)!), month, day);
  return d.day == day ? d : null;
}

typedef _Details = ({
  List<String>? slots,
  bool unclear,
  String? venue,
  double? right,
});

_Details _slotAndRoom(_Row row, double? idRight, double dateLeft) {
  List<String>? slots;
  String? venue;
  double? right;
  var nils = 0;
  var unclear = false;
  for (final p in row.pieces) {
    final from = idRight ?? row.course?.right;
    if (from == null || p.left < from || p.left >= dateLeft) continue;
    final text = p.text.toUpperCase().replaceAll(RegExp('[ .]'), '');
    final parts = [
      for (final s in text.split(RegExp(r'[+\-]+')))
        if (s.isNotEmpty) s,
    ];
    if (parts.isEmpty) continue;
    final asSlots = [for (final s in parts) ?fixSlot(s)];
    final asRoom = parts.length == 1 ? fixRoom(parts.single) : null;
    if (parts.length == 1 &&
        RegExp(r'^N[I1L|][L1I|]$').hasMatch(parts.single)) {
      // Slot above, room below; a cut-off row can show only one of them.
      if (p.cy < row.y) slots ??= const [];
      if (p.cy >= row.y) venue ??= 'NIL';
      nils++;
    } else if (asSlots.length == parts.length &&
        p.cy < row.y + p.height * 0.5) {
      slots = [...?slots, ...asSlots];
    } else if (asRoom != null && venue == null) {
      venue = asRoom;
    } else if (asSlots.isNotEmpty && text.contains('+')) {
      unclear = true;
    } else {
      continue;
    }
    if (right == null || p.right > right) right = p.right;
  }
  if (nils > 0) slots ??= const [];
  return (
    // Part of the slots would look like all of them.
    slots: unclear ? null : slots,
    unclear: unclear,
    venue: venue,
    right: right,
  );
}

ListRow _finish(
  _Row row,
  String? code,
  _Details details,
  double? slotRight,
  double dateLeft,
) {
  final course = row.course;
  String? title, type;
  if (course != null) {
    final parts = [_codeTitle.firstMatch(course.text)!.group(3)!];
    for (final p in row.pieces) {
      if (identical(p, course) ||
          p.cy <= course.bottom ||
          p.cx < course.left ||
          p.cx > course.right) {
        continue;
      }
      if (p.text.startsWith('(')) {
        type = p.text.replaceAll(RegExp(r'^[(\s]+|[)\s]+$'), '');
        break;
      }
      parts.add(p.text); // a title over two lines
    }
    title = parts.join(' ').trim();
    if (title.isEmpty) title = null;
  }

  int? serial;
  final left = course?.left ?? double.infinity;
  for (final p in row.pieces) {
    if (p.left < left && RegExp(r'^\d{1,2}$').hasMatch(p.text)) {
      serial = int.parse(p.text);
      break;
    }
  }

  String? faculty, school;
  if (slotRight != null) {
    final names = <String>[];
    for (final p in row.pieces) {
      if (p.left <= slotRight || p.left >= dateLeft) continue;
      // VTOP writes both in capitals.
      final t = p.text.replaceAll(RegExp(r'[\s.-]+$'), '').toUpperCase();
      if (p.cy > row.y && RegExp(r'^[A-Z]{2,}$').hasMatch(t)) {
        school = t;
      } else if (school == null && t.isNotEmpty) {
        names.add(t);
      }
    }
    if (names.isNotEmpty) faculty = names.join(' ');
  }
  return ListRow(
    serial: serial,
    code: code,
    title: title,
    type: type,
    classId: row.classId,
    slots: details.slots,
    slotsUnclear: details.unclear,
    venue: details.venue,
    faculty: faculty,
    school: school,
  );
}
