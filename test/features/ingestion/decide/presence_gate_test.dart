import 'package:backbench/features/ingestion/content/content_analyzer.dart';
import 'package:backbench/features/ingestion/content/visual_hint.dart';
import 'package:backbench/features/ingestion/decide/presence_gate.dart';
import 'package:flutter_test/flutter_test.dart';

VisualHint hint(Map<String, double> labels) => visualHint([
  for (final e in labels.entries) ImageLabelResult(e.key, e.value),
]);

GateItem item(
  String id, {
  String? window = 'a@480',
  bool passes = false,
  bool personal = false,
}) => GateItem(id: id, windowKey: window, passes: passes, personal: personal);

void main() {
  group('R-D2.1 visual check', () {
    test('board label >= 0.5 or OCR >= 40 chars', () {
      expect(
        passesVisualCheck(chars: 0, hint: hint({'Whiteboard': 0.9})),
        isTrue,
      );
      expect(
        passesVisualCheck(chars: 0, hint: hint({'Whiteboard': 0.4})),
        isFalse,
      );
      expect(passesVisualCheck(chars: 40, hint: const VisualHint()), isTrue);
      expect(passesVisualCheck(chars: 39, hint: const VisualHint()), isFalse);
      // a phone screen is not a class photo
      expect(
        passesVisualCheck(chars: 0, hint: hint({'Screenshot': 0.9})),
        isFalse,
      );
    });
  });

  group('R-D2.2 personal labels dominate', () {
    test('food beats nothing, loses to a board, and OCR text rescues', () {
      expect(personalDominates(chars: 0, hint: hint({'Food': 0.9})), isTrue);
      expect(
        personalDominates(
          chars: 0,
          hint: hint({'Food': 0.6, 'Whiteboard': 0.9}),
        ),
        isFalse,
      );
      expect(personalDominates(chars: 80, hint: hint({'Food': 0.9})), isFalse);
      expect(personalDominates(chars: 0, hint: hint({'Person': 0.5})), isFalse);
    });
  });

  group('R-D2.5 day-level likely_absent', () {
    test('>= 3 window photos, none passes, >= 2 personal', () {
      final d = evaluateDay([
        item('1', personal: true),
        item('2', personal: true),
        item('3'),
      ]);
      expect(d.likelyAbsent, isTrue);
      expect(gateFor(item('3'), d).rule, 'R-D2.5');
    });

    test('not absent when one passes, or fewer than 3 / 2 personal', () {
      expect(
        evaluateDay([
          item('1', personal: true),
          item('2', personal: true),
          item('3', passes: true),
        ]).likelyAbsent,
        isFalse,
      );
      expect(
        evaluateDay([item('1', personal: true), item('2', personal: true)])
            .likelyAbsent,
        isFalse,
      );
      expect(
        evaluateDay([item('1', personal: true), item('2'), item('3')])
            .likelyAbsent,
        isFalse,
      );
      // photos outside windows do not count
      expect(
        evaluateDay([
          item('1', personal: true, window: null),
          item('2', personal: true, window: null),
          item('3', window: null),
        ]).likelyAbsent,
        isFalse,
      );
    });
  });

  group('R-D2.8 lecture cluster', () {
    test('2 passing photos confirm the window for a text-poor third', () {
      final d = evaluateDay([
        item('1', passes: true),
        item('2', passes: true),
        item('3'),
        item('4', window: 'b@540'),
      ]);
      expect(d.confirmedWindows, {'a@480'});
      expect(
        gateFor(item('3'), d),
        isA<GateResult>()
            .having((g) => g.allowed, 'allowed', true)
            .having((g) => g.rule, 'rule', 'R-D2.8'),
      );
      expect(gateFor(item('4', window: 'b@540'), d).allowed, isFalse);
    });

    test('one passing photo is not a cluster; personal photos never pass', () {
      final d = evaluateDay([item('1', passes: true), item('2')]);
      expect(d.confirmedWindows, isEmpty);
      expect(gateFor(item('2'), d).allowed, isFalse);
      final c = evaluateDay([item('1', passes: true), item('2', passes: true)]);
      expect(gateFor(item('3', personal: true), c).allowed, isFalse);
    });
  });
}
