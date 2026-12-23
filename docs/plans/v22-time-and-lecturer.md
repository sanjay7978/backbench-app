# Pipeline v22 — camera data, lecturer, glued words (2026-12-23)

Two real photos were left in the Inbox: a slide photographed inside the
ChatGPT app during class, and a forwarded slide with the lecturer's email.

- **Camera EXIF** (`rules/exif_rules.dart`, R-B2): a photo in a folder no rule
  recognises counts as a camera photo when its EXIF names a camera maker and
  its capture time is within 2 minutes of the gallery date. The class time then
  counts. Forwards and generated images have no such EXIF.
- **Lecturer named exactly** (`namesLecturer`): the VIT email or the full name
  counts like a course code for P(course), if the lecturer teaches the user one
  class only. A partial or misspelt name stays the medium clue it was.
- **Glued code names** (`course_match.dart`): FINDCELEBRITY also counts as the
  syllabus word CELEBRITY.
- **Computer screens**: a forwarded photo that is surely "screen" or "other"
  (together >= 0.9) is never filed on its own. A VTOP page was filed in one run
  because OCR happened to read a course code.
- WhatsApp arrival time still does not pick a class. The forwarded slide came
  during Embedded Systems but belongs to Information Security.

Evals now use the debug build, which is its own app (`.dev`).

## Eval (410 labelled photos, with syllabi)

| metric | v21 | v22 |
|---|---|---|
| study recall | 85.7% | 85.7% |
| study precision (auto) | 100% | 100% |
| course accuracy (auto) | 100% | 100% |
| auto-filed photos | 3 | 5 |
| right course offered | 66.7% | 83.3% |
| review rate | 17.6% | 17.3% |

A1, A8, B3, B5 and B20 improve. C11 and C12 lose one photo from pass to review,
the same laptop-screen photo (1000217322). No new failures.
