import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_sheet.dart';
import 'screenshot_import_controller.dart';

/// "Use screenshots" on the import page: picks them, shows progress, and opens
/// the review page.
class ScreenshotCard extends ConsumerStatefulWidget {
  const ScreenshotCard({super.key});

  @override
  ConsumerState<ScreenshotCard> createState() => _ScreenshotCardState();
}

class _ScreenshotCardState extends ConsumerState<ScreenshotCard> {
  @override
  void initState() {
    super.initState();
    // After the first frame: providers must not change while building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _go(_controller.resumeLost());
    });
  }

  ScreenshotImportController get _controller =>
      ref.read(screenshotImportProvider.notifier);

  Future<void> _go(Future<bool> reading) async {
    if (await reading && mounted) context.go('/import/review');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(screenshotImportProvider);
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    const ink = Accents.ink; // the card is light blue in dark mode too
    final problem = switch (state.status) {
      ScreenshotImportStatus.notRecognised =>
        'No VTOP timetable found in those pictures. Check that the table is '
            'fully visible and the text is sharp.',
      ScreenshotImportStatus.failed =>
        'Those pictures could not be read. Try again, or paste the text.',
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          color: Accents.sky,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: InkWell(
            onTap: state.isReading
                ? null
                : () => _go(_controller.pickAndRead()),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 14,
                children: [
                  const AppIcon(AppIcons.image, size: 28, color: ink),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        Text(
                          state.isReading
                              ? 'Reading ${state.done + 1} of ${state.total}'
                              : 'Use screenshots',
                          style: text.titleMedium!.copyWith(color: ink),
                        ),
                        if (state.isReading)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                // Moving on its own until the first is done.
                                value: state.done == 0
                                    ? null
                                    : state.done / state.total,
                                minHeight: 6,
                                color: ink,
                                backgroundColor: ink.withValues(alpha: 0.15),
                              ),
                            ),
                          )
                        else
                          Text(
                            'Pick one or more of VTOP’s Time Table page. They '
                            'are read on your phone.',
                            style: text.bodySmall!.copyWith(color: ink),
                          ),
                      ],
                    ),
                  ),
                  if (!state.isReading)
                    const AppIcon(AppIcons.forward, color: ink),
                ],
              ),
            ),
          ),
        ),
        if (problem != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              problem,
              style: text.labelMedium!.copyWith(color: c.bad),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            // Lines up with the text around it.
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => showAppSheet<void>(
              context,
              builder: (_) => const _WhichPages(),
            ),
            child: const Text('Which screenshots work?'),
          ),
        ),
      ],
    );
  }
}

class _WhichPages extends StatelessWidget {
  const _WhichPages();

  @override
  Widget build(BuildContext context) {
    final body = Theme.of(context).textTheme.bodyMedium!;
    return AppSheetBody(
      title: 'Which screenshots work?',
      children: [
        const SizedBox(height: 8),
        const Text('In VTOP, open Academics, then Time Table.'),
        const SizedBox(height: 16),
        const _Example(
          title: 'Course list',
          text: 'Names, rooms, teachers and slots. This alone is enough.',
          grid: false,
        ),
        const SizedBox(height: 12),
        const _Example(
          title: 'Weekly grid',
          text: 'Gives your classes and rooms, but no course names.',
          grid: true,
        ),
        const SizedBox(height: 16),
        Text(
          'If the page doesn’t fit, scroll and take another one. Pick them all '
          'together; rows that appear twice are fine.',
          style: body,
        ),
      ],
    );
  }
}

class _Example extends StatelessWidget {
  const _Example({required this.title, required this.text, required this.grid});
  final String title, text;
  final bool grid;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    return Row(
      spacing: 14,
      children: [
        CustomPaint(
          size: const Size(112, 76),
          painter: _TablePainter(grid: grid, line: c.line, mute: c.mute),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: styles.titleMedium),
              Text(text, style: styles.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

/// A small drawing of one of VTOP's two tables.
class _TablePainter extends CustomPainter {
  const _TablePainter({
    required this.grid,
    required this.line,
    required this.mute,
  });
  final bool grid;
  final Color line, mute;

  /// Occupied cells of the drawn grid, as (column, row).
  static const _classes = {(1, 1), (2, 1), (4, 2), (1, 3), (3, 3), (5, 4)};

  @override
  void paint(Canvas canvas, Size size) {
    final frame = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(10),
    );
    canvas.save();
    canvas.clipRRect(frame);
    final columns = grid ? 6 : 4, rows = 5;
    final w = size.width / columns, h = size.height / rows;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, h),
      Paint()..color = grid ? line : Accents.sky,
    );
    final rule = Paint()
      ..color = line
      ..strokeWidth = 1;
    for (var r = 1; r < rows; r++) {
      canvas.drawLine(Offset(0, r * h), Offset(size.width, r * h), rule);
      for (var col = 0; col < columns; col++) {
        final cell = Rect.fromLTWH(col * w, r * h, w, h);
        if (grid && _classes.contains((col, r))) {
          canvas.drawRect(cell.deflate(1), Paint()..color = Accents.coral);
        } else if (!grid) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                cell.left + 4,
                cell.center.dy - 2,
                w * (col == 1 ? 0.8 : 0.5),
                4,
              ),
              const Radius.circular(2),
            ),
            Paint()..color = mute,
          );
        }
      }
    }
    for (var col = 1; col < columns; col++) {
      canvas.drawLine(Offset(col * w, 0), Offset(col * w, size.height), rule);
    }
    canvas.restore();
    canvas.drawRRect(
      frame,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_TablePainter old) =>
      old.grid != grid || old.line != line || old.mute != mute;
}
