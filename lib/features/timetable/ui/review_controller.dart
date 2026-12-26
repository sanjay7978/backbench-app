import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../data/timetable_providers.dart';
import '../data/timetable_repository.dart';
import '../domain/draft_edits.dart' as edits;
import '../domain/timetable_draft.dart';
import '../parser/models.dart';
import '../parser/vtop_parser.dart';

/// Everything the review screen shows and edits.
class ReviewState {
  const ReviewState({
    this.draft = const TimetableDraft(),
    this.rawPaste = '',
    this.warnings = const [],
    this.saved,
  });
  final TimetableDraft draft;

  /// The pasted text; null while editing the saved timetable.
  final String? rawPaste;
  final List<String> warnings;

  /// The timetable as it was when editing began; null for an import.
  final TimetableDraft? saved;

  bool get isEditing => saved != null;
  bool get hasChanges => saved != null && !draft.sameAs(saved!);
  bool get isEmpty =>
      !isEditing && draft.courses.isEmpty && draft.sessions.isEmpty;
}

/// Not auto-disposed on purpose: the paste screen fills it, then the review
/// screen (a different route) reads it.
final reviewControllerProvider =
    NotifierProvider<ReviewController, ReviewState>(ReviewController.new);

class ReviewController extends Notifier<ReviewState> {
  @override
  ReviewState build() => const ReviewState();

  /// Parses [raw]. Returns false when nothing was recognised (state is then
  /// left untouched so a bad paste never wipes a draft in progress).
  bool loadFromPaste(String raw) {
    final ParseResult r;
    try {
      r = parseVtopTimetable(raw);
    } catch (e, st) {
      debugPrint('Timetable parse failed: $e\n$st');
      return false;
    }
    if (r.courses.isEmpty && r.sessions.isEmpty) return false;
    // An incomplete paste gets what the saved timetable already knows.
    final saved = ref.read(activeTimetableProvider).value?.parsedCourses;
    state = ReviewState(
      draft: edits.fillFromSaved(
        TimetableDraft.fromParseResult(r),
        saved ?? const [],
      ),
      rawPaste: raw,
      warnings: r.warnings,
    );
    return true;
  }

  /// Starts editing the saved timetable.
  void loadSaved(ActiveTimetable timetable) {
    final draft = timetable.toDraft();
    state = ReviewState(draft: draft, rawPaste: null, saved: draft);
  }

  void _setDraft(TimetableDraft d) => state = ReviewState(
    draft: d,
    rawPaste: state.rawPaste,
    warnings: state.warnings,
    saved: state.saved,
  );

  void setSemesterStart(DateTime date) => _setDraft(
    state.draft.copyWith(
      semesterStart: DateTime(date.year, date.month, date.day),
    ),
  );

  void addCourse(ParsedCourse c) => _setDraft(edits.addCourse(state.draft, c));

  void updateCourse(ParsedCourse c) =>
      _setDraft(edits.updateCourse(state.draft, c));

  /// Removes the course and every session of it.
  void removeCourse(String code) =>
      _setDraft(edits.removeCourse(state.draft, code));

  void addSession(ParsedSession session) => _setDraft(
    state.draft.copyWith(sessions: [...state.draft.sessions, session]),
  );

  /// Replaces every period of a block shown as one row; null removes it.
  void replaceBlock(ParsedSession block, ParsedSession? edited) =>
      _setDraft(edits.replaceBlock(state.draft, block, edited));

  /// Saves the draft and makes it the active semester. An edit always goes to
  /// the semester it was loaded from.
  Future<Result<int>> save({ImportTarget target = ImportTarget.byName}) async {
    try {
      final id = await ref
          .read(timetableRepositoryProvider)
          .saveSemester(
            state.draft,
            rawPaste: state.rawPaste,
            target: state.isEditing ? ImportTarget.activeSemester : target,
          );
      return Ok(id);
    } catch (e, st) {
      debugPrint('Saving timetable failed: $e\n$st');
      return Err('Could not save the timetable. Please try again.', e, st);
    }
  }
}
