// Renders the README's screenshots from the app's real screens, and works out
// its scoring example with the app's real sorter. Everything shown is made up:
// drawn photos (photos.html), the anonymised timetable fixture and invented
// teachers. Run through tools/readme/build.sh.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:backbench/app/app.dart';
import 'package:backbench/app/router.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/app_kv.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/decide/course_match.dart';
import 'package:backbench/features/ingestion/decide/fusion.dart';
import 'package:backbench/features/ingestion/decide/sorting_pipeline.dart';
import 'package:backbench/features/ingestion/decide/evidence.dart';
import 'package:backbench/features/ingestion/gallery/photo_manager_source.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:backbench/features/ingestion/pipeline_config.dart';
import 'package:backbench/features/ingestion/scan_controller.dart';
import 'package:backbench/features/ingestion/scanner.dart'
    show kvConsentVersion;
import 'package:backbench/features/ingestion/scene/scene_classifier.dart';
import 'package:backbench/features/settings/data/schedule_changes_repository.dart';
import 'package:backbench/features/subjects/syllabus/syllabus_parser.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:backbench/features/timetable/ui/timetable_view_providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../test/features/ingestion/decide/decide_fixtures.dart';
import '../../test/features/ingestion/fake_gallery_source.dart';
import '../../test/features/ingestion/rules/rule_fixtures.dart' show istTime;

const _sheet = [
  ['timers', 'i2c', 'agile', 'rsa'],
  ['dh', 'aes', 'modes', 'sha'],
  ['quiz', 'topics', 'risk', 'pizza'],
  ['hills', 'cat', 'chat', 'meme'],
];

/// Serves the drawn photos: the asset id up to "-" names the picture.
class _DrawnGallery extends FakeGallerySource {
  _DrawnGallery(this.photos) : super(const []);
  final Map<String, Uint8List> photos;

  @override
  Future<Uint8List?> thumbnail(String id, {int size = 256}) async =>
      photos[id.split('-').first];
  @override
  Future<Uint8List?> fullImage(String id) => thumbnail(id);
}

class _NoScan extends ScanController {
  @override
  Future<void> startIncremental() async {}
  @override
  Future<void> startFull() async {}
}

