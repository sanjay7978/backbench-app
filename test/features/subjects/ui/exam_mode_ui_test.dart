// M5b: portion selector, R-K6 card and Home exam banner.
import 'dart:io';
import 'dart:typed_data';

import 'package:backbench/app/app.dart';
import 'package:backbench/app/widgets/app_icon.dart';
import 'package:backbench/app/widgets/app_segmented.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/db_provider.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/export/export_providers.dart';
import 'package:backbench/features/ingestion/gallery/photo_manager_source.dart';
import 'package:backbench/features/ingestion/ingestion_repository.dart';
import 'package:backbench/features/ingestion/scan_controller.dart';
import 'package:backbench/features/settings/data/schedule_changes_repository.dart';
import 'package:backbench/features/subjects/domain/exam_portion.dart';
import 'package:backbench/features/timetable/data/timetable_repository.dart';
import 'package:backbench/features/timetable/domain/timetable_draft.dart';
import 'package:backbench/features/timetable/parser/vtop_parser.dart';
import 'package:backbench/features/timetable/ui/timetable_view_providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../export/export_test_utils.dart' show jpeg;
import '../../ingestion/fake_gallery_source.dart';
import 'gallery_flow_test.dart' show settle;

class _FakeScan extends ScanController {
  @override
  Future<void> rescanSoon() async {}
}

/// Serves a real (tiny) JPEG for every photo, as the PDF export needs.
class _JpegGallery extends FakeGallerySource {
  _JpegGallery() : super(const []);
  @override
  Future<Uint8List?> fullImage(String id) async => jpeg(64, 48);

  // The export reads natively shrunk copies; serve one real tiny JPEG file.
  late final File _small = () {
    final f = File(
      '${Directory.systemTemp.createTempSync('bb_gal').path}/p.jpg',
    );
    f.writeAsBytesSync(jpeg(64, 48));
    return f;
  }();

  @override
  Future<String?> analysisImagePath(
    String id, {
    int maxSide = 1600,
    int slot = 0,
  }) async => _small.path;
}

class _FakeSharer implements PdfSharer {
  final shared = <String>[];
  @override
  Future<void> sharePdf(String path, {required String subject}) async =>
      shared.add(path);
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  // "Today" is Mon 14 Dec 2026 (IST). CAT-1 is 28-30 Dec: 14 days away.
  late AppDatabase db;
  late String bcse305l;
  late _FakeSharer sharer;
  late Directory exportDir;

