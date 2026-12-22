// Parses the text of a VIT course syllabus (as copied from the PDF: hard line
// breaks, page headers/footers, blank lines) into modules and topics, or for
// a lab into its list of experiments. Pure Dart, no Flutter imports.

import 'dart:convert';

/// One module of a theory syllabus.
class SyllabusModule {
  const SyllabusModule({
    required this.n,
    required this.title,
    this.hours,
    this.topics = const [],
  });

  final int n;
  final String title;
  final int? hours;

  /// Topic phrases of the module body (may be empty, e.g. "Contemporary
  /// Issues").
  final List<String> topics;

  Map<String, Object?> toJson() => {'n': n, 'title': title, 'topics': topics};

  factory SyllabusModule.fromJson(Map<String, Object?> j) => SyllabusModule(
    n: (j['n'] as num?)?.toInt() ?? 0,
    title: j['title'] as String? ?? '',
    topics: [for (final t in (j['topics'] as List? ?? const [])) '$t'],
  );
}

class ParsedSyllabus {
  const ParsedSyllabus({
    this.courseCode,
    this.title,
    this.modules = const [],
    this.experiments = const [],
  });

  final String? courseCode;
  final String? title;
  final List<SyllabusModule> modules;

  /// Lab experiments, one string each.
  final List<String> experiments;

  bool get isEmpty => modules.isEmpty && experiments.isEmpty;

  /// What is stored in `course_profiles.modules`: the modules, or for a lab
  /// its experiments as the topics of one module "Experiments".
  List<SyllabusModule> get profileModules => modules.isNotEmpty || isEmpty
      ? modules
      : [SyllabusModule(n: 1, title: 'Experiments', topics: experiments)];
}

String encodeModules(List<SyllabusModule> m) =>
    jsonEncode([for (final x in m) x.toJson()]);

/// Tolerant decoder of `course_profiles.modules` (bad JSON gives []).
List<SyllabusModule> decodeModules(String? json) {
  if (json == null || json.isEmpty) return const [];
  try {
    return [
      for (final m in jsonDecode(json) as List)
        SyllabusModule.fromJson((m as Map).cast<String, Object?>()),
    ];
  } catch (_) {
    return const [];
  }
}

final _moduleStart = RegExp(
  r'^Module\s*:?\s*(\d+)\s*(.*)$',
  caseSensitive: false,
);
final _hoursLine = RegExp(r'^(\d+)\s+hours?$', caseSensitive: false);
final _loneNumber = RegExp(r'^\d+$');
final _courseCode = RegExp(r'^[A-Z]{4}\d{3}[A-Z]$');
final _itemStart = RegExp(r'^(\d+)\s*[.)]?\s+(\S.*)$');
final _itemBare = RegExp(r'^(\d+)\s*[.)]?$');

// Page headers/footers the PDF copy drags in.
final _noise = RegExp(
  r'^(Agenda Item|Item \d+\s*/|Proceedings of the|Approved by|'
  r'Recommended by)',
  caseSensitive: false,
);
final _proceedings = RegExp(r'^Proceedings of the', caseSensitive: false);

// Where a module / the experiment list ends.
final _bodyEnd = RegExp(
  r'^(Total (Lecture|Laboratory|Practical) Hours|Text Books?|Reference Books?|'
  r'Mode of (Evaluation|Assessment))',
  caseSensitive: false,
);
final _labStart = RegExp(
  r'^(Indicative Experiments|List of Experiments)\b',
  caseSensitive: false,
);
final _labEnd = RegExp(
  r'^(Total (Laboratory|Practical|Lecture) Hours|Mode of|Text Books?|'
  r'Reference Books?)',
  caseSensitive: false,
);
final _splitTopics = RegExp(r'[,;:]|\s[-\u2013\u2014]\s');

/// Non-empty trimmed lines without page noise (and without the page number
/// that follows a "Proceedings of the ..." footer).
List<String> _cleanLines(String text) {
  final raw = [
    for (final l in text.split(RegExp(r'\r\n|\r|\n')))
      l.replaceAll(RegExp(r'\s+'), ' ').trim(),
  ].where((l) => l.isNotEmpty).toList();
  final out = <String>[];
  var afterFooter = false;
  for (final l in raw) {
    if (_proceedings.hasMatch(l)) {
      afterFooter = true;
      continue;
    }
    if (afterFooter && _loneNumber.hasMatch(l)) {
      afterFooter = false;
      continue;
    }
    afterFooter = false;
    if (_noise.hasMatch(l)) continue;
    out.add(l);
  }
  return out;
}

