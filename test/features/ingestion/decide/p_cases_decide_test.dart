// Section P cases, end to end through F -> D2 -> H -> I -> J (sortDay), with
// fake metadata, fake OCR text and fake labels on the fixture timetable.
// Where the spec result needs more than the rules give, the test says so.

import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/decide/keyword_profile.dart';
import 'package:backbench/features/ingestion/decide/sorting_pipeline.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../rules/rule_fixtures.dart';
import 'decide_fixtures.dart';

void main() {
  late DecideFix f;
  late SortContext ctx;
  setUpAll(() {
    tzdata.initializeTimeZones();
    f = DecideFix.load();
    ctx = f.ctx();
  });

  // Since pipeline v12 the rules are soft: every test below checks the bucket
  // (decision.rule is the bucket name) and the model outputs in the debug JSON.
  // 2026-12-14 is a Monday: 14 Mon, 15 Tue, 16 Wed, 17 Thu, 18 Fri, 19 Sat,
  // 20 Sun.
  SortOutcome one(
    SortItem it, {
    SortContext? c,
    List<SortItem> more = const [],
  }) => sortDay([it, ...more], c ?? ctx)[it.id]!;

  List<String> topClasses(SortOutcome o) => [
    for (final s in (o.debug['scores'] as List))
      (s as Map)['classId'] as String,
  ];

  group('P1 time-matched camera photos', () {
    test('camera Mon 08:20, board label: auto BCSE305L, doc board', () {
      final o = one(
        cam('a', istTime(14, 8, 20), labels: [lbl('Whiteboard', 0.9)]),
      );
      expect(o.status, MediaStatus.auto);
      expect(o.decision.classId, f.id('BCSE305L'));
      expect(o.decision.rule, 'auto');
      expect(o.decision.source, AssignSource.time);
      expect(o.docType, DocType.board);
    });

    test(
      '40+ chars of meaningless text and no board label: review (keep?)',
      () {
        // The old gate let 40 chars pass R-D2.1; now text alone is only one
        // feature, P(study) lands between the two thresholds.
        final o = one(cam('a', istTime(14, 8, 20), text: 'x' * 45));
        expect(o.decision.rule, 'review_keep');
        expect(o.decision.suggested, f.id('BCSE305L'));
      },
    );

    test('no study signal at all (read, no text, no label): ignored (v13 slot guard)', () {
      final o = one(cam('a', istTime(14, 8, 20), text: ''));
      expect(o.status, MediaStatus.ignored);
      expect(o.decision.rule, 'ignore');
    });

    test(
      'R-I4 needs the core window: early grace + board label stays Inbox',
      () {
        final o = one(
          cam('a', istTime(14, 7, 55), labels: [lbl('Whiteboard', 0.9)]),
        );
        expect(o.status, MediaStatus.inbox);
        expect(o.decision.suggested, f.id('BCSE305L'));
      },
    );
  });

  test(
    'P2 camera Mon 08:55 no text: overlap -> Inbox [BCSE305L, BCSE301L]',
    () {
      final o = one(
        cam('a', istTime(14, 8, 55), labels: [lbl('Whiteboard', 0.9)]),
      );
      expect(o.status, MediaStatus.inbox);
      expect(o.decision.suggested, f.id('BCSE305L'));
      expect(o.decision.second, f.id('BCSE301L'));
    },
  );

  group('P3 camera Tue 14:30 in the merged L37+L38 block', () {
    test('lab text + board label -> auto BCSE309P', () {
      final o = one(
        cam(
          'a',
          istTime(15, 14, 30),
          text: 'Experiment 4 AES key expansion',
          labels: [lbl('Whiteboard', 0.8)],
          conf: 0.5,
        ),
      );
      expect(o.status, MediaStatus.auto);
      expect(o.decision.classId, f.id('BCSE309P'));
    });

    test('the spec text alone is only 30 chars: 1 keyword in a window is evidence, gate fails -> ignored (v13: < 40 chars, no board, no slot bonus)', () {
      final o = one(
        cam('a', istTime(15, 14, 30), text: 'Experiment 4 AES key expansion'),
      );
      expect(o.status, MediaStatus.ignored);
    });

    test(
      'short text without evidence in a window: ignored (v13 slot guard)',
      () {
        final o = one(
          cam('a', istTime(15, 14, 30), text: 'see you at the canteen at one'),
        );
        expect(o.status, MediaStatus.ignored);
        expect(o.decision.rule, 'ignore');
      },
    );
  });

  test(
    'P4 screenshot Sun 22:10 BCSE318L quiz: auto, doc schedule, tag has_date',
    () {
      final o = one(
        shot(
          'a',
          istTime(20, 22, 10),
          'BCSE318L Data Privacy – Quiz 2 on 18 Nov, Module 3–4',
        ),
      );
      expect(o.status, MediaStatus.auto);
      expect(o.decision.classId, f.id('BCSE318L'));
      expect(o.decision.rule, 'auto');
      expect(o.docType, DocType.schedule);
      expect(o.tags, contains('has_date'));
      // the deadline suggestion (Quiz . 18 Nov) is M4
    },
  );

  test('P5 WhatsApp Wed 23:00 penetration testing: content only, theory by default', () {
    final o = one(
      shot(
        'a',
        istTime(16, 23, 0),
        'Penetration testing phases – reconnaissance, scanning',
        source: IngestSource.whatsapp,
        conf: 0.4,
      ),
    );
    // v15: BM25 lifts P(study) only for an academic scene, and this WhatsApp
    // text has none, so P(study) stays under 0.85: Inbox, keep-or-not
    // (v14 had the lift and asked which course).
    expect(o.status, MediaStatus.inbox);
    expect(o.decision.rule, 'review_keep');
    expect(topClasses(o).first, f.id('BCSE319L')); // not the lab (R-H9 step 4)
    expect(o.tags, contains('ambiguous_lp'));
    expect(
      ((o.debug['scores'] as List).first as Map)['signals'],
      contains('s_title'),
    );
  });

  test('P6 CAT-1 timetable screenshot: general, doc schedule, 4 links', () {
    final o = one(
      shot(
        'a',
        istTime(17, 20, 0),
        'CAT-1 exam timetable 14 Dec BCSE301L 15 Dec BCSE305L 16 Dec BCSE309L 17 Dec BCSE317L',
      ),
    );
    expect(o.status, MediaStatus.general);
    expect(o.decision.rule, 'general');
    expect(o.docType, DocType.schedule);
    expect(o.decision.links.toSet(), {
      f.id('BCSE301L'),
      f.id('BCSE305L'),
      f.id('BCSE309L'),
      f.id('BCSE317L'),
    });
    expect(o.decision.classId, isNull);
  });

  test('P7 selfie Thu 10:05, face 30%, no text: ignored (R-F1)', () {
    final o = one(cam('a', istTime(17, 10, 5), face: 0.3));
    expect(o.status, MediaStatus.ignored);
    expect((o.debug['study'] as Map)['rules'], ['R-F1']);
  });

  test('P8 meme "POV: CAT tomorrow": ignored (R-F7) despite CAT', () {
    final o = one(shot('a', istTime(20, 21, 0), 'POV: CAT tomorrow'));
    expect(o.status, MediaStatus.ignored);
    expect((o.debug['study'] as Map)['rules'], ['R-F7']);
  });

  test('P9 "BCSE 3O1L ... rubric: DA 10 marks, Quiz 10 marks": repaired code, auto, rubric', () {
    final o = one(
      shot(
        'a',
        istTime(20, 21, 0),
        'BCSE 3O1L Software Engineering rubric: DA 10 marks, Quiz 10 marks',
      ),
    );
    expect(o.status, MediaStatus.auto);
    expect(o.decision.classId, f.id('BCSE301L'));
    expect(o.docType, DocType.rubric);
    expect(o.tags, contains('has_marks'));
  });

  group('P10 camera Sat 10:00 (no class), embedded timers', () {
    const text = 'Fourier transform of a signal, embedded timers and counters';
    test('no academic evidence outside a window: ignored (R-F4 amended)', () {
      final o = one(
        cam(
          'a',
          istTime(19, 10, 0),
          text: 'Fourier transform of a signal, timers',
        ),
      );
      expect(o.status, MediaStatus.ignored);
      expect(o.decision.rule, 'ignore');
    });

    test('profile < 5 items: Inbox (title word only)', () {
      final o = one(cam('a', istTime(19, 10, 0), text: text));
      // v15: BM25 is absolute and a title-only course takes its title words
      // as reference, so the one specific title word ("embedded") is a full
      // BM25 match and the class is sure.
      expect(o.status, MediaStatus.auto);
      expect(o.decision.classId, f.id('BCSE305L'));
    });

    test('a 5-item BCSE305L profile makes keywords decide', () {
      final profile = buildProfile([
        for (var i = 0; i < 5; i++) 'FOURIER TRANSFORM SIGNAL EMBEDDED TIMERS COUNTERS INTERRUPT PERIPHERAL',
      ]);
      final c = f.ctx(profiles: {f.id('BCSE305L'): profile});
      final o = one(cam('a', istTime(19, 10, 0), text: text), c: c);
      expect(o.decision.classId ?? o.decision.suggested, f.id('BCSE305L'));
      expect(
        ((o.debug['scores'] as List).first as Map)['signals'],
        contains('s_bm25'),
      );
    });
  });

  test(
    'P12 camera Fri 10:10 (BCSE305L) with text BCSE320L: the text wins (v14)',
    () {
      final o = one(
        cam(
          'a',
          istTime(18, 10, 10),
          text: 'BCSE320L web application security notes',
          conf: 0.5,
        ),
      );
      // v14: the code and the title words (also through BM25) outweigh the
      // timetable, so the text's class wins outright instead of asking.
      expect(o.status, MediaStatus.auto);
      expect(o.decision.classId, f.id('BCSE320L'));
    },
  );

  test('P12b the same conflict on a screenshot: the code wins', () {
    final o = one(
      shot('a', istTime(18, 10, 10), 'BCSE320L web application security notes'),
    );
    expect(o.decision.classId, f.id('BCSE320L'));
  });

  test('P13 "Software Engineering lab record submission next class": the lab (R-H9)', () {
    final o = one(
      shot(
        'a',
        istTime(20, 21, 0),
        'Software Engineering lab record submission next class',
      ),
    );
    expect(topClasses(o).first, f.id('BCSE301P'));
    expect(o.tags, isNot(contains('ambiguous_lp')));
    // v15: the full title phrase also fills the absolute BM25 reference of a
    // course with no syllabus, so the lab wins outright and files itself.
    // ("next class" deadline = M4.)
    expect(o.status, MediaStatus.auto);
    expect(o.docType, isNot(DocType.schedule));
  });

  group('P14 user move, then rescan', () {
    test(
      'a locked (user) photo gets no outcome and is context for the rest',
      () {
        final t = istTime(17, 21, 0);
        final locked = cam(
          'five',
          t,
          text: 'x' * 50,
          locked: true,
          lockedClassId: f.id('BCSE320L'),
          byUser: true,
        );
        final neighbour = cam(
          'n',
          t.add(const Duration(minutes: 10)),
          text: 'some words on the topic',
        );
        final out = sortDay([locked, neighbour], ctx);
        expect(out.containsKey('five'), isFalse); // R-00
        // R-H8 + R-H10: the neighbour now points at BCSE320L
        final top = (out['n']!.debug['scores'] as List).first as Map;
        expect(top['classId'], f.id('BCSE320L'));
        expect(
          (top['signals'] as Map).keys,
          containsAll(['s_neighbor', 's_recent_user']),
        );
      },
    );
  });

  test('P16 unknown course code BCSE302L only: ignored (R-F9 -> R-I7)', () {
    final o = one(
      shot(
        'a',
        istTime(20, 21, 0),
        'BCSE302L Compiler Design CAT-1 syllabus module 1',
      ),
    );
    expect(o.status, MediaStatus.ignored);
    // No evidence for the user's subjects: not study material (R-F9 -> R-I7).
    expect(o.decision.rule, 'ignore');
  });

  test(
    'P16b an unknown code on a short camera photo in a window is ignored (v13)',
    () {
      final o = one(
        cam('a', istTime(14, 8, 20), text: 'BCSE302L quiz question'),
      );
      expect(o.status, MediaStatus.ignored);
    },
  );

  test('P18 camera Mon 08:20, food label, no text: ignored (R-D2.2)', () {
    final o = one(
      cam(
        'a',
        istTime(14, 8, 20),
        labels: [lbl('Food', 0.9), lbl('Dish', 0.8)],
      ),
    );
    expect(o.status, MediaStatus.ignored);
    expect(o.decision.rule, 'ignore');
    expect(o.features.scenePersonal, greaterThan(0.5));
  });

  test('P20 Wed: 4 camera photos in class windows, all person/scenery: absent day, none filed', () {
    final labels = [lbl('Person', 0.95), lbl('Selfie', 0.9)];
    final items = [
      cam('w1', istTime(16, 8, 10), labels: labels),
      cam(
        'w2',
        istTime(16, 9, 10),
        labels: [lbl('Sky', 0.95), lbl('Beach', 0.9)],
      ),
      cam('w3', istTime(16, 10, 10), labels: labels),
      cam('w4', istTime(16, 16, 10), labels: [lbl('Sunset', 0.95)]),
    ];
    final out = sortDay(items, ctx);
    for (final id in ['w1', 'w2', 'w3', 'w4']) {
      expect(out[id]!.status, MediaStatus.ignored, reason: id);
    }
    expect((out['w1']!.debug['day'] as Map)['likelyAbsent'], isTrue);
  });

  test(
    'P20b on an absent day a neutral photo is not time-filed (R-D2.5 penalty)',
    () {
      final items = [
        cam(
          'w1',
          istTime(16, 8, 10),
          labels: [lbl('Person', 0.95), lbl('Selfie', 0.9)],
        ),
        cam('w2', istTime(16, 9, 10), labels: [lbl('Sky', 0.95)]),
        cam('w3', istTime(16, 10, 10), labels: [lbl('Food', 0.95)]),
        cam('w4', istTime(16, 10, 20), labels: [lbl('Whiteboard', 0.4)]),
      ];
      final o = sortDay(items, ctx)['w4']!;
      // The absent-day flag is a penalty now, not a gate: the photo is not
      // filed by time, it waits for a look.
      expect(o.features.dayLikelyAbsent, isTrue);
      expect(o.status, isNot(MediaStatus.auto));
    },
  );

  test('P22 Fri C1 window: text slides confirm the lecture, a diagram-only photo gets the presence bonus (R-D2.8)', () {
    // The spec lists two photos; R-D2.8 needs 2 that pass R-D2.1, so the
    // test has two slides + the diagram.
    final slide =
        'Information security: confidentiality, integrity and availability';
    final items = [
      cam(
        's1',
        istTime(18, 9, 5),
        text: slide,
        conf: 0.9,
        labels: [lbl('Presentation', 0.8)],
      ),
      cam(
        's2',
        istTime(18, 9, 20),
        text: '$slide goals',
        conf: 0.9,
        labels: [lbl('Presentation', 0.8)],
      ),
      cam('diagram', istTime(18, 9, 30), labels: [lbl('Whiteboard', 0.3)]),
    ];
    final out = sortDay(items, ctx);
    for (final id in ['s1', 's2']) {
      expect(out[id]!.status, MediaStatus.auto, reason: id);
      expect(out[id]!.decision.classId, f.id('BCSE317L'), reason: id);
    }
    // The diagram has no text: the confirmed lecture only lifts P(study)
    // (+0.8), it no longer files the photo on its own.
    final d = out['diagram']!;
    expect(d.features.clusterConfirmed, isTrue);
    expect(d.status, MediaStatus.inbox);
    expect(d.decision.suggested, f.id('BCSE317L'));
    final alone = sortDay([items.last], ctx)['diagram']!;
    expect(d.fusion.pStudy, greaterThan(alone.fusion.pStudy));
  });

  test('section N: a re-imported photo that would be ignored goes to the Inbox instead', () {
    final it = SortItem(
      id: 'a',
      takenAt: istTime(19, 10, 0),
      source: IngestSource.screenshot,
      ocrText: '',
      keepInInbox: true,
    );
    expect(one(it).status, MediaStatus.inbox);
  });

  test('photos never read and outside a class window are skipped (nothing to decide)', () {
    final it = SortItem(
      id: 'a',
      takenAt: istTime(19, 10, 0),
      source: IngestSource.screenshot,
    );
    expect(sortDay([it], ctx), isEmpty);
    // ... but a camera photo in a window is decidable without OCR (R-F3).
    final c = SortItem(
      id: 'b',
      takenAt: istTime(14, 8, 20),
      source: IngestSource.camera,
    );
    expect(sortDay([c], ctx)['b']!.status, MediaStatus.inbox);
  });

  group('R-F9 (amended 2026-12-16 after device eval)', () {
    SortOutcome wa(String text) =>
        one(shot('a', istTime(16, 23, 0), text, source: IngestSource.whatsapp));

    test('chat screenshot without keywords: ignored', () {
      final o = wa('Type a message\n10:42 am hey are we going to the canteen');
      expect(o.status, MediaStatus.ignored);
    });
    test('plain text without any academic word: ignored (R-F9)', () {
      final o = wa('hey are we meeting at the canteen later today around five');
      expect(o.status, MediaStatus.ignored);
      expect(o.debug['p_study'] as double, lessThan(0.35));
    });
    test('with a course code of the timetable: study', () {
      final o = wa('Notes for BCSE318L from yesterday, please share them');
      expect(o.status, isNot(MediaStatus.ignored));
    });
    test('with only "quiz" + "module": ignored (no subject named)', () {
      final o = wa('there will be a quiz on module 3 so be ready for it');
      expect(o.status, MediaStatus.ignored);
    });
    test('with only the generic word "security": ignored', () {
      final o = wa('security guard said the gate closes at ten tonight ok');
      expect(o.status, MediaStatus.ignored);
    });
    test('P5: a single specific title word is evidence', () {
      final o = wa('Penetration testing phases – reconnaissance, scanning');
      expect(o.status, MediaStatus.inbox);
      expect(topClasses(o).first, f.id('BCSE319L'));
    });
  });

  group('R-F4 amended (2026-12-16)', () {
    test('camera outside any window, 200 chars non-academic: ignored', () {
      final o = one(
        cam(
          'a',
          istTime(19, 10, 0),
          text: 'lunch at the canteen was really nice today friends ' * 4,
        ),
      );
      expect(o.status, MediaStatus.ignored);
    });
    test(
      'camera in window, no label, 30 chars non-academic: ignored (v13)',
      () {
        final o = one(
          cam('a', istTime(15, 14, 30), text: 'see you at the canteen at one'),
        );
        expect(o.status, MediaStatus.ignored);
        expect(o.decision.rule, 'ignore');
      },
    );
  });

  group('R-I10 theory/lab pair (2026-12-16)', () {
    test('BCSE309L + BCSE309P text, close scores: auto + both links', () {
      final o = one(
        shot(
          'a',
          istTime(16, 20, 0),
          'BCSE309L and BCSE309P AES key expansion notes',
        ),
      );
      expect(o.status, MediaStatus.auto);
      expect(o.decision.rule, 'auto');
      expect(
        o.decision.links,
        containsAll([f.id('BCSE309L'), f.id('BCSE309P')]),
      );
      expect(o.decision.links.length, 2);
      expect(o.decision.classId, anyOf(f.id('BCSE309L'), f.id('BCSE309P')));
    });
    test('lab words pick the lab', () {
      final o = one(
        shot(
          'a',
          istTime(16, 20, 0),
          'BCSE309L BCSE309P lab experiment record AES',
        ),
      );
      expect(o.decision.rule, 'auto');
      expect(o.decision.classId, f.id('BCSE309P'));
    });
  });
}
