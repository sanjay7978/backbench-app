import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_loading.dart';
import '../../../app/theme.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_field.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_icon.dart';
import '../../ingestion/ingestion_config.dart';
import '../../ingestion/ingestion_providers.dart';
import '../../ingestion/never_scan.dart';
import '../../ingestion/scan_controller.dart';
import '../data/settings_providers.dart';

/// R-C6: folders whose photos are never looked at.
class FoldersScreen extends ConsumerWidget {
  const FoldersScreen({super.key});

  Future<void> _save(WidgetRef ref, Iterable<String> names) async {
    await writeNeverScanFolders(ref.read(appKvProvider), names);
    ref.invalidate(neverScanFoldersProvider);
    // The list is part of the scan fingerprint: this re-sorts old photos.
    await ref.read(scanControllerProvider.notifier).rescanSoon();
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    List<String> now,
  ) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Skip a folder'),
        content: AppField(
          'Folder name',
          top: 0,
          child: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'e.g. Memes'),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    final clean = name?.trim().toLowerCase() ?? '';
    if (clean.isEmpty || now.contains(clean)) return;
    await _save(ref, [...now, clean]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skipped = ref.watch(neverScanFoldersProvider).value;
    final found = ref.watch(galleryFoldersProvider).value ?? const {};
    final mute = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: AppColors.of(context).mute, height: 1.45);
    if (skipped == null) {
      return Scaffold(
        appBar: const AppHeader(title: 'Folders to skip'),
        body: const AppLoading(),
      );
    }
    // Names (e.g. "memes") and paths (end in "/", e.g. "dcim/camera/").
    final custom = [
      for (final n in skipped)
        if (n != IngestionConfig.neverScanHidden) n,
    ];
    final hidden = skipped.contains(IngestionConfig.neverScanHidden);
    final foundNames = found.keys.toList()..sort();

    return Scaffold(
      appBar: const AppHeader(title: 'Folders to skip'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        children: [
          Text(
            'Photos in these folders are never scanned or sorted. Switch a '
            'folder on to skip it.',
            style: mute,
          ),
          const SizedBox(height: 14),
          _SwitchCard([
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hidden folders'),
              subtitle: const Text('Folders whose name starts with a dot'),
              value: hidden,
              onChanged: (v) => _save(ref, [
                ...custom,
                if (v) IngestionConfig.neverScanHidden,
              ]),
            ),
          ]),
          const SectionTitle('Skipped'),
          if (custom.isEmpty) Text('No folders skipped', style: mute),
          for (final n in custom)
            AppRow(
              icon: AppIcons.folder,
              padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
              title: n,
              trailing: IconButton(
                tooltip: 'Stop skipping $n',
                icon: const AppIcon(AppIcons.close),
                onPressed: () => _save(ref, [
                  for (final x in skipped)
                    if (x != n) x,
                ]),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _add(context, ref, skipped),
            icon: const AppIcon(AppIcons.plus),
            label: const Text('Add folder'),
          ),
          const SectionTitle('Gallery folders'),
          if (foundNames.isEmpty)
            Text('Nothing scanned yet', style: mute)
          else
            _SwitchCard([
              for (final n in foundNames)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(n),
                  subtitle: Text(
                    '${found[n]} photo${found[n] == 1 ? '' : 's'}, '
                    '${custom.contains(n) ? 'skipped' : 'scanned'}',
                  ),
                  value: custom.contains(n),
                  onChanged: (v) => _save(ref, [
                    for (final x in skipped)
                      if (x != n) x,
                    if (v) n,
                  ]),
                ),
            ]),
        ],
      ),
    );
  }
}

/// Switch rows together in one card.
class _SwitchCard extends StatelessWidget {
  const _SwitchCard(this.rows);
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(children: rows),
    ),
  );
}
