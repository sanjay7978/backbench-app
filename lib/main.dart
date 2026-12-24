import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'app/app.dart';
import 'app/theme_mode.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Shows the TinyCLIP (MIT) and font (OFL) licences on the app's licence page.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'TinyCLIP scene model',
    ], await rootBundle.loadString('assets/models/LICENSE-TinyCLIP.txt'));
    yield LicenseEntryWithLineBreaks([
      'Bricolage Grotesque font',
    ], await rootBundle.loadString('assets/fonts/OFL-BricolageGrotesque.txt'));
    yield LicenseEntryWithLineBreaks([
      'Figtree font',
    ], await rootBundle.loadString('assets/fonts/OFL-Figtree.txt'));
  });
  tzdata.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
  // Holds all Riverpod state. Made here rather than by a ProviderScope so the
  // light/dark choice can be read before the first frame: otherwise the app
  // would flash in the phone's mode first.
  final container = ProviderContainer();
  try {
    await container
        .read(themeModeProvider.future)
        .timeout(const Duration(seconds: 1));
  } catch (e, st) {
    debugPrint('Could not read the appearance setting yet: $e\n$st');
  }
  runApp(UncontrolledProviderScope(container: container, child: const App()));
}
