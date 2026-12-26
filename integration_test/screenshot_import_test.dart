// Reads real VTOP screenshots with the app's own reader, on a device.
//
// The pictures are private and stay on the developer's Mac: push them first
// as tt_*.webp / tt_*.png into the app's external files folder, then
//   flutter drive -d <device> --keep-app-running \
//     --driver=test_driver/eval_driver.dart \
//     --target=integration_test/screenshot_import_test.dart \
//     --dart-define=COURSES=14 --dart-define=WITH_CLASSES=11 \
//     --dart-define=SESSIONS=29
// Without the counts it only reports. What was read lands in build/screenshots/result.json.
import 'dart:io';

import 'package:backbench/features/timetable/data/screenshot_reader.dart';
import 'package:backbench/features/timetable/parser/screenshot_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const _courses = int.fromEnvironment('COURSES');
const _withClasses = int.fromEnvironment('WITH_CLASSES');
const _sessions = int.fromEnvironment('SESSIONS');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('real VTOP screenshots', (tester) async {
    await tester.runAsync(() async {
      final dir = await getExternalStorageDirectory();
      final files = [
        for (final f in dir!.listSync().whereType<File>())
          if (p.basename(f.path).startsWith('tt_')) f.path,
      ]..sort();
      expect(files, isNotEmpty, reason: 'push the screenshots first');
      final reader = MlKitScreenshotReader();
      final readings = <List<OcrWord>>[];
      final ms = <int>[];
      for (final f in files) {
        final sw = Stopwatch()..start();
        readings.addAll(await reader.read(f));
        ms.add(sw.elapsedMilliseconds);
      }
      final sw = Stopwatch()..start();
      final r = parseVtopScreenshots(readings);
      binding.reportData = {
        'out': 'build/screenshots/result.json',
        'run': {
          'read_ms': ms,
          'parse_ms': sw.elapsedMilliseconds,
          'result': r.toJson(),
          'readings': [
            for (final words in readings)
              [
                for (final w in words)
                  [w.text, w.left, w.top, w.right, w.bottom],
              ],
          ],
        },
      };
      if (_courses == 0) return; // only report what was read
      expect(r.courses, hasLength(_courses));
      expect(
        r.courses.where((c) => c.slots.isNotEmpty),
        hasLength(_withClasses),
      );
      expect(r.sessions, hasLength(_sessions));
    });
  }, timeout: Timeout.none);
}
