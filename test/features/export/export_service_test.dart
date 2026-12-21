import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/export/export_plan.dart';
import 'package:backbench/features/export/export_service.dart';
import 'package:backbench/features/export/pdf_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'export_test_utils.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('bb_export_'));
  tearDown(() => dir.deleteSync(recursive: true));

  List<ExportEntry> entries(int n, {int importantFirst = 0}) => [
    for (var i = 0; i < n; i++)
      ExportEntry(
        media('p$i', DateTime.utc(2026, 12, 7 + i, 3), doc: DocType.board),
        'Caption $i',
        important: i < importantFirst,
      ),
  ];

  // Inline fakes: no gallery, no isolates (sync prepare), real PDF builder.
  Future<Uint8List?> load(String id) async => jpeg(40, 30);
  Future<Uint8List?> prepare(Uint8List b) async => b;
  Future<Uint8List> build(PdfCover c, List<PdfPageSpec> p) =>
      buildExportPdf(c, p, compress: false);

  Future<ExportResult> run(
    List<ExportEntry> e, {
    ImageBytesLoader? loader,
    ExportCancelToken? cancel,
    void Function(int, int)? onProgress,
    String name = 'Backbench_BCSE305_CAT1.pdf',
  }) => runPdfExport(
    entries: e,
    title: 'Embedded Systems',
    codes: 'BCSE305L',
    portionLabel: 'CAT-1 portion',
    dir: dir,
    fileName: name,
    load: loader ?? load,
    prepare: prepare,
    build: build,
    cancel: cancel,
    onProgress: onProgress,
    batchSize: 2,
  );

  test('writes cover + N pages to the named file', () async {
    final r = await run(entries(5));
    expect(r.pages, 5);
    expect(r.skipped, 0);
    expect(r.path, '${dir.path}/Backbench_BCSE305_CAT1.pdf');
    final text = latin1.decode(File(r.path).readAsBytesSync());
    expect(RegExp(r'/Type\s*/Page\b(?!s)').allMatches(text), hasLength(6));
  });

  test('progress counts photos, in batches, ending at the total', () async {
    final seen = <(int, int)>[];
    await run(entries(5), onProgress: (d, t) => seen.add((d, t)));
    expect(seen.first, (0, 5));
    expect(seen.last, (5, 5));
    expect(seen.map((s) => s.$1), [0, 2, 4, 5]);
  });

  test('the previous export is deleted, other files stay', () async {
    File('${dir.path}/Backbench_OLD_All.pdf').writeAsStringSync('old');
    File('${dir.path}/keep.txt').writeAsStringSync('x');
    await run(entries(1));
    final names = dir.listSync().map((f) => f.uri.pathSegments.last).toSet();
    expect(names, {'Backbench_BCSE305_CAT1.pdf', 'keep.txt'});
  });

  test('unreadable photos are skipped and counted', () async {
    final r = await run(
      entries(4),
      loader: (id) async => id == 'p1' ? null : jpeg(40, 30),
    );
    expect(r.pages, 3);
    expect(r.skipped, 1);
  });

  test('a loader that throws counts as skipped, not as a crash', () async {
    final r = await run(
      entries(3),
      loader: (id) async => id == 'p0' ? throw StateError('gone') : jpeg(8, 8),
    );
    expect((r.pages, r.skipped), (2, 1));
  });

  test('nothing readable -> friendly ExportException, no file', () async {
    await expectLater(
      run(entries(2), loader: (_) async => null),
      throwsA(isA<ExportException>()),
    );
    expect(dir.listSync(), isEmpty);
  });

  test(
    'cancel between batches throws ExportCancelled and writes nothing',
    () async {
      final cancel = ExportCancelToken();
      await expectLater(
        run(
          entries(6),
          cancel: cancel,
          onProgress: (d, _) {
            if (d >= 2) cancel.cancel();
          },
        ),
        throwsA(isA<ExportCancelled>()),
      );
      expect(dir.listSync(), isEmpty);
    },
  );

  test('date range covers the first and last photo (IST)', () {
    expect(exportDateRange(entries(3)), 'Mon, 7 Dec 2026 - Wed, 9 Dec 2026');
    expect(exportDateRange(entries(1)), 'Mon, 7 Dec 2026');
    expect(
      exportDateRange([ExportEntry(media('n', null), 'x', important: false)]),
      '',
    );
  });
}
