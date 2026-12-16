import 'dart:convert';

import '../../core/db/app_kv.dart';
import 'ingestion_config.dart';

/// app_kv key of the user's never-scan folder list (R-C6), a JSON list of
/// lower-case folder names. Absent = [IngestionConfig.defaultNeverScanFolders].
const kvNeverScanFolders = 'never_scan_folders';

Future<List<String>> readNeverScanFolders(AppKvStore kv) async {
  final raw = await kv.getString(kvNeverScanFolders);
  if (raw != null) {
    try {
      final v = jsonDecode(raw);
      if (v is List) return [for (final e in v) e.toString().toLowerCase()];
    } catch (_) {
      // Corrupt value: fall back to the defaults below.
    }
  }
  return IngestionConfig.defaultNeverScanFolders;
}

Future<void> writeNeverScanFolders(AppKvStore kv, Iterable<String> names) =>
    kv.setString(
      kvNeverScanFolders,
      jsonEncode({for (final n in names) n.trim().toLowerCase()}.toList()),
    );
