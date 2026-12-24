import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_field.dart';
import '../../../app/widgets/app_sheet.dart';
import '../../../core/db/enums.dart';
import '../../../core/time/ist.dart';
import '../../ingestion/ingestion_providers.dart' show appKvProvider;
import '../../settings/data/settings_providers.dart';
import '../../subjects/subjects_providers.dart';
import '../../timetable/ui/timetable_view_providers.dart';
import '../data/deadlines_repository.dart';
import '../deadlines_providers.dart';
import '../domain/deadline_labels.dart';
import '../domain/nl_deadline_parser.dart';
import '../domain/reminder_plan.dart';
import '../reminders/background_hint.dart';
import '../reminders/reminder_service.dart';

const kBackgroundHintPromptedKey = 'background_hint_prompted';

/// Opens the quick-add sheet. Returns the saved deadline's id, or null when
/// the sheet was dismissed.
///
/// [courseCode] is a course key ("BCSE301") or a course code ("BCSE301L") the
/// deadline belongs to by default. [initial] + [editId] edit an existing
/// deadline; [initial] alone prefills a new one (suggestion "Edit").
Future<int?> showQuickAddSheet(
  BuildContext context,
  WidgetRef ref, {
  String? courseCode,
  DeadlineDraft? initial,
  int? editId,
}) async {
  // Load the reminder setting first so the sheet can build synchronously.
  final settings = await loadReminderSettings(ref.read(appKvProvider));
  if (!context.mounted) return null;
  return showAppSheet<int>(
    context,
    builder: (_) => QuickAddSheet(
      courseCode: courseCode,
      initial: initial,
      editId: editId,
      reminderSettings: settings,
    ),
  );
}

