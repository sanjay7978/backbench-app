import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'app/app.dart';

void main() {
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
  // ProviderScope holds all Riverpod state.
  runApp(const ProviderScope(child: App()));
}
