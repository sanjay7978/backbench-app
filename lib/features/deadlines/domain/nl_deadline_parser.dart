// Pure Dart (no Flutter): quick-add text -> deadline fields (project brief s6,
// SORTING_RULES R-L1/R-L2). All dates are IST calendar dates, represented as
// `DateTime.utc(y, m, d)` so day arithmetic never meets DST. `now` must be IST
// wall-clock time (a `tz.TZDateTime` in Asia/Kolkata, or any DateTime whose
// fields already are IST).
//
// Interpretation rules (also asserted in tests):
//  * Numeric dates are dd/mm (India): 1/12 = 1 December. Separators / - .
//  * Year-less dates: next occurrence on or after the reference day (R-L2).
//    Explicit years are used as given (2-digit => 20xx), even if past.
//  * Bare "<day>": soonest FUTURE occurrence, 1..7 days ahead (today excluded).
//  * "this <day>": that weekday within the current Mon-Sun week, today
//    included; if already past this week, falls to the next occurrence.
//  * "next <day>": 7..13 days ahead = 7 + ((day - today) mod 7).
//  * Bare weekday is dropped when an explicit/relative date is also present.
//  * "midnight" = 23:59 same day; "after lunch" 14:00; morning 09:00;
//    afternoon 14:00; evening 18:00; noon 12:00. No time => all-day (null).
//  * Time priority: clock (9am, 14:00) > words (morning) > slot-derived.
//  * Slot name ("in F1") => start of that slot; if several blocks carry it,
//    prefer the named class, then the block on the resolved weekday, else the
//    earliest in the week. With no date, the date is that block's next day.
//  * "next class" uses the class named in the text (course code / unique title
//    word), else classIdContext. "before CAT-1" = day before its start.
//  * Only the first resolved date is used; extra date phrases are reported in
//    `unresolved`.

import '../../../core/db/enums.dart';
import '../../timetable/domain/schedule.dart';

/// Start dates of the exams (user entered); any may be unknown.
class ExamDates {
  const ExamDates({this.cat1Start, this.cat2Start, this.fatStart});
  final DateTime? cat1Start;
  final DateTime? cat2Start;
  final DateTime? fatStart;
}

enum SpanType { kind, date, time, subject }

/// A recognised part of the input, for UI highlighting. [end] is exclusive.
class ParsedSpan {
  const ParsedSpan(this.start, this.end, this.type);
  final int start;
  final int end;
  final SpanType type;
  @override
  String toString() => '$type[$start,$end)';
}

class ParsedDeadline {
  const ParsedDeadline({
    required this.kind,
    required this.date,
    required this.time,
    required this.title,
    required this.note,
    required this.inferredClassId,
    required this.confidence,
    required this.spans,
    required this.unresolved,
  });

  final DeadlineKind kind;

  /// IST calendar date (UTC-midnight DateTime), null if unresolved.
  final DateTime? date;

  /// Minutes of day; null = all-day.
  final int? time;
  final String title;
  final String? note;

  /// classId (or course code when the slot has no id) named in the text.
  final String? inferredClassId;
  final double confidence;
  final List<ParsedSpan> spans;
  final List<String> unresolved;
}

// ---------------------------------------------------------------- internals

enum DateHitType { explicit, relative, weekday, vit, nextClass }

class DateHit {
  DateHit(this.start, this.end, this.type, this.date, {this.exam});
  final int start;
  final int end;
  final DateHitType type;
  DateTime? date;
  final String? exam; // 'cat1' | 'cat2' | 'fat' for "before ..."
  int? timeFromClass; // set for "next class"
}

class TimeHit {
  const TimeHit(this.start, this.end, this.minutes, this.priority);
  final int start;
  final int end;
  final int minutes;
  final int priority; // 3 clock, 2 words, 1 slot-derived
}

