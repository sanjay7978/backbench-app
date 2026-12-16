import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/result.dart';
import '../../../core/time/ist.dart' show formatMinutes;
import '../../ingestion/scan_controller.dart';
import '../data/timetable_providers.dart';
import '../domain/labels.dart';
import '../parser/models.dart';
import '../parser/session_merge.dart';
import 'edit_course_sheet.dart';
import 'edit_session_sheet.dart';
import 'review_controller.dart';

const _fallbackSemesterName =
    'Current semester'; // same default as the repository

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

// SingleTickerProviderStateMixin is needed to own a TabController, which we
// want so the "Add class" button can show only on the Weekly tab.
class _ReviewScreenState extends ConsumerState<ReviewScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this);
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _tabs.addListener(() => setState(() {}));
  }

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

  Future<void> _save() async {
    final state = ref.read(reviewControllerProvider);
    final replacing = _semesterExists(state);
    if (replacing) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Replace this semester?'),
          content: const Text(
            'The saved timetable for this semester will be replaced with '
            'what you see here. Your photos stay sorted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Replace'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    setState(() => _saving = true);
    final result = await ref.read(reviewControllerProvider.notifier).save();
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
        if (mounted) context.go('/');
      case Err(:final message):
        _snack(message);
    }
  }

  Future<void> _editCourse(ParsedCourse c) async {
    final updated = await showEditCourseSheet(context, c);
    if (updated != null) {
      ref.read(reviewControllerProvider.notifier).updateCourse(c.code, updated);
    }
  }

  Future<bool> _confirmDeleteCourse(ParsedCourse c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${c.code}?'),
        content: const Text('Its weekly classes are removed too.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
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

  Future<void> _editSession(int? index, {int weekday = 1}) async {
    final state = ref.read(reviewControllerProvider);
    if (state.draft.courses.isEmpty) {
      _snack('Add a course first: the timetable has no courses.');
      return;
    }
    final ctrl = ref.read(reviewControllerProvider.notifier);
    final result = await showEditSessionSheet(
      context,
      session: index == null ? null : state.draft.sessions[index],
      courses: state.draft.courses,
      initialWeekday: weekday,
    );
    if (result == null) return;
    if (result.delete) {
      ctrl.removeSession(index!);
    } else {
      ctrl.upsertSession(index, result.session!);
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
    final theme = Theme.of(context);

    if (state.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Review timetable')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Nothing to review yet.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.go('/import'),
                child: const Text('Paste timetable'),
              ),
            ],
          ),
        ),
      );
    }

    final replacing = _semesterExists(state);
    return Scaffold(
      appBar: AppBar(
        title: Text(state.draft.semesterName ?? _fallbackSemesterName),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Courses'),
            Tab(text: 'Weekly'),
          ],
        ),
      ),
      body: Column(
        children: [
          if (state.warnings.isNotEmpty)
            MaterialBanner(
              content: Text(state.warnings.join('\n')),
              leading: Icon(
                Icons.warning_amber,
                color: theme.colorScheme.error,
              ),
              actions: const [SizedBox.shrink()], // banner needs >= 1 action
            ),
          _SemesterStartRow(
            start: state.draft.semesterStart,
            onPick: _pickSemesterStart,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _CoursesTab(
                  courses: state.draft.courses,
                  onEdit: _editCourse,
                  onDelete: _confirmDeleteCourse,
                ),
                _WeeklyTab(
                  sessions: state.draft.sessions,
                  courses: state.draft.courses,
                  onEdit: (i) => _editSession(i),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _tabs.index == 1
          ? FloatingActionButton.extended(
              onPressed: () => _editSession(null),
              icon: const Icon(Icons.add),
              label: const Text('Add class'),
            )
          : null,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(replacing ? 'Replace semester' : 'Save'),
          ),
        ),
      ),
    );
  }
}

