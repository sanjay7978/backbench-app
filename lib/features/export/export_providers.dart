import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a finished PDF to the Android share sheet. An interface so tests can
/// replace it (the real sheet needs a device).
abstract class PdfSharer {
  Future<void> sharePdf(String path, {required String subject});
}

class SharePlusPdfSharer implements PdfSharer {
  @override
  Future<void> sharePdf(String path, {required String subject}) =>
      SharePlus.instance.share(
        ShareParams(
          files: [XFile(path, mimeType: 'application/pdf')],
          subject: subject,
        ),
      );
}

final pdfSharerProvider = Provider<PdfSharer>((_) => SharePlusPdfSharer());

/// Where exports are written: the app cache folder (the system may clear it,
/// and the next export deletes the old file anyway).
final exportDirectoryProvider = Provider<Future<Directory> Function()>(
  (_) => getTemporaryDirectory,
);
