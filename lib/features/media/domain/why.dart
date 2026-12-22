// "Why is this here?": turns a row's `assign_debug` JSON into short, human
// sentences (SORTING_RULES.md section H/I/Q). Pure Dart, tolerant of missing
// or odd keys (older rows have only phase-1 data, some have none).

import 'dart:convert';

import '../../../core/db/enums.dart';

/// One line of the explanation: a [title] ("Decision", "Class time", ...) and
/// the [text] under it.
class WhyLine {
  const WhyLine(this.title, this.text);
  final String title;
  final String text;

  @override
  String toString() => '$title: $text';
}

/// Short labels for the signal keys of the class scorer (section H).
const signalLabels = {
  's_classid': 'Class ID',
  's_code': 'Course code',
  's_slot': 'Slot',
  's_faculty': 'Faculty name',
  's_title': 'Title words',
  's_time': 'Class time',
  's_kw': 'Keywords', // rows sorted before v14
  's_bm25': 'Topic words',
  's_phrase': 'Syllabus topics',
  's_venue': 'Venue',
  's_zone': 'Code in header/footer',
  's_neighbor': 'Nearby photos',
  's_recent_user': 'Your recent filing',
};

const _sourceLabels = {
  'camera': 'Camera photo',
  'screenshot': 'Screenshot',
  'whatsapp': 'WhatsApp image',
  'inApp': 'Taken in the app',
  'download': 'Downloaded image',
  'chat': 'Chat image',
  'other': 'Other folder',
};

const _docLabels = {
  DocType.board: 'Board',
  DocType.slide: 'Slide',
  DocType.syllabus: 'Syllabus',
  DocType.rubric: 'Rubric',
  DocType.schedule: 'Schedule',
  DocType.importantTopics: 'Important topics',
  DocType.notes: 'Notes',
  DocType.announcement: 'Announcement',
  DocType.question: 'Question',
  DocType.document: 'Document',
  DocType.other: 'Other',
};

Map<String, Object?>? _map(Object? o) =>
    o is Map ? o.cast<String, Object?>() : null;

List<Object?> _list(Object? o) => o is List ? o : const [];

double? _num(Object? o) => o is num ? o.toDouble() : null;

/// Explains [assignDebugJson] (the raw column text; null/garbage is fine).
/// [userMoved]: the user filed it by hand, which overrides what the pipeline
/// believed. [classLabels] maps class id -> display label; without it the
/// course code from the debug data is used.
List<WhyLine> explain(
  String? assignDebugJson, {
  bool userMoved = false,
  DocType? docType,
  Map<String, String> classLabels = const {},
}) {
  Map<String, Object?>? d;
  if (assignDebugJson != null && assignDebugJson.isNotEmpty) {
    try {
      d = _map(jsonDecode(assignDebugJson));
    } catch (_) {
      d = null;
    }
  }
  d ??= const {};

  final scores = [
    for (final s in _list(d['scores']))
      if (_map(s) != null) _map(s)!,
  ];
  String labelOf(Map<String, Object?> s) {
    final id = s['classId'];
    return (id is String ? classLabels[id] : null) ??
        (s['course'] is String ? s['course']! as String : 'a subject');
  }

  final out = <WhyLine>[];
  out.add(
    WhyLine(
      'Decision',
      userMoved
          ? 'You put this here.'
          : _decisionText(d, scores, labelOf, _liveTimeLabel(d, labelOf)),
    ),
  );

  // Source
  final source = d['source'];
  if (source is String) {
    out.add(WhyLine('Source', _sourceLabels[source] ?? source));
  }

  // Time window (camera photos only: the list is empty for other sources).
  final time = [
    for (final t in _list(d['time']))
      if (_map(t) != null) _map(t)!,
  ];
  final live = time.where((t) => (_num(t['score']) ?? 0) > 0).toList();
  if (live.isNotEmpty) {
    final names = live.map(labelOf).toSet().join(', ');
    final zone = live.first['zone'];
    out.add(
      WhyLine(
        'Class time',
        'Taken ${zone == 'core' ? 'during' : 'around'} $names'
            '${live.length > 1 ? ' (classes overlap)' : ''}.',
      ),
    );
  } else if (source == 'camera' && d.containsKey('time')) {
    out.add(const WhyLine('Class time', 'Not taken in any class window.'));
  }

  // Quality
  final q = _map(d['quality']);
  if (q != null) {
    final rule = q['rule'];
    out.add(
      WhyLine('Photo quality', switch (rule) {
        'R-E1' => 'Too blurry (R-E1).',
        'R-E2' => 'A little soft, kept (R-E2).',
        'R-E3' => 'Too dark or too bright (R-E3).',
        _ => 'Sharp enough.',
      }),
    );
  }

  // Study material
  final study = _map(d['study']);
  if (study != null) {
    final isStudy = study['isStudy'];
    final type = study['visualType'];
    final rules = _list(study['rules']).whereType<String>().join(', ');
    out.add(
      WhyLine(
        'Study material',
        '${isStudy == true
                ? 'Looks like study material'
                : isStudy == false
                ? 'Does not look like study material'
                : 'Not checked'}'
            '${type is String ? ' ($type)' : ''}'
            '${rules.isEmpty ? '' : ' [$rules]'}.',
      ),
    );
  }

  // Presence gate
  final gate = _map(d['gate']);
  final day = _map(d['day']);
  if (gate != null || day != null) {
    final parts = <String>[
      if (gate?['allowed'] == true) 'Looks like you were in class',
      if (gate?['allowed'] == false) 'No proof you were in class',
      if (day?['likelyAbsent'] == true) 'you seem to have missed this day',
      if (day?['cluster'] == true) 'part of a group of photos from one lecture',
    ];
    if (parts.isNotEmpty) {
      final s = parts.join('; ');
      out.add(
        WhyLine('Presence check', '${s[0].toUpperCase()}${s.substring(1)}.'),
      );
    }
  }

  if (docType != null) {
    out.add(WhyLine('Document type', _docLabels[docType] ?? docType.name));
  }

  // Top classes
  for (var i = 0; i < scores.length && i < 3; i++) {
    final s = scores[i];
    final total = _num(s['total']);
    final sig = _map(s['signals']) ?? const {};
    final parts = [
      for (final e
          in (sig.entries.where((e) => _num(e.value) != null).toList()
            ..sort((a, b) => _num(b.value)!.compareTo(_num(a.value)!))))
        '${signalLabels[e.key] ?? e.key} ${_signed(_num(e.value)!)}',
    ];
    out.add(
      WhyLine(
        '${i + 1}. ${labelOf(s)}',
        '${total == null ? '' : 'Score ${total.toStringAsFixed(1)}'}'
            '${parts.isEmpty ? '' : '${total == null ? '' : ': '}${parts.join(', ')}'}'
            '${s['h9'] == 'lost' ? ' (lost to its theory/lab twin)' : ''}',
      ),
    );
  }
  return out;
}

