// Pure Dart: VIT Vellore's weekly slot grid, as shown on VTOP's Time Table
// page. A slot name like "F1" or "L37" stands for fixed days and times.

import '../parser/models.dart';

typedef SlotTime = ({int weekday, int startMin, int endMin});

int _t(int h, int m) => h * 60 + m;

/// Column times of the theory and lab rows; null = no class in that column.
final List<(int, int)?> _theoryTimes = [
  (_t(8, 0), _t(8, 50)),
  (_t(9, 0), _t(9, 50)),
  (_t(10, 0), _t(10, 50)),
  (_t(11, 0), _t(11, 50)),
  (_t(12, 0), _t(12, 50)),
  null,
  null, // lunch
  (_t(14, 0), _t(14, 50)),
  (_t(15, 0), _t(15, 50)),
  (_t(16, 0), _t(16, 50)),
  (_t(17, 0), _t(17, 50)),
  (_t(18, 0), _t(18, 50)),
  null, // 18:51 to 19:00 never holds a class
  (_t(19, 1), _t(19, 50)),
];
final List<(int, int)?> _labTimes = [
  (_t(8, 0), _t(8, 50)),
  (_t(8, 51), _t(9, 40)),
  (_t(9, 51), _t(10, 40)),
  (_t(10, 41), _t(11, 30)),
  (_t(11, 40), _t(12, 30)),
  (_t(12, 31), _t(13, 20)),
  null, // lunch
  (_t(14, 0), _t(14, 50)),
  (_t(14, 51), _t(15, 40)),
  (_t(15, 51), _t(16, 40)),
  (_t(16, 41), _t(17, 30)),
  (_t(17, 40), _t(18, 30)),
  (_t(18, 31), _t(19, 20)),
];

/// Theory slots per day, Monday first, in the columns of [_theoryTimes].
const _theory = [
  'A1 F1 D1 TB1 TG1 - - A2 F2 D2 TB2 TG2 - V3',
  'B1 G1 E1 TC1 TAA1 - - B2 G2 E2 TC2 TAA2 - V4',
  'C1 A1 F1 V1 V2 - - C2 A2 F2 TD2 TBB2 - V5',
  'D1 B1 G1 TE1 TCC1 - - D2 B2 G2 TE2 TCC2 - V6',
  'E1 C1 TA1 TF1 TD1 - - E2 C2 TA2 TF2 TDD2 - V7',
  'V8 X11 X12 Y11 Y12 - - X21 Z21 Y21 W21 W22 - V9',
  'V10 Y11 Y12 X11 X12 - - Y21 Z21 X21 W21 W22 - V11',
];

/// Lab slots: per day the first number of the morning and of the afternoon;
/// each half day has six.
const _labs = [
  (1, 31),
  (7, 37),
  (13, 43),
  (19, 49),
  (25, 55),
  (71, 77),
  (83, 89),
];

/// Slot name -> when it meets every week.
final Map<String, List<SlotTime>> vitSlots = () {
  final out = <String, List<SlotTime>>{};
  void add(String slot, int day, (int, int)? time) {
    if (time == null || slot == '-') return;
    (out[slot] ??= []).add((
      weekday: day + 1,
      startMin: time.$1,
      endMin: time.$2,
    ));
  }

  for (var day = 0; day < 7; day++) {
    for (final (i, slot) in _theory[day].split(' ').indexed) {
      add(slot, day, _theoryTimes[i]);
    }
    final (morning, afternoon) = _labs[day];
    for (var i = 0; i < 6; i++) {
      add('L${morning + i}', day, _labTimes[i]);
      add('L${afternoon + i}', day, _labTimes[7 + i]);
    }
  }
  return out;
}();

/// Column of VTOP's grid a class starting at [startMin] is in; null if none.
int? gridColumn(int startMin, {required bool lab}) {
  final i = (lab ? _labTimes : _theoryTimes).indexWhere(
    (t) => t?.$1 == startMin,
  );
  return i < 0 ? null : i;
}

bool isLabSlot(String slot) => RegExp(r'^L\d+$').hasMatch(slot);

/// "f1+tf1", "F1, TF1" or "F1 TF1" -> [F1, TF1]. "NIL" means no slot.
List<String> parseSlots(String text) => [
  ...{
    for (final s in text.toUpperCase().split(RegExp(r'[^A-Z0-9]+')))
      if (s.isNotEmpty && s != 'NIL') s,
  },
];

/// Names in [slots] that VIT's grid does not have.
List<String> unknownSlots(Iterable<String> slots) => [
  for (final s in slots)
    if (!vitSlots.containsKey(s)) s,
];

/// VTOP's kind code for a class of [course] in [slot].
String kindForSlot(ParsedCourse course, String slot) {
  if (isLabSlot(slot)) return 'LO';
  return kindOfCourse(course);
}

/// Rough kind from the course type, for classes VTOP gave no kind for.
String kindOfCourse(ParsedCourse course) {
  final t = (course.type ?? '').toLowerCase();
  if (t.contains('soft')) return 'SS';
  if (t.contains('lab') && !t.contains('theory')) return 'LO';
  return 'TH';
}

/// The weekly classes of [course] in [slots], in week order.
List<ParsedSession> sessionsForSlots(
  ParsedCourse course,
  Iterable<String> slots,
) => [
  for (final slot in slots)
    for (final t in vitSlots[slot] ?? const <SlotTime>[])
      ParsedSession(
        weekday: t.weekday,
        startMin: t.startMin,
        endMin: t.endMin,
        slot: slot,
        courseCode: course.code,
        kind: kindForSlot(course, slot),
        venue: course.venue ?? '',
        classId: course.classId,
      ),
]..sort(compareSessions);

int compareSessions(ParsedSession a, ParsedSession b) {
  final d = a.weekday.compareTo(b.weekday);
  return d != 0 ? d : a.startMin.compareTo(b.startMin);
}
