import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../domain/published_calendar.dart';

/// Where published calendars come from. An interface so tests can fake it.
abstract class CalendarFeed {
  /// Newest calendars of the Vellore campus. Throws on network/HTTP errors.
  Future<List<PublishedCalendar>> fetch();
}

/// Reads the Supabase REST API with dart:io (no extra package).
class SupabaseCalendarFeed implements CalendarFeed {
  SupabaseCalendarFeed({required this.url, required this.anonKey});
  final String url, anonKey;

  @override
  Future<List<PublishedCalendar>> fetch() async {
    final uri = Uri.parse(
      '$url/rest/v1/academic_calendars?campus=eq.vellore'
      '&select=semester,version,start_date,end_date,data'
      '&order=start_date.desc&limit=5',
    );
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await client.getUrl(uri);
      req.headers
        ..set('apikey', anonKey)
        ..set('Authorization', 'Bearer $anonKey');
      final res = await req.close().timeout(const Duration(seconds: 10));
      final body = await res
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        throw HttpException('HTTP ${res.statusCode}', uri: uri);
      }
      return parseFeedRows(body);
    } finally {
      client.close(force: true);
    }
  }
}

/// Turns the REST response into calendars; rows this app version cannot read
/// (newer schema, broken data) are skipped, never fatal.
List<PublishedCalendar> parseFeedRows(String body) {
  final out = <PublishedCalendar>[];
  for (final row in jsonDecode(body) as List) {
    try {
      final r = row as Map<String, dynamic>;
      final cal = PublishedCalendar.fromJson(r['data'] as Map<String, dynamic>);
      if (cal.schema > 1) {
        debugPrint('Calendar "${cal.semester}" skipped: schema ${cal.schema}');
        continue;
      }
      // The table's version column is the source of truth.
      out.add(cal.copyWith(version: r['version'] as int?));
    } catch (e) {
      debugPrint('Calendar row skipped: $e');
    }
  }
  return out;
}
