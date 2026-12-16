import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Folder name, e.g. Memes',
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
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
    final theme = Theme.of(context);
    if (skipped == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Folders to skip')),
        body: const Center(child: CircularProgressIndicator()),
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
      appBar: AppBar(title: const Text('Folders to skip')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context, ref, skipped),
        icon: const Icon(Icons.add),
        label: const Text('Add folder'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text('Photos in these folders are never scanned or sorted.'),
          ),
          SwitchListTile(
            title: const Text('Hidden folders'),
            subtitle: const Text('Folders whose name starts with a dot'),
            value: hidden,
            onChanged: (v) =>
                _save(ref, [...custom, if (v) IngestionConfig.neverScanHidden]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Skipped', style: theme.textTheme.titleSmall),
          ),
          if (custom.isEmpty) const ListTile(title: Text('No folders skipped')),
          for (final n in custom)
            ListTile(
              title: Text(n),
              trailing: IconButton(
                tooltip: 'Stop skipping $n',
                icon: const Icon(Icons.close),
                onPressed: () => _save(ref, [
                  for (final x in skipped)
                    if (x != n) x,
                ]),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              'Folders found in your gallery',
              style: theme.textTheme.titleSmall,
            ),
          ),
          if (foundNames.isEmpty)
            const ListTile(title: Text('Nothing scanned yet')),
          for (final n in foundNames)
            SwitchListTile(
              title: Text(n),
              subtitle: Text('${found[n]} photo${found[n] == 1 ? '' : 's'}'),
              value: custom.contains(n),
              onChanged: (v) => _save(ref, [
                for (final x in skipped)
                  if (x != n) x,
                if (v) n,
              ]),
            ),
        ],
      ),
    );
  }
}
