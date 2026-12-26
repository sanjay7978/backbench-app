import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../../app/theme.dart';
import '../../../app/widgets/app_field.dart';
import '../../../app/widgets/app_icon.dart';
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
        // Not awaited: the next screen shows the scan's progress.
        ref.read(scanControllerProvider.notifier).startFull();
        router.pushReplacement('/scanning'); // back leads Home
        return;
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
    final text = Theme.of(context).textTheme;
    final mute = AppColors.of(context).mute;
    Widget point(AppIcons icon, Color color, String title, String body) => Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            IconTile(icon, color),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text(body, style: text.bodySmall!.copyWith(height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 24, 18, 8),
                children: [
                  Text('Your photos', style: text.displayMedium),
                  const SizedBox(height: 10),
                  Text(
                    'Read this before $kAppName looks at your gallery.',
                    style: text.bodyMedium!.copyWith(color: mute, height: 1.45),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        textStyle: text.labelLarge!.copyWith(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      onPressed: () => context.push('/settings/privacy'),
                      child: const Text('Privacy policy'),
                    ),
                  ),
                  const SizedBox(height: 6),
                  point(
                    AppIcons.image,
                    Accents.yellow,
                    'What is read',
                    'Each photo’s date and folder, the text in it, and whether '
                        'it shows a board, a slide or people. With your '
                        'timetable, that is how photos get sorted.',
                  ),
                  point(
                    AppIcons.phone,
                    Accents.mint,
                    'Stays on your phone',
                    'Your photos and their text are never uploaded. Google’s '
                        'text reader may send usage statistics, but not your '
                        'photos.',
                  ),
                  point(
                    AppIcons.copy,
                    Accents.lilac,
                    'Nothing is copied',
                    'Your photos are never copied or moved. $kAppName only '
                        'remembers where each one belongs.',
                  ),
                  point(
                    AppIcons.trash,
                    Accents.coral,
                    'Wipe it any time',
                    'Settings has a button that deletes everything '
                        '$kAppName stored. Your gallery is not touched.',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  FilledButton(
                    onPressed: _busy ? null : _allow,
                    child: const Text('Allow and scan'),
                  ),
                  OutlinedButton(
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
