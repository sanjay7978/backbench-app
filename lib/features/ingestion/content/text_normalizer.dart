// R-G2: normalise a *copy* of the OCR text for matching (raw text is kept
// for display and search). Pure Dart.

/// Result of [normalizeText].
class NormalizedText {
  const NormalizedText({
    required this.upper,
    required this.courseCodes,
    required this.classIds,
    required this.slots,
    required this.wordsNoPunct,
    required this.withPunct,
  });

  /// R-G2.1-3: upper-case, one-line, whitespace collapsed, codes repaired.
  final String upper;

  /// R-G2.2 repaired course codes, e.g. `BCSE301L` (unique, in order).
  final List<String> courseCodes;

  /// R-G2.3 repaired class ids, e.g. `VL2026270501042`.
  final List<String> classIds;

  /// R-G2.4 slot tokens (A1, TF1, L37 ...), unique, in order.
  final List<String> slots;

  /// R-G2.5 punctuation stripped, split into words (for keyword matching).
  final List<String> wordsNoPunct;

  /// R-G2.5 same text but keeping punctuation and line breaks (for dates).
  final String withPunct;

  /// Space-joined [wordsNoPunct]; what `text_norm` stores.
  String get joinedWords => wordsNoPunct.join(' ');
}

// Zero-width space/joiners, direction marks, word joiner, BOM, soft hyphen.
final _zeroWidth = RegExp('[​-‏⁠﻿­]');

// R-G2.2 loose pattern; \b on both sides so it never starts mid-word.
final _looseCourse = RegExp(
  r'\b([A-Z0O5S]{3,4})\s?([0-9OISZB]{3})\s?([LPJE])\b',
);

// R-G2.3
final _looseClassId = RegExp(r'\bVL\s?([0-9OISZB]{10,})\b');

// R-G2.4
final _slot = RegExp(r'\b(T?[A-G]{1,2}\d|L\d{1,2}|V\d{1,2}|[XYZW]\d{2})\b');

const _digitFix = {'O': '0', 'I': '1', 'S': '5', 'Z': '2', 'B': '8'};
const _letterFix = {'0': 'O', '5': 'S'};

String _fix(String s, Map<String, String> map) =>
    s.split('').map((c) => map[c] ?? c).join();

final _digit = RegExp(r'[0-9]');

NormalizedText normalizeText(String raw) {
  // R-G2.1: strip zero-width, upper-case, tidy whitespace. Line breaks are
  // kept for [withPunct] only.
  final lines = raw
      .replaceAll(_zeroWidth, '')
      .toUpperCase()
      .split(RegExp(r'\r\n|\r|\n'))
      .map((l) => l.replaceAll(RegExp(r'\s+'), ' ').trim())
      .where((l) => l.isNotEmpty)
      .toList();

  final classIds = <String>[];
  final courseCodes = <String>[];

  // R-G2.3 first: the digit-fixing must not be disturbed by the course rule.
  String repairLine(String line) {
    var out = line.replaceAllMapped(_looseClassId, (m) {
      final digits = m.group(1)!;
      // "VL" followed by only look-alike letters is a word, not an id.
      if (!digits.contains(_digit)) return m.group(0)!;
      final id = 'VL${_fix(digits, _digitFix)}';
      if (!classIds.contains(id)) classIds.add(id);
      return id;
    });
    // R-G2.2
    out = out.replaceAllMapped(_looseCourse, (m) {
      final letters = _fix(m.group(1)!, _letterFix);
      final digits = m.group(2)!;
      // Guard against ordinary words ("BOSS OOZE"): a real code has 4 letters
      // and at least one genuine digit in the number part.
      if (letters.length != 4 ||
          !RegExp(r'^[A-Z]{4}$').hasMatch(letters) ||
          !digits.contains(_digit)) {
        return m.group(0)!;
      }
      final code = '$letters${_fix(digits, _digitFix)}${m.group(3)}';
      if (!courseCodes.contains(code)) courseCodes.add(code);
      return code;
    });
    return out;
  }

  final fixed = [for (final l in lines) repairLine(l)];
  final upper = fixed.join(' ');

  final slots = <String>[];
  for (final m in _slot.allMatches(upper)) {
    final s = m.group(1)!;
    if (!slots.contains(s)) slots.add(s);
  }

  final words = upper
      .replaceAll(RegExp(r'[^A-Z0-9]+'), ' ')
      .trim()
      .split(' ')
      .where((w) => w.isNotEmpty)
      .toList();

  return NormalizedText(
    upper: upper,
    courseCodes: courseCodes,
    classIds: classIds,
    slots: slots,
    wordsNoPunct: words,
    withPunct: fixed.join('\n'),
  );
}
