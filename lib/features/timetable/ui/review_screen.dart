import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_segmented.dart';
import '../../../app/theme.dart';
import '../../../core/db/app_database.dart' show ClassSection;
import '../../../core/result.dart';
import '../../../core/time/ist.dart' show formatMinutes;
import '../../ingestion/scan_controller.dart';
import '../../subjects/subjects_providers.dart' show courseKeyOf;
import '../../subjects/ui/subject_color.dart';
import '../data/timetable_providers.dart';
import '../data/timetable_repository.dart';
import '../domain/draft_edits.dart' show overlaps;
import '../domain/labels.dart';
import '../parser/models.dart';
import '../parser/session_merge.dart';
import 'edit_course_sheet.dart';
import 'edit_session_sheet.dart';
import 'review_controller.dart';

const _fallbackSemesterName = TimetableRepository.fallbackName;

/// Opens the saved timetable in the review screen, for editing.
Future<void> openTimetableEditor(BuildContext context, WidgetRef ref) async {
  // Straight from the database: the provider can lag behind while the screens
  // that watch it are covered, and editing old data would undo the last edit.
  final active = await ref.read(timetableRepositoryProvider).loadActive();
  if (active == null || !context.mounted) return;
  ref.read(reviewControllerProvider.notifier).loadSaved(active);
  context.push('/timetable/edit');
}

/// "12 photos and 1 deadline"; null when nothing is filed there.
String? _filedText(({int photos, int deadlines}) filed) {
  String count(int n, String what) => '$n $what${n == 1 ? '' : 's'}';
  final parts = [
    if (filed.photos > 0) count(filed.photos, 'photo'),
    if (filed.deadlines > 0) count(filed.deadlines, 'deadline'),
  ];
  return parts.isEmpty ? null : parts.join(' and ');
}

/// Checks the timetable before it is saved: after an import, or while editing
/// the saved one.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

