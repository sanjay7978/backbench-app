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