Future<void> _loadFonts() async {
  for (final (family, file) in [
    ('BricolageGrotesque', 'BricolageGrotesque.ttf'),
    ('Figtree', 'Figtree.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(
      family,
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

/// The parts of `studyLogit` that are not zero in the example. Fails when they
/// no longer add up to the app's own score.
Map<String, double> _terms(PhotoFeatures f) {
  final g = f.guards;
  final t = {
    'Starting point': PipelineConfig.b0,
    'Looks like a board': PipelineConfig.wSceneAcademic * f.sceneAcademic,
    'Looks personal': g.personalTermOn
        ? -PipelineConfig.wScenePersonal * f.scenePersonal
        : 0.0,
    'Taken in class time': g.slotTermOn
        ? PipelineConfig.wSlot * f.tau * f.inSlot
        : 0.0,
    'Matches a syllabus':
        PipelineConfig.wTextMatch *
        math.min(1, f.textMatch / PipelineConfig.textMatchRef),
    'Uses course title words':
        PipelineConfig.wSpecific * math.min(1, f.specificTitleHits),
    'Amount of text': g.ocrTermOn
        ? PipelineConfig.wOcr *
              math.log(1 + f.ocrChars) /
              math.log(1 + PipelineConfig.ocrCharsRef)
        : 0.0,
  };
  expect(t.values.reduce((a, b) => a + b), closeTo(studyLogit(f), 1e-9));
  return t;
}

void main() {
  final out = Directory(Platform.environment['README_OUT'] ?? 'build/readme')
    ..createSync(recursive: true);

  setUpAll(() async {
    tzdata.initializeTimeZones();
    await _loadFonts();
  });

  test('scoring example', () {
    final f = DecideFix.load();
    // Taken in the Software Engineering slot, but it is about cryptography.
    const text =
        'RSA key generation\nchoose primes p, q\nn = p.q\n'
        'public key cryptography\ngcd(e, phi(n)) = 1';
    const modules = {
      'BCSE309L': [
        SyllabusModule(
          n: 1,
          title: 'Public Key Cryptography',
          topics: ['RSA', 'Key generation', 'Diffie-Hellman key exchange'],
        ),
      ],
      'BCSE301L': [
        SyllabusModule(
          n: 1,
          title: 'Software Process Models',
          topics: ['Waterfall model', 'Agile development', 'Scrum'],
        ),
      ],
    };
    final ctx = f.ctx(
      extra: {
        for (final e in modules.entries)
          f.id(e.key): CourseProfileData(modules: e.value),
      },
    );
    Map<String, Object?> run(String name, String ocr, SceneResult clip) {
      final o = sortDay([
        cam(name, istTime(14, 9, 20), text: ocr, clip: clip),
      ], ctx)[name]!;
      final codeOf = {for (final e in f.idByCode.entries) e.value: e.key};
      return {
        'bucket': o.fusion.bucket.dbName,
        'p_study': pStudyOf(o.features),
        'terms': _terms(o.features),
        'courses': [
          for (final c in o.fusion.probs.take(4))
            {'code': codeOf[c.classId] ?? c.classId, 'p': c.p, 'text': c.text},
        ],
      };
    }

    const board = SceneResult(
      scenes: {},
      academic: 0.92,
      screen: 0.02,
      personal: 0.03,
      other: 0.03,
      top: 'whiteboard',
    );
    const food = SceneResult(
      scenes: {},
      academic: 0.01,
      screen: 0,
      personal: 0.97,
      other: 0.02,
      top: 'food',
    );
    File('${out.path}/example.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'rsa_board': run('rsa', text, board),
        'plain_board': run('plain', 'x = 3', board),
        'pizza': run('pizza', '', food),
      }),
    );
  });

  for (final dark in [false, true]) {
    testWidgets('screens ${dark ? 'dark' : 'light'}', (tester) async {
      debugDisableShadows = false;
      WidgetsApp.debugAllowBannerOverride = false;
      final photos = (await tester.runAsync(() async {
        final sheet = img.decodeJpg(
          File('tools/readme/photos.jpg').readAsBytesSync(),
        )!;
        return {
          for (var y = 0; y < 4; y++)
            for (var x = 0; x < 4; x++)
              _sheet[y][x]: img.encodeJpg(
                img.copyCrop(
                  sheet,
                  x: x * 640,
                  y: y * 480,
                  width: 640,
                  height: 480,
                ),
                quality: 92,
              ),
        };
      }))!;

      rootBundle.clear(); // a text cached by the other theme's run never loads
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() => _seed(db));

      tester.view
        ..physicalSize = const Size(1170, 2430)
        ..devicePixelRatio = 3
        ..padding = const FakeViewPadding(top: 40 * 3);
      tester.platformDispatcher.platformBrightnessTestValue = dark
          ? Brightness.dark
          : Brightness.light;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final container = ProviderContainer(
        overrides: [
          dbProvider.overrideWithValue(db),
          gallerySourceProvider.overrideWithValue(_DrawnGallery(photos)),
          scanControllerProvider.overrideWith(_NoScan.new),
          // Mon 14 Dec 2026, 08:20 IST.
          clockProvider.overrideWithValue(
            () => DateTime.utc(2026, 12, 14, 2, 50),
          ),
        ],
      );
      final boundary = GlobalKey();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(key: boundary, child: const App()),
        ),
      );
      await _settle(tester);

      Future<void> shoot(String name) async {
        await _settle(tester);
        await tester.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) {
            await precacheImage((e.widget as Image).image, e);
          }
        });
        await tester.pump();
        final box =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await box.toImage(pixelRatio: 2);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('${out.path}/$name-${dark ? 'dark' : 'light'}.png')
              .writeAsBytesSync(png!.buffer.asUint8List());
          image.dispose();
        });
      }

      final router = container.read(routerProvider);
      await shoot('home');
      router.go('/subjects');
      await shoot('subjects');
      await tester.tap(find.textContaining('Cryptography').first);
      await shoot('subject');
      router.go('/inbox');
      await shoot('inbox');
      router.go('/calendar');
      await shoot('calendar');
      router.push('/search');
      await _settle(tester);
      await tester.enterText(find.byType(TextField).first, 'mod');
      await tester.pump(const Duration(milliseconds: 400));
      await shoot('search');

      // Other screens, to look at a change: SHOTS="/settings,/settings/privacy".
      for (final path in (Platform.environment['SHOTS'] ?? '').split(',')) {
        if (path.isEmpty) continue;
        router.go(path);
        await shoot(path.substring(1).replaceAll('/', '-'));
      }

      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
      debugDisableShadows = true;
    });
  }
}

