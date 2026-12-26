# Contributing to Backbench

You don't need to write code to help.

## Without code

- **Report a photo it got wrong.** This helps most, because the sorting has
  mainly been tested on one person's gallery. Use the
  [wrong sort form](https://github.com/sanjay7978/backbench-app/issues/new?template=1-wrong-sort.yml).
- **Send a missing syllabus** with the
  [syllabus form](https://github.com/sanjay7978/backbench-app/issues/new?template=3-syllabus.yml).

Issues are public. Describe photos instead of attaching them, and leave out
names, register numbers and faces.

## With code

1. For anything bigger than a small fix, open an issue first, so we agree on the
   approach before you spend time on it.
2. Set the project up as in
   [Run it yourself](README.md#run-it-yourself). "Where to start reading", just
   below it, says which file does what.
3. Branch from `main` and keep one change per pull request.
4. Before you push, run what GitHub will run:

   ```bash
   dart format lib test integration_test tools test_driver
   flutter analyze
   flutter test
   ```

   If you changed the widgets, also run
   `./gradlew :app:testDebugUnitTest` inside `android/` (after one
   `flutter build apk --debug`, which creates the Gradle files).

## A few rules

- **Keep logic in plain Dart.** Parsers, scoring and dates have no Flutter
  imports, so they can be tested without a phone.
- **Don't fit the sorting to single photos.** Add a test for the case you fixed.
  If a rule can't handle a photo, write that down instead of moving a limit until
  it passes. All limits live in
  [`pipeline_config.dart`](lib/features/ingestion/pipeline_config.dart).
- **Never commit real photos or timetables.** Use the anonymised fixtures in
  `test/fixtures`.
- **Ask before adding a package.** The app must keep working for free, on the
  phone.
- **Don't copy code from GPL projects.** Backbench is MIT-licensed, and your
  contribution will be too.

## What it won't become

Backbench stays small on purpose. It won't log in to VTOP, track attendance or
grades, or have a social feed or daily quizzes.
