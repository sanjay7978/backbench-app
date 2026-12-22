// Eval harness, run on the phone (docs/pipeline.md, "Evaluation harness").
//
// Runs the CURRENT scanner (all four phases, real ML Kit) on the eval photos
// and reports every photo's stage outputs + final result. The host side
// (test_driver/eval_driver.dart) writes the report to build/eval/run.json;
// tools/eval.py scores it against test/fixtures/photos/labels.csv.
//
// Run with tools/eval/run_on_device.sh (it pushes the id list first).
//
// Safety: the user's own data is never changed. The app database is copied
// (VACUUM INTO), the copy keeps the timetable, calendar and settings and
// loses every photo row, and the scan runs on the copy.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/features/ingestion/content/mlkit_content_analyzer.dart';
import 'package:backbench/features/ingestion/scene/onnx_scene_classifier.dart';
import 'package:backbench/features/subjects/syllabus/course_profile_store.dart';
import 'package:backbench/features/ingestion/ingestion_config.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:backbench/features/ingestion/scanner.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:drift/drift.dart' show ValueSerializer;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'eval/eval_gallery_source.dart';

/// Pushed by run_on_device.sh: one gallery asset id per line.
const _idsFile = 'eval_ids.txt';

/// Pushed by run_on_device.sh: `eval_syllabus_<COURSE CODE>.txt` per course
/// (absent = run without syllabi, e.g. NO_SYLLABUS=1 for an ablation).
const _syllabusPrefix = 'eval_syllabus_';

/// NO_SESSION=1 (run_on_device.sh): session propagation off, for the ablation.
const _noSession = bool.fromEnvironment('NO_SESSION');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // main.dart does this at app start; the scanner's IST helpers need it.
  tzdata.initializeTimeZones();

  testWidgets('eval: current pipeline on the eval photos', (tester) async {
    final ext = await getExternalStorageDirectory();
    final idsFile = File(p.join(ext!.path, _idsFile));
    expect(
      idsFile.existsSync(),
      isTrue,
      reason: '${idsFile.path} missing: run tools/eval/run_on_device.sh',
    );
    final ids = {
      for (final l in idsFile.readAsLinesSync())
        if (l.trim().isNotEmpty) l.trim(),
    };

    final db = await _scratchCopyOfAppDb();
    final syllabi = await _loadSyllabi(db, ext);
    final gallery = EvalGallerySource(ids);
    final analyzer = MlKitContentAnalyzer(scene: OnnxSceneClassifier());
    final views = PlatformDispatcher.instance.views;
    final scanner = Scanner(
      gallery: gallery,
      db: db,
      repo: IngestionRepository(db),
      timetable: TimetableRepository(db),
      deviceSize: views.isEmpty ? null : views.first.physicalSize,
      analyzer: analyzer,
      sessions: !_noSession,
    );

    final sw = Stopwatch()..start();
    // runAsync: the scan does real I/O and isolate work, which the fake
    // clock of testWidgets would otherwise never let finish.
    await tester.runAsync(() async {
      await for (final pr in scanner.fullScan()) {
        // ignore: avoid_print
        print('eval scan: $pr');
      }
    });
    sw.stop();

    final rows = await (db.select(
      db.mediaItems,
    )..where((t) => t.assetId.isIn(ids))).get();
    final links = await db.select(db.mediaLinks).get();
    // Stage outputs + both model results per photo (schema 7, P2.md §1).
    final evidence = {
      for (final e in await (db.select(
        db.photoEvidence,
      )..where((t) => t.assetId.isIn(ids))).get())
        e.assetId: e,
    };
    final classes = await db
        .customSelect(
          'SELECT cs.class_id, cs.course_code, c.title FROM class_sections cs '
          'LEFT JOIN courses c ON c.code = cs.course_code '
          'AND c.semester_id = cs.semester_id',
        )
        .get();
    final metas = {for (final a in await gallery.assets()) a.id: a};

    binding.reportData = {
      'out': 'build/eval/run.json',
      'run': {
        'pipeline_version': IngestionConfig.pipelineVersion,
        'run_at': DateTime.now().toUtc().toIso8601String(),
        'scan_ms': sw.elapsedMilliseconds,
        'n_ids': ids.length,
        'syllabi_loaded': syllabi,
        'sessions': !_noSession,
        'missing_from_gallery': (await gallery.missing()).toList()..sort(),
        'classes': {
          for (final c in classes)
            c.read<String>('class_id'): {
              'course_code': c.read<String>('course_code'),
              'title': c.readNullable<String>('title'),
            },
        },
        'photos': [
          for (final r in rows)
            {
              'asset_id': r.assetId,
              'meta': metas[r.assetId] == null
                  ? null
                  : {
                      'relative_path': metas[r.assetId]!.relativePath,
                      'title': metas[r.assetId]!.title,
                      'created_at': metas[r.assetId]!.createdAt
                          .toIso8601String(),
                      'width': metas[r.assetId]!.width,
                      'height': metas[r.assetId]!.height,
                      'mime': metas[r.assetId]!.mimeType,
                    },
              // Stage outputs, in pipeline order.
              'source': r.source.name, // B
              'taken_at': r.takenAt?.toUtc().toIso8601String(),
              'blur_score': r.blurScore, // E
              'phash': r.phash,
              'duplicate_of': r.duplicateOf,
              'ocr_text': r.ocrText, // G
              'ocr_conf': r.ocrConf,
              'labels': _json(r.labels),
              'face_ratio': r.faceRatio,
              'visual_type': r.visualType, // F
              'debug': _json(r.assignDebug), // D2, F, H, I
              // Final result.
              'status': r.status.name,
              'class_id': r.classId,
              'suggested_class_id': r.suggestedClassId,
              'second_suggested_class_id': r.secondSuggestedClassId,
              'assign_confidence': r.assignConfidence,
              'assign_source': r.assignSource?.name,
              'doc_type': r.docType?.name,
              'tags': r.tags,
              'bucket': evidence[r.assetId]?.bucket,
              'evidence': evidence[r.assetId]?.toJson(
                serializer: const _JsonSafe(),
              ),
              'links': [
                for (final l in links)
                  if (l.assetId == r.assetId) l.classId,
              ],
            },
        ],
      },
    };

    await analyzer.dispose();
    await db.close();
  }, timeout: Timeout.none);
}

