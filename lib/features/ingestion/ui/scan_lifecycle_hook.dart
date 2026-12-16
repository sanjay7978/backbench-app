import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ingestion_providers.dart';
import '../scan_controller.dart';

/// Starts an incremental scan when the app opens and each time it returns to
/// the foreground. Wraps the whole app (see App's `builder`).
class ScanLifecycleHook extends ConsumerStatefulWidget {
  const ScanLifecycleHook({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<ScanLifecycleHook> createState() => _ScanLifecycleHookState();
}

class _ScanLifecycleHookState extends ConsumerState<ScanLifecycleHook> {
  // AppLifecycleListener reports foreground/background changes.
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onResume: _scan);
    // Wait for the first frame so providers are ready.
    WidgetsBinding.instance.addPostFrameCallback((_) => _scan());
  }

  void _scan() {
    if (!mounted) return;
    // The user may have changed permission in system settings.
    ref.invalidate(galleryPermissionProvider);
    ref.read(scanControllerProvider.notifier).startIncremental();
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
