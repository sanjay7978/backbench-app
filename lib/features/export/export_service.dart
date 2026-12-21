// The export flow without any UI: load -> shrink -> build -> write. Every
// platform piece (gallery, isolates, folder) is a parameter, so tests run it
// with fakes.

import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/time/ist.dart';
import '../subjects/domain/photo_grouping.dart' show formatDayHeader;
import 'export_plan.dart';
import 'image_prep.dart';
import 'pdf_builder.dart';

/// Shown to the user as is, so keep the text friendly.
class ExportException implements Exception {
  const ExportException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ExportCancelled implements Exception {
  const ExportCancelled();
}

/// Set [cancel] from the Cancel button; the export checks it between batches.
class ExportCancelToken {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() => _cancelled = true;
}

class ExportResult {
  const ExportResult(this.path, this.pages, this.skipped);
  final String path;

  /// Photo pages in the PDF (the cover is not counted).
  final int pages;

  /// Photos that were gone from the gallery or could not be decoded.
  final int skipped;
}

typedef ImageBytesLoader = Future<Uint8List?> Function(String assetId);
typedef ImagePreparer = Future<Uint8List?> Function(Uint8List bytes);
typedef PdfBuilderFn = Future<Uint8List> Function(
  PdfCover cover,
  List<PdfPageSpec> pages,
);

/// [buildExportPdf] on a background isolate.
Future<Uint8List> buildExportPdfInIsolate(
  PdfCover cover,
  List<PdfPageSpec> pages,
) => Isolate.run(() => buildExportPdf(cover, pages));

/// "Mon, 7 Dec 2026 - Tue, 5 Jan 2027" of the dated entries, '' if none.
String exportDateRange(List<ExportEntry> entries) {
  final times = [
    for (final e in entries)
      if (e.item.takenAt != null) e.item.takenAt!,
  ]..sort();
  if (times.isEmpty) return '';
  String fmt(DateTime t) {
    final d = tz.TZDateTime.from(t, ist);
    return '${formatDayHeader(d)} ${d.year}';
  }

  final a = fmt(times.first), b = fmt(times.last);
  return a == b ? a : '$a - $b';
}

/// Loads, shrinks and assembles [entries] into `<dir>/<fileName>`, deleting
/// the previous export (any `Backbench_*.pdf` in [dir]) first.
///
/// Gallery bytes are loaded here on the calling (main) isolate, because
/// platform channels do not work in background isolates; only the CPU-heavy
/// shrinking and PDF assembly go to isolates, [batchSize] photos at a time.
/// Progress counts photos; [onProgress] gets (done, total).
Future<ExportResult> runPdfExport({
  required List<ExportEntry> entries,
  required String title,
  required String codes,
  required String portionLabel,
  required Directory dir,
  required String fileName,
  required ImageBytesLoader load,
  ImagePreparer prepare = prepareImageInIsolate,
  PdfBuilderFn build = buildExportPdfInIsolate,
  ExportCancelToken? cancel,
  void Function(int done, int total)? onProgress,
  int batchSize = 4,
}) async {
  final pages = <PdfPageSpec>[];
  final used = <ExportEntry>[];
  var skipped = 0, done = 0;
  onProgress?.call(0, entries.length);

  for (var i = 0; i < entries.length; i += batchSize) {
    if (cancel?.isCancelled ?? false) throw const ExportCancelled();
    final batch = entries.skip(i).take(batchSize).toList();
    // Sequential loads (platform channel), then the batch shrinks in parallel.
    final raw = <Uint8List?>[];
    for (final e in batch) {
      try {
        raw.add(await load(e.item.assetId));
      } catch (err) {
        debugPrint('Export: could not read ${e.item.assetId}: $err');
        raw.add(null);
      }
    }
    final small = await Future.wait([
      for (final b in raw)
        if (b == null) Future<Uint8List?>.value() else prepare(b),
    ]);
    for (var j = 0; j < batch.length; j++) {
      final jpeg = small[j];
      if (jpeg == null) {
        skipped++;
      } else {
        pages.add(PdfPageSpec(jpeg, batch[j].caption));
        used.add(batch[j]);
      }
    }
    done += batch.length;
    onProgress?.call(done, entries.length);
  }
  if (cancel?.isCancelled ?? false) throw const ExportCancelled();
  if (pages.isEmpty) {
    throw const ExportException(
      'None of these photos could be read. They may have been deleted from '
      'your gallery.',
    );
  }

  final cover = PdfCover(
    title: title,
    codes: codes,
    portion: portionLabel,
    dateRange: exportDateRange(used),
    importantCount: used.where((e) => e.important).length,
    photoCount: used.where((e) => !e.important).length,
  );
  final bytes = await build(cover, pages);
  if (cancel?.isCancelled ?? false) throw const ExportCancelled();

  try {
    await dir.create(recursive: true);
    // Only one export is kept: the previous one is deleted.
    await for (final f in dir.list()) {
      final name = f.uri.pathSegments.last;
      if (f is File && name.startsWith('Backbench_') && name.endsWith('.pdf')) {
        await f.delete();
      }
    }
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return ExportResult(file.path, pages.length, skipped);
  } on FileSystemException catch (e) {
    debugPrint('Export: writing failed: $e');
    throw const ExportException(
      'Could not save the PDF. Check that your phone has free space.',
    );
  }
}
