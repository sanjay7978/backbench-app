import 'package:backbench/features/timetable/domain/draft_edits.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/models.dart';
import 'package:backbench/features/timetable/parser/session_merge.dart';
import 'package:flutter_test/flutter_test.dart';

const theory = ParsedCourse(
  code: 'BCSE301L',
  title: 'Software Engineering',
  type: 'Theory Only',
  classId: 'VL1',
  slots: ['F1', 'TF1'],
  venue: 'SJT603',
  faculty: 'A TEACHER',
);
const lab = ParsedCourse(
  code: 'BCSE301P',
  title: 'Software Engineering Lab',
  type: 'Lab Only',
  classId: 'VL2',
  slots: ['L51', 'L52'],
  venue: 'SJT622',
);

ParsedCourse edited(ParsedCourse c, {List<String>? slots, String? venue}) =>
    ParsedCourse(
      code: c.code,
      title: c.title,
      type: c.type,
      classId: c.classId,
      slots: slots ?? c.slots,
      venue: venue ?? c.venue,
      faculty: c.faculty,
    );

void main() {
  late TimetableDraft d;
  setUp(() => d = addCourse(addCourse(const TimetableDraft(), theory), lab));

  List<String> of(TimetableDraft d, String code) => [
    for (final s in d.sessions)
      if (s.courseCode == code) '${s.weekday} ${s.slot} ${s.venue}',
  ];

  test('adding a course adds the classes of its slots', () {
    // F1: Mon and Wed, TF1: Fri. The lab: two periods on Thursday.
    expect(of(d, 'BCSE301L'), ['1 F1 SJT603', '3 F1 SJT603', '5 TF1 SJT603']);
    expect(of(d, 'BCSE301P'), ['4 L51 SJT622', '4 L52 SJT622']);
    expect(d.sessions.last.kind, 'LO');
  });

  test('changed slots change only those classes', () {
    final u = updateCourse(d, edited(theory, slots: ['F1', 'TA1']));
    expect(of(u, 'BCSE301L'), ['1 F1 SJT603', '3 F1 SJT603', '5 TA1 SJT603']);
    expect(of(u, 'BCSE301P'), of(d, 'BCSE301P'));
  });

  test('a new room moves the classes, but not one with a room of its own', () {
    final wed = d.sessions[1];
    final own = replaceBlock(d, wed, withSession(wed, venue: 'PRP101'));
    final u = updateCourse(own, edited(theory, venue: 'SJT404'));
    expect(of(u, 'BCSE301L'), ['1 F1 SJT404', '3 F1 PRP101', '5 TF1 SJT404']);
  });

  test('editing a joined lab changes both periods', () {
    final block = mergeAdjacent(d.sessions)
        .firstWhere((s) => s.courseCode == 'BCSE301P');
    expect(block.slot, 'L51+L52');
    final u = replaceBlock(
      d,
      block,
      withSession(block, weekday: 2, venue: 'SJT111'),
    );
    expect(of(u, 'BCSE301P'), ['2 L51 SJT111', '2 L52 SJT111']);

    // New times: one class with exactly those times.
    final moved = ParsedSession(
      weekday: 4,
      startMin: 600,
      endMin: 700,
      slot: block.slot,
      courseCode: block.courseCode,
      kind: block.kind,
      venue: block.venue,
    );
    final t = replaceBlock(d, block, moved);
    expect(of(t, 'BCSE301P'), ['4 L51+L52 SJT622']);
    // Taking away its slots still removes it.
    expect(of(updateCourse(t, edited(lab, slots: [])), 'BCSE301P'), isEmpty);

    expect(of(replaceBlock(d, block, null), 'BCSE301P'), isEmpty);
    expect(of(replaceBlock(d, block, null), 'BCSE301L'), hasLength(3));
  });

  test('a class given to another course drops the old class number', () {
    final s = withSession(d.sessions.first, courseCode: 'BCSE301P');
    expect(s.classId, isNull);
  });

  test('overlaps finds clashes between courses only', () {
    expect(overlaps(d.sessions), isEmpty);
    const other = ParsedCourse(code: 'BCSE999L', title: 'X', slots: ['TF1']);
    final (a, b) = overlaps(addCourse(d, other).sessions).single;
    expect({a.courseCode, b.courseCode}, {'BCSE301L', 'BCSE999L'});
    expect(a.weekday, 5);
    // G2 on Thursday touches both periods of the lab: still one clash.
    const g2 = ParsedCourse(code: 'BCSE998L', title: 'Y', slots: ['G2']);
    expect(overlaps(addCourse(d, g2).sessions), hasLength(1));
  });

  test('fillFromSaved completes a grid-only import', () {
    ParsedCourse bare(List<String> slots) => ParsedCourse(
      code: 'BCSE301L',
      title: 'Unknown',
      slots: slots,
      venue: 'SJT1',
    );
    ParsedCourse fill(ParsedCourse c) =>
        fillFromSaved(TimetableDraft(courses: [c]), [theory]).courses.single;
    final same = fill(bare(['TF1', 'F1']));
    expect(same.title, 'Software Engineering');
    expect(same.faculty, 'A TEACHER');
    expect(same.venue, 'SJT1');
    expect(same.classId, isNull); // the repository decides that
    // Other slots can mean another teacher.
    expect(fill(bare(['A1'])).faculty, isNull);
  });

  test('sameAs notices any change', () {
    expect(d.sameAs(d.copyWith()), isTrue);
    expect(d.sameAs(removeCourse(d, 'BCSE301P')), isFalse);
  });
}
