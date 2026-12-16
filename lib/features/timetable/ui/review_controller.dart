import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../data/timetable_providers.dart';
import '../domain/timetable_draft.dart';
import '../parser/models.dart';
import '../parser/vtop_parser.dart';

/// Everything the review screen shows and edits.
class ReviewState {
  const ReviewState({
    this.draft = const TimetableDraft(),
    this.rawPaste = '',
    this.warnings = const [],
  });
  final TimetableDraft draft;
  final String rawPaste;
  final List<String> warnings;

  bool get isEmpty => draft.courses.isEmpty && draft.sessions.isEmpty;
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
    state = ReviewState(
      draft: TimetableDraft.fromParseResult(r),
      rawPaste: raw,
      warnings: r.warnings,
    );
    return true;
  }

  void _setDraft(TimetableDraft d) => state = ReviewState(
    draft: d,
    rawPaste: state.rawPaste,
    warnings: state.warnings,
  );

  void setSemesterStart(DateTime date) => _setDraft(
    state.draft.copyWith(
      semesterStart: DateTime(date.year, date.month, date.day),
    ),
  );

  void updateCourse(String code, ParsedCourse updated) {
    final d = state.draft;
    _setDraft(
      d.copyWith(
        courses: [for (final c in d.courses) c.code == code ? updated : c],
      ),
    );
  }

  /// Removes the course and every session of it.
  void removeCourse(String code) {
    final d = state.draft;
    _setDraft(
      d.copyWith(
        courses: d.courses.where((c) => c.code != code).toList(),
        sessions: d.sessions.where((s) => s.courseCode != code).toList(),
      ),
    );
  }

  /// Replaces the session at [index], or appends when [index] is null.
  void upsertSession(int? index, ParsedSession session) {
    final list = [...state.draft.sessions];
    if (index == null) {
      list.add(session);
    } else {
      list[index] = session;
    }
    _setDraft(state.draft.copyWith(sessions: list));
  }

  void removeSession(int index) {
    final list = [...state.draft.sessions]..removeAt(index);
    _setDraft(state.draft.copyWith(sessions: list));
  }

  /// Saves the draft as the active semester (replacing one of the same name).
  Future<Result<int>> save() async {
    try {
      final id = await ref
          .read(timetableRepositoryProvider)
          .saveSemester(state.draft, rawPaste: state.rawPaste);
      return Ok(id);
    } catch (e, st) {
      debugPrint('Saving timetable failed: $e\n$st');
      return Err('Could not save the timetable. Please try again.', e, st);
    }
  }
}