// SingleTickerProviderStateMixin is needed to own a TabController.
class _ReviewScreenState extends ConsumerState<ReviewScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this);
  bool _saving = false;
  bool _leaving = false;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  bool _semesterExists(ReviewState s) {
    final active = ref.read(activeTimetableProvider).value;
    return active != null &&
        active.semester.name == (s.draft.semesterName ?? _fallbackSemesterName);
  }

  /// What the photos and deadlines of [codes] lose when those courses go;
  /// null when nothing is filed under them.
  Future<String?> _lossOf(Iterable<String> codes) async {
    final saved = ref.read(activeTimetableProvider).value;
    final ids = [
      for (final c in saved?.classSections ?? const <ClassSection>[])
        if (codes.contains(c.courseCode)) c.classId,
    ];
    if (ids.isEmpty) return null;
    final filed = _filedText(
      await ref.read(timetableRepositoryProvider).filedUnder(ids),
    );
    return filed == null
        ? null
        : '$filed will no longer have a subject. Nothing is deleted.';
  }

  /// Asks before an import replaces the saved semester. Null = cancelled.
  Future<ImportTarget?> _askTarget(ReviewState state) async {
    final active = ref.read(activeTimetableProvider).value;
    if (active == null) return ImportTarget.byName;
    final unnamed = state.draft.semesterName == null;
    if (!unnamed && !_semesterExists(state)) return ImportTarget.byName;

    final kept = {for (final c in state.draft.courses) c.code};
    final gone = [
      for (final c in active.courses)
        if (!kept.contains(c.code)) c.code,
    ];
    final loss = await _lossOf(gone);
    if (!mounted) return null;
    final note = gone.isEmpty
        ? 'Your photos stay sorted.'
        : '${gone.join(', ')} ${gone.length == 1 ? 'is' : 'are'} not in the '
              'new timetable. ${loss ?? 'Your photos stay sorted.'}';
    final name = active.semester.name;
    return showDialog<ImportTarget>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          unnamed ? 'Which semester is this?' : 'Replace this semester?',
        ),
        content: Text(
          unnamed
              ? 'The timetable has no semester name. Is it an update of '
                    '$name, or a new semester?\n\nIf you update: $note'
              : 'The saved timetable for this semester will be replaced with '
                    'what you see here. $note',
        ),
        actions: [
          if (unnamed)
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, ImportTarget.newSemester),
              child: const Text('New semester'),
            )
          else
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
          FilledButton(
            style: unnamed ? null : dangerButtonStyle,
            onPressed: () => Navigator.pop(ctx, ImportTarget.activeSemester),
            child: Text(unnamed ? 'Update' : 'Replace'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final state = ref.read(reviewControllerProvider);
    final editing = state.isEditing;
    var target = ImportTarget.activeSemester;
    if (!editing) {
      final answer = await _askTarget(state);
      if (answer == null || !mounted) return;
      target = answer;
    }
    setState(() => _saving = true);
    final result = await ref
        .read(reviewControllerProvider.notifier)
        .save(target: target);
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case Ok():
        // The router redirect checks hasTimetableProvider. Refresh it and wait
        // for the new value so "/" is not bounced back to /import.
        ref.invalidate(hasTimetableProvider);
        await ref.read(hasTimetableProvider.future);
        // New timetable: re-file the gallery (no-op until consent is given).
        // Not awaited: the scan runs on while Home is shown.
        unawaited(ref.read(scanControllerProvider.notifier).startFull());
        if (!mounted) return;
        if (editing) {
          _snack('Timetable saved');
          // pop() would ask about unsaved changes: _leaving says it is fine.
          setState(() => _leaving = true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) context.pop();
          });
        } else {
          context.go('/');
        }
      case Err(:final message):
        _snack(message);
    }
  }

  Future<void> _editCourse(ParsedCourse c) async {
    final updated = await showEditCourseSheet(
      context,
      course: c,
      onDelete: () => _confirmDeleteCourse(c),
    );
    if (updated != null) {
      ref.read(reviewControllerProvider.notifier).updateCourse(updated);
    }
  }

  Future<void> _addCourse() async {
    final added = await showEditCourseSheet(
      context,
      takenCodes: {
        for (final c in ref.read(reviewControllerProvider).draft.courses)
          c.code,
      },
    );
    if (added != null) {
      ref.read(reviewControllerProvider.notifier).addCourse(added);
    }
  }

  Future<void> _confirmDiscard() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard your changes?'),
        content: const Text('Your timetable stays as it was.'),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            style: dangerButtonStyle,
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  Future<bool> _confirmDeleteCourse(ParsedCourse c) async {
    final loss = await _lossOf([c.code]);
    if (!mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${c.code}?'),
        content: Text(['Its weekly classes are removed too.', ?loss].join(' ')),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: dangerButtonStyle,
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true) {
      ref.read(reviewControllerProvider.notifier).removeCourse(c.code);
    }
    return false; // the list rebuilds from state; never let Dismissible animate-remove
  }

  /// Edits one row of the weekly list, which can be several joined periods;
  /// null adds a class.
  Future<void> _editBlock(ParsedSession? block) async {
    final state = ref.read(reviewControllerProvider);
    if (state.draft.courses.isEmpty) {
      _snack('Add a course first: the timetable has no courses.');
      return;
    }
    final ctrl = ref.read(reviewControllerProvider.notifier);
    final result = await showEditSessionSheet(
      context,
      session: block,
      courses: state.draft.courses,
    );
    if (result == null) return;
    if (block == null) {
      ctrl.addSession(result.session!);
    } else {
      ctrl.replaceBlock(block, result.delete ? null : result.session);
    }
  }

  Future<void> _pickSemesterStart() async {
    final current = ref.read(reviewControllerProvider).draft.semesterStart;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1, 12, 31),
      helpText: 'Semester start date',
    );
    if (picked != null) {
      ref.read(reviewControllerProvider.notifier).setSemesterStart(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reviewControllerProvider);
    ref.watch(activeTimetableProvider); // kept current for the checks above

    if (state.isEmpty) {
      return Scaffold(
        appBar: const AppHeader(title: 'Review timetable'),
        body: EmptyPage(
          EmptyState(
            icon: AppIcons.checklist,
            color: Accents.yellow,
            title: 'Nothing to review yet',
            action: FilledButton(
              onPressed: () => context.go('/import'),
              child: const Text('Paste timetable'),
            ),
          ),
        ),
      );
    }

    final replacing = _semesterExists(state);
    final editing = state.isEditing;
    final titles = {for (final c in state.draft.courses) c.code: c.title};
    final warnings = [
      ...state.warnings,
      for (final (a, b) in overlaps(state.draft.sessions))
        '${weekdayName(b.weekday)} ${formatMinutes(b.startMin)}: '
            '${titles[a.courseCode] ?? a.courseCode} and '
            '${titles[b.courseCode] ?? b.courseCode} overlap',
    ];
    final n = warnings.length;
    const side = EdgeInsets.symmetric(horizontal: 18);
    final page = Scaffold(
      appBar: AppHeader(
        title: state.draft.semesterName ?? _fallbackSemesterName,
        subtitle: editing ? 'Edit timetable' : 'Check this before saving',
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (n > 0)
            Padding(
              padding: side.copyWith(top: 8, bottom: 8),
              // A long list scrolls, so the timetable stays visible.
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.25,
                ),
                child: Card(
                  margin: EdgeInsets.zero,
                  color: Accents.yellow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Text(
                      '$n thing${n == 1 ? '' : 's'} to fix:\n'
                      '${warnings.join('\n')}',
                      style: Theme.of(context).textTheme.labelLarge!
                          .copyWith(color: Accents.ink),
                    ),
                  ),
                ),
              ),
            ),
          _SemesterStartRow(
            start: state.draft.semesterStart,
            onPick: _pickSemesterStart,
          ),
          Padding(
            padding: side,
            child: AppTabBar(
              controller: _tabs,
              labels: const ['Courses', 'Weekly'],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _CoursesTab(
                  courses: state.draft.courses,
                  colors: _colors(state.draft.courses),
                  onEdit: _editCourse,
                  onDelete: _confirmDeleteCourse,
                  onAdd: _addCourse,
                ),
                _WeeklyTab(
                  sessions: state.draft.sessions,
                  courses: state.draft.courses,
                  colors: _colors(state.draft.courses),
                  onEdit: _editBlock,
                  onAdd: () => _editBlock(null),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
          child: FilledButton(
            onPressed:
                _saving ||
                    editing &&
                        (!state.hasChanges || state.draft.courses.isEmpty)
                ? null
                : _save,
            child: Text(
              editing
                  ? 'Save changes'
                  : replacing
                  ? 'Replace semester'
                  : 'Save timetable',
            ),
          ),
        ),
      ),
    );
    // Asks before the back button throws edits away.
    return PopScope(
      canPop: _leaving || !state.hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: page,
    );
  }
}

