import 'package:backbench/app/theme.dart';
import 'package:backbench/features/subjects/subjects_providers.dart';
import 'package:backbench/features/subjects/ui/subject_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('subjects take the accents in order and start again', () {
    final box = ProviderContainer(
      overrides: [
        subjectGroupsProvider.overrideWithValue([
          for (var i = 0; i < 6; i++)
            SubjectGroup(
              key: 'S$i',
              title: 'S$i',
              courseCodes: const [],
              classIds: const [],
            ),
        ]),
      ],
    );
    addTearDown(box.dispose);
    expect(
      [for (var i = 0; i < 6; i++) box.read(subjectColorProvider('S$i'))],
      [
        Accents.yellow,
        Accents.coral,
        Accents.mint,
        Accents.lilac,
        Accents.sky,
        Accents.yellow,
      ],
    );
    expect(box.read(subjectColorProvider('unknown')), Accents.yellow);
  });
}
