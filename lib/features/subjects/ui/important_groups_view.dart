import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../media/ui/asset_thumbnail.dart';
import '../domain/important_grouping.dart';

/// Header + thumbnail grid per doc type. Tapping opens the viewer, which
/// swipes through everything shown here. [sharedCounts] (asset id -> number
/// of subjects) adds a "Shared across N subjects" chip to General items.
class ImportantGroupsView extends StatelessWidget {
  const ImportantGroupsView({
    super.key,
    required this.groups,
    this.sharedCounts = const {},
  });
  final List<ImportantGroup> groups;
  final Map<String, int> sharedCounts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final order = [
      for (final g in groups)
        for (final m in g.items) m.assetId,
    ];
    return CustomScrollView(
      slivers: [
        for (final g in groups) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                g.title,
                style: g.docType == importantOrder.first
                    ? theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      )
                    : theme.textTheme.titleMedium,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 120,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: g.items.length,
              itemBuilder: (context, i) {
                final id = g.items[i].assetId;
                final shared = sharedCounts[id];
                return GestureDetector(
                  onTap: () => context.push('/photo/$id', extra: order),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AssetThumbnail(id),
                      if (shared != null && shared > 1)
                        Positioned(
                          left: 4,
                          right: 4,
                          bottom: 4,
                          child: Align(
                            alignment: Alignment.bottomLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Chip(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                label: Text(
                                  'Shared across $shared subjects',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}