/// Result of scanning one piece of text (shared with the OCR extractor).
class TextScan {
  TextScan({
    required this.text,
    required this.dates,
    required this.times,
    required this.kind,
    required this.kindStart,
    required this.kindEnd,
    required this.label,
    required this.subjectSpans,
    required this.inferredClassId,
    required this.unresolved,
    required this.slotDate,
  });
  final String text;
  final List<DateHit> dates;
  final List<TimeHit> times;
  final DeadlineKind kind;
  final int? kindStart;
  final int? kindEnd;
  final String label;
  final List<ParsedSpan> subjectSpans;
  final String? inferredClassId;
  final List<String> unresolved;
  final DateTime? slotDate; // date implied by a slot name when no date given
}

const _months = {
  'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
  'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12, //
};
const _days = {
  'mon': 1, 'tue': 2, 'wed': 3, 'thu': 4, 'fri': 5, 'sat': 6, 'sun': 7, //
};
const _monthRe =
    r'(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)';
const _dayRe =
    r'(monday|mon|tuesday|tues|tue|wednesday|weds|wed|thursday|thurs|thur|thu|friday|fri|saturday|sat|sunday|sun)';

DateTime _day(int y, int m, int d) => DateTime.utc(y, m, d);

bool _valid(int y, int m, int d) {
  if (m < 1 || m > 12 || d < 1 || d > 31) return false;
  final t = DateTime.utc(y, m, d);
  return t.month == m && t.day == d;
}

/// R-L2: next occurrence of d/m on or after [ref] (ref = date-only UTC).
DateTime? _nextOccurrence(int d, int m, DateTime ref) {
  for (var y = ref.year; y < ref.year + 9; y++) {
    if (_valid(y, m, d)) {
      final c = _day(y, m, d);
      if (!c.isBefore(ref)) return c;
    }
  }
  return null;
}

DateTime? _withYear(int d, int m, int y) {
  final yy = y < 100 ? 2000 + y : y;
  return _valid(yy, m, d) ? _day(yy, m, d) : null;
}

DateTime _plus(DateTime d, int n) => DateTime.utc(d.year, d.month, d.day + n);

class _Claims {
  _Claims(int n) : _c = List.filled(n, false);
  final List<bool> _c;
  bool free(int s, int e) {
    for (var i = s; i < e; i++) {
      if (_c[i]) return false;
    }
    return true;
  }

  void take(int s, int e) {
    for (var i = s; i < e; i++) {
      _c[i] = true;
    }
  }

  bool at(int i) => _c[i];
}

