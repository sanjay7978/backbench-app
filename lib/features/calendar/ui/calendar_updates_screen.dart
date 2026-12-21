import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    return Scaffold(
      appBar: AppBar(title: const Text('Academic calendar')),
      body: ListView(
        children: [
          if (!enabled)
            const ListTile(
              leading: Icon(Icons.cloud_off_outlined),
              title: Text('Calendar updates are not set up in this build'),
            )
          else if (i != null) ...[
            ListTile(
              title: const Text('Applied calendar'),
              subtitle: Text(
                applied == null || at < 0
                    ? 'None yet'
                    : '${applied.substring(0, at)} · version ${applied.substring(at + 1)}',
              ),
            ),
            ListTile(
              title: const Text('Source'),
              subtitle: Text(
                i.manual
                    ? 'Edited by you'
                    : i.from == null
                    ? 'None yet'
                    : 'From ${i.from}, shared by Backbench',
              ),
            ),
            ListTile(
              title: const Text('Last checked'),
              subtitle: Text(i.last == null ? 'Never' : _fmt(i.last!)),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: _busy ? null : _check,
                icon: const Icon(Icons.refresh),
                label: Text(_busy ? 'Checking…' : 'Check for updates'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