  // Photos: two before CAT-1 (CAT-1 portion), one after (CAT-2 portion), and
  // a syllabus screenshot dated after CAT-1 (pinned to every view, R-K5).
  Future<void> seedPhotos(IngestionRepository repo) async {
    Future<void> add(String id, DateTime at, {DocType? doc}) =>
        repo.upsertMedia(
          MediaItemsCompanion.insert(
            assetId: id,
            source: MediaSource.camera,
            takenAt: Value(at),
            status: const Value(MediaStatus.auto),
            classId: Value(bcse305l),
            docType: Value(doc ?? DocType.board),
          ),
        );
    await add('a', DateTime.utc(2026, 12, 7, 3));
    await add('b', DateTime.utc(2026, 12, 8, 3));
    await add('c', DateTime.utc(2027, 1, 5, 3));
    await add('syl', DateTime.utc(2027, 1, 6, 3), doc: DocType.syllabus);
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    bool withExamDates = true,
    DateTime? now,
  }) async {
    final raw = File('test/fixtures/timetables/vtop_sample_anon.txt')
        .readAsStringSync();
    db = AppDatabase(NativeDatabase.memory());
    final draft = TimetableDraft.fromParseResult(parseVtopTimetable(raw));
    await tester.runAsync(() async {
      await TimetableRepository(db).saveSemester(draft, rawPaste: raw);
      final sections = await db.select(db.classSections).get();
      bcse305l = sections.firstWhere((c) => c.courseCode == 'BCSE305L').classId;
      await seedPhotos(IngestionRepository(db));
      if (withExamDates) {
        final sem = await db.select(db.semesters).getSingle();
        await ScheduleChangesRepository(db).setExamPeriod(
          sem.id,
          'CAT1',
          DateTime(2026, 12, 28),
          DateTime(2026, 12, 30),
        );
      }
    });
    sharer = _FakeSharer();
    exportDir = Directory.systemTemp.createTempSync('bb_ui_export_');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          gallerySourceProvider.overrideWithValue(_JpegGallery()),
          pdfSharerProvider.overrideWithValue(sharer),
          exportDirectoryProvider.overrideWithValue(() async => exportDir),
          clockProvider.overrideWithValue(
            () => now ?? DateTime.utc(2026, 12, 14, 2),
          ),
          scanControllerProvider.overrideWith(_FakeScan.new),
        ],
        child: const App(),
      ),
    );
    // Two rounds: timetable first, then the streams that depend on it.
    await settle(tester);
    await settle(tester);
  }

  Future<void> teardown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
    exportDir.deleteSync(recursive: true);
  }

  Future<void> openSubject(WidgetTester tester) async {
    await tester.tap(find.text('Subjects'));
    await settle(tester);
    await tester.tap(find.text('Embedded Systems'));
    await settle(tester);
  }

  testWidgets('selector defaults to CAT-1 close to it and filters (R-K1..K5)', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSubject(tester);

    ExamView selected() => tester
        .widget<AppSegmented<ExamView>>(find.byType(AppSegmented<ExamView>))
        .selected;

    // 14 days before CAT-1 -> opens on CAT-1: a, b + pinned syllabus.
    expect(selected(), ExamView.cat1);
    expect(find.text('3 items in this view'), findsOneWidget);

    await tester.tap(find.text('CAT-2'));
    await settle(tester);
    expect(find.text('2 items in this view'), findsOneWidget); // c + syllabus

    await tester.tap(find.text('FAT'));
    await settle(tester);
    expect(find.text('4 items in this view'), findsOneWidget); // R-K4

    await tester.tap(find.text('All'));
    await settle(tester);
    expect(find.text('4 items in this view'), findsOneWidget);

    // Important tab: the syllabus stays visible in the CAT-1 view (R-K5).
    await tester.tap(find.text('CAT-1'));
    await settle(tester);
    await tester.tap(find.text('Important'));
    await settle(tester);
    expect(find.text('Syllabus'), findsOneWidget);

    // The choice stays while the page is open (switching tabs keeps it).
    await tester.tap(find.text('Photos'));
    await settle(tester);
    expect(selected(), ExamView.cat1);
    await teardown(tester);
  });

  testWidgets('far from any exam the default is All', (tester) async {
    await pumpApp(tester, now: DateTime.utc(2026, 11, 1, 2));
    await openSubject(tester);
    expect(find.text('4 items in this view'), findsOneWidget);
    await teardown(tester);
  });

  testWidgets('R-K6: no exam dates -> card, no selector, links to settings', (
    tester,
  ) async {
    await pumpApp(tester, withExamDates: false);
    await openSubject(tester);
    expect(find.byType(AppSegmented<ExamView>), findsNothing);
    expect(find.text('Set your CAT dates to see exam portions'), findsOne);
    await tester.tap(find.text('Set your CAT dates to see exam portions'));
    await settle(tester);
    expect(find.text('Exam dates'), findsWidgets);
    await teardown(tester);
  });

  testWidgets('Home banner shows within 21 days, counting subjects', (
    tester,
  ) async {
    await pumpApp(tester);
    // a and b are CAT-1 photos of one subject.
    expect(find.text('14'), findsOne);
    expect(find.text('days to CAT-1'), findsOne);
    expect(find.text('1 subject has material'), findsOne);
    await teardown(tester);
  });

  testWidgets('Home banner hidden when the exam is more than 21 days away', (
    tester,
  ) async {
    await pumpApp(tester, now: DateTime.utc(2026, 11, 1, 2)); // 57 days
    expect(find.textContaining('to CAT-1'), findsNothing);
    await teardown(tester);
  });

  testWidgets('Home banner hidden without exam dates', (tester) async {
    await pumpApp(tester, withExamDates: false);
    expect(find.textContaining('CAT-1'), findsNothing);
    await teardown(tester);
  });

  testWidgets('Export PDF exports the current view and opens the share sheet', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSubject(tester); // CAT-1 view: a, b and the pinned syllabus
    expect(find.byTooltip('Export PDF'), findsOneWidget);
    await tester.tap(find.byTooltip('Export PDF'));
    // Real isolates need real time: keep settling until the sheet opens.
    for (var i = 0; i < 40 && sharer.shared.isEmpty; i++) {
      await settle(tester);
    }
    expect(sharer.shared, hasLength(1));
    expect(sharer.shared.single, endsWith('Backbench_BCSE305_CAT1.pdf'));
    expect(File(sharer.shared.single).existsSync(), isTrue);
    await settle(tester);
    expect(find.text('Creating PDF'), findsNothing); // dialog closed
    await teardown(tester);
  });

  testWidgets('Export PDF is disabled, with a tooltip, for an empty view', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Subjects'));
    await settle(tester);
    await tester.tap(find.text('Data Privacy')); // no photos at all
    await settle(tester);
    expect(find.byTooltip('Nothing to export in this view'), findsOneWidget);
    final button = tester.widget<IconButton>(
      find.ancestor(
        of: find.byWidgetPredicate(
          (w) => w is AppIcon && w.icon == AppIcons.pdf,
        ),
        matching: find.byType(IconButton),
      ),
    );
    expect(button.onPressed, isNull);
    await teardown(tester);
  });
}