ParsedSyllabus parseSyllabus(String text) {
  final lines = _cleanLines(text);
  final (code, title) = _header(lines);
  final modules = _modules(lines);
  final experiments = modules.isEmpty ? _experiments(lines) : const <String>[];
  return ParsedSyllabus(
    courseCode: code,
    title: title,
    modules: modules,
    experiments: experiments,
  );
}

(String?, String?) _header(List<String> lines) {
  String? code, title;
  for (var i = 0; i < lines.length && i < 40; i++) {
    if (_courseCode.hasMatch(lines[i])) {
      code = lines[i];
      break;
    }
  }
  // "Course Title" label (some PDFs), else the first line after the code.
  for (var i = 0; i < lines.length && i < 60; i++) {
    if (lines[i].toLowerCase() == 'course title' && i + 1 < lines.length) {
      title = lines[i + 1];
      break;
    }
  }
  if (title == null && code != null) {
    final at = lines.indexOf(code);
    for (var i = at + 1; i < lines.length && i < at + 6; i++) {
      final l = lines[i];
      if (RegExp(r'^pre-?requisite', caseSensitive: false).hasMatch(l) ||
          l.toUpperCase() == 'NIL') {
        continue;
      }
      title = l;
      break;
    }
  }
  return (code, title);
}

List<SyllabusModule> _modules(List<String> lines) {
  final out = <SyllabusModule>[];
  var i = 0;
  while (i < lines.length) {
    final m = _moduleStart.firstMatch(lines[i]);
    if (m == null) {
      i++;
      continue;
    }
    final n = int.parse(m.group(1)!);
    var title = m.group(2)!.trim();
    i++;
    var titleOnOwnLine = false;
    // "Module:2" alone: the title is on the next line.
    if (title.isEmpty && i < lines.length && !_hoursLine.hasMatch(lines[i])) {
      title = lines[i];
      titleOnOwnLine = true;
      i++;
    }
    int? hours;
    if (i < lines.length) {
      final h = _hoursLine.firstMatch(lines[i]);
      if (h != null) {
        hours = int.parse(h.group(1)!);
        i++;
      }
    }
    // A title that wrapped across the hours line ("...Project / 6 hours /
    // Management"): a short unpunctuated line right after the hours.
    if (titleOnOwnLine && hours != null && i + 1 < lines.length) {
      final l = lines[i];
      if (l.split(' ').length <= 3 &&
          !RegExp(r'[,;:.\-]').hasMatch(l) &&
          !_moduleStart.hasMatch(l) &&
          !_bodyEnd.hasMatch(l)) {
        title = '$title $l';
        i++;
      }
    }
    final body = <String>[];
    while (i < lines.length &&
        !_moduleStart.hasMatch(lines[i]) &&
        !_bodyEnd.hasMatch(lines[i])) {
      // Page numbers inside a body are lone numbers.
      if (!_loneNumber.hasMatch(lines[i])) body.add(lines[i]);
      i++;
    }
    out.add(
      SyllabusModule(
        n: n,
        title: title,
        hours: hours,
        topics: _topics(body.join(' ')),
      ),
    );
  }
  return out;
}

/// Splits a module body into topic phrases.
List<String> _topics(String body) {
  final out = <String>[];
  for (final part in body.split(_splitTopics)) {
    final t = part
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^[\s.\-\u2013]+|[\s.]+$'), '')
        .trim();
    if (t.length < 3 || RegExp(r'^[\d\s.]+$').hasMatch(t)) continue;
    if (!out.contains(t)) out.add(t);
  }
  return out;
}

List<String> _experiments(List<String> lines) {
  var i = lines.indexWhere(_labStart.hasMatch);
  if (i < 0) return const [];
  i++;
  final items = <StringBuffer>[];
  var expected = 1;
  for (; i < lines.length; i++) {
    final l = lines[i];
    if (_labEnd.hasMatch(l)) break;
    // An item starts with the next number in sequence, so a wrapped line
    // that happens to begin with a number ("64 bit block size") is not one.
    final s = _itemStart.firstMatch(l);
    if (s != null && int.parse(s.group(1)!) == expected) {
      items.add(StringBuffer(s.group(2)!));
      expected++;
      continue;
    }
    // A bare "3": the text of the item is on the next line.
    final b = _itemBare.firstMatch(l);
    if (b != null && int.parse(b.group(1)!) == expected) {
      items.add(StringBuffer());
      expected++;
      continue;
    }
    if (items.isEmpty || _loneNumber.hasMatch(l)) continue; // stray page no.
    final cur = items.last;
    if (cur.isNotEmpty) cur.write(' ');
    cur.write(l);
  }
  return [
    for (final b in items)
      if (b.toString().trim().isNotEmpty)
        b.toString().replaceAll(RegExp(r'\s+'), ' ').trim(),
  ];
}
