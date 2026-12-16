// Raw strings (r'...') so backslashes reach the regex engine untouched.

final courseRe = RegExp(r'^([A-Z]{4}\d{3}[A-Z])\s*-\s*(.+)$');
final classIdRe = RegExp(r'^VL\d{10,}$');
final cellRe = RegExp(
  r'^([A-Z]+\d+)-([A-Z]{4}\d{3}[A-Z])-([A-Z]+)-([A-Z0-9]+)-(\w+)$',
);
final slotListRe = RegExp(r'^[A-Z]+\d+(\+[A-Z]+\d+)*$');
final semesterRe = RegExp(r'^(Fall|Winter|Summer)\b.*Semester\b.*\d{4}');
final dateOnlyRe = RegExp(r'^\d{2}-[A-Z][a-z]{2}-\d{4}$');
final venueRe = RegExp(r'^[A-Z0-9]+$');
final timeRe = RegExp(r'^(\d{1,2}):(\d{2})$');
