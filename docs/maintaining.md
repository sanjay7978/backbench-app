# Maintaining Backbench

## Adding syllabi

The app downloads the syllabi of a person's courses from Supabase
(`supabase/course_syllabi.sql`). To add or change some, put one text file per
course in a folder, named by course code (`BCSE301L.txt`), and run
`python3 tools/syllabi/publish.py <folder>`, then again with `--publish`.

The text is what you get by copying a VIT syllabus PDF.
[sample_theory.txt](../test/fixtures/syllabus_synthetic/sample_theory.txt) and
[sample_lab.txt](../test/fixtures/syllabus_synthetic/sample_lab.txt) show the
layout. Publishing needs the project's service key, so contributors can send the
text in an issue instead.

## Making a release

1. Raise `version:` in `pubspec.yaml`, including the number after the `+`, and
   `kAppVersion` in `lib/app/app_info.dart`.
2. Write what's new for students in `CHANGELOG.md`, under
   `## <version> (<date>)`. It becomes the release notes, together with
   `tools/release_footer.md`.
3. Merge to `main`.
4. Run `tools/release.sh` to build and check the APK, or
   `tools/release.sh --publish` to also put it on GitHub Releases.

The signing key is not in this repo. The script expects it in
`~/.backbench/release/`.

## Updating the README pictures

Run `tools/readme/build.sh` after a visible change to the app (macOS, needs
Google Chrome and ffmpeg). It renders the app's real screens with made-up data,
runs the real sorter for the "three different answers" picture, and builds the
moving picture from `tools/readme/demo.html`.
