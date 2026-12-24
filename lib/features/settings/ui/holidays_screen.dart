import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_field.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../ingestion/scan_controller.dart';
import '../../timetable/data/timetable_providers.dart';
import '../data/settings_providers.dart';

const _mon = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _d(DateTime d) => '${d.day} ${_mon[d.month - 1]} ${d.year}';

/// "20 Dec 2026" or "20 Dec 2026 – 24 Dec 2026".
String formatRange(DateTime a, DateTime b) =>
    DateUtils.isSameDay(a, b) ? _d(a) : '${_d(a)} – ${_d(b)}';

/// R-D2.3 holidays and R-D2.7 personal leave: camera photos on these days are
/// not matched to classes.
class HolidaysScreen extends ConsumerWidget {
  const HolidaysScreen({super.key});

  Future<void> _add(
    BuildContext context,
    WidgetRef ref, {
    required bool leave,
  }) async {
    final semester = ref.read(activeTimetableProvider).value?.semester;
    if (semester == null) return;
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      helpText: leave ? 'When are you away?' : 'Holiday dates',
    );
    if (range == null || !context.mounted) return;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          leave ? 'Name this leave (optional)' : 'Name this holiday (optional)',
        ),
        content: AppField(
          'Name',
          top: 0,
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: leave ? 'e.g. Home visit' : 'e.g. Pongal',
            ),
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null) return; // cancelled
    final repo = ref.read(scheduleChangesRepositoryProvider);
    if (leave) {
      await repo.addLeave(semester.id, range.start, range.end, name: name);
    } else {
      await repo.addHoliday(semester.id, range.start, range.end, name: name);
    }
    await ref.read(scanControllerProvider.notifier).rescanSoon();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periods = ref.watch(holidaysAndLeaveProvider).value ?? const [];
    final mute = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: AppColors.of(context).mute, height: 1.45);
    final holidays = [
      for (final p in periods)
        if (p.kind == PeriodKind.holiday) p,
    ];
    final leave = [
      for (final p in periods)
        if (p.kind != PeriodKind.holiday) p,
    ];

    Widget section(
      String title,
      String addLabel,
      Color color,
      bool isLeave,
      List<Period> ps,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title),
        if (ps.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('None yet', style: mute),
          ),
        for (final p in ps)
          AppRow(
            stripe: color,
            padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
            title: p.name,
            subtitle: formatRange(p.startDate, p.endDate),
            trailing: IconButton(
              tooltip: 'Delete ${p.name}',
              icon: const AppIcon(AppIcons.trash),
              onPressed: () async {
                await ref
                    .read(scheduleChangesRepositoryProvider)
                    .deletePeriod(p.id);
                await ref.read(scanControllerProvider.notifier).rescanSoon();
              },
            ),
          ),
        FilledButton.icon(
          onPressed: () => _add(context, ref, leave: isLeave),
          icon: const AppIcon(AppIcons.plus),
          label: Text(addLabel),
        ),
      ],
    );

    return Scaffold(
      appBar: const AppHeader(title: 'Holidays and leave'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        children: [
          Text(
            'Camera photos taken on these days are not filed under a class.',
            style: mute,
          ),
          section('Holidays', 'Add holiday', Accents.lilac, false, holidays),
          section("I'm away", 'Add leave', Accents.sky, true, leave),
        ],
      ),
    );
  }
}
