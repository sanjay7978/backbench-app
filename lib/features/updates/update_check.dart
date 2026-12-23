// "Is there a newer Backbench?" The app is shared as an APK on GitHub, so no
// store tells people about updates.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../core/db/app_kv.dart';

const _repo = 'https://github.com/sanjay7978/backbench-app';

/// Always the newest APK; opened in the browser, which downloads it.
final updateDownloadUri = Uri.parse(
  '$_repo/releases/latest/download/Backbench.apk',
);

/// Where the newest version number comes from. An interface for tests.
abstract class ReleaseFeed {
  /// Newest published version ("0.9.3"), or null when the answer makes no
  /// sense. Throws on network errors.
  Future<String?> latestVersion();
}

/// GitHub answers `/releases/latest` with a redirect to `/releases/tag/v0.9.3`.
/// Reading that needs no key and has no hourly limit, unlike GitHub's API,
/// which a whole campus Wi-Fi would share. Nothing about the user is sent.
class GitHubReleaseFeed implements ReleaseFeed {
  static const _timeout = Duration(seconds: 10);

  @override
  Future<String?> latestVersion() async {
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final req = await client.headUrl(Uri.parse('$_repo/releases/latest'));
      req.followRedirects = false;
      final res = await req.close().timeout(_timeout);
      return versionFromTagUrl(res.headers.value('location'));
    } finally {
      client.close(force: true);
    }
  }
}

/// "https://github.com/x/y/releases/tag/v0.9.3" -> "0.9.3".
String? versionFromTagUrl(String? url) =>
    RegExp(r'/releases/tag/v(\d+\.\d+\.\d+)$').firstMatch(url ?? '')?.group(1);

/// Is version [a] newer than [b]? Compares numbers, so 0.10.0 > 0.9.9.
bool isNewerVersion(String a, String b) {
  List<int> parts(String v) => [
    for (final p in v.split('.')) int.tryParse(p) ?? 0,
  ];
  final x = parts(a), y = parts(b);
  for (var i = 0; i < 3; i++) {
    final p = i < x.length ? x[i] : 0, q = i < y.length ? y[i] : 0;
    if (p != q) return p > q;
  }
  return false;
}

/// AppKv keys.
const kvUpdateLast = 'update_check_last';
const kvUpdateLatest = 'update_latest';
const kvUpdateHidden = 'update_hidden'; // version the user said "Later" to

/// Looks for a newer version, at most once a day.
class UpdateChecker {
  UpdateChecker({
    required this.feed,
    required this.kv,
    required this.installed,
    required this.now,
  });

  /// Null in debug builds: no network calls and no notice.
  final ReleaseFeed? feed;
  final AppKvStore kv;
  final String installed;
  final DateTime Function() now;

  /// The newer version, or null. Between checks (and offline) the last known
  /// answer is used. [force] checks now and throws when that fails.
  Future<String?> newerVersion({bool force = false}) async {
    final feed = this.feed;
    if (feed == null) return null;
    final last = await kv.getDateTime(kvUpdateLast);
    final age = last == null ? null : now().toUtc().difference(last);
    // A negative age means the clock was moved back: check again.
    final fresh = age != null && !age.isNegative && age.inHours < 24;
    if (force || !fresh) {
      try {
        final latest = await feed.latestVersion();
        if (latest == null) throw const FormatException('no version found');
        await kv.setString(kvUpdateLatest, latest);
        await kv.setDateTime(kvUpdateLast, now());
      } catch (e) {
        debugPrint('Update check failed: $e');
        if (force) rethrow;
      }
    }
    final latest = await kv.getString(kvUpdateLatest);
    return latest != null && isNewerVersion(latest, installed) ? latest : null;
  }

  /// "Later": no Home card for this version; the next version shows again.
  Future<void> hide(String version) => kv.setString(kvUpdateHidden, version);

  Future<bool> isHidden(String version) async =>
      await kv.getString(kvUpdateHidden) == version;
}
