# Backbench

**Your VIT timetable, with every class photo and screenshot sorted into the
right subject automatically, ready for CAT and FAT.**

For VIT Vellore students on Android. A student project, not an official VIT app.

## Download

### [⬇ Download Backbench for Android](https://github.com/sanjay7978/backbench-app/releases/latest/download/Backbench.apk)

About 110 MB. Needs Android 7 or newer and a 64-bit phone (nearly every phone
since about 2017). There is no iPhone version.

1. Open the link on your phone and download `Backbench.apk`.
2. Tap the file. Android asks you to allow installs from your browser: allow it.
3. Play Protect may say it doesn't know the app, because it isn't on the Play
   Store. Choose **More details → Install anyway** if you trust this page.
4. Open Backbench. On a computer or phone, open VTOP → Academics → Time Table,
   select all, copy, and paste it into the app.
5. Allow access to **all** photos, so it can find your class photos.

**Updating:** the app tells you when there is a new version (from 0.9.3 on).
Download it and install it over the old one. Your data stays. Don't uninstall first, because that deletes it.

This is an early test version. Something wrong or missing? Use **Report a
problem** in the app's Settings to message the person who gave you Backbench, or
[open an issue](https://github.com/sanjay7978/backbench-app/issues), and please
don't attach photos with other people in them.

## What it does

- **Home:** today's classes, the next class with its room, and coming deadlines.
- **Sorts your gallery:** class photos and screenshots go to the right subject.
  Anything it isn't sure about waits in the **Inbox** for one tap.
- **Subjects:** photos by date and exam, important screenshots, and dates.
- **Search** the text inside your photos.
- **Deadlines:** type `quiz monday module 3`, get reminders.
- **Exam mode:** photos for CAT-1, CAT-2 or FAT, exported as one PDF.

## Your privacy

- Sorting happens on your phone. Your photos and the text in them are never
  uploaded, and there is no account or login.
- Backbench never asks for your VTOP password.
- Photos are never copied, moved or deleted. The app only remembers where each
  one belongs.
- It goes online to download the VIT academic calendar and the syllabi of your
  courses (it sends the course codes), and to ask GitHub for the newest version
  number. Google's on-device text
  recognition (ML Kit) may send usage statistics to Google, not your photos.
- To delete everything it stores: phone Settings → Apps → Backbench → Storage →
  Clear data.

## How the sorting works

Each photo collects evidence instead of passing or failing a chain of rules:

1. When and where it came from, checked against the timetable.
2. What it shows: a TinyCLIP image model on the phone (board, slide, notes, chat,
   food, ...).
3. Boards are found, straightened and cleaned with OpenCV, then read with ML Kit
   text recognition.
4. The text is compared with each course: code, title, faculty, room and
   syllabus topics (BM25).
5. Two scores, "is it study material?" and "which course?", decide between
   filing it, asking in the Inbox, and leaving it out.

The full design is in [docs/pipeline.md](docs/pipeline.md) and each step's
results are in [docs/plans](docs/plans).

### Results so far

Measured on a real phone with 410 labelled photos from one person. Only 7 of
them are current study photos, so read these as a direction, not a promise.

| | Result | Goal |
|---|---|---|
| Study photos kept | 85.7% | 97% |
| Auto-filed photos that are study material | 100% | 95% |
| Auto-filed into the right course | 100% | 97% |
| Photos that need a manual check | 17.3% | 10% |

## For developers

Flutter, Riverpod, go_router, drift (SQLite with full-text search), ML Kit, ONNX
Runtime and OpenCV.

```bash
cp config/backend.example.json config/backend.json   # may stay empty
flutter pub get
flutter test
flutter run --dart-define-from-file=config/backend.json
```

You need `cmake` (`brew install cmake`). The first build compiles OpenCV and
takes several minutes. Don't run two `flutter test` commands at once: they
overwrite each other's native libraries.

### Adding syllabi

The app downloads the syllabi of a person's courses from Supabase
(`supabase/course_syllabi.sql`). To add or change some, put one text file per
course in a folder, named by course code, and run
`python3 tools/syllabi/publish.py <folder>`, then again with `--publish`.

### Making a release

1. Raise `version:` in `pubspec.yaml`, including the number after the `+`, and
   `kAppVersion` in `lib/app/app_info.dart`.
2. Merge to `main`.
3. Run `tools/release.sh` to build and check the APK, or
   `tools/release.sh --publish` to also put it on GitHub Releases.

The signing key is not in this repo. The script expects it in
`~/.backbench/release/`.

## Third-party

The scene model is [TinyCLIP](https://github.com/microsoft/Cream/tree/main/TinyCLIP)
(MIT, see `assets/models/LICENSE-TinyCLIP.txt`). Other licences are listed in the
app under Settings → Licences.