/// drift's default serializer turns DateTime into an int; keep ISO strings
/// and decode the JSON text columns so run.json stays readable.
class _JsonSafe extends ValueSerializer {
  const _JsonSafe();

  @override
  T fromJson<T>(dynamic json) => json as T;

  @override
  dynamic toJson<T>(T value) {
    if (value is DateTime) return value.toUtc().toIso8601String();
    if (value is String && (value.startsWith('{') || value.startsWith('['))) {
      return _json(value);
    }
    return value;
  }
}

/// Stores each pushed syllabus on the scratch copy (the same parser and
/// store the Course topics screen uses), so eval runs use the real syllabi
/// without pasting them on the phone. Files are looked up by course code
/// (`eval_syllabus_<CODE>.txt`): the app may read files adb pushed, but may
/// not list a folder adb created. Returns the course codes loaded.
Future<List<String>> _loadSyllabi(AppDatabase db, Directory ext) async {
  final now = DateTime.now();
  final loaded = <String>[];
  for (final s in await db.select(db.classSections).get()) {
    final f = File(p.join(ext.path, '$_syllabusPrefix${s.courseCode}.txt'));
    if (!f.existsSync()) continue;
    await ensureCourseProfiles(db, s.semesterId, now: now);
    await saveSyllabus(db, s.classId, f.readAsStringSync(), now: now);
    loaded.add(s.courseCode);
  }
  return loaded..sort();
}

Object? _json(String? s) {
  if (s == null) return null;
  try {
    return jsonDecode(s);
  } catch (_) {
    return s;
  }
}

/// A copy of the app's database with the timetable, calendar and settings
/// but no photo rows, so every eval photo is scanned fresh.
Future<AppDatabase> _scratchCopyOfAppDb() async {
  final docs = await getApplicationDocumentsDirectory();
  final live = File(p.join(docs.path, 'backbench.sqlite'));
  expect(
    live.existsSync(),
    isTrue,
    reason: 'no app database: import the timetable in the app first',
  );
  final tmp = await getTemporaryDirectory();
  final copy = File(p.join(tmp.path, 'eval_backbench.sqlite'));
  if (copy.existsSync()) copy.deleteSync();

  // VACUUM INTO writes a consistent copy (WAL included) and only reads
  // the live file.
  final src = AppDatabase(NativeDatabase(live));
  await src.customStatement('VACUUM INTO ?', [copy.path]);
  await src.close();

  final db = AppDatabase(NativeDatabase(copy));
  await db.customStatement('PRAGMA foreign_keys = OFF');
  for (final t in [
    'media_links',
    'deadline_media',
    'dismissed_suggestions',
    'assignment_events',
    'class_keywords',
    'media_items',
  ]) {
    await db.customStatement('DELETE FROM $t');
  }
  // Scan cursors and versions: the copy must look like a first scan. The
  // never-scan folder list (a user setting) is kept.
  await db.customStatement(
    'DELETE FROM app_kv WHERE key IN (?, ?, ?, ?, ?, ?)',
    [
      kvLastScanAt,
      kvLastScanRunAt,
      kvPipelineVersion,
      kvScanContextHash,
      kvDupCheckPending,
      kvLegacySortingRulesVersion,
    ],
  );
  await db.customStatement('PRAGMA foreign_keys = ON');
  return db;
}
