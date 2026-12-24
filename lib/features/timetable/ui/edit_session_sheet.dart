import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_field.dart';
import '../../../app/widgets/app_sheet.dart';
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
  return showAppSheet<SessionSheetResult>(
    context,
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
    return AppSheetBody(
      title: widget.session == null ? 'Add class' : 'Edit class',
      children: [
        const SizedBox(height: 14),
        AppChoicePills<int>(
          options: {for (var d = 1; d <= 7; d++) d: weekdayShort(d)},
          selected: _weekday,
          onChanged: (d) => setState(() => _weekday = d),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(
              child: AppField(
                'Starts',
                child: AppPickerField(
                  value: formatMinutes(_start),
                  onTap: () => _pickTime(start: true),
                ),
              ),
            ),
            Expanded(
              child: AppField(
                'Ends',
                child: AppPickerField(
                  value: formatMinutes(_end),
                  onTap: () => _pickTime(start: false),
                ),
              ),
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _error!,
              style: Theme.of(context).textTheme.labelMedium!
                  .copyWith(color: AppColors.of(context).bad),
            ),
          ),
        AppField(
          'Course',
          child: DropdownButtonFormField<String>(
            initialValue: _code,
            isExpanded: true,
            dropdownColor: AppColors.of(context).card,
            borderRadius: BorderRadius.circular(18),
            style: Theme.of(context).textTheme.bodyLarge,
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
        ),
        AppField('Venue', child: TextField(controller: _venue)),
        const SizedBox(height: 16),
        Row(
          spacing: 8,
          children: [
            if (widget.session != null)
              Expanded(
                child: OutlinedButton(
                  style: dangerOutlinedStyle(context),
                  onPressed: () =>
                      Navigator.of(context)
                          .pop(const SessionSheetResult.delete()),
                  child: const Text('Delete'),
                ),
              ),
            Expanded(
              flex: 2,
              child: FilledButton(onPressed: _save, child: const Text('Done')),
            ),
          ],
        ),
      ],
    );
  }
}
