import 'package:backbench/features/ingestion/content/content_analyzer.dart';

/// Test analyser: returns canned results by file path (/fake/ID.jpg),
/// throws for paths in [failing].
class FakeContentAnalyzer implements ContentAnalyzer {
  final Map<String, ContentResult> results = {};
  final Set<String> failing = {};
  final List<String> calls = [];
  bool disposed = false;

  ContentResult fallback = const ContentResult(ocrText: '', faceRatio: null);

  @override
  Future<ContentResult> analyze(String filePath, {bool runBoard = true}) async {
    calls.add(filePath);
    if (failing.contains(filePath)) throw StateError('cannot decode');
    return results[filePath] ?? fallback;
  }

  @override
  Future<void> dispose() async => disposed = true;
}
