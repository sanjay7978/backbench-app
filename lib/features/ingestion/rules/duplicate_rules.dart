// R-E4 / R-E5: near-duplicate and cross-source duplicate grouping. Pure Dart.

import '../ingestion_config.dart';
import '../pipeline_config.dart';
import '../quality/image_quality.dart' show hamming;
import 'source_rules.dart';

/// What the duplicate rules need to know about one item.
class DupItem {
  const DupItem({
    required this.id,
    required this.source,
    this.takenAt,
    this.phash,
    this.blurScore,
    this.width,
    this.height,
    this.text,
  });
  final String id;
  final IngestSource source;
  final DateTime? takenAt;

  /// 16-hex-char dHash; items without one never match.
  final String? phash;
  final double? blurScore;
  final int? width, height;

  /// The OCR text. Null = not read yet: such an item is never a candidate.
  final String? text;
}

/// Upper-case alphanumeric tokens of length >= 2.
Set<String> dupTokens(String text) => {
  for (final m in RegExp(r'[A-Z0-9]{2,}').allMatches(text.toUpperCase()))
    m.group(0)!,
};

/// Token Jaccard of two texts (1 when both have no tokens).
double tokenJaccard(String a, String b) {
  final ta = dupTokens(a), tb = dupTokens(b);
  if (ta.isEmpty && tb.isEmpty) return 1;
  final inter = ta.intersection(tb).length;
  return inter / (ta.length + tb.length - inter);
}

/// S9: do two candidate pairs (already close by hash and time) really show the
/// same page? Texts decide; with no text on both sides only a near-identical
/// image counts; one text and one blank is never a copy.
bool sameContent(String a, String b, int hamming) {
  final shortA = a.trim().length < PipelineConfig.dupShortTextChars;
  final shortB = b.trim().length < PipelineConfig.dupShortTextChars;
  if (shortA && shortB) return hamming <= PipelineConfig.dupShortTextMaxHamming;
  if (shortA != shortB) return false;
  return tokenJaccard(a, b) >= PipelineConfig.dupMinTextJaccard;
}

/// One primary and the copies that point at it (`duplicate_of`).
class DuplicateGroup {
  const DuplicateGroup(this.primaryId, this.duplicateIds, this.rules);
  final String primaryId;
  final List<String> duplicateIds;

  /// Rule IDs that linked members: {'R-E4'}, {'R-E5'} or both.
  final Set<String> rules;

  @override
  String toString() => 'DuplicateGroup($primaryId <- $duplicateIds $rules)';
}

// camera and in_app photos are the same "original" family for R-E4.
String _group(IngestSource s) =>
    s == IngestSource.inApp ? IngestSource.camera.name : s.name;

bool _isCamera(IngestSource s) =>
    s == IngestSource.camera || s == IngestSource.inApp;

/// Groups duplicates (only groups of 2+ are returned).
///
/// * R-E4: Hamming <= 6 and taken within 10 minutes, same source group.
/// * R-E5: camera vs WhatsApp, Hamming <= 8, any time gap.
///
/// A candidate pair is a copy only if [sameContent] (text Jaccard, or the
/// image alone when both texts are short). Linking is transitive (A~B, B~C ->
/// one group). Primary: when a group holds a camera original and copies from
/// elsewhere, the camera original; then largest width x height, sharpest
/// (unknown blur counts as sharp), earliest taken; ties keep input order. O(n^2): call it per day or
/// per batch, not on a whole gallery at once.
List<DuplicateGroup> findDuplicates(List<DupItem> items) {
  final parent = List<int>.generate(items.length, (i) => i);
  int find(int i) {
    while (parent[i] != i) {
      parent[i] = parent[parent[i]];
      i = parent[i];
    }
    return i;
  }

  final rulesByPair = <(int, int), String>{};
  for (var i = 0; i < items.length; i++) {
    final a = items[i];
    final ha = a.phash;
    if (ha == null || a.text == null) continue;
    for (var j = i + 1; j < items.length; j++) {
      final b = items[j];
      final hb = b.phash;
      if (hb == null || b.text == null) continue;
      String? rule;
      if (_group(a.source) == _group(b.source)) {
        if (a.takenAt != null &&
            b.takenAt != null &&
            a.takenAt!.difference(b.takenAt!).abs() <=
                IngestionConfig.dupMaxGap &&
            hamming(ha, hb) <= IngestionConfig.dupMaxHamming) {
          rule = 'R-E4';
        }
      } else if ((_isCamera(a.source) && b.source == IngestSource.whatsapp) ||
          (_isCamera(b.source) && a.source == IngestSource.whatsapp)) {
        if (hamming(ha, hb) <= IngestionConfig.crossSourceMaxHamming) {
          rule = 'R-E5';
        }
      }
      if (rule != null && !sameContent(a.text!, b.text!, hamming(ha, hb))) {
        rule = null;
      }
      if (rule != null) {
        parent[find(j)] = find(i);
        rulesByPair[(i, j)] = rule;
      }
    }
  }

  final members = <int, List<int>>{};
  for (var i = 0; i < items.length; i++) {
    members.putIfAbsent(find(i), () => []).add(i);
  }
  final out = <DuplicateGroup>[];
  for (final idx in members.values) {
    if (idx.length < 2) continue;
    final set = idx.toSet();
    final cams = idx.where((i) => _isCamera(items[i].source)).toList();
    final hasCopy = idx.length > cams.length;
    final pool = cams.isNotEmpty && hasCopy ? cams : idx;
    // Keep order: camera original (the pool), then most pixels, then
    // sharpest, then earliest; ties keep input order.
    int pixels(int i) => (items[i].width ?? 0) * (items[i].height ?? 0);
    double sharp(int i) => items[i].blurScore ?? double.infinity;
    bool better(int i, int best) {
      if (pixels(i) != pixels(best)) return pixels(i) > pixels(best);
      if (sharp(i) != sharp(best)) return sharp(i) > sharp(best);
      final ti = items[i].takenAt, tb = items[best].takenAt;
      if (ti != null && tb != null) return ti.isBefore(tb);
      return ti != null && tb == null;
    }

    var primary = pool.first;
    for (final i in pool.skip(1)) {
      if (better(i, primary)) primary = i;
    }
    out.add(
      DuplicateGroup(
        items[primary].id,
        [
          for (final i in idx)
            if (i != primary) items[i].id,
        ],
        {
          for (final e in rulesByPair.entries)
            if (set.contains(e.key.$1)) e.value,
        },
      ),
    );
  }
  return out;
}
