import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_loading.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/theme.dart';
import '../../../app/widgets/app_header.dart';
import '../domain/important_grouping.dart';
import '../subjects_providers.dart';
import 'important_groups_view.dart';

/// R-I2: items that belong to several subjects (exam schedule, timetable...).
class GeneralScreen extends ConsumerWidget {
  const GeneralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final general = ref.watch(generalItemsProvider);
    return Scaffold(
      appBar: const AppHeader(
        title: 'General',
        subtitle: 'Shared by several subjects',
      ),
      body: general.when(
        loading: () => const AppLoading(),
        error: (e, _) => const EmptyPage(
          EmptyState.error(
            title: 'Could not load this',
            body: 'Please reopen.',
          ),
        ),
        data: (list) => list.isEmpty
            ? const EmptyPage(
                EmptyState(
                  icon: AppIcons.image,
                  color: Accents.sky,
                  title: 'Nothing here',
                  body:
                      'Photos that mention several of your subjects, like an '
                      'exam schedule, show up here.',
                ),
              )
            : ImportantGroupsView(
                groups: importantGroups(const [], [
                  for (final g in list) g.item,
                ]),
                sharedCounts: {
                  for (final g in list) g.item.assetId: g.classIds.length,
                },
              ),
      ),
    );
  }
}