/// Real database work needs real time inside a widget test.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> _seed(AppDatabase db) async {
  final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
      .readAsStringSync();
  await TimetableRepository(db).saveSemester(
    TimetableDraft.fromParseResult(parseVtopTimetable(raw)),
    rawPaste: raw,
  );
  final sections = await db.select(db.classSections).get();
  String idOf(String code) =>
      sections.firstWhere((c) => c.courseCode == code).classId;
  const teachers = ['Dr. Asha Rao', 'Dr. Kiran Das', 'Dr. Leela Menon'];
  for (final (i, s) in sections.indexed) {
    await (db.update(
      db.classSections,
    )..where((c) => c.classId.equals(s.classId))).write(
      ClassSectionsCompanion(faculty: Value(teachers[i % teachers.length])),
    );
  }
  await AppKvStore(db).setString(kvConsentVersion, '1');
  final sem = await db.select(db.semesters).getSingle();
  await ScheduleChangesRepository(db).setExamPeriod(
    sem.id,
    'CAT1',
    DateTime(2026, 12, 23),
    DateTime(2026, 12, 29),
  );

  final repo = IngestionRepository(db);
  Future<void> add(
    String id,
    DateTime at, {
    String? course,
    String? guess,
    String? second,
    bool keep = false,
    String text = '',
    DocType doc = DocType.board,
    MediaSource source = MediaSource.camera,
  }) async {
    await repo.upsertMedia(
      MediaItemsCompanion.insert(
        assetId: id,
        source: source,
        takenAt: Value(at),
        status: Value(course == null ? MediaStatus.inbox : MediaStatus.auto),
        classId: Value(course == null ? null : idOf(course)),
        docType: Value(doc),
        ocrText: Value(text),
        isScreenshot: Value(source == MediaSource.screenshot),
      ),
    );
    // The search index, which the scanner fills in the app.
    await db
        .into(db.mediaFts)
        .insert(MediaFtsCompanion.insert(assetId: id, ocrText: text, note: ''));
    if (guess == null && !keep) return;
    await db
        .into(db.photoEvidence)
        .insert(
          PhotoEvidenceCompanion.insert(
            assetId: id,
            bucket: Value(keep ? 'review_keep' : 'review_course'),
            topClassId: Value(guess == null ? null : idOf(guess)),
            secondClassId: Value(second == null ? null : idOf(second)),
          ),
        );
  }

  const crypto = 'BCSE309L';
  await add(
    'rsa-1',
    istTime(10, 10, 12),
    course: crypto,
    text: 'RSA key generation d = e^-1 mod phi(n)',
  );
  await add(
    'dh-1',
    istTime(10, 10, 31),
    course: crypto,
    text: 'Diffie-Hellman A = g^a mod p B = g^b mod p',
  );
  await add(
    'aes-1',
    istTime(8, 9, 14),
    course: crypto,
    doc: DocType.slide,
    text: 'AES round SubBytes ShiftRows MixColumns',
  );
  await add(
    'sha-1',
    istTime(8, 9, 33),
    course: crypto,
    text: 'SHA-256 512-bit blocks 64 rounds',
  );
  await add(
    'modes-1',
    istTime(7, 12, 20),
    course: crypto,
    doc: DocType.notes,
    text: 'Block cipher modes ECB CBC CTR',
  );
  await add('rsa-2', istTime(7, 12, 41), course: crypto, text: 'RSA');
  await add(
    'topics-1',
    istTime(11, 20, 5),
    course: crypto,
    doc: DocType.importantTopics,
    source: MediaSource.screenshot,
    text: 'Important for CAT-1',
  );
  await add(
    'timers-1',
    istTime(9, 9, 20),
    course: 'BCSE305L',
    doc: DocType.slide,
    text: '8051 timers TMOD selects mode 0 to 3',
  );
  await add(
    'i2c-1',
    istTime(11, 10, 15),
    course: 'BCSE305L',
    text: 'I2C bus SDA SCL',
  );
  await add(
    'agile-1',
    istTime(9, 10, 22),
    course: 'BCSE301L',
    text: 'Agile vs Waterfall',
  );
  await add('sha-2', istTime(11, 9, 12), course: 'BCSE317L', text: 'Hashing');
  await add('modes-3', istTime(9, 8, 20), course: 'BCSE317L', text: 'Ciphers');
  await add(
    'topics-2',
    istTime(8, 11, 20),
    course: 'BCSE317L',
    text: 'Threats',
  );
  await add('risk-2', istTime(10, 8, 15), course: 'BCSE318L', text: 'Consent');
  await add(
    'topics-3',
    istTime(11, 12, 9),
    course: 'BCSE318L',
    text: 'Anonymity',
  );
  await add('agile-2', istTime(10, 11, 14), course: 'BSTS302P', text: 'Greedy');
  await add(
    'quiz-1',
    istTime(13, 22, 10),
    keep: true,
    source: MediaSource.whatsapp,
    text: 'Quiz 1',
  );
  await add(
    'modes-2',
    istTime(13, 21, 2),
    guess: crypto,
    second: 'BCSE317L',
    text: 'cipher',
  );
  await add(
    'risk-1',
    istTime(11, 18, 40),
    guess: 'BCSE301L',
    second: 'BCSE319L',
    text: 'Risk',
  );

  Future<void> due(String course, DeadlineKind k, String title, DateTime at) =>
      db
          .into(db.deadlines)
          .insert(
            DeadlinesCompanion.insert(
              classId: Value(idOf(course)),
              kind: k,
              title: title,
              dueAt: at,
              source: DeadlineSource.manual,
              createdAt: istTime(12, 9, 0),
            ),
          );
  await due(
    crypto,
    DeadlineKind.quiz,
    'Quiz 1, modules 1 and 2',
    istTime(17, 10, 0),
  );
  await due('BCSE305L', DeadlineKind.da, 'DA 1', istTime(19, 23, 59));
}
