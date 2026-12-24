# Pipeline v23 — scene model fixes (2026-12-23)

A tester's Inbox held shoes, a meme, a notebook cover and a game score.

1. **Nine everyday scenes** (object, clothing, room, vehicle, cover, game,
   medical, phone screen, app page; `tools/eval/scene/add_scenes.py`). The
   model must pick one of its scenes, so without these an odd photo became a
   "document". The 20 older scenes are unchanged.
2. **Shrinking bug** (`scene_preprocess.dart`): photos were shrunk to 224 px by
   sampling a few pixels, which turned small text on a laptop screen into
   scribbles that look like a whiteboard. Now every pixel is averaged in, as the
   model was trained. In P6a these screens scored 0.04 because the benchmark ran
   on the Mac with proper shrinking; the app never matched it.

Tried and dropped: "ignore a photo with no clue to any class unless it looks
like a board". The score already ignores all of those, so it changed nothing.

## Eval (410 labelled photos, on the phone, with syllabi)

| metric | v22 | scenes only | scenes + shrinking fix |
|---|---|---|---|
| study recall | 85.7% | 85.7% | 85.7% |
| study precision (auto) | 100% | 100% | 100% |
| course accuracy (auto) | 100% | 100% | 100% |
| review rate | 17.3% | 16.3% | **8.8%** |
| photos in review | 71 | 67 | 36 |
| of them, the aptitude-test burst | 32 | 32 | 5 |

C3, C10, C11 and C12 improve, no scenario gets worse, and no photo newly enters
review. Most of the gain is one burst of 37 laptop photos; the other photos in
review go from 39 to 31.

## v24: updates now really re-read the photos

On the real app the Inbox did not shrink like in the eval. Phase 1 stamped every
row with the new pipeline version before phase 3 looked for rows with an older
one, so an app update re-read only photos without text. It also dropped the
stored scene result, and so did any re-check after a new timetable or syllabus;
sorting then fell back to the weaker ML Kit labels. The eval never showed it,
because it always starts with an empty database.

Now `assign_debug.read` holds the version that read the photo, and an unchanged
photo keeps its scene and board results on a re-check. Eval: same as v23. On the
developer's phone all 487 photos were read again, and likely class photos went
from 133 to 96.