/// The class whose time window the photo fell in (first live candidate).
String? _liveTimeLabel(
  Map<String, Object?> d,
  String Function(Map<String, Object?>) labelOf,
) {
  for (final t in _list(d['time'])) {
    final m = _map(t);
    if (m != null && (_num(m['score']) ?? 0) > 0) return labelOf(m);
  }
  return null;
}

String _signed(double v) =>
    '${v >= 0 ? '+' : '-'}${v.abs().toStringAsFixed(v.abs() == v.abs().roundToDouble() ? 0 : 1)}';

/// The strongest signal of [top] as a phrase: "course code BCSE318L found in
/// the text".
String _evidence(Map<String, Object?> top, String label) {
  final sig = _map(top['signals']) ?? const {};
  double v(String k) => _num(sig[k]) ?? 0;
  if (v('s_classid') > 0) return 'class ID found in the text';
  if (v('s_zone') > 0) return 'course code $label in the header or footer';
  if (v('s_code') > 0) return 'course code $label found in the text';
  if (v('s_faculty') > 0) return 'faculty name found in the text';
  if (v('s_title') > 0) return 'subject title words found in the text';
  if (v('s_time') > 0) return 'taken during its class time';
  if (v('s_phrase') > 0) return 'syllabus topics of this subject found';
  if (v('s_bm25') > 0 || v('s_kw') > 0) {
    return 'the words match this subject';
  }
  return 'best match for $label';
}

String _decisionText(
  Map<String, Object?> d,
  List<Map<String, Object?>> scores,
  String Function(Map<String, Object?>) labelOf,
  String? timeLabel,
) {
  final dec = _map(d['decision']);
  final rule = dec?['rule'];
  final top = scores.isEmpty ? null : scores.first;
  final topLabel = top == null ? 'a subject' : labelOf(top);
  if (rule is! String) {
    // Only phase 1 ran (or nothing yet).
    final rules = _list(d['rules']).whereType<String>().toList();
    final q = _map(d['quality']);
    if (rules.contains('N-reimport')) {
      return 'Sent to Inbox because your timetable changed (N).';
    }
    if (q?['rule'] == 'R-E1' || q?['rule'] == 'R-E3') {
      return 'Ignored: photo quality too low (${q!['rule']}).';
    }
    final ex = d['excludeReason'];
    if (ex is String) {
      return 'Skipped: $ex${rules.isEmpty ? '' : ' (${rules.last})'}.';
    }
    if (rules.contains('R-D1')) {
      return 'In Inbox until its content is read; taken in class time (R-D1).';
    }
    if (d.isEmpty) return 'No details recorded yet.';
    return 'Waiting for its text to be read.';
  }
  final tag = ' ($rule)';
  switch (rule) {
    case 'R-I1':
      return 'Filed automatically: class ID found in the text$tag';
    case 'R-I3':
      return 'Filed automatically: '
          '${top == null ? 'clear best match' : _evidence(top, topLabel)}$tag';
    case 'R-I4':
      return 'Filed automatically: taken during ${timeLabel ?? topLabel} class time$tag';
    case 'R-I10':
      return 'Filed automatically under $topLabel; theory and lab both fit, '
          'so it shows under both$tag';
    case 'R-I2':
      return 'Kept in General: it mentions several of your subjects$tag';
    case 'R-I5':
      return 'In Inbox: best guess is $topLabel, but not sure enough$tag';
    case 'R-I6':
      return 'In Inbox: study material, but no subject stands out$tag';
    case 'R-I7':
      return 'Ignored: does not look like study material$tag';
    case 'R-I8':
      return 'In Inbox: class time and the text point to different subjects$tag';
    case 'R-I9':
      final r = dec?['reason'];
      return 'It mentions a course code that is not in your timetable'
          '${r is String && r.isNotEmpty ? ' ($r)' : ''}$tag';
    case 'R-F4':
      return 'Ignored: taken in class time but nothing shows you were in '
          'class or that it is study material$tag';
    case 'R-D2.2':
      return 'Ignored: looks like a personal photo$tag';
  }
  final status = dec?['status'];
  return 'Decided by rule $rule${status is String ? ' ($status)' : ''}.';
}
