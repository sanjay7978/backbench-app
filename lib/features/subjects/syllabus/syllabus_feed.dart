import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// One syllabus as published online (supabase/course_syllabi.sql).
class OnlineSyllabus {
  const OnlineSyllabus(this.courseCode, this.version, this.text);
  final String courseCode;
  final int version;
  final String text;
}

/// Where syllabi come from. An interface so tests can fake it.
abstract class SyllabusFeed {
  /// The published syllabi among [courseCodes]; courses without one are
  /// missing. Throws on network/HTTP errors.
  Future<List<OnlineSyllabus>> fetch(Set<String> courseCodes);
}

/// Reads the Supabase REST API with dart:io (no extra package). Only the
/// course codes are sent.
class SupabaseSyllabusFeed implements SyllabusFeed {
  SupabaseSyllabusFeed({required this.url, required this.anonKey});
  final String url, anonKey;
  static const _timeout = Duration(seconds: 15);

  @override
  Future<List<OnlineSyllabus>> fetch(Set<String> courseCodes) async {
    if (courseCodes.isEmpty) return const [];
    final uri = Uri.parse(
      '$url/rest/v1/course_syllabi'
      '?course_code=in.(${courseCodes.join(',')})'
      '&select=course_code,version,syllabus',
    );
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final req = await client.getUrl(uri);
      req.headers
        ..set('apikey', anonKey)
        ..set('Authorization', 'Bearer $anonKey');
      final res = await req.close().timeout(_timeout);
      final body = await res.transform(utf8.decoder).join().timeout(_timeout);
      if (res.statusCode != 200) {
        throw HttpException('HTTP ${res.statusCode}', uri: uri);
      }
      return parseSyllabusRows(body);
    } finally {
      client.close(force: true);
    }
  }
}

List<OnlineSyllabus> parseSyllabusRows(String body) => [
  for (final r in jsonDecode(body) as List)
    if (r case {
      'course_code': final String code,
      'version': final int version,
      'syllabus': final String text,
    })
      OnlineSyllabus(code, version, text),
];
