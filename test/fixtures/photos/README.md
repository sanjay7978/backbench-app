# Eval photo set

Ground truth for the sorting pipeline (docs/pipeline.md, "Evaluation harness
and targets"). The photos are personal gallery images: they stay on this Mac
(git-ignored); only `labels.csv` and this file are committed. Each file is a
copy named `<gallery asset id>__<original file name>`; the original is still
in the phone's gallery, and the harness scans the original.

## labels.csv

| column | meaning |
| --- | --- |
| `file` | `<asset id>__<name>` in this folder |
| `source` | where it really came from: `camera`, `screenshot`, `whatsapp`, `otherChat`, `download`, `other` |
| `taken_at` | when the phone says it was taken (UTC, from MediaStore) |
| `is_study` | `1` = class material a student would want before CAT/FAT; `0` = anything else |
| `course` | course code of the user's current timetable (`BCSE301L`, `BCSE301P`...) when `is_study = 1`; `GENERAL` = belongs to several of the user's courses (exam timetable); `OTHER` = study material of no current course (a friend's subject, a generic topic); `PREV` = study material from an earlier semester; empty when `is_study = 0` |
| `type` | see below |
| `duplicate_of` | `file` of the better copy when this is a near-copy (burst, same forward twice); empty otherwise. Consecutive slides with different text are NOT duplicates |
| `scenario_ids` | scenario rows from docs/pipeline.md, `;`-separated (e.g. `A1;B3`) |

`type` values: `lecture` (board, slide, projected screen during class),
`notes` (handwritten or own notes), `course_info` (syllabus, course plan,
rubric, assessment table, office hours), `announcement` (quiz/CAT/FAT/deadline
date, weightage), `practice` (question paper, PYQ, question bank),
`reference` (textbook page, handout, NPTEL/YouTube/web article on a topic),
`code` (lab code or output), `portal` (VTOP marks, attendance, timetable,
FFCS), `document` (hall ticket, receipt, ID), `chat`, `meme`, `social`,
`person`, `food`, `scene`, `other`.

## How the metrics read these labels (tools/eval.py)

- Study material that should be **kept** = `is_study = 1` and `course` is not
  `PREV`. `PREV` rows count as photos that should not be filed (the app is
  for the current semester).
- Course accuracy is graded on rows with a real course code.
- The draft labels are machine pre-labels (a vision model looking at each photo); every row must
  be checked by a person before the numbers are trusted.