String _cap(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();

String _key(ClassSlot s) => s.classId ?? s.courseCode;

final _kindRes = <(RegExp, DeadlineKind)>[
  (
    RegExp(r'\blab\s+(?:exam|record|viva|test)\b|\b(?:record|viva|lab)\b'),
    DeadlineKind.lab,
  ),
  (
    RegExp(r'\b(?:zeroth\s+|project\s+|final\s+)?review\b'),
    DeadlineKind.review,
  ),
  (RegExp(r'\bdigital\s+assignment\b|\bassignment\b|\bda\b'), DeadlineKind.da),
  (RegExp(r'\bquiz(?:zes)?\b'), DeadlineKind.quiz),
  (RegExp(r'\b(?:presentation|ppt)\b'), DeadlineKind.presentation),
  (
    RegExp(r'\b(?:cat\s*-?\s*[12]|cat|fat|exam|test|midterm)\b'),
    DeadlineKind.exam,
  ),
];

String _labelFor(DeadlineKind k, String m) {
  final s = m.replaceAll(RegExp(r'\s+'), ' ');
  switch (k) {
    case DeadlineKind.quiz:
      return 'Quiz';
    case DeadlineKind.presentation:
      return 'Presentation';
    case DeadlineKind.da:
      return s == 'da' ? 'DA' : _cap(s);
    case DeadlineKind.exam:
      final c = RegExp(r'^cat\s*-?\s*([12])$').firstMatch(s);
      if (c != null) return 'CAT-${c.group(1)}';
      if (s == 'cat' || s == 'fat') return s.toUpperCase();
      return _cap(s);
    default:
      return _cap(s);
  }
}

/// Core scanner. [ref] is "now" (IST wall clock) for the quick-add, or the
/// screenshot's taken_at for OCR text (R-L3). [strictNumeric] (OCR mode)
/// accepts a year-less numeric date only with '/' so "Module 3-4" and "9.30"
/// are not read as dates.
TextScan scanText(
  String text, {
  required DateTime ref,
  List<ClassSlot> classSlots = const [],
  ExamDates? examDates,
  String? classIdContext,
  bool strictNumeric = false,
}) {
  final lower = text.length == text.toLowerCase().length
      ? text.toLowerCase()
      : text;
  final today = _day(ref.year, ref.month, ref.day);
  final nowMin = ref.hour * 60 + ref.minute;
  final claims = _Claims(text.length);
  final dates = <DateHit>[];
  final times = <TimeHit>[];

  Iterable<RegExpMatch> find(RegExp r) =>
      r.allMatches(lower).where((m) => claims.free(m.start, m.end)).toList();

  // 1. VIT: "before CAT-1".
  for (final m in find(RegExp(r'\bbefore\s+(?:cat\s*-?\s*([12])|(fat))\b'))) {
    if (!claims.free(m.start, m.end)) continue;
    claims.take(m.start, m.end);
    final key = m.group(2) != null ? 'fat' : 'cat${m.group(1)}';
    final start = switch (key) {
      'cat1' => examDates?.cat1Start,
      'cat2' => examDates?.cat2Start,
      _ => examDates?.fatStart,
    };
    dates.add(
      DateHit(
        m.start,
        m.end,
        DateHitType.vit,
        start == null ? null : _plus(start, -1),
        exam: key,
      ),
    );
  }
  // 2. "next class" (resolved after the subject is known).
  for (final m in find(RegExp(r'\bnext\s+(?:class|lecture|period)\b'))) {
    claims.take(m.start, m.end);
    dates.add(DateHit(m.start, m.end, DateHitType.nextClass, null));
  }

  // 3. Explicit dates.
  void explicit(RegExp r, DateTime? Function(RegExpMatch) f) {
    for (final m in find(r)) {
      if (!claims.free(m.start, m.end)) continue;
      final d = f(m);
      if (d == null) continue;
      claims.take(m.start, m.end);
      dates.add(DateHit(m.start, m.end, DateHitType.explicit, d));
    }
  }

  // Times first so "9 am" / "11:59 pm" are not eaten by date patterns.
  for (final m in find(
    RegExp(r'(?<![\d:/])\b(\d{1,2})(?::(\d{2}))?\s*(am|pm)\b'),
  )) {
    final h = int.parse(m.group(1)!);
    final mi = int.tryParse(m.group(2) ?? '0') ?? 0;
    if (h < 1 || h > 12 || mi > 59) continue;
    claims.take(m.start, m.end);
    final pm = m.group(3) == 'pm';
    times.add(TimeHit(m.start, m.end, ((h % 12) + (pm ? 12 : 0)) * 60 + mi, 3));
  }
  for (final m in find(
    RegExp(r'(?<![\d:/.\-])\b([01]?\d|2[0-3]):([0-5]\d)\b(?![\d:/])'),
  )) {
    claims.take(m.start, m.end);
    times.add(
      TimeHit(
        m.start,
        m.end,
        int.parse(m.group(1)!) * 60 + int.parse(m.group(2)!),
        3,
      ),
    );
  }
  const words = <String, int>{
    'noon': 12 * 60,
    'midnight': 23 * 60 + 59,
    'after lunch': 14 * 60,
    'morning': 9 * 60,
    'afternoon': 14 * 60,
    'evening': 18 * 60,
  };
  for (final m in find(
    RegExp(r'\b(noon|midnight|after\s+lunch|morning|afternoon|evening)\b'),
  )) {
    claims.take(m.start, m.end);
    final k = m.group(1)!.replaceAll(RegExp(r'\s+'), ' ');
    times.add(TimeHit(m.start, m.end, words[k]!, 2));
  }

  explicit(
    RegExp(
      r'(?<![\d:/.\-])\b(\d{1,2})([/\-.])(\d{1,2})\2(\d{4}|\d{2})\b(?![\d/])',
    ),
    (m) => _withYear(
      int.parse(m.group(1)!),
      int.parse(m.group(3)!),
      int.parse(m.group(4)!),
    ),
  );
  explicit(
    RegExp(
      '\\b(\\d{1,2})(?:st|nd|rd|th)?\\s*(?:of\\s+)?$_monthRe\\b(?:\\s*,?\\s*(\\d{4}))?',
    ),
    (m) {
      final mo = _months[m.group(2)!.substring(0, 3)]!;
      final d = int.parse(m.group(1)!);
      return m.group(3) != null
          ? _withYear(d, mo, int.parse(m.group(3)!))
          : _nextOccurrence(d, mo, today);
    },
  );
  explicit(
    RegExp(
      '\\b$_monthRe\\s+(\\d{1,2})(?:st|nd|rd|th)?\\b(?:\\s*,?\\s*(\\d{4}))?',
    ),
    (m) {
      final mo = _months[m.group(1)!.substring(0, 3)]!;
      final d = int.parse(m.group(2)!);
      return m.group(3) != null
          ? _withYear(d, mo, int.parse(m.group(3)!))
          : _nextOccurrence(d, mo, today);
    },
  );
  explicit(
    RegExp(
      strictNumeric
          ? r'(?<![\d:/.\-])\b(\d{1,2})(/)(\d{1,2})\b(?![\d:]|[/.\-]\d)'
          : r'(?<![\d:/.\-])\b(\d{1,2})([/\-.])(\d{1,2})\b(?![\d:]|[/.\-]\d)',
    ),
    (m) {
      final d = int.parse(m.group(1)!), mo = int.parse(m.group(3)!);
      return _valid(2000, mo, d) || (d == 29 && mo == 2)
          ? _nextOccurrence(d, mo, today)
          : null;
    },
  );

  // 4. Relative dates.
  void rel(RegExp r, DateHitType t, DateTime Function(RegExpMatch) f) {
    for (final m in find(r)) {
      if (!claims.free(m.start, m.end)) continue;
      claims.take(m.start, m.end);
      dates.add(DateHit(m.start, m.end, t, f(m)));
    }
  }

  rel(
    RegExp(r'\bday\s+after\s+(?:tomorrow|tmrw|tmr)\b'),
    DateHitType.relative,
    (_) => _plus(today, 2),
  );
  rel(
    RegExp(r'\b(?:tomorrow|tmrw|tmr)\b'),
    DateHitType.relative,
    (_) => _plus(today, 1),
  );
  rel(RegExp(r'\b(?:today|tonight|tdy)\b'), DateHitType.relative, (_) => today);
  rel(
    RegExp(r'\bin\s+(\d{1,3}|a|an|one)\s+(day|week)s?\b'),
    DateHitType.relative,
    (m) {
      final n = int.tryParse(m.group(1)!) ?? 1;
      return _plus(today, m.group(2) == 'week' ? n * 7 : n);
    },
  );
  rel(RegExp('\\b(next|this)\\s+$_dayRe\\b'), DateHitType.weekday, (m) {
    final target = _days[m.group(2)!.substring(0, 3)]!;
    final diff = (target - today.weekday) % 7;
    if (m.group(1) == 'next') return _plus(today, 7 + diff);
    // this <day>: within this Mon-Sun week, else the next occurrence.
    return _plus(today, diff);
  });
  rel(RegExp('\\b$_dayRe\\b'), DateHitType.weekday, (m) {
    final target = _days[m.group(1)!.substring(0, 3)]!;
    final diff = (target - today.weekday) % 7;
    return _plus(today, diff == 0 ? 7 : diff);
  });

  // 5. Slot names ("in F1").
  final slotTokens = <String>{
    for (final s in classSlots)
      for (final t in s.slotLabel.split('+')) t.trim().toLowerCase(),
  };
  String? slotToken;
  for (final m in find(RegExp(r'\b(?:in|during)\s+([a-z]{1,3}\d{1,2})\b'))) {
    if (!slotTokens.contains(m.group(1))) continue;
    claims.take(m.start, m.end);
    slotToken ??= m.group(1);
  }

  // 6. Kind keyword (earliest wins; ties by list order).
  DeadlineKind kind = DeadlineKind.other;
  int? ks, ke;
  var label = '';
  for (final (re, k) in _kindRes) {
    for (final m in find(re)) {
      if (ks == null || m.start < ks) {
        kind = k;
        ks = m.start;
        ke = m.end;
        label = _labelFor(k, m.group(0)!);
      }
      break;
    }
  }
  if (ks != null) {
    // Attach a trailing number: "quiz 2", "review 3", "DA 1".
    if (kind != DeadlineKind.exam && kind != DeadlineKind.lab) {
      final n = RegExp(r'^\s+(\d{1,2})\b').firstMatch(lower.substring(ke!));
      if (n != null && claims.free(ke, ke + n.end)) {
        label = '$label ${n.group(1)}';
        ke += n.end;
      }
    }
    claims.take(ks, ke!);
  }

  // 7. Subject: course code / unique title word.
  final votes = <String>{};
  final subj = <ParsedSpan>[];
  final wordKeys = <String, Set<String>>{};
  final codeKeys = <String, String>{};
  for (final s in classSlots) {
    codeKeys.putIfAbsent(s.courseCode.toLowerCase(), () => _key(s));
    for (final w in s.title.toLowerCase().split(RegExp(r'[^a-z0-9]+'))) {
      if (w.length >= 4 && w != 'with' && w != 'from') {
        wordKeys.putIfAbsent(w, () => {}).add(_key(s));
      }
    }
  }
  for (final m in find(RegExp(r'\b[a-z]{4}\d{3}[a-z]\b'))) {
    final k = codeKeys[m.group(0)];
    if (k != null) {
      votes.add(k);
      subj.add(ParsedSpan(m.start, m.end, SpanType.subject));
    }
  }
  final wordHits = <(int, int, String)>[];
  for (final m in find(RegExp(r'\b[a-z]{4,}\b'))) {
    final ks2 = wordKeys[m.group(0)];
    if (ks2 != null && ks2.length == 1) {
      wordHits.add((m.start, m.end, ks2.first));
    }
  }
  final allVotes = {...votes, for (final h in wordHits) h.$3};
  String? inferred;
  if (allVotes.length == 1) {
    inferred = allVotes.first;
    for (final h in wordHits) {
      subj.add(ParsedSpan(h.$1, h.$2, SpanType.subject));
    }
    for (final s in subj) {
      claims.take(s.start, s.end);
    }
  } else {
    subj.clear();
  }

  // 8. Resolve deferred pieces.
  final unresolved = <String>[];
  final target = inferred ?? classIdContext;
  final byClass = target == null
      ? const <ClassSlot>[]
      : [
          for (final s in classSlots)
            if (_key(s) == target) s,
        ];
  for (final h in dates.where((d) => d.type == DateHitType.nextClass)) {
    final n = byClass.isEmpty ? null : Schedule(byClass).nextSlot(ref);
    if (n != null) {
      h.date = _plus(today, n.daysAhead);
      h.timeFromClass = n.slot.startMin;
    }
  }
  for (final h in dates) {
    if (h.date == null) unresolved.add(text.substring(h.start, h.end));
  }
  // Bare/this/next weekday is redundant next to an explicit date.
  final hasStrong = dates.any(
    (d) => d.date != null && d.type != DateHitType.weekday,
  );
  if (hasStrong) {
    dates.removeWhere((d) => d.type == DateHitType.weekday);
  }
  for (final h in dates) {
    if (h.timeFromClass != null) {
      times.add(TimeHit(h.start, h.end, h.timeFromClass!, 1));
    }
  }

  DateTime? slotDate;
  if (slotToken != null) {
    final cands = [
      for (final s in classSlots)
        if (s.slotLabel
            .toLowerCase()
            .split('+')
            .map((e) => e.trim())
            .contains(slotToken))
          s,
    ];
    final firstDate = dates.where((d) => d.date != null).firstOrNull?.date;
    ClassSlot pick(List<ClassSlot> l) => l.first;
    var pool = cands;
    if (target != null && pool.any((s) => _key(s) == target)) {
      pool = [
        for (final s in pool)
          if (_key(s) == target) s,
      ];
    }
    if (firstDate != null && pool.any((s) => s.weekday == firstDate.weekday)) {
      pool = [
        for (final s in pool)
          if (s.weekday == firstDate.weekday) s,
      ];
    }
    pool.sort(
      (a, b) => a.weekday != b.weekday
          ? a.weekday.compareTo(b.weekday)
          : a.startMin.compareTo(b.startMin),
    );
    final s = pick(pool);
    times.add(TimeHit(0, 0, s.startMin, 1));
    if (firstDate == null) {
      var diff = (s.weekday - today.weekday) % 7;
      if (diff == 0 && s.startMin <= nowMin) diff = 7;
      slotDate = _plus(today, diff);
    }
  }

  return TextScan(
    text: text,
    dates: dates,
    times: times,
    kind: kind,
    kindStart: ks,
    kindEnd: ke,
    label: label,
    subjectSpans: subj,
    inferredClassId: inferred,
    unresolved: unresolved,
    slotDate: slotDate,
  );
}

const _fillers = {
  'on', 'at', 'by', 'the', 'is', 'due', 'in', 'during', 'for', 'of', 'a',
  'an', 'before', 'this', 'next', 'to', //
};

String _leftover(String text, List<ParsedSpan> spans) {
  final masked = text.split('');
  for (final s in spans) {
    for (var i = s.start; i < s.end; i++) {
      masked[i] = ' ';
    }
  }
  final out = <String>[];
  for (var w in masked.join().split(RegExp(r'\s+'))) {
    w = w.replaceAll(RegExp(r'^[\s,;:.\-–—()\[\]]+|[\s,;:.\-–—()\[\]]+$'), '');
    if (w.isEmpty || _fillers.contains(w.toLowerCase())) continue;
    out.add(w);
  }
  return out.join(' ');
}

/// Parses a quick-add line such as "quiz monday module 3".
/// Never throws; unknown input yields kind `other` and a null date.
ParsedDeadline parseQuickAdd(
  String text, {
  required DateTime now,
  List<ClassSlot> classSlots = const [],
  ExamDates? examDates,
  String? classIdContext,
}) {
  final sc = scanText(
    text,
    ref: now,
    classSlots: classSlots,
    examDates: examDates,
    classIdContext: classIdContext,
  );
  final unresolved = [...sc.unresolved];

  final resolved = sc.dates.where((d) => d.date != null).toList()
    ..sort((a, b) => a.start.compareTo(b.start));
  DateTime? date = resolved.isEmpty ? null : resolved.first.date;
  for (final extra in resolved.skip(1)) {
    unresolved.add(text.substring(extra.start, extra.end));
  }
  date ??= sc.slotDate;

  final times = [...sc.times]
    ..sort((a, b) {
      final p = b.priority.compareTo(a.priority);
      return p != 0 ? p : a.start.compareTo(b.start);
    });
  final time = times.isEmpty ? null : times.first.minutes;

  final spans = <ParsedSpan>[
    if (sc.kindStart != null)
      ParsedSpan(sc.kindStart!, sc.kindEnd!, SpanType.kind),
    for (final d in sc.dates) ParsedSpan(d.start, d.end, SpanType.date),
    for (final t in sc.times)
      if (t.end > t.start && t.priority > 1)
        ParsedSpan(t.start, t.end, SpanType.time),
    ...sc.subjectSpans,
  ]..sort((a, b) => a.start.compareTo(b.start));

  final left = _leftover(text, spans);
  final title = sc.label.isEmpty
      ? (left.isEmpty ? 'Deadline' : left)
      : (left.isEmpty ? sc.label : '${sc.label} · $left');

  if (spans.isEmpty && left.isNotEmpty) unresolved.add(left);

  var conf = 0.0;
  if (sc.kind != DeadlineKind.other) conf += 0.3;
  if (date != null) conf += 0.5;
  if (time != null) conf += 0.1;
  if (sc.inferredClassId != null) conf += 0.1;
  conf -= 0.2 * unresolved.length;
  conf = conf.clamp(0.0, 1.0);

  return ParsedDeadline(
    kind: sc.kind,
    date: date,
    time: time,
    title: title,
    note: left.isEmpty ? null : left,
    inferredClassId: sc.inferredClassId,
    confidence: conf,
    spans: spans,
    unresolved: unresolved,
  );
}
