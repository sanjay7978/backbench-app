# Pipeline v21 — blank images and lock screens (2026-12-23)

The scene model reads a black frame and a lock screen as a "blackboard", so
both reached the Inbox. Two rules in `decide/junk_rules.dart` ignore them
before the score counts:

- **Blank image**, any source: outside the R-E3 brightness limits, below the
  R-E1 blur limit and fewer than 10 characters of text. All three are needed,
  because dark-mode notes are just as dark. Photos in a class slot are left to
  the score. The limits already existed; before, darkness only counted for
  camera photos.
- **Lock screen**, not for camera photos: a notification count (or "swipe to
  unlock") together with a "Mon, Dec 14" style date. Kept when the text has a
  course match or any academic word, e.g. a quiz notice. English only.

Ignored photos can still be rescued in Settings → Ignored photos.

## Eval (410 labelled photos, with syllabi)

| metric | v20 | v21 |
|---|---|---|
| study recall | 85.7% | 85.7% |
| study precision (auto) | 100% | 100% |
| course accuracy (auto) | 100% | 100% |
| review rate | 19.0% | 17.6% |

6 photos leave review (2 blank, 4 lock screens), all labelled not-study. The
rules match 11 photos in all, none of them study. C1, C10 and C11 improve; no
scenario gets worse.
