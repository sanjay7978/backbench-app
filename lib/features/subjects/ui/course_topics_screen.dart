import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../../app/theme.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_field.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_header.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/db_provider.dart';
import '../../ingestion/scan_controller.dart';
import '../../timetable/ui/timetable_view_providers.dart' show clockProvider;
import '../subjects_providers.dart';
import '../syllabus/course_profile_store.dart';
import '../syllabus/syllabus_parser.dart';
import 'subject_color.dart';

/// The stored profile row of a class (live); null until the timetable has
/// been imported with schema 8 or the first save.
final courseProfileProvider = StreamProvider.autoDispose
    .family<CourseProfile?, String>((ref, classId) {
      final db = ref.watch(dbProvider);
      return (db.select(
        db.courseProfiles,
      )..where((p) => p.classId.equals(classId))).watchSingleOrNull();
    });

/// "Course topics": paste the syllabus text of a class, see what was
/// understood, save. Theory and lab are separate classes, each with its own
/// syllabus, so a subject with both shows a switch at the top.
class CourseTopicsScreen extends ConsumerStatefulWidget {
  const CourseTopicsScreen({super.key, required this.courseKey});
  final String courseKey;

  @override
  ConsumerState<CourseTopicsScreen> createState() => _CourseTopicsScreenState();
}

class _CourseTopicsScreenState extends ConsumerState<CourseTopicsScreen> {
  final _controller = TextEditingController();
  String? _classId;

  /// The text last loaded from / saved to the database, to know what is new.
  String _saved = '';
  bool _loadedFor = false;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(String classId) => setState(() {
    _classId = classId;
    _loadedFor = false; // reload the text of the other class
  });

  Future<void> _save(String classId) async {
    setState(() => _saving = true);
    final parsed = await saveSyllabus(
      ref.read(dbProvider),
      classId,
      _controller.text,
      now: ref.read(clockProvider)(),
    );
    // Saving changes what the sorter reads, so the next scan re-sorts.
    unawaited(ref.read(scanControllerProvider.notifier).rescanSoon());
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = _controller.text.trim();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          parsed.isEmpty
              ? 'Topics cleared.'
              : 'Saved. Your photos are re-checked on the next scan.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final group = ref
        .watch(subjectGroupsProvider)
        .where((g) => g.key == widget.courseKey)
        .firstOrNull;
    final infos = ref.watch(classInfosProvider);
    final classIds = group?.classIds ?? const <String>[];
    if (classIds.isEmpty) {
      return Scaffold(
        appBar: const AppHeader(title: 'Course topics'),
        body: const EmptyPage(
          EmptyState.error(title: 'This subject was not found'),
        ),
      );
    }
    final classId = classIds.contains(_classId) ? _classId! : classIds.first;
    final profile = ref.watch(courseProfileProvider(classId));
    // Fill the field once per class, when its saved text arrives.
    if (!_loadedFor && !profile.isLoading) {
      _loadedFor = true;
      _saved = profile.value?.syllabusRaw ?? '';
      _controller.text = _saved;
    }
    final parsed = parseSyllabus(_controller.text);
    final text = _controller.text.trim();
    final canSave =
        !_saving && text != _saved && (text.isEmpty || !parsed.isEmpty);

    final theme = Theme.of(context).textTheme;
    final mute = theme.bodyMedium!.copyWith(
      color: AppColors.of(context).mute,
      height: 1.45,
    );
    // "Theory" and "Lab"; the full label if that would not tell them apart.
    final kinds = {for (final id in classIds) infos[id]?.kind ?? ''};
    final short = kinds.length == classIds.length && !kinds.contains('');

    return Scaffold(
      appBar: AppHeader(title: 'Course topics', subtitle: group?.title),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        children: [
          Text(
            'Used to work out which subject a photo belongs to.',
            style: mute,
          ),
          if (classIds.length > 1) ...[
            const SizedBox(height: 14),
            AppChoicePills<String>(
              options: {
                for (final id in classIds)
                  id: short ? infos[id]!.kind : infos[id]?.label ?? id,
              },
              selected: classId,
              onChanged: _select,
            ),
          ],
          AppField(
            'Syllabus text',
            top: 14,
            child: TextField(
              controller: _controller,
              minLines: 5,
              maxLines: 10,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Paste the text copied from the course syllabus PDF',
              ),
            ),
          ),
          _Preview(
            text: text,
            parsed: parsed,
            color: ref.watch(subjectColorProvider(widget.courseKey)),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: canSave ? () => _save(classId) : null,
            child: const Text('Save topics'),
          ),
          if (text != _saved.trim())
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'You have unsaved changes.',
                textAlign: TextAlign.center,
                style: mute,
              ),
            ),
        ],
      ),
    );
  }
}

/// What was understood from the pasted text.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.text,
    required this.parsed,
    required this.color,
  });
  final String text;
  final ParsedSyllabus parsed;
  final Color color; // of the subject

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 16),
        child: EmptyState(
          icon: AppIcons.checklist,
          color: Accents.yellow,
          title: 'No topics yet',
          body:
              'Paste the syllabus and $kAppName uses its topics to sort your '
              'photos into this subject.',
        ),
      );
    }
    if (parsed.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 16),
        child: EmptyState.error(
          title: 'Nothing recognised',
          body:
              'Look for lines like "Module:1 Title" or "Indicative '
              'Experiments".',
        ),
      );
    }
    final modules = parsed.modules, experiments = parsed.experiments;
    String found(int n, String what) => '$n $what${n == 1 ? '' : 's'} found';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (modules.isEmpty) ...[
          SectionTitle(found(experiments.length, 'experiment')),
          for (final (i, e) in experiments.indexed)
            AppRow(stripe: color, title: '${i + 1}. $e'),
        ] else ...[
          SectionTitle(found(modules.length, 'module')),
          for (final m in modules)
            AppRow(
              stripe: color,
              title: 'Module ${m.n} · ${m.title}',
              subtitle: m.topics.isEmpty ? null : m.topics.join(', '),
            ),
        ],
      ],
    );
  }
}
