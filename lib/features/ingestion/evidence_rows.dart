// Maps pipeline results to `photo_evidence` rows (schema 7).

import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../../core/db/app_database.dart';
import 'decide/evidence.dart';
import 'decide/fusion.dart';
import 'decide/sorting_pipeline.dart';
import 'rules/source_rules.dart';

/// The full row for a photo that went through the fusion step.
PhotoEvidenceCompanion evidenceFromOutcome(
  SortOutcome o, {
  required int pipelineVersion,
  required DateTime at,
}) {
  final f = o.features;
  final fu = o.fusion;
  final top5 = [
    for (final c in fu.probs.where((c) => c.classId != otherStudy).take(5)) c,
    for (final c in fu.probs.where((c) => c.classId == otherStudy)) c,
  ];
  return PhotoEvidenceCompanion(
    assetId: Value(o.id),
    pipelineVersion: Value(pipelineVersion),
    updatedAt: Value(at.toUtc()),
    source: Value(f.source),
    tau: Value(f.tau),
    onHoliday: Value(f.onHoliday),
    inSlot: Value(f.inSlot),
    slotClassId: Value(f.slotClassId),
    slotCandidates: Value(jsonEncode(f.slotCandidates)),
    sceneAcademic: Value(f.sceneAcademic),
    scenePersonal: Value(f.scenePersonal),
    visualType: Value(f.visualType),
    blur: Value(f.blur),
    brightness: Value(f.brightness),
    ocrChars: Value(f.ocrChars),
    ocrLines: Value(f.ocrLines),
    ocrConf: Value(f.ocrConf),
    faceRatio: Value(f.faceRatio),
    selfie: Value(f.selfie),
    academicKwHits: Value(f.academicKwHits),
    specificTitleHits: Value(f.specificTitleHits),
    userCodeHits: Value(f.userCodeHits),
    foreignCodeHits: Value(f.foreignCodeHits),
    classIdHit: Value(f.classIdHit),
    chatCue: Value(f.chatCue),
    memeCue: Value(f.memeCue),
    socialCue: Value(f.socialCue),
    registrationCue: Value(f.registrationCue),
    dayLikelyAbsent: Value(f.dayLikelyAbsent),
    clusterConfirmed: Value(f.clusterConfirmed),
    sessionKey: Value(o.sessionKey),
    pStudy: Value(fu.pStudy),
    courseProbs: Value(jsonEncode([for (final c in top5) c.toJson()])),
    topClassId: Value(fu.topClassId),
    topP: Value(fu.topP),
    secondClassId: Value(fu.secondClassId),
    bucket: Value(fu.bucket.dbName),
    features: Value(jsonEncode(f.toJson())),
  );
}

/// A row for a photo that never reached the fusion step (hard exclude or
/// duplicate): only provenance, time trust and the bucket.
PhotoEvidenceCompanion evidenceWithoutScores({
  required String assetId,
  required IngestSource source,
  required bool hasTime,
  required PhotoBucket bucket,
  required int pipelineVersion,
  required DateTime at,
  bool clockSuspect = false,
}) => PhotoEvidenceCompanion(
  assetId: Value(assetId),
  pipelineVersion: Value(pipelineVersion),
  updatedAt: Value(at.toUtc()),
  source: Value(source.name),
  tau: Value(tauOf(source, clockSuspect: clockSuspect, hasTime: hasTime)),
  bucket: Value(bucket.dbName),
);
