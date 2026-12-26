// Pure Dart: venue string -> Google Maps search.

const _knownBlocks = [
  'CDMM', 'SJT', 'PRP', 'SMV', 'GDN', 'MGB', 'MB', 'TT', 'CBMR', 'AB', //
];

// Longest first, so e.g. "CBMR" is tried before a shorter prefix could win.
final _blocksLongestFirst = [..._knownBlocks]
  ..sort((a, b) => b.length.compareTo(a.length));

/// "SJT603" -> "SJT". Unknown blocks fall back to the leading letters;
/// empty / "NIL" give ''.
String blockFromVenue(String venue) {
  final v = venue.trim().toUpperCase();
  if (v.isEmpty || v == 'NIL') return '';
  for (final b in _blocksLongestFirst) {
    if (v.startsWith(b)) return b;
  }
  return RegExp(r'^[A-Z]+').firstMatch(v)?.group(0) ?? '';
}

/// True for a room in a block we know, e.g. "SJT311A".
bool isKnownRoom(String venue) {
  final m = RegExp(r'^([A-Z]+)\d+[A-Z]?$').firstMatch(venue);
  return m != null && _knownBlocks.contains(m.group(1));
}

/// "ST422" or "SIT422" -> "SJT422": puts back one letter that text recognition
/// dropped from the block name, or read as its look-alike. Null unless exactly
/// one known block fits.
String? repairRoom(String venue) {
  final m = RegExp(r'^([A-Z]+)(\d+[A-Z]?)$').firstMatch(venue);
  if (m == null) return null;
  final name = m.group(1)!;
  bool fits(String block) {
    if (block.replaceAll('J', 'I') == name) return true;
    for (var i = 0; i < block.length; i++) {
      if (block.replaceRange(i, i + 1, '') == name) return true;
    }
    return false;
  }

  final blocks = _knownBlocks.where(fits).toList();
  return blocks.length == 1 ? '${blocks.single}${m.group(2)}' : null;
}

/// Google Maps search for the venue's block, e.g. "SJT VIT Vellore".
Uri mapsSearchUri(String venue) {
  final block = blockFromVenue(venue);
  final query = block.isEmpty ? 'VIT Vellore' : '$block VIT Vellore';
  // Uri encodes the query for us (space becomes '+').
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': query,
  });
}
