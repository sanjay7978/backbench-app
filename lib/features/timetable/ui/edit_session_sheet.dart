import 'package:material_ui/material_ui.dart';

import '../../../core/time/ist.dart';
import '../domain/labels.dart';
import '../parser/models.dart';

/// What the session sheet gives back: a saved session, or a delete request.
class SessionSheetResult {
  const SessionSheetResult.save(ParsedSession this.session) : delete = false;
  const SessionSheetResult.delete() : session = null, delete = true;
  final ParsedSession? session;
  final bool delete;
}

/// Bottom sheet to add ([session] null) or edit one class.
Future<SessionSheetResult?> showEditSessionSheet(
  BuildContext context, {
  ParsedSession? session,
  required List<ParsedCourse> courses,
  int initialWeekday = 1,
}) {
  return showModalBottomSheet<SessionSheetResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _EditSessionForm(
      session: session,
      courses: courses,
      initialWeekday: initialWeekday,
    ),
  );
}

class _EditSessionForm extends StatefulWidget {
  const _EditSessionForm({
    required this.session,
    required this.courses,
    required this.initialWeekday,
  });
  final ParsedSession? session;
  final List<ParsedCourse> courses;
  final int initialWeekday;

  @override
  State<_EditSessionForm> createState() => _EditSessionFormState();
}

class _EditSessionFormState extends State<_EditSessionForm> {
  late int _weekday = widget.session?.weekday ?? widget.initialWeekday;
  late int _start = widget.session?.startMin ?? 8 * 60;
  late int _end = widget.session?.endMin ?? 8 * 60 + 50;
  late String _code = widget.session?.courseCode ?? widget.courses.first.code;
  late final _venue = TextEditingController(
    text: widget.session?.venue ?? widget.courses.first.venue ?? '',
  );
  String? _error;

  @override
  void dispose() {
    _venue.dispose();
    super.dispose();
  }

  ParsedCourse get _course => widget.courses.firstWhere((c) => c.code == _code);

  Future<void> _pickTime({required bool start}) async {
    final current = start ? _start : _end;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (t == null) return;
    setState(() {
      final m = t.hour * 60 + t.minute;
      if (start) {
        _start = m;
      } else {
        _end = m;
      }
      _error = null;
    });
  }

  /// Rough kind from the course type, used only for brand-new sessions.
  String _kindFor(ParsedCourse c) {
    final t = (c.type ?? '').toLowerCase();
    if (t.contains('lab')) return 'LO';
    if (t.contains('soft')) return 'SS';
    return 'TH';
  }

  void _save() {
    if (_end <= _start) {
      setState(() => _error = 'End time must be after the start time');
      return;
    }
    final old = widget.session;
    final c = _course;
    Navigator.of(context).pop(
      SessionSheetResult.save(
        ParsedSession(
          weekday: _weekday,
          startMin: _start,
          endMin: _end,
          slot: old?.slot ?? '',
          courseCode: _code,
          kind: old?.kind ?? _kindFor(c),
          venue: _venue.text.trim(),
          classId: c.classId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.session == null ? 'Add class' : 'Edit class',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _weekday,
              decoration: const InputDecoration(labelText: 'Day'),
              items: [
                for (var d = 1; d <= 7; d++)
                  DropdownMenuItem(value: d, child: Text(weekdayName(d))),
              ],
              onChanged: (v) => setState(() => _weekday = v ?? _weekday),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickTime(start: true),
                    child: Text('Start ${formatMinutes(_start)}'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickTime(start: false),
                    child: Text('End ${formatMinutes(_end)}'),
                  ),
                ),
              ],
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _code,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Course'),
              items: [
                for (final c in widget.courses)
                  DropdownMenuItem(
                    value: c.code,
                    child: Text(
                      '${c.code} · ${c.title}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() {
                _code = v ?? _code;
                // Convenience: prefill the venue if it is still empty.
                if (_venue.text.trim().isEmpty) {
                  _venue.text = _course.venue ?? '';
                }
              }),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _venue,
              decoration: const InputDecoration(labelText: 'Venue'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (widget.session != null)
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context)
                            .pop(const SessionSheetResult.delete()),
                    child: Text(
                      'Delete',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const Spacer(),
                FilledButton(onPressed: _save, child: const Text('Done')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
