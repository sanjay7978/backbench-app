// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;
import 'generated/schema_v6.dart' as v6;
import 'generated/schema_v7.dart' as v7;
import 'generated/schema_v8.dart' as v8;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  // The following template shows how to write tests ensuring your migrations
  // preserve existing data.
  // Testing this can be useful for migrations that change existing columns
  // (e.g. by alterating their type or constraints). Migrations that only add
  // tables or columns typically don't need these advanced tests. For more
  // information, see https://drift.simonbinder.eu/migrations/tests/#verifying-data-integrity
  // TODO: This generated template shows how these tests could be written. Adopt
  // it to your own needs when testing migrations with data integrity.
  test('migration from v1 to v2 does not corrupt data', () async {
    // Add data to insert into the old database, and the expected rows after the
    // migration.
    // A v1 DB with a semester, class section and media item upgrades intact
    // (new columns come out null).
    final oldSemestersData = <v1.SemestersData>[
      const v1.SemestersData(
        id: 1,
        name: 'Fall 2026',
        importedAt: '2026-11-01T10:00:00.000',
        isActive: 1,
        rawPaste: 'raw',
      ),
    ];
    final expectedNewSemestersData = <v2.SemestersData>[
      const v2.SemestersData(
        id: 1,
        name: 'Fall 2026',
        importedAt: '2026-11-01T10:00:00.000',
        isActive: 1,
        rawPaste: 'raw',
      ),
    ];

    final oldCoursesData = <v1.CoursesData>[];
    final expectedNewCoursesData = <v2.CoursesData>[];

    final oldClassSectionsData = <v1.ClassSectionsData>[
      const v1.ClassSectionsData(
        classId: 'VL1',
        semesterId: 1,
        courseCode: 'BCSE305L',
        slots: '["A1"]',
        venue: 'SJT617',
      ),
    ];
    final expectedNewClassSectionsData = <v2.ClassSectionsData>[
      const v2.ClassSectionsData(
        classId: 'VL1',
        semesterId: 1,
        courseCode: 'BCSE305L',
        slots: '["A1"]',
        venue: 'SJT617',
      ),
    ];

    final oldSessionsData = <v1.SessionsData>[];
    final expectedNewSessionsData = <v2.SessionsData>[];

    final oldPeriodsData = <v1.PeriodsData>[];
    final expectedNewPeriodsData = <v2.PeriodsData>[];

    final oldMediaItemsData = <v1.MediaItemsData>[
      const v1.MediaItemsData(
        assetId: 'a1',
        takenAt: '2026-11-02T08:20:00.000',
        source: 'camera',
        isScreenshot: 0,
        width: 3000,
        height: 4000,
        classId: 'VL1',
        assignConfidence: 0.9,
        assignSource: 'time',
        status: 'auto',
        userCorrected: 0,
      ),
    ];
    final expectedNewMediaItemsData = <v2.MediaItemsData>[
      const v2.MediaItemsData(
        assetId: 'a1',
        takenAt: '2026-11-02T08:20:00.000',
        source: 'camera',
        isScreenshot: 0,
        width: 3000,
        height: 4000,
        classId: 'VL1',
        assignConfidence: 0.9,
        assignSource: 'time',
        status: 'auto',
        userCorrected: 0,
      ),
    ];

    final oldDeadlinesData = <v1.DeadlinesData>[];
    final expectedNewDeadlinesData = <v2.DeadlinesData>[];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.semesters, oldSemestersData);
        batch.insertAll(oldDb.courses, oldCoursesData);
        batch.insertAll(oldDb.classSections, oldClassSectionsData);
        batch.insertAll(oldDb.sessions, oldSessionsData);
        batch.insertAll(oldDb.periods, oldPeriodsData);
        batch.insertAll(oldDb.mediaItems, oldMediaItemsData);
        batch.insertAll(oldDb.deadlines, oldDeadlinesData);
      },
      validateItems: (newDb) async {
        expect(
          expectedNewSemestersData,
          await newDb.select(newDb.semesters).get(),
        );
        expect(expectedNewCoursesData, await newDb.select(newDb.courses).get());
        expect(
          expectedNewClassSectionsData,
          await newDb.select(newDb.classSections).get(),
        );
        expect(
          expectedNewSessionsData,
          await newDb.select(newDb.sessions).get(),
        );
        expect(expectedNewPeriodsData, await newDb.select(newDb.periods).get());
        expect(
          expectedNewMediaItemsData,
          await newDb.select(newDb.mediaItems).get(),
        );
        expect(
          expectedNewDeadlinesData,
          await newDb.select(newDb.deadlines).get(),
        );
      },
    );
  });

  // M2.5a (schema v3): a v2 database with data upgrades intact, existing
  // statuses keep working, and the new columns/tables get their defaults.
  test('migration from v2 to v3 keeps data and fills defaults', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.semesters,
          const v2.SemestersData(
            id: 1,
            name: 'Winter 2026',
            importedAt: '2026-11-01T10:00:00.000',
            isActive: 1,
          ),
        );
        batch.insert(
          oldDb.periods,
          const v2.PeriodsData(
            id: 1,
            semesterId: 1,
            kind: 'pause',
            name: 'FAT',
            startDate: '2026-12-14T00:00:00.000',
            endDate: '2026-12-20T00:00:00.000',
          ),
        );
        batch.insert(
          oldDb.mediaItems,
          const v2.MediaItemsData(
            assetId: 'a1',
            takenAt: '2026-11-02T08:20:00.000',
            source: 'camera',
            isScreenshot: 0,
            status: 'inbox',
            userCorrected: 0,
          ),
        );
        batch.insert(
          oldDb.assignmentEvents,
          const v2.AssignmentEventsData(
            id: 1,
            assetId: 'a1',
            source: 'time',
            at: '2026-11-02T08:21:00.000',
          ),
        );
      },
      validateItems: (newDb) async {
        final media = await newDb.select(newDb.mediaItems).getSingle();
        expect(media.assetId, 'a1');
        expect(media.status, 'inbox');
        expect(media.pipelineVersion, 0);
        expect(media.tags, '[]');
        expect(media.modifiedAt, isNull);
        expect(media.duplicateOf, isNull);
        expect(media.portion, isNull);

        final period = await newDb.select(newDb.periods).getSingle();
        expect(period.kind, 'pause');
        expect(period.scope, 'academic');

        final ev = await newDb.select(newDb.assignmentEvents).getSingle();
        expect(ev.assetId, 'a1');
        expect(ev.signalsJson, isNull);

        expect(await newDb.select(newDb.mediaLinks).get(), isEmpty);
        expect(await newDb.select(newDb.slotOverrides).get(), isEmpty);
        expect(await newDb.select(newDb.sessionExceptions).get(), isEmpty);
      },
    );
  });

  // M3a (schema v4): a v3 database with data upgrades intact; new columns are
  // null, class_keywords and media_fts exist and work.
  test('migration from v3 to v4 keeps data and adds FTS + keywords', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 4,
      createOld: v3.DatabaseAtV3.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.semesters,
          const v3.SemestersData(
            id: 1,
            name: 'Winter 2026',
            importedAt: '2026-11-01T10:00:00.000',
            isActive: 1,
          ),
        );
        batch.insert(
          oldDb.mediaItems,
          const v3.MediaItemsData(
            assetId: 'a1',
            takenAt: '2026-11-02T08:20:00.000',
            source: 'camera',
            isScreenshot: 0,
            ocrText: 'old text',
            status: 'inbox',
            userCorrected: 0,
            note: 'keep me',
            pipelineVersion: 4,
            tags: '["blurry"]',
          ),
        );
      },
      validateItems: (newDb) async {
        final media = await newDb.select(newDb.mediaItems).getSingle();
        expect(media.assetId, 'a1');
        expect(media.ocrText, 'old text');
        expect(media.note, 'keep me');
        expect(media.pipelineVersion, 4);
        expect(media.tags, '["blurry"]');
        expect(media.ocrBlocks, isNull);
        expect(media.labels, isNull);
        expect(media.faceRatio, isNull);
        expect(media.textNorm, isNull);

        expect(await newDb.select(newDb.classKeywords).get(), isEmpty);
        // The FTS table exists and accepts rows.
        await newDb.customStatement(
          "INSERT INTO media_fts(asset_id, ocr_text, note) "
          "VALUES ('a1', 'old text', 'keep me')",
        );
        final hit = await newDb
            .customSelect(
              "SELECT asset_id FROM media_fts WHERE media_fts MATCH 'keep'",
            )
            .get();
        expect(hit.single.read<String>('asset_id'), 'a1');
      },
    );
  });

  test(
    'migration from v4 to v5 keeps deadlines (allDay=true, updatedAt null)',
    () async {
      await verifier.testWithDataIntegrity(
        oldVersion: 4,
        newVersion: 5,
        createOld: v4.DatabaseAtV4.new,
        createNew: v5.DatabaseAtV5.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insert(
            oldDb.deadlines,
            const v4.DeadlinesData(
              id: 7,
              kind: 'quiz',
              title: 'Quiz 1',
              dueAt: '2026-11-18T00:00:00.000',
              isDone: 0,
              source: 'manual',
              reminders: '[]',
              notificationIds: '[]',
              createdAt: '2026-11-01T10:00:00.000',
            ),
          );
        },
        validateItems: (newDb) async {
          final d = await newDb.select(newDb.deadlines).getSingle();
          expect(d.id, 7);
          expect(d.title, 'Quiz 1');
          expect(d.allDay, 1); // raw schema-v5 row: bool is stored as 1
          expect(d.updatedAt, isNull);
          expect(await newDb.select(newDb.deadlineMedia).get(), isEmpty);
          expect(await newDb.select(newDb.dismissedSuggestions).get(), isEmpty);
        },
      );
    },
  );

  test('migration from v5 to v6 keeps periods (origin null)', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 5,
      newVersion: 6,
      createOld: v5.DatabaseAtV5.new,
      createNew: v6.DatabaseAtV6.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.semesters,
          const v5.SemestersData(
            id: 1,
            name: 'Fall 2026',
            importedAt: '2026-11-01T10:00:00.000',
            isActive: 1,
          ),
        );
        batch.insert(
          oldDb.periods,
          const v5.PeriodsData(
            id: 3,
            semesterId: 1,
            kind: 'exam',
            name: 'CAT1',
            startDate: '2026-09-22T00:00:00.000',
            endDate: '2026-09-27T00:00:00.000',
            scope: 'academic',
          ),
        );
      },
      validateItems: (newDb) async {
        final p = await newDb.select(newDb.periods).getSingle();
        expect(p.name, 'CAT1');
        expect(p.origin, isNull);
        expect(await newDb.select(newDb.academicDays).get(), isEmpty);
      },
    );
  });
  test('migration from v6 to v7 adds an empty photo_evidence table', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 6,
      newVersion: 7,
      createOld: v6.DatabaseAtV6.new,
      createNew: v7.DatabaseAtV7.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.mediaItems,
          const v6.MediaItemsData(
            assetId: 'a1',
            source: 'camera',
            isScreenshot: 0,
            status: 'inbox',
            userCorrected: 0,
            pipelineVersion: 11,
            tags: '[]',
          ),
        );
      },
      validateItems: (newDb) async {
        // Existing photos are kept; they get an evidence row on the next scan.
        expect(
          (await newDb.select(newDb.mediaItems).get()).single.assetId,
          'a1',
        );
        expect(await newDb.select(newDb.photoEvidence).get(), isEmpty);
        // The new table works, and deleting the photo cascades.
        await newDb
            .into(newDb.photoEvidence)
            .insert(const v7.PhotoEvidenceData(assetId: 'a1', bucket: 'auto'));
        expect(await newDb.select(newDb.photoEvidence).get(), hasLength(1));
        await newDb.customStatement('PRAGMA foreign_keys = ON');
        await newDb.delete(newDb.mediaItems).go();
        expect(await newDb.select(newDb.photoEvidence).get(), isEmpty);
      },
    );
  });

  test('migration from v7 to v8 adds an empty course_profiles table', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 7,
      newVersion: 8,
      createOld: v7.DatabaseAtV7.new,
      createNew: v8.DatabaseAtV8.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.semesters,
          const v7.SemestersData(
            id: 1,
            name: 'Winter 2026',
            importedAt: '2026-11-01T10:00:00.000',
            isActive: 1,
          ),
        );
        batch.insert(
          oldDb.classSections,
          const v7.ClassSectionsData(
            classId: 'VL1',
            semesterId: 1,
            courseCode: 'BCSE301L',
            slots: '["A1"]',
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.classSections).get(), hasLength(1));
        expect(await newDb.select(newDb.courseProfiles).get(), isEmpty);
        // The new table works, and deleting the class cascades.
        await newDb
            .into(newDb.courseProfiles)
            .insert(
              const v8.CourseProfilesData(
                classId: 'VL1',
                courseCode: 'BCSE301L',
                title: 'Software Engineering',
                component: 'theory',
                facultyShared: 0,
                modules: '[]',
                learnedTerms: '{}',
                updatedAt: '2026-11-01T10:00:00.000',
                version: 1,
              ),
            );
        expect(await newDb.select(newDb.courseProfiles).get(), hasLength(1));
        await newDb.customStatement('PRAGMA foreign_keys = ON');
        await newDb.delete(newDb.classSections).go();
        expect(await newDb.select(newDb.courseProfiles).get(), isEmpty);
      },
    );
  });
}
