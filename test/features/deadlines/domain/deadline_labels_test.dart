import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/deadlines/domain/deadline_labels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 16, 10, 0);

  test('countdownLabel for all-day items', () {
    String f(DateTime d) => countdownLabel(d, true, now);
    expect(f(DateTime(2026, 12, 16)), 'Today');
    expect(f(DateTime(2026, 12, 17)), 'Tomorrow');
    expect(f(DateTime(2026, 12, 19)), 'In 3 days');
    expect(f(DateTime(2026, 12, 15)), 'Yesterday');
    expect(f(DateTime(2026, 12, 14)), '2 days ago');
    expect(f(DateTime(2027, 1, 2)), 'In 17 days');
  });

  test('countdownLabel for timed items', () {
    String f(DateTime d) => countdownLabel(d, false, now);
    expect(f(DateTime(2026, 12, 16, 13, 0)), 'in 3 h');
    expect(f(DateTime(2026, 12, 16, 10, 20)), 'in 20 min');
    expect(f(DateTime(2026, 12, 16, 9, 0)), 'Today'); // already passed today
    expect(f(DateTime(2026, 12, 17, 9, 0)), 'Tomorrow');
  });

  test('formatDue', () {
    expect(formatDue(DateTime(2026, 11, 18), true), 'Wed 18 Nov');
    expect(formatDue(DateTime(2026, 11, 18, 9, 5), false), 'Wed 18 Nov, 09:05');
  });

  test('pickClassId prefers lab for lab, else theory, else first', () {
    const kinds = {'T': 'Theory', 'P': 'Lab'};
    expect(pickClassId(['T', 'P'], DeadlineKind.lab, kinds), 'P');
    expect(pickClassId(['T', 'P'], DeadlineKind.quiz, kinds), 'T');
    expect(pickClassId(['P'], DeadlineKind.quiz, kinds), 'P');
    expect(pickClassId(['X'], DeadlineKind.lab, const {}), 'X');
    expect(pickClassId(const [], DeadlineKind.lab, kinds), isNull);
  });
}
