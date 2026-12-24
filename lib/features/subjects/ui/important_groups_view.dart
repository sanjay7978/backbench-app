import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/time/ist.dart';
import '../../media/ui/photo_tile.dart';
import '../domain/important_grouping.dart';
import '../../timetable/domain/labels.dart' show monthNames;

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
    final order = [
      for (final g in groups)
        for (final m in g.items) m.assetId,
    ];
    return CustomScrollView(
      slivers: [
        for (final g in groups) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            sliver: SliverToBoxAdapter(
              child: Text(
                g.title,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverGrid.builder(
              gridDelegate: photoGrid(context),
              itemCount: g.items.length,
              itemBuilder: (context, i) {
                final m = g.items[i];
                final shared = sharedCounts[m.assetId];
                return PhotoTile(
                  assetId: m.assetId,
                  caption: [
                    photoSourceLabel(m.source),
                    if (m.takenAt != null)
                      _shortDate(tz.TZDateTime.from(m.takenAt!, ist)),
                  ].join(', '),
                  onTap: () =>
                      context.push('/photo/${m.assetId}', extra: order),
                  badges: [
                    if (shared != null && shared > 1)
                      Positioned(
                        left: 6,
                        right: 6,
                        bottom: 6,
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: PhotoBadge('Shared across $shared subjects'),
                          ),
                        ),
                      ),
                  ],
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

/// "22 Dec".
String _shortDate(DateTime d) =>
    '${d.day} ${monthNames[d.month - 1].substring(0, 3)}';
