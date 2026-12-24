import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../../app/theme.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_icon.dart';
import '../../ingestion/ingestion_providers.dart';
import '../sync/calendar_sync_providers.dart';
import '../sync/calendar_sync_service.dart';

/// What the app downloaded last, and a button to check again.
class CalendarUpdatesScreen extends ConsumerStatefulWidget {
  const CalendarUpdatesScreen({super.key});

  @override
  ConsumerState<CalendarUpdatesScreen> createState() => _State();
}

class _Info {
  const _Info(this.applied, this.from, this.last, this.manual);
  final String? applied, from;
  final DateTime? last;
  final bool manual;
}

class _State extends ConsumerState<CalendarUpdatesScreen> {
  _Info? _info;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final kv = ref.read(appKvProvider);
    final info = _Info(
      await kv.getString(kvApplied),
      await kv.getString(kvAppliedFrom),
      await kv.getDateTime(kvSyncLast),
      await kv.getString(kvSource) == 'manual',
    );
    if (mounted) setState(() => _info = info);
  }

  Future<void> _check() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final r = await ref
        .read(calendarSyncServiceProvider)
        .syncIfDue(force: true);
    if (!mounted) return;
    setState(() => _busy = false);
    await _load();
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (r) {
          SyncResult.updated => 'Academic calendar updated',
          SyncResult.upToDate => 'Already up to date',
          SyncResult.noneAvailable =>
            'No calendar published for your semester yet',
          SyncResult.disabled =>
            'Calendar updates are not set up in this build',
          SyncResult.offline => 'No internet connection',
          SyncResult.error => 'Could not check for updates',
        }),
      ),
    );
  }

  String _fmt(DateTime t) {
    final l = t.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${l.year}-${two(l.month)}-${two(l.day)} ${two(l.hour)}:${two(l.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(calendarFeedProvider) != null;
    final i = _info;
    final applied = i?.applied;
    final at = applied?.lastIndexOf('@') ?? -1;
    final c = AppColors.of(context);
    final mute = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: c.mute);
    return Scaffold(
      appBar: const AppHeader(title: 'Academic calendar'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        children: [
          if (!enabled)
            const EmptyState(
              icon: AppIcons.calendar,
              color: Accents.coral,
              title: 'Not available',
              body: 'Calendar updates are not set up in this build',
            )
          else if (i != null) ...[
            Card(
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      applied == null || at < 0
                          ? 'No calendar yet'
                          : applied.substring(0, at),
                      style: headingStyle(22, color: c.ink),
                    ),
                    if (applied != null && at >= 0)
                      Text('Version ${applied.substring(at + 1)}', style: mute),
                    if (i.manual)
                      Text('Edited by you', style: mute)
                    else if (i.from != null)
                      Text('From ${i.from}, shared by $kAppName', style: mute),
                    Text(
                      'Last checked: '
                      '${i.last == null ? 'never' : _fmt(i.last!)}',
                      style: mute,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _busy ? null : _check,
              child: Text(_busy ? 'Checking…' : 'Check for updates'),
            ),
          ],
        ],
      ),
    );
  }
}
