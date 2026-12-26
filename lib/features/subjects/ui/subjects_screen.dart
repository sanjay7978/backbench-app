import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/theme.dart';
import '../../timetable/data/timetable_providers.dart';
import '../subjects_providers.dart';
import 'subject_color.dart';

class SubjectsScreen extends ConsumerWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(subjectGroupsProvider);
    final counts = ref.watch(photoCountsProvider).value ?? const {};
    final general = ref.watch(generalItemsProvider).value ?? const [];
    final infos = ref.watch(classInfosProvider);
    final semester = ref.watch(
      activeTimetableProvider.select((t) => t.value?.semester.name),
    );

    // "BCSE301 · F1+TF1 · L51+L52"; the kinds when there are no slots.
    String detail(SubjectGroup g) {
      final slots = [
        for (final c in classesOf(g, infos))
          if (c.slots.isNotEmpty) c.slots.join('+'),
      ];
      if (slots.isNotEmpty) return [g.key, ...slots].join(' · ');
      final kinds = {
        for (final id in g.classIds) ?infos[id]?.kind.toLowerCase(),
      }.where((k) => k.isNotEmpty).toList()..sort((a, b) => b.compareTo(a));
      return kinds.isEmpty ? g.key : '${g.key} · ${kinds.join(' and ')}';
    }

    final folders = [
      if (general.isNotEmpty)
        _Folder(
          color: Colors.white, // in both modes, like the accents
          title: 'General',
          detail: 'Shared by several subjects',
          count: general.length,
          onTap: () => context.push('/general'),
        ),
      for (final g in groups)
        _Folder(
          color: ref.watch(subjectColorProvider(g.key)),
          title: g.title,
          detail: detail(g),
          count: g.classIds.fold(0, (sum, id) => sum + (counts[id] ?? 0)),
          onTap: () => context.push('/subjects/${g.key}'),
        ),
    ];
    final total = folders.fold(0, (sum, f) => sum + f.count);
    return Scaffold(
      appBar: AppHeader(
        title: 'Subjects',
        eyebrow: semester,
        large: true,
        actions: [
          RoundIconButton(
            tooltip: 'Search',
            icon: AppIcons.search,
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
      body: folders.isEmpty
          ? EmptyPage(
              EmptyState(
                icon: AppIcons.folder,
                color: Accents.yellow,
                title: 'No subjects yet',
                body: 'Import your VTOP timetable to create them.',
                action: FilledButton(
                  onPressed: () => context.push('/import'),
                  child: const Text('Import timetable'),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
              children: [
                Text(
                  '$total ${total == 1 ? 'photo' : 'photos'}, sorted on your '
                  'phone',
                  style: Theme.of(context).textTheme.bodyMedium!
                      .copyWith(color: AppColors.of(context).mute),
                ),
                const SizedBox(height: 14),
                _FolderStack(folders),
              ],
            ),
    );
  }
}

/// Folders that overlap: each one covers the bottom of the one before it.
class _FolderStack extends StatelessWidget {
  const _FolderStack(this.folders);
  final List<_Folder> folders;

  static const _tab = 18.0, _body = 126.0, _overlap = 34.0;

  @override
  Widget build(BuildContext context) {
    // Folders grow with the phone's text size, so titles are never covered.
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final body = _body * scale;
    final step = _tab + body - _overlap;
    return LayoutBuilder(
      builder: (context, box) {
        // Each tab sits 40 further right, starting over at the right edge.
        final places = math.max(1, (box.maxWidth - 36 - 120) ~/ 40 + 1);
        return SizedBox(
          height: step * (folders.length - 1) + _tab + 104 * scale,
          child: Stack(
            // The first folder's shadow may leave the box.
            clipBehavior: Clip.none,
            children: [
              for (final (i, f) in folders.indexed)
                Positioned(
                  top: step * i,
                  left: 0,
                  right: 0,
                  height: _tab + (i == folders.length - 1 ? 104 * scale : body),
                  child: _FolderView(f, tabLeft: 18 + 40.0 * (i % places)),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Folder {
  const _Folder({
    required this.color,
    required this.title,
    required this.detail,
    required this.count,
    required this.onTap,
  });
  final Color color;
  final String title, detail;
  final int count;
  final VoidCallback onTap;
}

class _FolderView extends StatelessWidget {
  const _FolderView(this.folder, {required this.tabLeft});
  final _Folder folder;
  final double tabLeft;

  @override
  Widget build(BuildContext context) => FolderCard(
    color: folder.color,
    tabWidth: 120,
    tabHeight: _FolderStack._tab,
    tabLeft: tabLeft,
    stacked: true,
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
    onTap: folder.onTap,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                folder.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: headingStyle(22, color: Accents.ink, height: 1.15),
              ),
              const SizedBox(height: 2),
              Text(
                folder.detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall!
                    .copyWith(color: Accents.ink, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        Text(
          '${folder.count}',
          semanticsLabel:
              '${folder.count} ${folder.count == 1 ? 'photo' : 'photos'}',
          style: headingStyle(34, color: Accents.ink, height: 1),
        ),
      ],
    ),
  );
}
