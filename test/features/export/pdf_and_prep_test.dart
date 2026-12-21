import 'dart:convert';

import 'package:backbench/features/export/image_prep.dart';
import 'package:backbench/features/export/pdf_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'export_test_utils.dart';

void main() {
  const cover = PdfCover(
    title: 'Embedded Systems',
    codes: 'BCSE305L',
    portion: 'CAT-1 portion',
    dateRange: 'Mon, 7 Dec 2026',
    importantCount: 1,
    photoCount: 2,
  );

  group('buildExportPdf', () {
    // Uncompressed output, so page objects and text can be searched.
    Future<String> build(int n) async {
      final bytes = await buildExportPdf(cover, [
        for (var i = 0; i < n; i++)
          PdfPageSpec(i.isEven ? jpeg(80, 60) : jpeg(60, 80), 'Caption $i'),
      ], compress: false);
      return latin1.decode(bytes);
    }

    // Text runs of the document, one per word (pdf writes each word as its own
    // `[(word)] TJ`); joined with spaces they read like the page.
    List<String> textLines(String pdf) => [
      for (final m in RegExp(r'\[(.*?)\]\s*TJ').allMatches(pdf))
        RegExp(r'\(((?:\\.|[^)])*)\)')
            .allMatches(m.group(1)!)
            .map((p) => p.group(1)!)
            .join(),
    ];

    int pageCount(String pdf) =>
        RegExp(r'/Type\s*/Page\b(?!s)').allMatches(pdf).length;

    test('cover plus one page per image', () async {
      for (final n in [1, 3, 7]) {
        expect(pageCount(await build(n)), n + 1, reason: '$n images');
      }
    });

    test('"Made with Backbench" is on every page', () async {
      final text = textLines(await build(3)).join(' ');
      // Cover + 3 photo pages.
      expect(RegExp(pdfFooterText).allMatches(text), hasLength(4));
    });

    test('captions and cover text are in the document', () async {
      final pdf = await build(2);
      final text = textLines(pdf).join(' ');
      for (final t in [
        'Caption 0',
        'Caption 1',
        'Embedded Systems',
        'CAT-1 portion',
      ]) {
        expect(text, contains(t));
      }
    });

    test('starts with the PDF header', () async {
      final bytes = await buildExportPdf(cover, [PdfPageSpec(jpeg(8, 8), 'x')]);
      expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    });
  });

  group('prepareImage', () {
    List<int> size(List<int>? b) {
      final d = img.decodeJpg(b! as dynamic)!;
      return [d.width, d.height];
    }

    test('downscales the long side to 1600 and keeps the aspect', () {
      final big = img.encodeJpg(img.Image(width: 3200, height: 2400));
      final out = prepareImage(big as dynamic);
      expect(size(out), [1600, 1200]);
    });

    test('portrait photos are limited by their height', () {
      final big = img.encodeJpg(img.Image(width: 2400, height: 3200));
      expect(size(prepareImage(big as dynamic)), [1200, 1600]);
    });

    test('small images are not enlarged', () {
      expect(size(prepareImage(jpeg(400, 300))), [400, 300]);
    });

    test('undecodable bytes give null', () {
      expect(prepareImage(jpeg(10, 10).sublist(0, 0)), isNull);
    });
  });
}
