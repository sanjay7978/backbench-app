import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../subjects_providers.dart';

/// Subjects take the accents in this order, then start again.
const _order = [
  Accents.yellow,
  Accents.coral,
  Accents.mint,
  Accents.lilac,
  Accents.sky,
];

/// The colour of the subject at position [i] of the title-sorted list.
Color subjectColorAt(int i) => _order[i < 0 ? 0 : i % _order.length];

/// Colour of a subject by its key ("BCSE301"), the same on every screen.
/// Unknown subjects get the first colour.
final subjectColorProvider = Provider.family<Color, String?>((ref, key) {
  final i = ref.watch(subjectGroupsProvider).indexWhere((g) => g.key == key);
  return subjectColorAt(i);
});

/// The same, by class id (theory and lab share their subject's colour).
final classColorProvider = Provider.family<Color, String?>(
  (ref, classId) => ref.watch(
    subjectColorProvider(ref.watch(classInfosProvider)[classId]?.groupKey),
  ),
);
