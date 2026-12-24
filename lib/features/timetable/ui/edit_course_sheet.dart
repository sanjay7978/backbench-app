import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_field.dart';
import '../../../app/widgets/app_sheet.dart';
import '../parser/models.dart';

/// Modal bottom sheet to fix a course. Returns the edited course, or null if
/// dismissed.
Future<ParsedCourse?> showEditCourseSheet(
  BuildContext context,
  ParsedCourse course, {
  required VoidCallback onDelete,
}) {
  return showAppSheet<ParsedCourse>(
    context,
    builder: (_) => _EditCourseForm(course: course, onDelete: onDelete),
  );
}

class _EditCourseForm extends StatefulWidget {
  const _EditCourseForm({required this.course, required this.onDelete});
  final VoidCallback onDelete;
  final ParsedCourse course;

  @override
  State<_EditCourseForm> createState() => _EditCourseFormState();
}

class _EditCourseFormState extends State<_EditCourseForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.course.title);
  late final _venue = TextEditingController(text: widget.course.venue ?? '');
  late final _faculty = TextEditingController(
    text: widget.course.faculty ?? '',
  );
  late final _slots = TextEditingController(
    text: widget.course.slots.join(', '),
  );

  @override
  void dispose() {
    _title.dispose();
    _venue.dispose();
    _faculty.dispose();
    _slots.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final c = widget.course;
    String? orNull(TextEditingController t) =>
        t.text.trim().isEmpty ? null : t.text.trim();
    Navigator.of(context).pop(
      ParsedCourse(
        code: c.code,
        title: _title.text.trim(),
        type: c.type,
        classId: c.classId,
        slots: [
          for (final s in _slots.text.split(','))
            if (s.trim().isNotEmpty) s.trim().toUpperCase(),
        ],
        venue: orNull(_venue),
        faculty: orNull(_faculty),
        school: c.school,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AppSheetBody(
        title: 'Edit course',
        children: [
          Text(
            widget.course.code,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          AppField(
            'Title',
            child: TextFormField(
              controller: _title,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
            ),
          ),
          AppField('Venue', child: TextFormField(controller: _venue)),
          AppField('Faculty', child: TextFormField(controller: _faculty)),
          AppField(
            'Slots, separated by commas',
            child: TextFormField(
              controller: _slots,
              decoration: const InputDecoration(hintText: 'F1, TF1'),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: OutlinedButton(
                  style: dangerOutlinedStyle(context),
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onDelete(); // asks before deleting
                  },
                  child: const Text('Delete'),
                ),
              ),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
