import 'package:backbench/features/timetable/parser/models.dart';
import 'package:backbench/features/timetable/parser/session_merge.dart';
import 'package:flutter_test/flutter_test.dart';

ParsedSession s(
  int day,
  int start,
  int end,
  String slot,
  String code, [
  String kind = 'LO',
]) => ParsedSession(
  weekday: day,
  startMin: start,
  endMin: end,
  slot: slot,
  courseCode: code,
  kind: kind,
  venue: 'SJT316',
);

void main() {
  test('merges L37 + L38', () {
    final out = mergeAdjacent([
      s(1, 14 * 60 + 51, 15 * 60 + 40, 'L38', 'BCSE309P'),
      s(1, 14 * 60, 14 * 60 + 50, 'L37', 'BCSE309P'),
    ]);
    expect(out.length, 1);
    expect(out.single.startMin, 14 * 60);
    expect(out.single.endMin, 15 * 60 + 40);
    expect(out.single.slot, 'L37+L38');
  });

  test('does not merge across courses, days, kinds or large gaps', () {
    final out = mergeAdjacent([
      s(1, 480, 530, 'L1', 'A'),
      s(1, 531, 580, 'L2', 'B'),
      s(2, 531, 580, 'L2', 'A'),
      s(1, 531, 580, 'L2', 'A', 'TH'),
      s(1, 600, 650, 'L3', 'A'),
    ]);
    expect(out.length, 5);
  });

  test('merges three in a row', () {
    final out = mergeAdjacent([
      s(1, 480, 530, 'L1', 'A'),
      s(1, 531, 580, 'L2', 'A'),
      s(1, 581, 630, 'L3', 'A'),
    ]);
    expect(out.single.slot, 'L1+L2+L3');
    expect(out.single.endMin, 630);
  });

  test('empty input', () => expect(mergeAdjacent([]), isEmpty));
}
