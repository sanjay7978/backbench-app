// Regression: the five photos pipeline v15 filed into a class by mistake
// (feature vectors only, no images or text). With the S7 photo type, chats
// go to review_keep and VTOP portal pages to General.

import 'dart:convert';
import 'dart:io';

import 'package:backbench/core/db/enums.dart';
import 'package:backbench/features/ingestion/decide/class_scoring.dart';
import 'package:backbench/features/ingestion/decide/doc_type.dart';
import 'package:backbench/features/ingestion/decide/evidence.dart';
import 'package:backbench/features/ingestion/decide/fusion.dart';
import 'package:backbench/features/ingestion/decide/photo_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw = jsonDecode(
    File('test/fixtures/sorting/type_regression_cases.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final cases = (raw['cases'] as List).cast<Map<String, dynamic>>();

  FusionDecision decide(Map<String, dynamic> c, {PhotoType? type}) {
    final f = PhotoFeatures.fromJson(
      Map<String, Object?>.from(c['features'] as Map),
    );
    final probs = [
      for (final p in c['course_probs'] as List)
        CourseProb(p['classId'] as String, 0, (p['p'] as num).toDouble()),
    ];
    final scores = [
      for (final p in probs)
        if (p.classId != otherStudy)
          ClassScore(
            ClassInfo(classId: p.classId, courseCode: 'XXXX000L', title: 't'),
            const {},
          ),
    ];
    return decideBucket(
      pStudy: pStudyOf(f),
      probs: probs,
      scores: scores,
      mentioned: const [],
      upper: '',
      photoType: type ?? f.photoType,
      courseHit: f.userCodeHits > 0 || f.classIdHit || f.specificTitleHits > 0,
    );
  }

  group('v15 wrong auto-files', () {
    for (final c in cases) {
      final id = c['asset_id'] as String;
      test(
        '$id ends in ${c['expect_bucket']}',
        skip: c['known_miss'] as String?,
        () {
          // Without the type guard the photo is filed (the v15 behaviour).
          expect(decide(c, type: PhotoType.material).bucket, PhotoBucket.auto);
          final r = decide(c);
          expect(r.bucket.dbName, c['expect_bucket']);
          expect(r.decision.classId, isNull);
          if (r.bucket == PhotoBucket.general) {
            expect(r.decision.status, MediaStatus.general);
            expect(r.decision.rule, 'type_portal');
          } else {
            expect(r.decision.status, MediaStatus.inbox);
            expect(r.flags, [announcementCandidate]);
          }
        },
      );
    }
  });

  test('chat that would be ignored stays ignored', () {
    final c = {...cases.first, 'p_study': 0.0};
    final f = Map<String, Object?>.from(c['features'] as Map)
      ..['photo_type'] = 'chat'
      ..['scene_academic'] = 0.0
      ..['ocr_chars'] = 3
      ..['academic_kw_hits'] = 0
      ..['specific_title_hits'] = 0
      ..['user_code_hits'] = 0
      ..['academic_evidence'] = false
      ..['text_match'] = 0.0
      ..['chat_cue'] = true;
    c['features'] = f;
    final r = decide(c);
    expect(r.bucket, PhotoBucket.ignore);
  });
}
