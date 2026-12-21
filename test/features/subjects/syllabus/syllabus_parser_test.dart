import 'dart:io';

import 'package:backbench/features/subjects/syllabus/syllabus_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Hand-written fixtures in the layout of VIT's syllabus PDFs.
  String read(String name) =>
      File('test/fixtures/syllabus_synthetic/$name').readAsStringSync();

  group('theory syllabus', () {
    final p = parseSyllabus(read('sample_theory.txt'));

    test('header', () {
      expect(p.courseCode, 'BXYZ101L');
      expect(p.title, 'Sample Topics In Computing');
      expect(p.experiments, isEmpty);
    });

    test('modules, titles and hours', () {
      expect(p.modules.map((m) => m.n), [1, 2, 3, 4]);
      expect(p.modules[0].title, 'Overview Of Widgets');
      expect(p.modules[0].hours, 6);
      // Title on its own line, wrapped across the "6 hours" line.
      expect(p.modules[1].title, 'Introduction To Flange Planning Management');
      expect(p.modules[1].hours, 6);
    });

    test('topics split on , ; : and " - ", noise and numbers dropped', () {
      expect(p.modules[0].topics, [
        'Widget basics',
        'Widget life cycle',
        'Gadget assembly',
        'Gizmo wiring',
        'Sprocket design',
      ]);
      expect(p.modules[1].topics, [
        'Flange sizing',
        'Washer selection',
        'Gasket types',
        'Bolt torque and tolerance limits',
      ]);
    });

    test('empty module kept; page footer/header and book list ignored', () {
      expect(p.modules[2].title, 'Contemporary Issues');
      expect(p.modules[2].topics, isEmpty);
      expect(p.modules[3].topics, [
        'Pressure valves',
        'Flow valves',
        'Ball valve actuation',
      ]);
      final all = p.modules.expand((m) => m.topics).join('|');
      expect(all, isNot(contains('Proceedings')));
      expect(all, isNot(contains('Sample Book')));
      expect(all, isNot(contains('Agenda')));
    });

    test('profileModules is the modules', () {
      expect(p.profileModules, hasLength(4));
    });
  });

  group('lab syllabus', () {
    final p = parseSyllabus(read('sample_lab.txt'));

    test('header', () {
      expect(p.courseCode, 'BXYZ101P');
      expect(p.title, 'Sample Topics In Computing Lab');
      expect(p.modules, isEmpty);
    });

    test('numbered, bare-number and wrapped experiments', () {
      expect(p.experiments, hasLength(6));
      expect(
        p.experiments[0],
        'Assemble a widget using the standard kit and record the steps taken',
      );
      // A wrapped line starting with a number ("64 bit") is not an item.
      expect(p.experiments[1], contains('64 bit display'));
      expect(p.experiments[2], 'Tune a sprocket by hand');
      expect(
        p.experiments[4],
        'Test valve actuation under load Record the pressure readings for '
        'both valves.',
      );
      // Page footer between items is skipped; "6)" style numbering works.
      expect(p.experiments[5], 'Write a short report on the results');
    });

    test('experiments become one module "Experiments"', () {
      final m = p.profileModules.single;
      expect(m.title, 'Experiments');
      expect(m.topics, hasLength(6));
    });
  });

  test('empty or unrelated text parses to nothing', () {
    expect(parseSyllabus('').isEmpty, isTrue);
    expect(parseSyllabus('hello there\nsome notes').isEmpty, isTrue);
  });

  test('modules JSON round-trips; bad JSON gives []', () {
    final m = parseSyllabus(read('sample_theory.txt')).modules;
    final back = decodeModules(encodeModules(m));
    expect(back.map((x) => x.title), m.map((x) => x.title));
    expect(back[0].topics, m[0].topics);
    expect(decodeModules('not json'), isEmpty);
    expect(decodeModules(null), isEmpty);
  });

  // Real syllabi live in a git-ignored folder; skipped when it is absent.
  final dir = Directory('test/fixtures/syllabus_text');
  final files = dir.existsSync()
      ? (dir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.txt'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path)))
      : <File>[];
  test('real syllabi (git-ignored) parse', () {
    for (final f in files) {
      final name = f.uri.pathSegments.last.replaceAll('.txt', '');
      final p = parseSyllabus(f.readAsStringSync());
      expect(p.courseCode, name, reason: name);
      if (p.modules.isNotEmpty) {
        expect(p.modules.length, greaterThanOrEqualTo(5), reason: name);
        for (final m in p.modules) {
          if (m.title.toLowerCase().contains('contemporary')) continue;
          expect(m.topics, isNotEmpty, reason: '$name module ${m.n}');
        }
        // ignore: avoid_print
        print(
          '$name: ${p.modules.length} modules, '
          '${p.modules.fold<int>(0, (a, m) => a + m.topics.length)} topics',
        );
      } else {
        expect(p.experiments.length, greaterThanOrEqualTo(5), reason: name);
        // ignore: avoid_print
        print('$name: ${p.experiments.length} experiments');
      }
    }
  }, skip: files.isEmpty ? 'test/fixtures/syllabus_text not present' : false);
}
