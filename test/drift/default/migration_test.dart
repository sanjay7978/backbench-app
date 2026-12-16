// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:backbench/core/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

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
}
