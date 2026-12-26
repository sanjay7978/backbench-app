import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_info.dart';
import '../../../app/theme.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/dashed_border.dart';
import '../../feedback/report_problem.dart';
import '../data/timetable_providers.dart';
import 'review_controller.dart';
import 'screenshot_card.dart';

class PasteScreen extends ConsumerStatefulWidget {
  const PasteScreen({super.key});

  @override
  ConsumerState<PasteScreen> createState() => _PasteScreenState();
}

class _PasteScreenState extends ConsumerState<PasteScreen> {
  // A controller lets us read and set the text field's content.
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose(); // controllers hold resources; always dispose them
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final t = data?.text;
      if (t == null || t.trim().isEmpty) {
        _snack('The clipboard is empty. Copy the VTOP page first.');
        return;
      }
      setState(() {
        _text.text = t;
        _error = null;
      });
    } catch (e, st) {
      debugPrint('Clipboard read failed: $e\n$st');
      _snack('Could not read the clipboard. Long-press the box and paste.');
    }
  }

  void _read() {
    final ok = ref
        .read(reviewControllerProvider.notifier)
        .loadFromPaste(_text.text);
    if (!ok) {
      setState(
        () => _error =
            'No timetable found. On the VTOP Time Table page, select all '
            'the text on the page, copy it, and paste it here.',
      );
      return;
    }
    setState(() => _error = null);
    context.go('/import/review');
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(activeTimetableProvider); // fills the gaps of a short paste
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final mute = text.bodyMedium!.copyWith(color: c.mute, height: 1.45);
    return Scaffold(
      appBar: AppHeader(
        title: kAppName,
        actions: [
          // Settings cannot be reached before a timetable is saved, and a
          // failing paste is the problem we most need to hear about.
          RoundIconButton(
            tooltip: 'Report a problem',
            icon: AppIcons.warning,
            onPressed: () =>
                showReportProblem(context, ref, where: 'Import timetable'),
          ),
        ],
      ),
      // SafeArea keeps content clear of system bars; the Scaffold already
      // resizes for the keyboard, and the list scrolls what no longer fits.
      body: SafeArea(
        child: SingleChildScrollView(
          clipBehavior: Clip.none, // keeps the shadow above the first bar
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Bars(),
              const SizedBox(height: 22),
              Text('Add your\ntimetable once', style: text.displaySmall),
              const SizedBox(height: 10),
              Text(
                '$kAppName sorts your photos using your class times. You can '
                'check everything before it is saved.',
                style: mute,
              ),
              const SizedBox(height: 16),
              const ScreenshotCard(),
              const SizedBox(height: 10),
              Text('Or paste the text', style: text.titleMedium),
              const SizedBox(height: 4),
              Text(
                'In VTOP, go to Academics, Time Table, select the whole page and '
                'copy it.',
                style: mute,
              ),
              const SizedBox(height: 12),
              CustomPaint(
                foregroundPainter: DashedBorder(c.line, radius: 22),
                child: SizedBox(
                  height: 140,
                  // expands:true makes the field fill the box.
                  child: TextField(
                    controller: _text,
                    expands: true,
                    maxLines: null,
                    minLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    keyboardType: TextInputType.multiline,
                    decoration: InputDecoration(
                      hintText: 'Paste the copied VTOP text here',
                      fillColor: c.card,
                      contentPadding: const EdgeInsets.all(16),
                      border: _box,
                      enabledBorder: _box,
                      focusedBorder: _box,
                    ),
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                  ),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    style: text.labelMedium!.copyWith(color: c.bad),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _pasteFromClipboard,
                      child: const Text('Paste'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: _read,
                      child: const Text('Read timetable'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  AppIcon(AppIcons.lock, size: 18, color: c.mute),
                  Flexible(
                    child: Text(
                      'We never ask for your VTOP password.',
                      style: text.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _box = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(22)),
  borderSide: BorderSide.none,
);

/// Decoration: five coloured bars lying over each other.
class _Bars extends StatelessWidget {
  const _Bars();

  // Distance from the left, right and top edge, and the colour.
  static const _bars = [
    (0.0, 56.0, 0.0, Accents.sky),
    (14.0, 42.0, 18.0, Accents.lilac),
    (28.0, 28.0, 36.0, Accents.mint),
    (42.0, 14.0, 54.0, Accents.coral),
    (56.0, 0.0, 72.0, Accents.yellow),
  ];

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 118,
      child: Stack(
        children: [
          for (final (left, right, top, color) in _bars)
            Positioned(
              left: left,
              right: right,
              top: top,
              height: 46,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      offset: Offset(0, -6),
                      blurRadius: 14,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
