// Publishes VIT's academic calendar for every Backbench user.
//
//   dart run tools/calendar/publish.dart [--pdf <file>] [--from-json <file>]
//                                        [--campus <name>] [--dry-run]
//
// Default input: the newest *.pdf in ~/Desktop/vit_calendar. The PDF is read
// with macOS text recognition (tools/calendar/ocr_pdf.swift), parsed, saved as
// an editable "<pdf name>.json" draft next to the PDF, checked, and (after you
// type "yes") uploaded to Supabase with the service-role key.
// Uses only dart:io, so it needs no extra packages.

import 'dart:convert';
import 'dart:io';

import 'package:backbench/features/calendar/domain/published_calendar.dart';
import 'package:backbench/features/calendar/parser/circular_parser.dart';

import 'publish_lib.dart';

Never fail(String message) {
  stderr.writeln('\nERROR: $message');
  exit(1);
}

Future<void> main(List<String> args) async {
  String? pdfArg, jsonArg, campusArg;
  var dryRun = false;
  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--pdf':
        pdfArg = args[++i];
      case '--from-json':
        jsonArg = args[++i];
      case '--campus':
        campusArg = args[++i];
      case '--dry-run':
        dryRun = true;
      default:
        fail('Unknown option ${args[i]}');
    }
  }

  // The repo root is two folders above this script (tools/calendar/).
  final repoRoot = File.fromUri(Platform.script).parent.parent.parent.path;
  final home = Platform.environment['HOME'] ?? '';

  PublishedCalendar calendar;
  var warnings = <String>[];
  if (jsonArg != null) {
    calendar = PublishedCalendar.fromJson(
      jsonDecode(File(jsonArg).readAsStringSync()) as Map<String, dynamic>,
    );
    stdout.writeln('Using edited draft: $jsonArg');
  } else {
    final pdf = pdfArg ?? _newestPdf('$home/Desktop/vit_calendar');
    stdout.writeln('Reading $pdf (text recognition takes about a minute)...');
    final ocr = await Process.run('swift', [
      'tools/calendar/ocr_pdf.swift',
      pdf,
    ], workingDirectory: repoRoot);
    if (ocr.exitCode != 0) fail('OCR failed:\n${ocr.stderr}');
    final pages = [
      for (final p in jsonDecode(ocr.stdout as String) as List)
        PdfPageText.fromJson(p as Map<String, dynamic>),
    ];
    final result = parseCircular(pages);
    warnings = result.warnings;
    final parsed = result.calendar;
    if (parsed == null) {
      fail('Could not understand the circular.\n${warnings.join('\n')}');
    }
    calendar = parsed;
    final draft = File(
      '${pdf.replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), '')}.json',
    );
    draft.writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(calendar.toJson()),
    );
    stdout.writeln('Draft saved: ${draft.path}');
    stdout.writeln('(Edit it and run again with --from-json to fix mistakes.)');
  }

  if (campusArg != null) {
    calendar = PublishedCalendar(
      schema: calendar.schema,
      campus: campusArg,
      semester: calendar.semester,
      version: calendar.version,
      source: calendar.source,
      start: calendar.start,
      end: calendar.end,
      events: calendar.events,
    );
  }

  stdout.writeln('\n${formatSummary(calendar, warnings)}');

  final errors = validatePublished(calendar);
  if (errors.isNotEmpty) {
    fail('Not publishing, fix these first:\n  - ${errors.join('\n  - ')}');
  }

  final url = _readConfig('$home/.backbench/supabase_url');
  final key = _readConfig('$home/.backbench/supabase_service_key');
  if (dryRun || url == null || key == null) {
    if (!dryRun) {
      stdout.writeln('''
Supabase is not set up on this Mac yet, so nothing was published.
Setup:
  1. Create a free project at supabase.com.
  2. Paste supabase/academic_calendars.sql into its SQL editor and run it.
  3. mkdir -p ~/.backbench
  4. Put the project URL (https://xxxx.supabase.co) in ~/.backbench/supabase_url
  5. Put the service_role key (Settings > API) in ~/.backbench/supabase_service_key
     Keep that key private: never commit it or put it in the app.
Then run this command again.''');
    } else {
      stdout.writeln('Dry run: nothing was published.');
    }
    return;
  }

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  try {
    final versionRes = await _send(
      client,
      'GET',
      versionUri(url, calendar.campus, calendar.semester),
      key,
    );
    if (versionRes.$1 != 200) {
      fail(
        'Could not look up the current version (HTTP ${versionRes.$1}): ${versionRes.$2}',
      );
    }
    final version = nextVersion(versionRes.$2);
    calendar = calendar.copyWith(version: version);

    stdout.write(
      'Publish "${calendar.semester}" (version $version) for every Backbench user? Type yes: ',
    );
    if (stdin.readLineSync()?.trim() != 'yes') {
      stdout.writeln('Cancelled. Nothing was published.');
      return;
    }

    final res = await _send(
      client,
      'POST',
      upsertUri(url),
      key,
      body: upsertBody(calendar),
      prefer: upsertPreferHeader,
    );
    if (res.$1 >= 200 && res.$1 < 300) {
      stdout.writeln('Published "${calendar.semester}" as version $version.');
    } else {
      fail('Upload failed (HTTP ${res.$1}): ${res.$2}');
    }
  } on SocketException catch (e) {
    fail('Network error: ${e.message}');
  } finally {
    client.close();
  }
}

/// Newest *.pdf (by modified time) in [dir].
String _newestPdf(String dir) {
  final d = Directory(dir);
  if (!d.existsSync()) fail('Folder not found: $dir (or pass --pdf <file>)');
  final pdfs =
      d
          .listSync()
          .whereType<File>()
          .where((f) => f.path.toLowerCase().endsWith('.pdf'))
          .toList()
        ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
  if (pdfs.isEmpty) fail('No PDF found in $dir');
  return pdfs.first.path;
}

/// Trimmed file contents, or null when missing/empty.
String? _readConfig(String path) {
  final f = File(path);
  if (!f.existsSync()) return null;
  final v = f.readAsStringSync().trim();
  return v.isEmpty ? null : v.replaceFirst(RegExp(r'/+$'), '');
}

Future<(int, String)> _send(
  HttpClient client,
  String method,
  Uri uri,
  String key, {
  String? body,
  String? prefer,
}) async {
  final req = await client.openUrl(method, uri);
  authHeaders(key).forEach(req.headers.set);
  if (prefer != null) req.headers.set('Prefer', prefer);
  if (body != null) {
    req.headers.contentType = ContentType.json;
    req.write(body);
  }
  final res = await req.close();
  return (res.statusCode, await res.transform(utf8.decoder).join());
}
