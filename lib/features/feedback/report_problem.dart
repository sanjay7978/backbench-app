import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/app_field.dart';

import 'package:share_plus/share_plus.dart';

import '../../app/app_info.dart';
import '../deadlines/reminders/background_hint.dart' show deviceInfoProvider;

/// Opens the system share sheet with a text. Behind an interface so tests can
/// replace it (the real sheet needs a device).
abstract class TextSharer {
  Future<void> shareText(String text);
}

class SharePlusTextSharer implements TextSharer {
  @override
  Future<void> shareText(String text) =>
      SharePlus.instance.share(ShareParams(text: text));
}

final textSharerProvider = Provider<TextSharer>((_) => SharePlusTextSharer());

/// The message people send. It holds only what is shown in the dialog: their
/// own words, the versions and the phone model. Never photos, the timetable or
/// text found in photos.
String problemReport({
  required String what,
  required String where,
  required String phone,
}) => [
  '$kAppName problem',
  what.trim(),
  '',
  reportDetails(where: where, phone: phone),
].join('\n');

String reportDetails({required String where, required String phone}) =>
    '$kAppName $kAppVersion · $where\n$phone';

/// Asks what went wrong, then lets the person choose how to send it (WhatsApp,
/// mail...). [where] is the screen they came from.
Future<void> showReportProblem(
  BuildContext context,
  WidgetRef ref, {
  required String where,
}) async {
  String phone;
  try {
    phone = await ref.read(deviceInfoProvider).describe();
  } catch (e) {
    debugPrint('Could not read the phone model: $e');
    phone = 'Unknown phone';
  }
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final what = await showDialog<String>(
    context: context,
    builder: (_) => _ReportDialog(
      details: reportDetails(where: where, phone: phone),
    ),
  );
  if (what == null) return;
  try {
    await ref
        .read(textSharerProvider)
        .shareText(problemReport(what: what, where: where, phone: phone));
  } catch (e, st) {
    debugPrint('Could not share the report: $e\n$st');
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not open the share menu.')),
    );
  }
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog({required this.details});
  final String details;

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _what = TextEditingController();

  @override
  void dispose() {
    _what.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    return AlertDialog(
      title: const Text('Report a problem'),
      scrollable: true, // keeps the field visible above the keyboard
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppField(
            'What went wrong?',
            top: 0,
            child: TextField(
              controller: _what,
              autofocus: true,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 12),
          Text('Also sent:\n${widget.details}', style: small),
          const SizedBox(height: 8),
          Text(
            'Your photos and timetable are not included. Send it to the '
            'person who gave you $kAppName.',
            style: small,
          ),
        ],
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _what.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, _what.text),
          child: const Text('Send'),
        ),
      ],
    );
  }
}