/// Course code -> the colour its subject will have once saved (subjects are
/// coloured in title order, theory and lab together).
Map<String, Color> _colors(List<ParsedCourse> courses) {
  final titles = <String, String>{}; // subject key -> title
  final sorted = [...courses]..sort((a, b) => a.code.compareTo(b.code));
  for (final c in sorted) {
    final key = courseKeyOf(c.code);
    if (!titles.containsKey(key) || c.code.endsWith('L')) titles[key] = c.title;
  }
  final keys = titles.keys.toList()
    ..sort(
      (a, b) => titles[a]!.toLowerCase().compareTo(titles[b]!.toLowerCase()),
    );
  return {
    for (final c in courses)
      c.code: subjectColorAt(keys.indexOf(courseKeyOf(c.code))),
  };
}

/// When the semester starts, or a warning when the paste had no date.
/// The scanner ignores photos before this date, so it matters.
class _SemesterStartRow extends StatelessWidget {
  const _SemesterStartRow({required this.start, required this.onPick});
  final DateTime? start;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final bad = AppColors.of(context).bad;
    final s = start;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s == null ? 'Semester start not found' : 'Semester starts',
                  style: text.titleSmall!.copyWith(
                    color: s == null ? bad : null,
                  ),
                ),
                Text(
                  s == null
                      ? 'Set it so older photos are skipped.'
                      : '${longDay(s)} ${s.year}',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onPick,
            child: Text(s == null ? 'Set date' : 'Edit'),
          ),
        ],
      ),
    );
  }
}

bool _missing(String? v) {
  final t = v?.trim().toUpperCase();
  return t == null || t.isEmpty || t == 'NIL' || t == 'UNKNOWN';
}

class _CoursesTab extends StatelessWidget {
  const _CoursesTab({
    required this.courses,
    required this.colors,
    required this.onEdit,
    required this.onDelete,
    required this.onAdd,
  });
  final VoidCallback onAdd;
  final List<ParsedCourse> courses;
  final Map<String, Color> colors;
  final void Function(ParsedCourse) onEdit;
  final Future<bool> Function(ParsedCourse) onDelete;

