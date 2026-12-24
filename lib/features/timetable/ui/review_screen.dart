import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_segmented.dart';
import '../../../app/theme.dart';
import '../../../core/result.dart';
import '../../../core/time/ist.dart' show formatMinutes;
import '../../ingestion/scan_controller.dart';
import '../../subjects/subjects_providers.dart' show courseKeyOf;
import '../../subjects/ui/subject_color.dart';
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

// SingleTickerProviderStateMixin is needed to own a TabController.
class _ReviewScreenState extends ConsumerState<ReviewScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this);
  bool _saving = false;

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
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: dangerButtonStyle,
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
    final updated = await showEditCourseSheet(
      context,
      c,
      onDelete: () => _confirmDeleteCourse(c),
    );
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
    final n = state.warnings.length;
    const side = EdgeInsets.symmetric(horizontal: 18);
    return Scaffold(
      appBar: AppHeader(
        title: state.draft.semesterName ?? _fallbackSemesterName,
        subtitle: 'Check this before saving',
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
                      '${state.warnings.join('\n')}',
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
                ),
                _WeeklyTab(
                  sessions: state.draft.sessions,
                  courses: state.draft.courses,
                  colors: _colors(state.draft.courses),
                  onEdit: (i) => _editSession(i),
                  onAdd: () => _editSession(null),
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
            onPressed: _saving ? null : _save,
            child: Text(replacing ? 'Replace semester' : 'Save timetable'),
          ),
        ),
      ),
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
  });
  final List<ParsedCourse> courses;
  final Map<String, Color> colors;
  final void Function(ParsedCourse) onEdit;
  final Future<bool> Function(ParsedCourse) onDelete;

  @override
  Widget build(BuildContext context) {
    final sorted = [...courses]..sort((a, b) => a.code.compareTo(b.code));
    if (sorted.isEmpty) {
      return const EmptyPage(
        EmptyState(
          icon: AppIcons.folder,
          color: Accents.yellow,
          title: 'No courses found',
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      itemCount: sorted.length,
      itemBuilder: (context, i) {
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
    final details = [
      if (c.slots.isNotEmpty) c.slots.join(' + '),
      if (!_missing(c.venue)) c.venue!,
      if (!_missing(c.faculty)) c.faculty!,
    ];
    final missing = [
      if (c.slots.isEmpty) 'Slots missing',
      if (_missing(c.venue)) 'Venue missing',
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
  final void Function(int index) onEdit;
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
    ];
  }

  String _range(ParsedSession s) =>
      '${formatMinutes(s.startMin)} to ${formatMinutes(s.endMin)}';
}
