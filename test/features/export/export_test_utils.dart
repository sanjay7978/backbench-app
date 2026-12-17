import 'dart:typed_data';

import 'package:backbench/core/db/app_database.dart';
import 'package:backbench/core/db/enums.dart';
import 'package:image/image.dart' as img;

/// A real, tiny JPEG (the PDF package reads its size from the header).
Uint8List jpeg(int w, int h) =>
    Uint8List.fromList(img.encodeJpg(img.Image(width: w, height: h)));

MediaItem media(
  String id,
  DateTime? takenAt, {
  DocType? doc = DocType.board,
  MediaStatus status = MediaStatus.auto,
}) => MediaItem(
  assetId: id,
  takenAt: takenAt,
  source: MediaSource.camera,
  isScreenshot: false,
  status: status,
  docType: doc,
  userCorrected: false,
  pipelineVersion: 0,
  tags: const [],
);
