import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';

import '../../ingestion/ingestion_providers.dart' show gallerySourceProvider;
import '../../settings/data/settings_providers.dart';
import '../../subjects/domain/exam_portion.dart';
import '../../subjects/subjects_providers.dart';
import '../export_plan.dart';
import '../export_providers.dart';
import '../export_service.dart';
import '../image_prep.dart' show exportMaxSide;

String _portionLabel(ExamView v) => switch (v) {
  ExamView.all => 'All photos',
  ExamView.cat1 => 'CAT-1 portion',
  ExamView.cat2 => 'CAT-2 portion',
  ExamView.fat => 'FAT (all portions)',
};

/// Used in the file name: Backbench_BCSE305_CAT1.pdf
String _portionToken(ExamView v) => switch (v) {
  ExamView.all => 'All',
  ExamView.cat1 => 'CAT1',
  ExamView.cat2 => 'CAT2',
  ExamView.fat => 'FAT',
};

/// Builds the PDF of [courseKey] for [view], shows a progress dialog with
/// Cancel, then opens the share sheet. Errors become a snack bar.
Future<void> exportSubjectPdf(
  BuildContext context,
  WidgetRef ref, {
  required String courseKey,
  required ExamView view,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final group = ref
      .read(subjectGroupsProvider)
      .where((g) => g.key == courseKey)
      .firstOrNull;
  if (group == null) return;

  final progress = ValueNotifier<(int, int)>((0, 0));
  final cancel = ExportCancelToken();
  // Not awaited: the dialog stays until we pop it below.
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ProgressDialog(progress: progress, cancel: cancel),
  );

  try {
    final photos = await ref.read(subjectPhotosProvider(courseKey).future);
    final entries = buildExportPlan(
      subjectItems: photos,
      generalItems: [
        for (final g in ref.read(subjectGeneralProvider(courseKey))) g.item,
      ],
      view: view,
      schedule: ref.read(examScheduleProvider),
      slots: ref.read(classSlotsProvider),
    );
    if (entries.isEmpty) {
      throw const ExportException('There is nothing to export in this view.');
    }
    final dir = await ref.read(exportDirectoryProvider)();
    final gallery = ref.read(gallerySourceProvider);
    final result = await runPdfExport(
      entries: entries,
      title: group.title,
      codes: group.courseCodes.join(' · '),
      portionLabel: _portionLabel(view),
      dir: dir,
      fileName: 'Backbench_${courseKey}_${_portionToken(view)}.pdf',
      // Android shrinks each photo to ~1600 px natively first, so we never
      // decode a full 50 MP original in Dart (that can run a phone out of
      // memory). Slot 99 keeps this temp file apart from the scanner's.
      load: (id) async {
        final path = await gallery.analysisImagePath(
          id,
          maxSide: exportMaxSide,
          slot: 99,
        );
        return path == null ? null : File(path).readAsBytes();
      },
      cancel: cancel,
      onProgress: (d, t) => progress.value = (d, t),
    );
    if (navigator.canPop()) navigator.pop(); // close the dialog
    if (result.skipped > 0) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${result.skipped} photo${result.skipped == 1 ? ' was' : 's were'} '
            'left out (deleted or unreadable).',
          ),
        ),
      );
    }
    await ref
        .read(pdfSharerProvider)
        .sharePdf(
          result.path,
          subject: '${group.title} - ${_portionLabel(view)}',
        );
  } on ExportCancelled {
    if (navigator.canPop()) navigator.pop();
    messenger.showSnackBar(const SnackBar(content: Text('Export cancelled.')));
  } on ExportException catch (e) {
    if (navigator.canPop()) navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  } catch (e, st) {
    // Never fail silently: log it, tell the student something went wrong.
    debugPrint('PDF export failed: $e\n$st');
    if (navigator.canPop()) navigator.pop();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Could not create the PDF. Please try again.'),
      ),
    );
  } finally {
    progress.dispose();
  }
}

class _ProgressDialog extends StatefulWidget {
  const _ProgressDialog({required this.progress, required this.cancel});
  final ValueNotifier<(int, int)> progress;
  final ExportCancelToken cancel;

  @override
  State<_ProgressDialog> createState() => _ProgressDialogState();
}

class _ProgressDialogState extends State<_ProgressDialog> {
  bool _cancelling = false;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Creating PDF'),
    content: ValueListenableBuilder<(int, int)>(
      valueListenable: widget.progress,
      builder: (context, p, _) {
        final (done, total) = p;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
              color: Accents.yellow,
              value: total == 0 ? null : done / total,
            ),
            const SizedBox(height: 12),
            Text(
              _cancelling
                  ? 'Cancelling...'
                  : total == 0
                  ? 'Getting ready...'
                  : done >= total
                  ? 'Putting the pages together...'
                  : 'Preparing photo $done of $total',
            ),
          ],
        );
      },
    ),
    actions: [
      OutlinedButton(
        onPressed: _cancelling
            ? null
            : () {
                widget.cancel.cancel();
                setState(() => _cancelling = true);
              },
        child: const Text('Cancel'),
      ),
    ],
  );
}
