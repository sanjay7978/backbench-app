// Phase 2: features (evidence.dart), the two models and the buckets
// (fusion.dart), and session propagation, on the fixture timetable.

import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/decide/evidence.dart';
import 'package:backbench/features/ingestion/decide/fusion.dart';
import 'package:backbench/features/ingestion/decide/sorting_pipeline.dart';
import 'package:backbench/features/ingestion/pipeline_config.dart';
import 'package:backbench/features/ingestion/rules/exclude_rules.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:backbench/features/ingestion/scene/scene_classifier.dart';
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

  // 2026-12-14 is a Monday (BCSE305L 08:00-08:50).
  SortOutcome one(SortItem it, {SortContext? c}) =>
      sortDay([it], c ?? ctx)[it.id]!;

  SceneResult clipOf({
    double academic = 0,
    double personal = 0,
    String top = 'x',
  }) => SceneResult(
    scenes: const {},
    academic: academic,
    screen: 0,
    personal: personal,
    other: 1 - academic - personal,
    top: top,
  );

  group('TinyCLIP scene (P6b)', () {
    // A getter: the time zone database is loaded in setUpAll.
    DateTime t() => istTime(14, 8, 20);

    test('clip groups replace the ML Kit scene values', () {
      final o = one(
        cam(
          'a',
          t(),
          text: 'Public key cryptography: RSA key generation steps',
          labels: [lbl('Whiteboard', 0.9)],
          clip: clipOf(academic: 0.3, personal: 0.4, top: 'selfie'),
        ),
      );
      expect(o.features.sceneAcademic, 0.3);
      expect(o.features.scenePersonal, 0.4);
      final j = o.features.toJson();
      expect(j['clip_academic'], 0.3);
      expect(j['clip_personal'], 0.4);
      expect(j['clip_top'], 'selfie');
    });

    test('no clip result: ML Kit values as before, clip_* are null', () {
      final o = one(
        cam('a', t(), text: 'RSA steps', labels: [lbl('Whiteboard', 0.9)]),
      );
      expect(o.features.clip, isNull);
      expect(o.features.sceneAcademic, greaterThan(0.5));
      final j = o.features.toJson();
      for (final k in ['academic', 'screen', 'personal', 'other', 'top']) {
        expect(j['clip_$k'], isNull);
      }
    });

    test('early exit: personal >= 0.9 and little text is ignored', () {
      final o = one(cam('a', t(), text: 'hi', clip: clipOf(personal: 0.95)));
      expect(sceneEarlyExit(o.features), isTrue);
      expect(o.fusion.bucket, PhotoBucket.ignore);
    });

    test('early exit does not apply with enough text or lower personal', () {
      final long = one(
        cam(
          'a',
          t(),
          text: 'Public key cryptography: RSA key generation steps and proof',
          clip: clipOf(personal: 0.95),
        ),
      );
      expect(sceneEarlyExit(long.features), isFalse);
      final low = one(cam('b', t(), text: 'hi', clip: clipOf(personal: 0.85)));
      expect(sceneEarlyExit(low.features), isFalse);
    });

    test('features survive the JSON round trip', () {
      final o = one(
        cam('a', t(), text: 'hi', clip: clipOf(academic: 0.2, personal: 0.7)),
      );
      final back = PhotoFeatures.fromJson(o.features.toJson());
      expect(back.clip!.personal, 0.7);
      expect(back.sceneAcademic, 0.2);
    });
  });

  group('the five sanity cases of P(study)', () {
    test('time-matched camera photo of a board with 40+ chars >= 0.85', () {
      final o = one(
        cam(
          'a',
          istTime(14, 8, 20),
          text: 'Public key cryptography: RSA key generation steps and proof',
          labels: [lbl('Whiteboard', 0.9)],
        ),
      );
      expect(o.fusion.pStudy, greaterThanOrEqualTo(0.85));
    });

    test('selfie in a class slot < 0.35', () {
      final o = one(
        cam(
          'a',
          istTime(14, 8, 20),
          face: 0.3,
          labels: [lbl('Selfie', 0.9), lbl('Person', 0.9)],
        ),
      );
      expect(o.fusion.pStudy, lessThan(0.35));
      expect(o.fusion.bucket, PhotoBucket.ignore);
    });

    test('screenshot "Data privacy quiz 1 on 23rd dec" >= 0.85', () {
      final o = one(
        shot('a', istTime(20, 22, 10), 'Data privacy quiz 1 on 23rd dec'),
      );
      expect(o.fusion.pStudy, greaterThanOrEqualTo(0.85));
    });

    test('food photo next to a lab slot < 0.35', () {
      // Tue 14:30 is inside the BCSE309P lab block.
      final o = one(cam('a', istTime(15, 14, 30), labels: [lbl('Food', 0.95)]));
      expect(o.features.inSlot, 1.0);
      expect(o.fusion.pStudy, lessThan(0.35));
    });

    test('an FFCS registration page < 0.35', () {
      final o = one(
        shot(
          'a',
          istTime(20, 22, 10),
          'FFCS COURSE REGISTRATION BCSE301L SOFTWARE ENGINEERING SLOT F1+TF1 '
              'VENUE SJT603 FACULTY ARAVIN CLASS NBR 1042 CREDITS 3',
        ),
      );
      expect(o.features.registrationCue, isTrue);
      expect(o.fusion.pStudy, lessThan(0.35));
    });
  });

  group('guard-rails (v13)', () {
    PhotoFeatures feat(Map<String, Object?> over) =>
        PhotoFeatures.fromJson({'tau': 1.0, 'camera': true, ...over});

    test(
      'a: long text without academic scene or course match adds nothing',
      () {
        final long = feat({'ocr_chars': 1500});
        final none = feat({'ocr_chars': 0});
        expect(long.guards.ocrTermOn, isFalse);
        expect(studyLogit(long), closeTo(studyLogit(none), 1e-9));
        // Academic scene or a course match turns the term on.
        expect(
          feat({'ocr_chars': 1500, 'scene_academic': 0.6}).guards.ocrTermOn,
          isTrue,
        );
        expect(
          feat({'ocr_chars': 1500, 'user_code_hits': 1}).guards.ocrTermOn,
          isTrue,
        );
        expect(
          feat({'ocr_chars': 1500, 'academic_evidence': true}).guards.ocrTermOn,
          isTrue,
        );
      },
    );

    test('b: no slot term for screenshots or personal-looking photos', () {
      final base = {'in_slot': 1.0, 'ocr_chars': 10};
      final shotF = feat({...base, 'camera': false, 'ocr_chars': 200});
      expect(shotF.guards.slotTermOn, isFalse);
      final personalF = feat({
        ...base,
        'ocr_chars': 100,
        'scene_personal': 0.4,
      });
      expect(personalF.guards.slotTermOn, isFalse);
      expect(feat(base).guards.slotTermOn, isFalse); // no board, < 40 chars
      expect(feat({...base, 'ocr_chars': 40}).guards.slotTermOn, isTrue);
      expect(feat({...base, 'scene_academic': 0.6}).guards.slotTermOn, isTrue);
    });

    test('c: board present ignores personal labels, no board counts them', () {
      final board = feat({'scene_academic': 0.6, 'scene_personal': 0.8});
      final boardClean = feat({'scene_academic': 0.6});
      expect(board.guards.personalTermOn, isFalse);
      expect(studyLogit(board), closeTo(studyLogit(boardClean), 1e-9));
      final noBoard = feat({'scene_personal': 0.8});
      expect(noBoard.guards.personalTermOn, isTrue);
      expect(studyLogit(noBoard), lessThan(studyLogit(feat({}))));
    });

    test('guard flags are in the features JSON', () {
      final j = feat({}).toJson();
      expect(
        j.keys,
        containsAll(['ocr_term_on', 'slot_term_on', 'personal_term_on']),
      );
    });
  });

  group('features', () {
    test('tau by source, clock_suspect and holidays', () {
      expect(tauOf(IngestSource.camera, clockSuspect: false, hasTime: true), 1);
      expect(
        tauOf(IngestSource.camera, clockSuspect: true, hasTime: true),
        PipelineConfig.tauClockSuspect,
      );
      expect(
        tauOf(IngestSource.screenshot, clockSuspect: false, hasTime: true),
        0.4,
      );
      expect(
        tauOf(IngestSource.whatsapp, clockSuspect: false, hasTime: true),
        0.25,
      );
      expect(
        tauOf(IngestSource.whatsapp, clockSuspect: false, hasTime: false),
        0,
      );
      expect(
        tauOf(IngestSource.download, clockSuspect: false, hasTime: true),
        0,
      );
    });

    test('selfie = face ratio x (1 - scene_academic)', () {
      final o = one(
        cam(
          'a',
          istTime(14, 8, 20),
          face: 0.2,
          labels: [lbl('Whiteboard', 0.5)],
        ),
      );
      expect(
        o.features.selfie,
        closeTo(0.2 * (1 - o.features.sceneAcademic), 1e-9),
      );
    });

    test('an academic holiday switches the timetable prior off', () {
      final day = DateRange(DateTime(2026, 12, 14), DateTime(2026, 12, 14));
      final holiday = SortContext(
        classes: f.classes,
        slots: f.slots,
        holidays: [day],
        now: testNow,
      );
      final it = cam(
        'a',
        istTime(14, 8, 20),
        text: 'Public key cryptography: RSA key generation steps and proof',
        labels: [lbl('Whiteboard', 0.9)],
      );
      final normal = one(it);
      final off = one(it, c: holiday);
      expect(normal.features.inSlot, 1.0);
      expect(off.features.onHoliday, isTrue);
      expect(off.features.inSlot, 0);
      expect(off.features.slotClassId, isNull);
      expect(off.fusion.pStudy, lessThan(normal.fusion.pStudy));
      // Still read and scored by its content: not excluded, not auto by time.
      expect(off.status, isNot(MediaStatus.auto));
    });

    test('blurry and dark camera photos only lower P(study)', () {
      SortItem withQuality(double blur, double brightness) => SortItem(
        id: 'a',
        takenAt: istTime(14, 8, 20),
        source: IngestSource.camera,
        ocrText: 'Public key cryptography: RSA key generation steps and proof',
        labels: [lbl('Whiteboard', 0.9)],
        blur: blur,
        brightness: brightness,
      );
      final ok = one(withQuality(300, 120));
      final blurry = one(withQuality(10, 120));
      final dark = one(withQuality(300, 10));
      expect(ok.features.blurLow, isFalse);
      expect(blurry.features.blurLow, isTrue);
      expect(dark.features.dark, isTrue);
      expect(blurry.fusion.pStudy, lessThan(ok.fusion.pStudy));
      expect(dark.fusion.pStudy, lessThan(blurry.fusion.pStudy));
      // Quality never drops the photo on its own.
      expect(dark.status, isNot(MediaStatus.ignored));
    });

    test('text cues: foreign codes, user codes, class id', () {
      final o = one(
        shot('a', istTime(20, 22, 10), 'BCSE318L and BCSE302L notes'),
      );
      expect(o.features.userCodeHits, 1);
      expect(o.features.foreignCodeHits, 1);
    });
  });

  group('P(course)', () {
    test('probabilities sum to 1 and other_study is one of them', () {
      final o = one(
        cam('a', istTime(14, 8, 20), labels: [lbl('Whiteboard', 0.9)]),
      );
      final probs = o.fusion.probs;
      expect(probs.fold<double>(0, (a, b) => a + b.p), closeTo(1, 1e-9));
      expect(probs.map((p) => p.classId), contains(otherStudy));
      expect(probs.length, f.classes.length + 1);
    });

    test('a strong code in the text beats the timetable prior', () {
      // Fri 10:10 is BCSE305L's slot; the text names BCSE320L and its title.
      final o = one(
        cam(
          'a',
          istTime(18, 10, 10),
          text: 'BCSE320L web application security notes',
        ),
      );
      expect(o.fusion.topClassId, f.id('BCSE320L'));
    });

    test('flat priors suggest nothing', () {
      final o = one(
        shot(
          'a',
          istTime(20, 22, 10),
          'textbook and reference books mode of evaluation lecture',
        ),
      );
      expect(o.decision.suggested, isNull);
    });
  });

  group('buckets', () {
    test('auto: board photo in its slot, one class clearly on top', () {
      final o = one(
        cam('a', istTime(14, 8, 20), labels: [lbl('Whiteboard', 0.9)]),
      );
      expect(o.fusion.bucket, PhotoBucket.auto);
      expect(o.status, MediaStatus.auto);
      expect(o.decision.classId, f.id('BCSE305L'));
      expect(o.fusion.topP, greaterThanOrEqualTo(PipelineConfig.courseAuto));
    });

    test('review_course: study material, two classes overlap', () {
      // 08:55 is the midpoint of the 08:50-09:00 gap: A1 0.35, F1 0.30 (A3
      // linear split). The board needs its own text now to count as study
      // material; the time alone no longer lifts it.
      final o = one(
        cam(
          'a',
          istTime(14, 8, 55),
          text: 'Public key cryptography: RSA key generation steps and proof',
          labels: [lbl('Whiteboard', 0.9)],
        ),
      );
      expect(o.fusion.bucket, PhotoBucket.reviewCourse);
      expect(o.status, MediaStatus.inbox);
      expect(o.decision.suggested, f.id('BCSE305L'));
      expect(o.decision.second, f.id('BCSE301L'));
    });

    test('review_keep: P(study) between the thresholds', () {
      final o = one(cam('a', istTime(14, 8, 20), text: 'x' * 45));
      expect(o.fusion.bucket, PhotoBucket.reviewKeep);
      expect(o.fusion.pStudy, inInclusiveRange(0.35, 0.85));
      expect(o.decision.suggested, f.id('BCSE305L'));
    });

    test('ignore: restorable (status ignored, nothing filed)', () {
      final o = one(cam('a', istTime(17, 10, 5), face: 0.3));
      expect(o.fusion.bucket, PhotoBucket.ignore);
      expect(o.status, MediaStatus.ignored);
      expect(o.decision.classId, isNull);
    });

    test(
      'general: 3+ of the user classes in the text (R-I2) keeps its links',
      () {
        final o = one(
          shot(
            'a',
            istTime(17, 20, 0),
            'CAT-1 exam timetable 14 Dec BCSE301L 15 Dec BCSE305L 16 Dec BCSE309L',
          ),
        );
        expect(o.fusion.bucket, PhotoBucket.general);
        expect(o.status, MediaStatus.general);
        expect(o.decision.links, hasLength(3));
      },
    );

    test('theory/lab tie: filed under one, linked to both', () {
      final o = one(
        shot(
          'a',
          istTime(16, 20, 0),
          'BCSE309L and BCSE309P AES key expansion notes',
        ),
      );
      expect(o.fusion.bucket, PhotoBucket.auto);
      expect(
        o.decision.links,
        containsAll([f.id('BCSE309L'), f.id('BCSE309P')]),
      );
    });

    test('bucket names match what photo_evidence stores', () {
      expect(PhotoBucket.values.map((b) => b.dbName), [
        'auto',
        'review_course',
        'review_keep',
        'ignore',
        'general',
        'excluded',
        'duplicate',
      ]);
    });
  });

  group('session propagation', () {
    // Mon 08:00-08:50 BCSE305L.
    final text = 'BCSE305L Software Engineering requirements modelling notes';
    SortItem weak(String id, int minute) =>
        cam(id, istTime(14, 8, minute), labels: [lbl('Whiteboard', 0.9)]);

    test('photos < 12 min apart share a session key, others do not', () {
      final keys = assignSessions([
        (id: 'a', takenAt: istTime(14, 8, 0), tau: 1.0),
        (id: 'b', takenAt: istTime(14, 8, 10), tau: 1.0),
        (id: 'c', takenAt: istTime(14, 8, 20), tau: 1.0),
        (id: 'd', takenAt: istTime(14, 9, 0), tau: 1.0),
        (id: 'shot', takenAt: istTime(14, 8, 5), tau: 0.4),
      ]);
      expect(keys['a'], keys['b']);
      expect(keys['b'], keys['c']); // chained: each gap is under 12 minutes
      expect(keys['d'], isNot(keys['a']));
      expect(keys.containsKey('shot'), isFalse); // tau < 0.8
    });

    test('a photo that is surely course c lifts c for its neighbours', () {
      final strong = cam(
        'strong',
        istTime(14, 8, 20),
        text: text,
        labels: [lbl('Whiteboard', 0.9)],
      );
      // Eight minutes later, same room: only a board label of its own.
      final neighbour = weak('n', 28);
      final alone = sortDay([neighbour], ctx)['n']!;
      final both = sortDay([strong, neighbour], ctx);
      expect(both['strong']!.fusion.topP, greaterThanOrEqualTo(0.9));
      expect(both['n']!.sessionKey, both['strong']!.sessionKey);
      final pAlone = alone.fusion.probs
          .firstWhere((p) => p.classId == f.id('BCSE305L'))
          .p;
      final pWith = both['n']!.fusion.probs
          .firstWhere((p) => p.classId == f.id('BCSE305L'))
          .p;
      expect(pWith, greaterThan(pAlone));
    });

    test(
      'P(study) is not propagated: a selfie next to a slide stays ignored',
      () {
        final slide = cam(
          'slide',
          istTime(14, 8, 20),
          text: text,
          labels: [lbl('Whiteboard', 0.9)],
        );
        final selfie = cam(
          'selfie',
          istTime(14, 8, 25),
          face: 0.3,
          labels: [lbl('Selfie', 0.9)],
        );
        final out = sortDay([slide, selfie], ctx);
        expect(out['selfie']!.status, MediaStatus.ignored);
      },
    );

    test('a donor that is not study material does not propagate', () {
      final selfie = cam(
        'selfie',
        istTime(14, 8, 20),
        face: 0.3,
        labels: [lbl('Selfie', 0.9)],
      );
      final other = weak('o', 25);
      final alone = sortDay([other], ctx)['o']!;
      final out = sortDay([selfie, other], ctx)['o']!;
      expect(out.fusion.topP, closeTo(alone.fusion.topP!, 1e-9));
    });
  });

  group('WhatsApp same-day prior (P5)', () {
    SortItem wa(String id, DateTime t) =>
        shot(id, t, 'some forwarded note', source: IngestSource.whatsapp);

    test('s_time is tau / n_day, in_slot stays 0, no session', () {
      final held = {
        for (final s in f.slots)
          if (s.weekday == 1 && s.classId != null) s.classId!,
      };
      final prep = PhotoPrep(wa('w', istTime(14, 8, 20)), ctx);
      expect(prep.dayPrior.keys.toSet(), held);
      expect(prep.live, isEmpty);
      final o = one(wa('w', istTime(14, 8, 20)));
      expect(o.features.inSlot, 0);
      expect(o.features.slotClassId, isNull);
      expect(o.sessionKey, isNull);
    });

    test('holiday switches the prior off', () {
      final holiday = SortContext(
        classes: f.classes,
        slots: f.slots,
        holidays: [DateRange(DateTime(2026, 12, 14), DateTime(2026, 12, 14))],
        now: testNow,
      );
      expect(PhotoPrep(wa('w', istTime(14, 8, 20)), holiday).dayPrior, isEmpty);
    });

    test('a WhatsApp photo does not join a camera session', () {
      final cam1 = cam(
        'c',
        istTime(14, 8, 20),
        labels: [lbl('Whiteboard', 0.9)],
      );
      final out = sortDay([cam1, wa('w', istTime(14, 8, 22))], ctx);
      expect(out['c']!.sessionKey, isNotNull);
      expect(out['w']!.sessionKey, isNull);
    });
  });

  group('session propagation switch (P5)', () {
    test('sessions: false gives no session bonus and no keys', () {
      final text = 'BCSE305L Software Engineering requirements modelling notes';
      final strong = cam(
        'strong',
        istTime(14, 8, 20),
        text: text,
        labels: [lbl('Whiteboard', 0.9)],
      );
      final neighbour = cam(
        'n',
        istTime(14, 8, 28),
        labels: [lbl('Whiteboard', 0.9)],
      );
      final alone = sortDay([neighbour], ctx)['n']!;
      final off = sortDay([strong, neighbour], ctx, sessions: false);
      final on = sortDay([strong, neighbour], ctx);
      double p(SortOutcome o) =>
          o.fusion.probs.firstWhere((x) => x.classId == f.id('BCSE305L')).p;
      expect(off['n']!.sessionKey, isNull);
      expect(p(off['n']!), closeTo(p(alone), 1e-9));
      expect(p(on['n']!), greaterThan(p(off['n']!)));
    });
  });
}