  @override
  Widget build(BuildContext context) {
    final sorted = [...courses]..sort((a, b) => a.code.compareTo(b.code));
    final add = OutlinedButton.icon(
      onPressed: onAdd,
      icon: const AppIcon(AppIcons.plus),
      label: const Text('Add course'),
    );
    if (sorted.isEmpty) {
      return EmptyPage(
        EmptyState(
          icon: AppIcons.folder,
          color: Accents.yellow,
          title: 'No courses yet',
          action: add,
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      itemCount: sorted.length + 1,
      itemBuilder: (context, i) {
        if (i == sorted.length) return add;
        final c = sorted[i];
        // Dismissible = swipe to delete. onDelete asks for confirmation.
        return Dismissible(
          key: ValueKey(c.code),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => onDelete(c),
          background: Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: Accents.coral,
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const AppIcon(AppIcons.trash, color: Accents.ink),
          ),
          child: _CourseCard(
            course: c,
            color: colors[c.code]!,
            onTap: () => onEdit(c),
            onDelete: () => onDelete(c),
          ),
        );
      },
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.course,
    required this.color,
    required this.onTap,
    required this.onDelete,
  });
  final ParsedCourse course;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final bad = AppColors.of(context).bad;
    final c = course;
    final noTitle = _missing(c.title);
    // Internships and online courses have neither slot nor room.
    final noClasses = c.slots.isEmpty && _missing(c.venue);
    final details = [
      if (noClasses) 'No weekly classes',
      if (c.slots.isNotEmpty) c.slots.join(' + '),
      if (!_missing(c.venue)) c.venue!,
      if (!_missing(c.faculty)) c.faculty!,
    ];
    final missing = [
      if (c.slots.isEmpty && !noClasses) 'Slots missing',
      if (_missing(c.venue) && !noClasses) 'Venue missing',
      if (_missing(c.faculty)) 'Faculty missing',
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        noTitle ? 'Title missing' : c.title,
                        style: text.titleMedium!.copyWith(
                          color: noTitle ? bad : null,
                        ),
                      ),
                      Text(
                        [c.code, ?c.type].join(' · '),
                        style: text.bodySmall,
                      ),
                      if (details.isNotEmpty)
                        Text(details.join(' · '), style: text.bodySmall),
                      for (final m in missing)
                        Text(m, style: text.labelMedium!.copyWith(color: bad)),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const AppIcon(AppIcons.more),
                  onSelected: (v) => v == 'edit' ? onTap() : onDelete(),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeeklyTab extends StatelessWidget {
  const _WeeklyTab({
    required this.sessions,
    required this.courses,
    required this.colors,
    required this.onEdit,
    required this.onAdd,
  });
  final List<ParsedSession> sessions;
  final List<ParsedCourse> courses;
  final Map<String, Color> colors;
  final void Function(ParsedSession block) onEdit;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final titles = {for (final c in courses) c.code: c.title};
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
      children: [
        for (var day = 1; day <= 7; day++) ...[
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 8),
            child: Text(weekdayName(day), style: text.titleSmall),
          ),
          ..._dayRows(context, day, titles),
        ],
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const AppIcon(AppIcons.plus),
          label: const Text('Add class'),
        ),
      ],
    );
  }

  List<Widget> _dayRows(
    BuildContext context,
    int day,
    Map<String, String> titles,
  ) {
    final merged = mergeAdjacent(
      sessions.where((s) => s.weekday == day).toList(),
    );
    if (merged.isEmpty) {
      return [Text('No classes', style: Theme.of(context).textTheme.bodySmall)];
    }
    return [
      for (final m in merged)
        AppRow(
          stripe: colors[m.courseCode] ?? Accents.yellow,
          title: titles[m.courseCode] ?? m.courseCode,
          subtitle: [
            _range(m),
            '${m.courseCode} ${kindLabel(m.kind)}',
            if (m.venue.isNotEmpty) m.venue,
            if (m.slot.isNotEmpty) m.slot,
          ].join(' · '),
          onTap: () => onEdit(m),
        ),
    ];
  }

  String _range(ParsedSession s) =>
      '${formatMinutes(s.startMin)} to ${formatMinutes(s.endMin)}';
}
