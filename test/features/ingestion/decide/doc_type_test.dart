import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/content/text_normalizer.dart';
import 'package:backbench/features/ingestion/decide/doc_type.dart';
import 'package:backbench/features/ingestion/rules/source_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DocResult doc(
    String text, {
    IngestSource source = IngestSource.screenshot,
    bool chat = false,
    bool kw = false,
    bool window = false,
    double? conf = 0.95,
    int? w,
    int? h,
  }) => classifyDoc(
    text: normalizeText(text),
    source: source,
    isChat: chat,
    hasKeyword: kw,
    inClassWindow: window,
    ocrConf: conf,
    width: w,
    height: h,
  );

  test('R-J1 syllabus: two of the syllabus cues', () {
    final d = doc('Course Objectives: learn.\nText Books: 1. Pressman');
    expect((d.docType, d.rule), (DocType.syllabus, 'R-J1'));
    expect(doc('Module 3 only').docType, isNot(DocType.syllabus));
  });

  test('R-J2 rubric needs two cues and a marks pattern', () {
    expect(doc('Rubric: DA 10 marks, Quiz 10 marks').docType, DocType.rubric);
    expect(
      doc('Assessment total 100').docType,
      isNot(DocType.rubric),
    ); // no number+marks
    expect(doc('weightage CAT 30%').docType, DocType.rubric);
  });

  test('R-J3 schedule: date pattern + an exam word', () {
    expect(doc('Quiz 2 on 18 Nov').docType, DocType.schedule);
    expect(doc('CAT-1 on 18/11').docType, DocType.schedule);
    expect(doc('DA submission due Nov 18').docType, DocType.schedule);
    expect(doc('Quiz next week').docType, isNot(DocType.schedule));
    expect(
      doc('18 Nov holiday').docType,
      isNot(DocType.schedule),
    ); // no exam word
  });

  test(
    'date helper: day-month, month-day, dd/mm(/yy), no decimals or times',
    () {
      expect(hasDatePattern('ON 18TH NOV'), isTrue);
      expect(hasDatePattern('18 NOVEMBER 2026'), isTrue);
      expect(hasDatePattern('NOV 18'), isTrue);
      expect(hasDatePattern('18/11/26'), isTrue);
      expect(hasDatePattern('18-11'), isTrue);
      expect(hasDatePattern('3.14 AND 08.50'), isFalse);
      expect(hasDatePattern('10:30 TO 11:30'), isFalse);
      expect(hasDatePattern('MODULE 3'), isFalse);
    },
  );

  test('R-J4 important topics', () {
    expect(
      doc('Important topics for the exam: sorting').docType,
      DocType.importantTopics,
    );
    expect(
      doc('sir said this is a sure question').docType,
      DocType.importantTopics,
    );
  });

  test('R-J5 questions: two lines that look like questions', () {
    final d = doc(
      'Q1 Define a process\nQ2 Explain paging\nQ3 what is a thread?',
    );
    expect(d.docType, DocType.question);
    expect(doc('Define a process').docType, isNot(DocType.question));
  });

  test('R-J6 announcement: chat with a keyword, or cancellation phrases', () {
    expect(
      doc('class cancelled tomorrow, sir is away today ok').docType,
      DocType.announcement,
    );
    expect(
      doc('see you all in the lab hall tomorrow', chat: true, kw: true).docType,
      DocType.announcement,
    );
    expect(
      doc('see you all in the hall tomorrow', chat: true).docType,
      isNot(DocType.announcement),
    );
  });

  test('R-J7 slide: typed title + bullets, landscape', () {
    const text = 'Process States\n- new\n- ready\n- running\n- waiting';
    expect(
      doc(
        text,
        source: IngestSource.camera,
        conf: 0.9,
        w: 4000,
        h: 3000,
      ).docType,
      DocType.slide,
    );
    expect(
      doc(
        text,
        source: IngestSource.camera,
        conf: 0.9,
        w: 3000,
        h: 4000,
      ).docType,
      isNot(DocType.slide), // portrait
    );
  });

  test(
    'R-J8 board: camera, low OCR confidence, in a window; R-J9 notes outside',
    () {
      final b = doc(
        'derivation of the formula here',
        source: IngestSource.camera,
        window: true,
        conf: 0.4,
        w: 3000,
        h: 4000,
      );
      expect((b.docType, b.rule), (DocType.board, 'R-J8'));
      expect(b.tags, contains('handwritten'));
      expect(
        doc('', source: IngestSource.camera, window: true, conf: null).docType,
        DocType.board,
      );
      final n = doc(
        'handwritten page about hashing and its collisions',
        source: IngestSource.camera,
        conf: 0.4,
        w: 3000,
        h: 4000,
      );
      expect((n.docType, n.rule), (DocType.notes, 'R-J9'));
    },
  );

  test('R-J10 document, R-J11 other', () {
    expect(
      doc('A long typed page of the VTOP time table with plenty of words in it')
          .docType,
      DocType.document,
    );
    expect(doc('short').docType, DocType.other);
  });

  test('tags: has_date, has_marks', () {
    final d = doc('Total 20 marks, quiz on 18 Nov');
    expect(d.tags, containsAll(['has_date', 'has_marks']));
  });

  test('top-down: syllabus beats rubric beats schedule', () {
    expect(
      doc('Course objectives, text book, quiz 10 marks 18 Nov DA').docType,
      DocType.syllabus,
    );
  });
}
