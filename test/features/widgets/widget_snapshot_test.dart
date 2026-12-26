import 'package:backbench/features/calendar/domain/calendar_day.dart';
import 'package:backbench/features/calendar/domain/day_kind_rules.dart';
import 'package:backbench/features/timetable/domain/schedule.dart';
import 'package:backbench/features/widgets/widget_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

ClassSlot slot(String id, int weekday, int start, {String? venue = 'SJT603'}) =>
    ClassSlot(
      classId: id,
      courseCode: 'BCSE301L',
      title: 'Software Engineering',
      kind: 'TH',
      venue: venue,
      weekday: weekday,
      startMin: start,
      endMin: start + 50,
      slotLabel: 'F1',
    );

void main() {
  final monday = DateTime(2026, 12, 28);

  Map<String, Object?> build({
    bool hasTimetable = true,
    Set<String> cancelled = const {},
    Map<DateTime, DayInfo> special = const {},
    List<WidgetDeadline> deadlines = const [],
  }) => buildWidgetSnapshot(
    today: monday,
    hasTimetable: hasTimetable,
    schedule: Schedule([
      slot('b', 1, 600, venue: null),
      slot('a', 1, 540),
      slot('c', 2, 540),
    ]),
    infoOn: (d) => special[d] ?? fallbackDay(d, const []),
    cancelledToday: cancelled,
    colorOf: (_) => 0xFFFFE24B,
    courseKeyOf: (_) => 'BCSE301',
    deadlines: deadlines,
  );

  List<Map<String, Object?>> days(Map<String, Object?> s) =>
      (s['days']! as List).cast();
  List<Object?> classes(Map<String, Object?> day) => day['classes']! as List;

  test('a class day, in time order', () {
    final d = days(build());
    expect(d, hasLength(kWidgetDays));
    expect(d.first['date'], '2026-12-28');
    expect(d.last['date'], '2027-02-25');
    expect(classes(d.first), [
      {
        'start': 540,
        'end': 590,
        'title': 'Software Engineering',
        'room': 'SJT603',
        'color': 0xFFFFE24B,
        'course': 'BCSE301',
      },
      {
        'start': 600,
        'end': 650,
        'title': 'Software Engineering',
        'color': 0xFFFFE24B,
        'course': 'BCSE301',
      },
    ]);
    expect(d.first.containsKey('off'), isFalse);
    expect(classes(d[5]), isEmpty); // Saturday
  });

  test('a class cancelled today comes back next week', () {
    final d = days(build(cancelled: {'a'}));
    expect(classes(d.first), hasLength(1));
    expect(classes(d[7]), hasLength(2));
  });

  test('holidays and exam days have a reason and no classes', () {
    final d = days(
      build(
        special: {
          monday: const DayInfo(DayKind.holiday, label: 'Pongal'),
          DateTime(2026, 12, 29): const DayInfo(DayKind.exam, examName: 'CAT1'),
        },
      ),
    );
    expect([d[0]['off'], d[1]['off']], ['Pongal', 'CAT-1 exam day']);
    expect([...classes(d[0]), ...classes(d[1])], isEmpty);
  });

  test('deadlines keep their time only when they have one', () {
    WidgetDeadline deadline(bool allDay) => WidgetDeadline(
      id: 7,
      title: 'Module 3',
      subtitle: 'Quiz · Software Engineering',
      color: 1,
      due: DateTime(2027, 1, 4, 14, 30),
      allDay: allDay,
    );
    final s = build(deadlines: [deadline(false), deadline(true)]);
    final list = (s['deadlines']! as List).cast<Map<String, Object?>>();
    expect(list[0]['minute'], 870);
    expect(list[1].containsKey('minute'), isFalse);
    expect(list[0]['date'], '2027-01-04');
  });

  test('without a timetable there are no days', () {
    expect(days(build(hasTimetable: false)), isEmpty);
  });
}
