import 'package:backbench/features/timetable/domain/venue.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('blockFromVenue', () {
    expect(blockFromVenue('SJT603'), 'SJT');
    expect(blockFromVenue('PRP350'), 'PRP');
    expect(blockFromVenue('TT101'), 'TT');
    expect(blockFromVenue('SMV214'), 'SMV');
    expect(blockFromVenue('MB224'), 'MB');
    expect(blockFromVenue('GDN129'), 'GDN');
    expect(blockFromVenue('CDMM101'), 'CDMM');
    expect(blockFromVenue('xyz12'), 'XYZ'); // unknown: leading letters
    expect(blockFromVenue('NIL'), '');
    expect(blockFromVenue(''), '');
  });

  test('mapsSearchUri', () {
    final u = mapsSearchUri('SJT603').toString();
    expect(u, startsWith('https://www.google.com/maps/search/?api=1&query='));
    expect(
      u,
      anyOf(contains('SJT%20VIT%20Vellore'), contains('SJT+VIT+Vellore')),
    );
    expect(mapsSearchUri('NIL').queryParameters['query'], 'VIT Vellore');
  });

  test('repairs a block name that is one letter off', () {
    expect(repairRoom('ST422'), 'SJT422');
    expect(repairRoom('SIT311A'), 'SJT311A');
    expect(repairRoom('XYZ101'), isNull);
    expect(isKnownRoom('SJT311A'), isTrue);
    expect(isKnownRoom('SIT311'), isFalse);
  });
}
