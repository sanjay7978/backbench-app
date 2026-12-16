import 'package:material_ui/material_ui.dart';

import '../parser/models.dart';

/// Modal bottom sheet to fix a course. Returns the edited course, or null if
/// dismissed.
Future<ParsedCourse?> showEditCourseSheet(
  BuildContext context,
  ParsedCourse course,
) {
  return showModalBottomSheet<ParsedCourse>(
    context: context,
    // isScrollControlled lets the sheet grow above the keyboard.
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _EditCourseForm(course: course),
  );
}

class _EditCourseForm extends StatefulWidget {
  const _EditCourseForm({required this.course});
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
    return Padding(
      // viewInsets.bottom = keyboard height.
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.course.code,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _venue,
                decoration: const InputDecoration(labelText: 'Venue'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _faculty,
                decoration: const InputDecoration(labelText: 'Faculty'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _slots,
                decoration: const InputDecoration(
                  labelText: 'Slots (comma separated)',
                  hintText: 'F1, TF1',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _save, child: const Text('Done')),
            ],
          ),
        ),
      ),
    );
  }
}
