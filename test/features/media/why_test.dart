import 'dart:convert';

import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/media/domain/why.dart';
import 'package:flutter_test/flutter_test.dart';

String _debug(Map<String, Object?> m) => jsonEncode(m);

String _text(List<WhyLine> l, String title) =>
    l.firstWhere((x) => x.title == title).text;

void main() {
  final r3 = _debug({
    'source': 'screenshot',
    'rules': ['R-B2'],
    'decision': {'rule': 'R-I3', 'status': 'auto'},
    'study': {
      'isStudy': true,
      'visualType': 'document',
      'rules': ['R-F9'],
    },
    'gate': {'allowed': false, 'rule': 'none'},
    'day': {'likelyAbsent': false, 'cluster': false},
    'doc': 'R-J1',
    'scores': [
      {
        'classId': 'C1',
        'course': 'BCSE318L',
        'total': 4.2,
        'signals': {'s_title': 0.7, 's_code': 3.5},
      },
      {
        'classId': 'C2',
        'course': 'BCSE301L',
        'total': 0.5,
        'signals': {'s_kw': 0.5},
      },
    ],
  });

  test('R-I3 with a course code reads in plain words', () {
    final l = explain(r3, docType: DocType.syllabus);
    expect(
      _text(l, 'Decision'),
      'Filed automatically: course code BCSE318L found in the text (R-I3)',
    );
    expect(_text(l, 'Source'), 'Screenshot');
    expect(_text(l, 'Document type'), 'Syllabus');
    expect(_text(l, 'Study material'), contains('Looks like study material'));
    // Top classes, strongest signal first, with readable labels.
    expect(
      _text(l, '1. BCSE318L'),
      'Score 4.2: Course code +3.5, Title words +0.7',
    );
    expect(_text(l, '2. BCSE301L'), contains('Keywords'));
  });

  test('class labels override the course code', () {
    final l = explain(r3, classLabels: {'C1': 'BCSE318L · Theory'});
    expect(l.any((x) => x.title == '1. BCSE318L · Theory'), isTrue);
  });

  test('user-moved items say so', () {
    final l = explain(r3, userMoved: true);
    expect(_text(l, 'Decision'), 'You put this here.');
  });

  test('camera time window and R-I4 / R-I5', () {
    final l = explain(
      _debug({
        'source': 'camera',
        'time': [
          {'classId': 'C1', 'course': 'BCSE305L', 'zone': 'core', 'score': 2.0},
        ],
        'decision': {'rule': 'R-I4', 'status': 'auto'},
      }),
    );
    expect(_text(l, 'Decision'), contains('during BCSE305L class time'));
    expect(_text(l, 'Class time'), 'Taken during BCSE305L.');

    final i5 = explain(
      _debug({
        'decision': {'rule': 'R-I5'},
        'scores': [
          {'classId': 'C1', 'course': 'BCSE305L', 'total': 1.8},
        ],
      }),
    );
    expect(
      _text(i5, 'Decision'),
      startsWith('In Inbox: best guess is BCSE305L'),
    );
  });

  test('quality and gate flags', () {
    final l = explain(
      _debug({
        'quality': {'blur': 3.0, 'rule': 'R-E1'},
        'gate': {'allowed': false, 'rule': 'R-D2.5'},
        'day': {'likelyAbsent': true, 'cluster': false},
      }),
    );
    expect(_text(l, 'Decision'), contains('R-E1'));
    expect(_text(l, 'Photo quality'), 'Too blurry (R-E1).');
    expect(_text(l, 'Presence check'), contains('missed this day'));
  });

  test('missing, empty and broken JSON do not throw', () {
    expect(_text(explain(null), 'Decision'), 'No details recorded yet.');
    expect(_text(explain(''), 'Decision'), 'No details recorded yet.');
    expect(_text(explain('not json'), 'Decision'), 'No details recorded yet.');
    expect(_text(explain('[1,2]'), 'Decision'), 'No details recorded yet.');
    // Wrong types everywhere.
    final l = explain(
      _debug({
        'scores': [
          'x',
          {'total': 'high', 'signals': 5},
        ],
        'time': 3,
        'study': 'no',
        'decision': {'rule': 7},
      }),
    );
    expect(l, isNotEmpty);
    // Unknown rule falls back to its id.
    expect(
      _text(
        explain(
          _debug({
            'decision': {'rule': 'R-Z9', 'status': 'inbox'},
          }),
        ),
        'Decision',
      ),
      contains('R-Z9'),
    );
  });

  test('phase-1 only rows explain what they wait for', () {
    final l = explain(
      _debug({
        'source': 'camera',
        'rules': ['R-B1', 'R-D1'],
        'time': <Object>[],
      }),
    );
    expect(_text(l, 'Decision'), contains('R-D1'));
    expect(_text(l, 'Class time'), 'Not taken in any class window.');
  });
}
