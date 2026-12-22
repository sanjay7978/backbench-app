import 'package:backbench/features/ingestion/decide/photo_type.dart';
import 'package:flutter_test/flutter_test.dart';

PhotoType type({
  bool camera = false,
  double academic = 0,
  int codes = 0,
  int ui = 0,
  bool registration = false,
  bool document = false,
  bool chat = false,
}) => classifyPhotoType(
  camera: camera,
  sceneAcademic: academic,
  distinctCodes: codes,
  portalUiWords: ui,
  registrationCue: registration,
  documentCue: document,
  chatCue: chat,
);

void main() {
  test(
    'plain screenshot is material',
    () => expect(type(), PhotoType.material),
  );
  test('3 different codes: portal', () {
    expect(type(codes: 2), PhotoType.material);
    expect(type(codes: 3), PhotoType.portal);
  });
  test('2 VTOP words: portal', () {
    expect(type(ui: 1), PhotoType.material);
    expect(type(ui: 2), PhotoType.portal);
  });
  test('registration cue: portal', () {
    expect(type(registration: true), PhotoType.portal);
  });
  test('document and chat cues', () {
    expect(type(document: true), PhotoType.document);
    expect(type(chat: true), PhotoType.chat);
  });
  test('precedence portal > document > chat', () {
    expect(type(codes: 3, document: true, chat: true), PhotoType.portal);
    expect(type(document: true, chat: true), PhotoType.document);
  });
  test('a camera photo of a board is always material', () {
    expect(
      type(camera: true, academic: 0.9, codes: 4, ui: 3, chat: true),
      PhotoType.material,
    );
    // a camera photo of something else is not exempt
    expect(type(camera: true, academic: 0.1, codes: 4), PhotoType.portal);
  });
  test('countPortalUiWords counts distinct whole words', () {
    expect(countPortalUiWords('VTOP TIME TABLE VTOP'), 2);
    expect(countPortalUiWords('SLOTS AND ATTENDANCES'), 0);
    expect(countPortalUiWords('CLASS  NBR AND VENUE'), 2);
  });

  test('hasDocumentWord needs a personal-document word', () {
    expect(hasDocumentWord('CAT-1 HALL TICKET REG NO'), isTrue);
    expect(hasDocumentWord('FEE RECEIPT 2026'), isTrue);
    expect(hasDocumentWord('MODULE 3 NORMAL FORMS AND KEYS'), isFalse);
    expect(hasDocumentWord('VALID ID CARDS'), isFalse);
  });
}
