// Host side of integration_test/eval_run_test.dart: writes the report the
// phone sends back to the file it names (build/eval/run.json).

import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    if (data == null) return;
    final out = File(data['out'] as String);
    out.parent.createSync(recursive: true);
    out.writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(data['run']),
    );
    stdout.writeln('eval: wrote ${out.path}');
  },
);
