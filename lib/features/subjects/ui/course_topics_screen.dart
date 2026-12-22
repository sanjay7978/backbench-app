import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/db_provider.dart';
import '../../ingestion/scan_controller.dart';
import '../../timetable/ui/timetable_view_providers.dart' show clockProvider;
import '../subjects_providers.dart';
import '../syllabus/course_profile_store.dart';
import '../syllabus/syllabus_parser.dart';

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
        appBar: AppBar(title: const Text('Course topics')),
        body: const Center(child: Text('This subject was not found.')),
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

    return Scaffold(
      appBar: AppBar(title: Text(group?.title ?? 'Course topics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (classIds.length > 1) ...[
            SegmentedButton<String>(
              segments: [
                for (final id in classIds)
                  ButtonSegment(value: id, label: Text(infos[id]?.label ?? id)),
              ],
              selected: {classId},
              onSelectionChanged: (s) => _select(s.first),
            ),
            const SizedBox(height: 16),
          ],
          TextField(
            controller: _controller,
            minLines: 5,
            maxLines: 10,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Syllabus text',
              hintText: 'Paste the text copied from the course syllabus PDF',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: canSave ? () => _save(classId) : null,
              child: const Text('Save'),
            ),
          ),
          const SizedBox(height: 8),
          _Preview(text: text, parsed: parsed),
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.text, required this.parsed});
  final String text;
  final ParsedSyllabus parsed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (text.isEmpty) {
      return _Note(
        'No topics yet',
        'Paste the syllabus and Backbench uses its topics to sort your '
            'photos into this subject.',
      );
    }
    if (parsed.isEmpty) {
      return _Note(
        'Nothing recognised',
        'Look for lines like "Module:1 Title" or "Indicative Experiments".',
      );
    }
    if (parsed.modules.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${parsed.experiments.length} experiments',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          for (final (i, e) in parsed.experiments.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('${i + 1}. $e'),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${parsed.modules.length} modules',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        for (final m in parsed.modules)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Module ${m.n} · ${m.title}',
                    style: theme.textTheme.titleSmall,
                  ),
                  if (m.topics.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final t in m.topics) Chip(label: Text(t)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.title, this.hint);
  final String title, hint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Column(
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(hint, textAlign: TextAlign.center),
      ],
    ),
  );
}