class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({
    super.key,
    this.courseCode,
    this.initial,
    this.editId,
    this.reminderSettings = const ReminderSettings(),
  });
  final String? courseCode;
  final DeadlineDraft? initial;
  final int? editId;
  final ReminderSettings reminderSettings;

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  late final TextEditingController _text;

  // Values the user picked by tapping a chip (or that came from `initial`).
  // They win over what the parser read from the text.
  DeadlineKind? _kindOv;
  DateTime? _dateOv;
  bool _timeTouched = false;
  int? _timeOv; // null while _timeTouched = "all day"
  bool _subjectTouched = false;
  String? _pickedKey; // course key chosen in the picker; null = no subject

  late bool _remind;
  bool _calendar = false;
  bool _saving = false;
  // While true the title/note are the initial draft's (the text field only
  // shows the title); typing hands control back to the parser.
  late bool _useInitialText;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _text = TextEditingController(text: i?.title ?? '')
      ..addListener(() {
        _useInitialText = false;
        setState(() {});
      });
    _useInitialText = i != null;
    if (i != null) {
      _kindOv = i.kind;
      _dateOv = DateTime(i.dueAt.year, i.dueAt.month, i.dueAt.day);
      _timeTouched = true;
      _timeOv = i.allDay ? null : i.dueAt.hour * 60 + i.dueAt.minute;
    }
    _remind = widget.editId == null
        ? widget.reminderSettings.enabled
        : (i?.reminders.isNotEmpty ?? false);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  // ---- derived values ----------------------------------------------------

  SubjectGroup? _groupFor(String? codeOrKey) {
    if (codeOrKey == null) return null;
    final u = codeOrKey.toUpperCase();
    return ref
        .read(subjectGroupsProvider)
        .where((g) => g.key.toUpperCase() == u || g.courseCodes.contains(u))
        .firstOrNull;
  }

  ParsedDeadline _parse() {
    final infos = ref.watch(classInfosProvider);
    final group = _groupFor(widget.courseCode);
    return parseQuickAdd(
      _text.text,
      now: nowIst(clock: ref.watch(clockProvider)),
      classSlots: ref.watch(classSlotsProvider),
      examDates: ref.watch(examDatesProvider),
      classIdContext: group?.classIds.where(infos.containsKey).firstOrNull,
    );
  }

  /// The course key shown on the subject chip, or null for "no subject".
  String? _subjectKey(ParsedDeadline p) {
    if (_subjectTouched) return _pickedKey;
    final i = widget.initial;
    final infos = ref.read(classInfosProvider);
    if (i?.classId != null) return infos[i!.classId]?.groupKey;
    final given = _groupFor(widget.courseCode);
    if (given != null) return given.key;
    final inferred = p.inferredClassId;
    if (inferred == null) return null;
    return infos[inferred]?.groupKey ?? _groupFor(inferred)?.key;
  }

  String? _classId(String? key, DeadlineKind kind) {
    final i = widget.initial;
    // An untouched edit keeps its exact class (theory or lab).
    if (!_subjectTouched && i?.classId != null) return i!.classId;
    if (key == null) return null;
    final group = ref
        .read(subjectGroupsProvider)
        .where((g) => g.key == key)
        .firstOrNull;
    if (group == null) return null;
    final infos = ref.read(classInfosProvider);
    final known = group.classIds.where(infos.containsKey);
    return pickClassId(known, kind, {
      for (final id in known) id: infos[id]!.kind,
    });
  }

  // ---- pickers -----------------------------------------------------------

  /// Dialog with one row per choice; null if dismissed.
  Future<T?> _choose<T>(String title, List<(T, String)> choices) =>
      showDialog<T>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text(title),
          contentPadding: const EdgeInsets.fromLTRB(0, 8, 0, 14),
          children: [
            for (final (value, label) in choices)
              SimpleDialogOption(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                onPressed: () => Navigator.pop(ctx, value),
                child: Text(label, style: Theme.of(ctx).textTheme.titleSmall),
              ),
          ],
        ),
      );

  Future<void> _pickKind() async {
    final k = await _choose('Type', [
      for (final k in DeadlineKind.values) (k, deadlineKindLabel(k)),
    ]);
    if (k != null) setState(() => _kindOv = k);
  }

  Future<void> _pickDate(DateTime? current) async {
    final now = nowIst(clock: ref.read(clockProvider));
    final today = DateTime(now.year, now.month, now.day);
    final d = await showDatePicker(
      context: context,
      initialDate: current ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 3),
    );
    if (d != null) setState(() => _dateOv = DateTime(d.year, d.month, d.day));
  }

  Future<void> _pickTime(int? current) async {
    // showTimePicker cannot return "nothing", so "All day" is its own option.
    final choice = await _choose('Time', [
      ('pick', 'Pick a time'),
      ('clear', 'All day (no time)'),
    ]);
    if (choice == 'clear') {
      setState(() {
        _timeTouched = true;
        _timeOv = null;
      });
    } else if (choice == 'pick' && mounted) {
      final c = current ?? 9 * 60;
      final t = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: c ~/ 60, minute: c % 60),
      );
      if (t != null) {
        setState(() {
          _timeTouched = true;
          _timeOv = t.hour * 60 + t.minute;
        });
      }
    }
  }

  Future<void> _pickSubject() async {
    final groups = ref.read(subjectGroupsProvider);
    // Wrapped in a record: "No subject" is null, and so is a dismissed dialog.
    final r = await _choose<({String? key})>('Subject', [
      ((key: null), 'No subject'),
      for (final g in groups) ((key: g.key), g.title),
    ]);
    if (r != null) {
      setState(() {
        _subjectTouched = true;
        _pickedKey = r.key;
      });
    }
  }

  // ---- save --------------------------------------------------------------

  Future<void> _save(ParsedDeadline p, DateTime date, int? minutes) async {
    setState(() => _saving = true);
    final kind = _kindOv ?? p.kind;
    final dueAt = DateTime(
      date.year,
      date.month,
      date.day,
      (minutes ?? 0) ~/ 60,
      (minutes ?? 0) % 60,
    );
    final allDay = minutes == null;
    final reminders = _remind
        ? defaultReminderOffsets(dueAt, allDay, widget.reminderSettings)
        : <int>[];
    final i = widget.initial;
    final note = _useInitialText ? i?.note : p.note;
    final draft = DeadlineDraft(
      classId: _classId(_subjectKey(p), kind),
      kind: kind,
      title: _useInitialText ? i!.title : p.title,
      note: note,
      dueAt: dueAt,
      allDay: allDay,
      source: i?.source ?? DeadlineSource.manual,
      sourceMediaId: i?.sourceMediaId,
      reminders: reminders,
    );
    final actions = ref.read(deadlineActionsProvider);
    final int id;
    if (widget.editId != null) {
      id = widget.editId!;
      await actions.update(id, draft);
    } else {
      id = await actions.save(draft);
    }
    if (_calendar) {
      final row = await ref.read(deadlinesRepositoryProvider).getById(id);
      if (row != null) await actions.addToCalendar(row);
    }
    if (reminders.isNotEmpty && mounted) await _maybeShowBackgroundHint();
    if (mounted) Navigator.pop(context, id);
  }

  /// Once, after the first save with reminders: on phones that kill
  /// background apps (vivo...) explain how to allow it.
  Future<void> _maybeShowBackgroundHint() async {
    final kv = ref.read(appKvProvider);
    if (await kv.getString(kBackgroundHintPromptedKey) == 'true') return;
    final brand = await ref.read(backgroundHintProvider.future);
    if (brand == null || !mounted) return;
    await kv.setString(kBackgroundHintPromptedKey, 'true');
    if (!mounted) return;
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(kBackgroundHintTitle),
        content: Text(
          '$kBackgroundHintBody\n\n${backgroundSettingSteps(brand)}',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Later'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true) await ref.read(deviceInfoProvider).openAppSettings();
  }

  // ---- build -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    ref.watch(subjectGroupsProvider); // rebuild if the timetable changes
    final p = _parse();
    final kind = _kindOv ?? p.kind;
    final pd = p.date;
    final date =
        _dateOv ?? (pd == null ? null : DateTime(pd.year, pd.month, pd.day));
    final minutes = _timeTouched ? _timeOv : p.time;
    final key = _subjectKey(p);
    final groupTitle = key == null
        ? null
        : ref
              .watch(subjectGroupsProvider)
              .where((g) => g.key == key)
              .firstOrNull
              ?.title;
    final unresolved = _useInitialText ? const <String>[] : p.unresolved;

    final small = theme.textTheme.bodySmall;

    Widget chip(String label, Color color, VoidCallback onPressed) =>
        ActionChip(
          label: Text(label),
          labelStyle: theme.textTheme.labelMedium!.copyWith(color: Accents.ink),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          backgroundColor: color,
          onPressed: onPressed,
        );
    Widget toggle(String label, bool value, ValueChanged<bool> onChanged) =>
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          value: value,
          onChanged: onChanged,
        );

    return AppSheetBody(
      title: widget.editId == null ? 'Add deadline' : 'Edit deadline',
      children: [
        AppField(
          'Type it your way',
          top: 14,
          child: TextField(
            controller: _text,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(hintText: 'quiz monday module 3'),
          ),
        ),
        const SizedBox(height: 14),
        Text('Understood as', style: theme.textTheme.labelMedium),
        const SizedBox(height: 2),
        Wrap(
          spacing: 6,
          children: [
            chip(deadlineKindLabel(kind), Accents.coral, _pickKind),
            chip(
              date == null ? 'Pick a date' : formatDay(date),
              Accents.yellow,
              () => _pickDate(date),
            ),
            chip(
              minutes == null ? 'All day' : formatClock(minutes),
              Accents.lilac,
              () => _pickTime(minutes),
            ),
            chip(groupTitle ?? 'No subject', Accents.sky, _pickSubject),
          ],
        ),
        const SizedBox(height: 2),
        Text('Tap a chip to change it.', style: small),
        if (unresolved.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Not understood: ${unresolved.join(', ')}',
              style: small,
            ),
          ),
        const SizedBox(height: 6),
        toggle('Remind me', _remind, (v) => setState(() => _remind = v)),
        toggle(
          'Add to calendar',
          _calendar,
          (v) => setState(() => _calendar = v),
        ),
        const SizedBox(height: 10),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ),
            Expanded(
              flex: 2,
              child: FilledButton(
                // No date, no deadline.
                onPressed: date == null || _saving
                    ? null
                    : () => _save(p, date, minutes),
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
