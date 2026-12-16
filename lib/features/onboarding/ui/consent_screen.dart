import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../ingestion/gallery/gallery_source.dart';
import '../../ingestion/ingestion_providers.dart';
import '../../ingestion/scan_controller.dart';
import '../../ingestion/scanner.dart';

/// Shown before the first scan: what we read, and that it never leaves
/// the phone.
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _busy = false;

  Future<void> _allow() async {
    setState(() => _busy = true);
    // Grab these before the awaits: a context/ref must not be used after the
    // widget may have been removed.
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      await ref.read(appKvProvider).setString(kvConsentVersion, '1');
      ref.invalidate(consentVersionProvider);
      final perm = await ref.read(gallerySourceProvider).requestPermission();
      ref.invalidate(galleryPermissionProvider);
      if (perm == GalleryPermission.denied) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              '$kAppName cannot see your photos yet. '
              'You can allow access from Home.',
            ),
          ),
        );
      } else {
        // Not awaited: the scan keeps running while Home shows its progress.
        ref.read(scanControllerProvider.notifier).startFull();
      }
    } catch (e, st) {
      debugPrint('Consent flow failed: $e\n$st');
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
      if (mounted) setState(() => _busy = false);
      return;
    }
    router.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget point(IconData icon, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Your photos')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    'Sort your class photos',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$kAppName files the photos and screenshots in your gallery '
                    'under the right subject, using your timetable.',
                  ),
                  const SizedBox(height: 16),
                  point(
                    Icons.visibility_outlined,
                    'Now it reads only each photo’s date, size and folder. '
                    'Later it will also read the text inside images.',
                  ),
                  point(
                    Icons.phone_android,
                    'Everything stays on your phone. Nothing is uploaded.',
                  ),
                  point(
                    Icons.photo_library_outlined,
                    'Your photos are never copied or moved. $kAppName only '
                    'remembers where each one belongs.',
                  ),
                  point(
                    Icons.delete_outline,
                    'You can wipe everything $kAppName stores at any time in '
                    'Settings.',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: _busy ? null : _allow,
                    child: const Text('Allow and scan'),
                  ),
                  TextButton(
                    onPressed: _busy ? null : () => context.go('/'),
                    child: const Text('Not now'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
