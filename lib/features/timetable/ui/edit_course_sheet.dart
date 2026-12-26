import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_field.dart';
import '../../../app/widgets/app_sheet.dart';
import '../../../core/time/ist.dart' show formatMinutes;
import '../domain/labels.dart';
import '../domain/vit_slots.dart';
import '../parser/models.dart';
import '../parser/session_merge.dart';

/// Modal bottom sheet to fix a course, or to add one ([course] null). Returns
/// the course, or null if dismissed. [takenCodes] can't be added again.
Future<ParsedCourse?> showEditCourseSheet(
  BuildContext context, {
  ParsedCourse? course,
  Set<String> takenCodes = const {},
  VoidCallback? onDelete,
}) {
  return showAppSheet<ParsedCourse>(
    context,
    builder: (_) => _EditCourseForm(
      course: course,
      takenCodes: takenCodes,
      onDelete: onDelete,
    ),
  );
}

class _EditCourseForm extends StatefulWidget {
  const _EditCourseForm({
    required this.course,
    required this.takenCodes,
    required this.onDelete,
  });
  final VoidCallback? onDelete;
  final Set<String> takenCodes;
  final ParsedCourse? course;

  @override
  State<_EditCourseForm> createState() => _EditCourseFormState();
}

class _EditCourseFormState extends State<_EditCourseForm> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController();
  late final _title = TextEditingController(text: widget.course?.title);
  late final _venue = TextEditingController(text: widget.course?.venue);
  late final _faculty = TextEditingController(text: widget.course?.faculty);
  late final _slots = TextEditingController(
    text: widget.course?.slots.join('+'),
  );

  @override
  void dispose() {
    _code.dispose();
    _title.dispose();
    _venue.dispose();
    _faculty.dispose();
    _slots.dispose();
    super.dispose();
  }

  String? _checkCode(String? v) {
    final code = (v ?? '').trim().toUpperCase();
    if (!RegExp(r'^[A-Z]{4}\d{3}[A-Z]$').hasMatch(code)) {
      return 'Enter a course code like BCSE301L';
    }
    return widget.takenCodes.contains(code)
        ? '$code is already in your timetable'
        : null;
  }

  String? _checkSlots(String? v) {
    // Names that came with the import are accepted even if VIT's grid here
    // doesn't have them.
    final known = widget.course?.slots ?? const [];
    final bad = unknownSlots(parseSlots(v ?? ''))..removeWhere(known.contains);
    if (bad.isEmpty) return null;
    return bad.length == 1
        ? '${bad.single} is not a VIT slot'
        : '${bad.join(', ')} are not VIT slots';
  }

  /// The course as typed so far.
  ParsedCourse _typed() {
    final c = widget.course;
    String? orNull(TextEditingController t) =>
        t.text.trim().isEmpty ? null : t.text.trim();
    final code = c?.code ?? _code.text.trim().toUpperCase();
    final slots = parseSlots(_slots.text);
    final lab =
        slots.isNotEmpty && slots.every(isLabSlot) || code.endsWith('P');
    return ParsedCourse(
      code: code,
      title: _title.text.trim(),
      // The same words VTOP uses.
      type: c != null
          ? c.type
          : lab
          ? 'Lab Only'
          : code.contains('STS')
          ? 'Soft Skill'
          : 'Theory Only',
      classId: c?.classId,
      slots: slots,
      venue: orNull(_venue)?.toUpperCase(),
      faculty: orNull(_faculty),
      school: c?.school,
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_typed());
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final text = Theme.of(context).textTheme;
    return Form(
      key: _formKey,
      child: AppSheetBody(
        title: course == null ? 'Add course' : 'Edit course',
        children: [
          if (course != null)
            Text(course.code, style: text.bodySmall)
          else
            AppField(
              'Course code',
              child: TextFormField(
                key: const Key('course-code'),
                controller: _code,
                autofocus: true,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                decoration: const InputDecoration(hintText: 'BCSE301L'),
                validator: _checkCode,
              ),
            ),
          AppField(
            'Title',
            child: TextFormField(
              key: const Key('course-title'),
              controller: _title,
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
            ),
          ),
          AppField(
            'Slots',
            child: TextFormField(
              key: const Key('course-slots'),
              controller: _slots,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              decoration: const InputDecoration(hintText: 'F1+TF1'),
              validator: _checkSlots,
            ),
          ),
          // Shows at once which classes the slots stand for.
          ValueListenableBuilder(
            valueListenable: _slots,
            builder: (context, _, _) {
              final classes = mergeAdjacent(
                sessionsForSlots(_typed(), parseSlots(_slots.text)),
              );
              return AnimatedSize(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                alignment: Alignment.topCenter,
                child: classes.isEmpty
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final s in classes)
                              _TimePill(
                                '${weekdayShort(s.weekday)} '
                                '${formatMinutes(s.startMin)}',
                              ),
                          ],
                        ),
                      ),
              );
            },
          ),
          AppField(
            'Venue',
            child: TextFormField(
              key: const Key('course-venue'),
              controller: _venue,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
            ),
          ),
          AppField(
            'Faculty',
            child: TextFormField(
              controller: _faculty,
              textCapitalization: TextCapitalization.words,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 8,
            children: [
              if (widget.onDelete != null)
                Expanded(
                  child: OutlinedButton(
                    style: dangerOutlinedStyle(context),
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onDelete!(); // asks before deleting
                    },
                    child: const Text('Delete'),
                  ),
                ),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(course == null ? 'Add course' : 'Done'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimePill extends StatelessWidget {
  const _TimePill(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: Accents.mint,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelMedium!
          .copyWith(color: Accents.onMint),
    ),
  );
}
