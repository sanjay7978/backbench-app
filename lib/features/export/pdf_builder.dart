// Builds the PDF bytes from already-prepared JPEGs. No Flutter, no platform
// channels: it runs in an isolate and is unit-tested with generated images.

import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Printed on every page: the growth loop (students forward these PDFs).
const pdfFooterText = 'Made with Backbench';

class PdfCover {
  const PdfCover({
    required this.title,
    required this.codes,
    required this.portion,
    required this.dateRange,
    required this.importantCount,
    required this.photoCount,
  });
  final String title;

  /// "BCSE305L · BCSE305P"
  final String codes;

  /// "CAT-1 portion", "All photos" ...
  final String portion;

  /// "7 Dec 2026 - 8 Dec 2026", or empty when no photo has a date.
  final String dateRange;
  final int importantCount;
  final int photoCount;
}

class PdfPageSpec {
  const PdfPageSpec(this.jpeg, this.caption);
  final Uint8List jpeg;
  final String caption;
}

/// Cover page + one page per image, each with [pdfFooterText]. [compress]
/// is false only in tests, so the page text can be searched in the bytes.
Future<Uint8List> buildExportPdf(
  PdfCover cover,
  List<PdfPageSpec> pages, {
  bool compress = true,
}) async {
  final doc = pw.Document(
    title: '${cover.title} - ${cover.portion}',
    creator: 'Backbench',
    compress: compress,
  );
  const margin = 28.0;

  pw.Widget footer() => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 6),
    child: pw.Text(
      pdfFooterText,
      style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
    ),
  );

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(48),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Spacer(),
          pw.Text(
            cover.title,
            style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text(cover.codes, style: const pw.TextStyle(fontSize: 14)),
          pw.SizedBox(height: 24),
          pw.Text(cover.portion, style: const pw.TextStyle(fontSize: 18)),
          if (cover.dateRange.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(cover.dateRange, style: const pw.TextStyle(fontSize: 12)),
          ],
          pw.SizedBox(height: 12),
          pw.Text(
            '${cover.importantCount} important, ${cover.photoCount} class '
            'photo${cover.photoCount == 1 ? '' : 's'}',
            style: const pw.TextStyle(fontSize: 12),
          ),
          pw.Spacer(flex: 3),
          footer(),
        ],
      ),
    ),
  );

  for (final p in pages) {
    final image = pw.MemoryImage(p.jpeg);
    // Wide photos get a landscape page so a board fills it.
    final landscape = (image.width ?? 1) > (image.height ?? 1);
    doc.addPage(
      pw.Page(
        pageFormat: landscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(margin),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(p.caption, style: const pw.TextStyle(fontSize: 10)),
            pw.SizedBox(height: 6),
            pw.Expanded(
              child: pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
            ),
            footer(),
          ],
        ),
      ),
    );
  }
  return doc.save();
}
