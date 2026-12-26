// Draws made-up VTOP pages as the words text recognition would return.
import 'package:backbench/features/timetable/domain/vit_slots.dart';
import 'package:backbench/features/timetable/parser/models.dart';
import 'package:backbench/features/timetable/parser/screenshot_parser.dart';

const _char = 8.0, _h = 16.0, _space = 6.0;

/// The words of [text], centred on [cx] or starting at [left].
List<OcrWord> say(String text, double cy, {double? cx, double? left}) {
  final words = text.split(' ');
  final width =
      text.replaceAll(' ', '').length * _char + (words.length - 1) * _space;
  var x = left ?? cx! - width / 2;
  return [
    for (final w in words)
      () {
        final o = OcrWord(w, x, cy - _h / 2, x + w.length * _char, cy + _h / 2);
        x = o.right + _space;
        return o;
      }(),
  ];
}

/// Rows of the course list, 88 pixels each like VTOP's.
List<OcrWord> listPage(
  List<ParsedCourse> courses, {
  int firstSerial = 1,
  String date = '02-Nov-2026',
}) => [
  for (final (i, c) in courses.indexed) ...[
    ...say('${firstSerial + i}', i * 88 + 44, cx: 88),
    ...say('General', i * 88 + 32, left: 124),
    ...say('(Semester)', i * 88 + 56, left: 124),
    ...say('${c.code} - ${c.title}', i * 88 + 32, cx: 480),
    if (c.type != null) ...say('( ${c.type} )', i * 88 + 56, cx: 480),
    ...say('Regular', i * 88 + 44, cx: 860),
    if (c.classId != null) ...say(c.classId!, i * 88 + 44, cx: 990),
    ...say('${_or(c.slots.join('+'))} -', i * 88 + 20, cx: 1150),
    ...say(_or(c.venue ?? ''), i * 88 + 68, cx: 1150),
    if (c.faculty != null) ...say('${c.faculty} -', i * 88 + 20, left: 1240),
    if (c.school != null) ...say(c.school!, i * 88 + 68, left: 1240),
    ...say('01-Nov-2026 12:04', i * 88 + 44, cx: 1600),
    ...say(date, i * 88 + 32, cx: 1800),
    ...say('- Biometric', i * 88 + 56, cx: 1800),
  ],
  ...say('Total Number Of Credits: 20.5', courses.length * 88 + 24, cx: 980),
];

String _or(String s) => s.isEmpty ? 'NIL' : s;

const _left = 320.0, _column = 150.0, _row = 80.0;

/// The weekly grid with every slot name, and [sessions] in their cells,
/// wrapped over two or three lines as VTOP does.
List<OcrWord> gridPage(List<ParsedSession> sessions) {
  final taken = {for (final s in sessions) (s.weekday, s.startMin, s.slot): s};
  final out = <OcrWord>[];
  for (final MapEntry(key: slot, value: times) in vitSlots.entries) {
    final lab = isLabSlot(slot);
    for (final t in times) {
      final x = _left + gridColumn(t.startMin, lab: lab)! * _column;
      final y = 100 + ((t.weekday - 1) * 2 + (lab ? 1 : 0)) * _row;
      final s = taken[(t.weekday, t.startMin, slot)];
      if (s == null) {
        out.addAll(say(slot, y, cx: x));
        continue;
      }
      final lines = slot.length > 2 && !lab
          ? ['$slot-', '${s.courseCode}-${s.kind}-', '${s.venue}-ALL']
          : ['$slot-${s.courseCode}-', '${s.kind}-${s.venue}-ALL'];
      for (final (i, l) in lines.indexed) {
        out.addAll(say(l, y + (i - (lines.length - 1) / 2) * 22, cx: x));
      }
    }
  }
  return out;
}

/// [words] with every text equal to [from] read as [to].
List<OcrWord> misread(List<OcrWord> words, String from, String to) {
  assert(words.any((w) => w.text == from), '$from is not on the page');
  return [
    for (final w in words)
      w.text == from ? OcrWord(to, w.left, w.top, w.right, w.bottom) : w,
  ];
}

/// The part of a page between [top] and [bottom], as after scrolling.
List<OcrWord> cut(List<OcrWord> words, double top, double bottom) => [
  for (final w in words)
    if (w.cy > top && w.cy < bottom) w,
];
