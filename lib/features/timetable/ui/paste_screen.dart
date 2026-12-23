import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../feedback/report_problem.dart';
import 'review_controller.dart';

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
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import timetable'),
        actions: [
          // Settings cannot be reached before a timetable is saved, and a
          // failing paste is the problem we most need to hear about.
          IconButton(
            tooltip: 'Report a problem',
            icon: const Icon(Icons.feedback_outlined),
            onPressed: () =>
                showReportProblem(context, ref, where: 'Import timetable'),
          ),
        ],
      ),
      // SafeArea keeps content clear of system bars; the Scaffold already
      // resizes for the keyboard.
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('1. Open VTOP → Academics → Time Table'),
              const SizedBox(height: 4),
              Text('2. Select all (long-press → Select all) and copy'),
              const SizedBox(height: 4),
              Text('3. Paste below'),
              const SizedBox(height: 12),
              // Expanded + expands:true makes the field fill the free space.
              Expanded(
                child: TextField(
                  controller: _text,
                  expands: true,
                  maxLines: null,
                  minLines: null,
                  textAlignVertical: TextAlignVertical.top,
                  keyboardType: TextInputType.multiline,
                  decoration: InputDecoration(
                    hintText: 'Paste the Time Table page text here',
                    border: const OutlineInputBorder(),
                    errorText: _error,
                    errorMaxLines: 4,
                  ),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'We never ask for your VTOP password.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _pasteFromClipboard,
                    icon: const Icon(Icons.content_paste),
                    label: const Text('Paste from clipboard'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _read,
                      child: const Text('Read timetable'),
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