const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "Semester started: 2 Nov 2026", or a warning when the paste had no date.
/// The scanner ignores photos before this date, so it matters.
class _SemesterStartRow extends StatelessWidget {
  const _SemesterStartRow({required this.start, required this.onPick});
  final DateTime? start;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = start;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
      child: Row(
        children: [
          if (s == null)
            Icon(Icons.warning_amber, size: 18, color: theme.colorScheme.error),
          if (s == null) const SizedBox(width: 6),
          Expanded(
            child: Text(
              s == null
                  ? 'Semester start date not found. Set it so old photos are skipped.'
                  : 'Semester started: ${s.day} ${_monthNames[s.month - 1]} ${s.year}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: s == null ? theme.colorScheme.error : null,
              ),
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
    required this.onEdit,
    required this.onDelete,
  });
  final List<ParsedCourse> courses;
  final void Function(ParsedCourse) onEdit;
  final Future<bool> Function(ParsedCourse) onDelete;

  @override
  Widget build(BuildContext context) {
    final sorted = [...courses]..sort((a, b) => a.code.compareTo(b.code));
    if (sorted.isEmpty) {
      return const Center(child: Text('No courses found.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: sorted.length,
      itemBuilder: (context, i) {
        final c = sorted[i];
        // Dismissible = swipe to delete. onDelete asks for confirmation.
        return Dismissible(
          key: ValueKey(c.code),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => onDelete(c),
          background: Container(
            color: Theme.of(context).colorScheme.errorContainer,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete_outline),
          ),
          child: _CourseCard(
            course: c,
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
    required this.onTap,
    required this.onDelete,
  });
  final ParsedCourse course;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final err = theme.colorScheme.error;
    Widget line(
      IconData icon,
      String label,
      String? value, {
      bool bad = false,
    }) {
      final missing = bad || _missing(value);
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Icon(icon, size: 16, color: missing ? err : null),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                missing ? '$label missing' : value!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: missing ? err : null,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.code, style: theme.textTheme.labelLarge),
                    Text(
                      _missing(course.title) ? 'Title missing' : course.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: _missing(course.title) ? err : null,
                      ),
                    ),
                    if (course.type != null)
                      Text(course.type!, style: theme.textTheme.bodySmall),
                    line(
                      Icons.schedule,
                      'Slots',
                      course.slots.join(' + '),
                      bad: course.slots.isEmpty,
                    ),
                    line(Icons.place_outlined, 'Venue', course.venue),
                    line(Icons.person_outline, 'Faculty', course.faculty),
                  ],
                ),
              ),
              PopupMenuButton<String>(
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
    );
  }
}

class _WeeklyTab extends StatelessWidget {
  const _WeeklyTab({
    required this.sessions,
    required this.courses,
    required this.onEdit,
  });
  final List<ParsedSession> sessions;
  final List<ParsedCourse> courses;
  final void Function(int index) onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titles = {for (final c in courses) c.code: c.title};
    return ListView(
      // Extra bottom padding so the FAB never covers the last row.
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      children: [
        for (var day = 1; day <= 7; day++) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4, left: 4),
            child: Text(
              weekdayName(day),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          ..._dayRows(context, day, titles),
        ],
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
      return [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Text(
            'No classes',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ];
    }
    return [
      for (final m in merged)
        Card(
          child: ListTile(
            title: Text('${_range(m)} · ${m.courseCode} ${kindLabel(m.kind)}'),
            subtitle: Text(
              [
                if (titles[m.courseCode] != null) titles[m.courseCode]!,
                if (m.venue.isNotEmpty) m.venue,
                if (m.slot.isNotEmpty) m.slot,
              ].join(' · '),
            ),
            // A merged row stands for several grid cells; editing it edits the
            // FIRST underlying session (found by day + start + course + kind).
            onTap: () {
              final i = sessions.indexWhere(
                (s) =>
                    s.weekday == m.weekday &&
                    s.startMin == m.startMin &&
                    s.courseCode == m.courseCode &&
                    s.kind == m.kind,
              );
              if (i >= 0) onEdit(i);
            },
          ),
        ),
    ];
  }

  String _range(ParsedSession s) =>
      '${formatMinutes(s.startMin)}–${formatMinutes(s.endMin)}';
}
