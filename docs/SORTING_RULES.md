# Sorting Rules — how a gallery image becomes a subject item

> Spec for the ingestion + assignment pipeline (M2–M3). Implement this as pure Dart where possible (`lib/features/ingestion/`), with every threshold in one constants file (`ingestion_config.dart`) so they can be tuned from eval results. Every rule below has an ID (R-xx) — reference it in code comments and tests.

---

## 0. Overview

```
Gallery asset
  → A. Read metadata            (no pixels yet — cheap)
  → B. Detect source            camera / screenshot / whatsapp / shared / download / other
  → C. Hard excludes            videos, stickers, tiny, outside semester, paused periods…
  → D. Time match               which session (if any) was running when it was taken
  → E. Quality                  blur, too dark, duplicates/bursts
  → F. Study-material check     board / slide / notes / document vs selfie / meme / random
  → G. OCR + text normalisation
  → H. Score every class        class id, course code, slot, faculty, title, time, keywords, neighbours
  → I. Decide                   auto-file / Inbox / General / ignore
  → J. Doc type                 board, slide, syllabus, rubric, schedule, important topics…
  → K. Exam portion tag         CAT-1 / CAT-2 / FAT
  → L. Date extraction          suggest deadline cards (never auto-create)
  → M. Learn from corrections
```

Final status of every asset is exactly one of:

| status | meaning |
|---|---|
| `auto` | filed into a class automatically |
| `user` | filed or moved by the user (never overridden by the pipeline) |
| `inbox` | probably study material, but class unsure → user decides |
| `general` | study material that belongs to several/all subjects (e.g. full exam timetable) |
| `duplicate` | near-copy of a better image; hidden but linked to it |
| `ignored` | not study material (selfie, meme, random photo) |
| `excluded` | never processed (video, sticker, outside semester…) |

**Golden rule (R-00):** if `user_corrected = true`, the pipeline never changes that item's class, status or doc type again — not on re-scan, not on timetable re-import, not on model upgrade.

---

## A. Metadata to read (per asset, from `photo_manager`)

| field | source | notes |
|---|---|---|
| `asset_id` | AssetEntity.id | stable key |
| `type` | image / video / audio | |
| `mime` | mimeType | jpeg, png, heic, webp, gif |
| `width`, `height` | | |
| `create_dt` | createDateTime | when the file appeared on the phone |
| `exif_dt` | EXIF `DateTimeOriginal` (read lazily) | when the camera actually took it |
| `modified_dt` | modifiedDateTime | edits/crops change this |
| `relative_path` | relativePath (Android) | e.g. `DCIM/Camera/`, `Pictures/Screenshots/` |
| `bucket` / album name | | |
| `camera_make/model` | EXIF | present for camera photos, absent for screenshots/WhatsApp |
| `orientation` | | |

**R-A1 — Taken time.** `taken_at = exif_dt ?? create_dt` for camera photos; `create_dt` for screenshots; for WhatsApp/shared see R-B3. Always convert to `Asia/Kolkata`.

**R-A2 — Edited photos.** If `modified_dt` differs from `taken_at`, still use `taken_at` (cropping a board photo at night must not move it out of its class slot).

---

## B. Source detection

Evaluate in this order; first match wins.

| ID | source | condition |
|---|---|---|
| R-B1 | `screenshot` | `relative_path` contains `Screenshots` (any case) **or** file name starts with `Screenshot` **or** (no camera EXIF **and** dimensions equal the device screen size or a common phone screen ratio ≥ 1.9:1 portrait, PNG) |
| R-B2 | `camera` | `relative_path` starts with `DCIM/Camera` or `DCIM/` **or** camera EXIF present |
| R-B3 | `whatsapp` | path contains `WhatsApp Images` or `com.whatsapp` (incl. `Sent/`) — receive time ≠ class time; use `exif_dt` only if present (WhatsApp usually strips it) |
| R-B4 | `telegram` / `other_chat` | path contains `Telegram`, `Signal`, `Instagram`, `Snapchat` |
| R-B5 | `download` | path contains `Download` |
| R-B6 | `shared` | arrived via Android share sheet into Backbench |
| R-B7 | `in_app` | taken with Backbench's own camera button → class already known |
| R-B8 | `other` | everything else |

**Time-trust per source (R-B9):**

| source | time signal usable? |
|---|---|
| camera, in_app | ✅ yes (strong) |
| screenshot | ⚠️ weak — only as a small bonus if inside a session window (people screenshot slides on their phone during class) |
| whatsapp, telegram, download, shared, other | ❌ no — content only (unless real EXIF time exists) |

---

## C. Hard excludes (status = `excluded`, never OCR'd)

| ID | rule |
|---|---|
| R-C1 | `type` is video or audio |
| R-C2 | GIF, or WebP from WhatsApp `Stickers` folder |
| R-C3 | shortest side < 300 px |
| R-C4 | `taken_at` before semester start − 7 days or after semester end + 30 days (semester dates from the academic calendar / periods table; if unknown, use first and last day of the timetable's semester months) |
| R-C5 | inside a `pause` period (exam/holiday mode) **and** source is camera — screenshots inside pause periods are still processed (exam schedules arrive then) |
| R-C6 | folder on the user's "never scan" list (settings) — default list: `Instagram`, `Snapchat`, `Pinterest`, `Memes`, any hidden folder |
| R-C7 | already processed and unchanged (same asset_id + same modified_dt) |
| R-C8 | asset deleted from gallery → delete our row (and its links) |

---

## D. Time match (camera photos; weak bonus for screenshots)

Sessions come from the `sessions` table (weekday, start_min, end_min, class_id, kind TH/LO/SS).

**Windows (R-D1):**

```
core window  = [start, end]                       → time_score = 1.0
early grace  = [start − 10 min, start)            → time_score = 0.6
late grace   = (end, end + 15 min]                → time_score = 0.7   (board photo right after class is very common)
```

**R-D2 — Merge back-to-back sessions of the same class** (L37+L38, F1 then TF1 on different days are NOT merged) into one block before matching, so a 2-hour lab is one window.

**R-D3 — Overlapping windows** (late grace of class A overlaps early grace of class B, e.g. 08:50–09:00): give both candidates their time_score; the closer edge wins a +0.1 tie-break. Never auto-file on time alone in an overlap — require a content signal (R-I3).

**R-D4 — No session at that time** (gap, lunch, evening, Sunday): time_score = 0 for all classes. The photo is still processed — content decides (extra classes, makeup classes, friend's notebook at night).

**R-D5 — Saturday/Sunday or a weekday with no timetable entry but a session today in `extra_sessions`** (future feature: user adds "extra class Saturday 10am BCSE305L") → treat like a normal session.

**R-D6 — Phone clock sanity:** if `taken_at` is in the future or before 2020 → time_score = 0, flag `clock_suspect`.

**R-D7 — Screenshot bonus:** screenshots inside a core window get time_score × 0.3 (weak), never more.

---

## D2. Class-presence gate — "was I actually in class, and is this a class photo?"

A photo taken during class time is NOT automatically a class photo (holidays, skipped classes, cancelled classes, leave). Time may only decide on its own when these checks pass.

| ID | rule | effect |
|---|---|---|
| R-D2.1 | **Visual check:** the image must look like study material — on-device image labelling (v1.5: ML Kit Image Labeling base model; v2: MobileCLIP zero-shot) gives `visual_type ∈ {board, slide/projector, paper_notes, document}` with confidence ≥ 0.5, **or** OCR text ≥ 40 chars | required for time-only auto-filing (R-I4) |
| R-D2.2 | **Personal-photo labels** (person/selfie, food, pet, scenery, vehicle, party…) dominate the labels | `ignored`, time signal discarded |
| R-D2.3 | **Academic-calendar holidays** (from the periods table, `kind = holiday`, auto-imported later; manual for now) | treated like a pause period for camera photos (same as R-C5) |
| R-D2.4 | **Location (privacy-safe):** if EXIF GPS exists, compute distance to VIT Vellore campus centre on device; > 2 km → `off_campus = true` → `s_time = 0`. Store only the boolean, never coordinates. No GPS → no effect | removes home/trip photos |
| R-D2.5 | **Day-level presence:** for each calendar day, if ≥ 3 camera photos were taken in class windows and **none** passes R-D2.1 while ≥ 2 hit R-D2.2 → mark the day `likely_absent`; all time-only decisions that day become `ignored`/`inbox` | handles skipped days |
| R-D2.6 | **Class cancelled today:** user taps a session on Home → "Cancelled today" → that session instance is excluded from time matching (later: shared to the class space and confirmed by classmates) | |
| R-D2.7 | **Personal leave / on-duty:** user sets a date range ("I'm away 20–24 Dec") → `periods(kind = pause, scope = personal)` | same as R-C5 |
| R-D2.8 | **Lecture cluster bonus:** ≥ 2 photos within the same class window that pass R-D2.1 → presence confirmed for that session; other low-text photos in the same window may then be time-filed (diagram-only boards) | |

Order inside the pipeline: run R-D2.3/R-D2.4/R-D2.6/R-D2.7 right after section D (metadata only, cheap); run R-D2.1/R-D2.2 after OCR + labelling; run R-D2.5/R-D2.8 after the whole day's batch is processed (re-evaluate that day's `auto`/`inbox` items that relied on time only).

---

## D3. Model roadmap (how "ML" enters this pipeline)

| version | component | notes |
|---|---|---|
| v1 | rules + weighted score (H, I) | no training data needed; every decision explainable |
| v1.5 | ML Kit Image Labeling (on-device, free) for R-D2.1/R-D2.2 | check its label list for board/whiteboard/paper/screen/text-like labels; map labels → visual_type in one config table |
| v2 | **learned assigner**: logistic regression (or small gradient-boosted trees trained offline, exported as weights/JSON) over the same signal vector from H + D2, trained on the `corrections` table + hand-labelled eval set | replaces the hand weights in R-H11; keep the rule version as the baseline for the ablation table |
| v2 | MobileCLIP zero-shot (ONNX/TFLite) for visual_type | better than labels for boards/slides; lazy-download the model on Wi-Fi to keep the APK small |
| v2 | MiniLM/e5 sentence embeddings for `s_kw` | replaces TF-IDF |

---

## E. Quality & duplicates

Work on a 512-px-long-side grayscale thumbnail in an isolate.

| ID | rule | action |
|---|---|---|
| R-E1 | Laplacian variance < `BLUR_HARD` (start 40) | `ignored` (unless OCR later finds ≥ 30 chars — then keep, flag `blurry`) |
| R-E2 | Laplacian variance in [`BLUR_HARD`, `BLUR_SOFT`=100) | keep, flag `blurry` (lower priority in PDF export) |
| R-E3 | mean brightness < 25 or > 245 (0–255) | `ignored` (pocket shots, blank frames) |
| R-E4 | **Burst/duplicate:** dHash/pHash Hamming distance ≤ 6 **and** taken within 10 minutes of each other | group; keep the one with the highest blur score as primary; others → `duplicate` linked to primary |
| R-E5 | Cross-source duplicate (same board photo in camera + WhatsApp from a friend): Hamming ≤ 8, any time gap | keep the camera original; WhatsApp copy → `duplicate` |

Thresholds are starting values — tune them on the eval set.

> **Amended 2026-12-16 after device eval (v9):** R-E1 and R-E3 apply to **camera photos only** — screenshots and forwarded images are sharp by nature, and dark-mode chats or white document pages must reach OCR. For R-F9 evidence, R-J5 counts only when ≥ 2 **numbered** question lines (`Q1 …`, `2) …`) also carry a question cue (`?`, explain, define, derive…); plain lines ending in `?` are everyday chat.


---

## F. Is it study material?

v1 = heuristics. v2 = MobileCLIP zero-shot behind the same interface `StudyMaterialClassifier` returning `{is_study: bool, confidence, visual_type}` where `visual_type ∈ {board, slide, paper_notes, document, screenshot_text, chat_screenshot, person, meme, scene, other}`.

**v1 heuristics (run after OCR, since text is the best signal):**

| ID | rule | result |
|---|---|---|
| R-F1 | ML Kit face detection: a face covers > 8% of the image | `person` → `ignored` (unless OCR text ≥ 150 chars, e.g. photo of faculty in front of a full board → keep). **Gate:** detection runs only if a person-group label has conf >= 0.3 or OCR text < 150 chars; otherwise `faceRatio` is stored as null (tag `face_skipped`), meaning "not needed" = no dominant face. |
| R-F2 | OCR text ≥ 40 characters **or** ≥ 4 lines | likely study material |
| R-F3 | camera photo inside a core window with little text (< 40 chars) | still keep as `board` candidate — diagrams and handwriting give little OCR text |
| R-F4 | camera photo, no session window, < 40 chars, no academic keyword | `ignored`. **Amended 2026-12-16 after device eval:** outside any session window, a camera photo with text but no *academic evidence* (see R-F9) is `ignored` whatever the text length. Inside a window the evidence bar is lower (1 academic keyword **or** 1 specific title token, since the time already says "class"); if the presence gate fails (R-I4) **and** the photo has text but not even that → `ignored` (was Inbox when ≥ 15 chars). Photos that pass the gate (board/slide label or ≥ 40 chars in window) are unchanged. |
| R-F5 | screenshot with < 20 chars | `ignored` |
| R-F6 | **chat screenshot** (contains WhatsApp/Telegram UI cues: "Type a message", "online", "last seen", many `hh:mm` timestamps, "Forwarded") | keep **only** if it contains an academic keyword (list in J) or a course code; else `ignored` |
| R-F7 | meme cues: very large font short text (< 15 words) over a picture, or text like "when the", "me:", "POV" | `ignored` |
| R-F8 | screenshot of social apps (Instagram/YouTube UI cues: "Follow", "Subscribe", "likes", "views") without academic keyword | `ignored` |
| R-F10 | **registration / timetable screenshot** (added 2026-12-16, device eval): ≥ 3 of FFCS, registration, registered, class nbr, credits, course code, course title, allocation, slot, venue, faculty — and no exam/deadline word (quiz, CAT, FAT, assignment, submission, deadline, due, presentation, review, viva, exam, seating) | `ignored` — the timetable is already imported; without this, FFCS pages became `general` schedules (R-I2) |
| R-F9 | **(new 2026-12-16; amended 2026-12-16, second device eval)** non-camera sources (screenshot, whatsapp, download, otherChat, other, shared), after R-F5..R-F8 | study material only with *academic evidence* = any of: a course code (or class id) of the user's timetable (after R-G2 repair); 1 *specific* title token (R-H5) on its own (e.g. penetration, cryptography); a full course-title phrase (2+ words, or one specific word); a syllabus (R-J1) or rubric (R-J2) page. Generic academic keywords (quiz, module, important, sir...) are **not** evidence for these sources, however many; they count only for a camera photo inside a session window (lenient: 1 keyword is enough). Numbered questions (R-J5), schedules (R-J3) and important-topics (R-J4) no longer count on their own. Otherwise `ignored`, reason R-F9. R-F2 alone is not enough. |

**Academic keyword set (used across F, H, J)** — case-insensitive, word boundary:
`module, unit, syllabus, course, objective, outcome, text book, reference, CAT, FAT, DA, digital assignment, quiz, assignment, lab, experiment, record, viva, presentation, ppt, review, project, rubric, marks, weightage, deadline, due, submit, submission, exam, test, important, imp, question, define, explain, derive, prove, theorem, algorithm, diagram, example, slot, venue, faculty, prof, sir, ma'am`

Plus the *specific* words ≥ 4 letters of the user's course titles (e.g. *embedded, cryptography, privacy, penetration, vulnerability*) and the full course-title phrases. *(Amended 2026-12-16 after device eval: generic title words like data, security, software, engineering no longer count, see R-H5.)*

---

## G. OCR + text normalisation

**R-G1 — Engine:** ML Kit Text Recognition (Latin) on-device. Store raw text, per-block text and average confidence. Never send to cloud automatically (cloud OCR only on explicit user tap, see project brief).

**R-G2 — Normalise a copy for matching** (keep raw for display/search):
1. Uppercase; collapse whitespace; remove zero-width chars.
2. **Course-code repair:** find tokens matching the *loose* pattern
   `[A-Z0O5S]{3,4}\s?[0-9OISZB]{3}\s?[LPJE]` and fix common OCR confusions **only inside the digit part** (`O→0, I/l→1, S→5, Z→2, B→8`) and letter part (`0→O, 5→S`), then remove inner spaces → `BCSE 3O1L` becomes `BCSE301L`.
3. **Class-id repair:** `VL\s?\d{10,}` with same digit fixes.
4. **Slot tokens:** `\b(T?[A-G]{1,2}\d|L\d{1,2}|V\d{1,2}|[XYZW]\d{2})\b` (A1, TF1, TAA1, L37, V3, X11).
5. Strip punctuation for keyword matching; keep a version with punctuation for date parsing.

**R-G3 — FTS:** index raw OCR text + user note + voice-note transcript into FTS5.

---

## H. Scoring every class

For each class `c` in the active semester compute signals in [0, 1]:

| signal | ID | how |
|---|---|---|
| `s_classid` | R-H1 | normalised text contains `c.class_id` → 1 |
| `s_code` | R-H2 | text contains `c.course_code` exactly → 1. Base-code match with wrong suffix (`BCSE301` found, class is `BCSE301P`) → 0.5 for both L and P; resolve with R-H9 |
| `s_slot` | R-H3 | any of `c.slots` appears as a slot token → 0.6 (slots repeat across courses of other students, so it's weaker) |
| `s_faculty` | R-H4 | fuzzy match of faculty name: tokenise (`ARAVIN S M` → {aravin}); ignore tokens ≤ 2 chars and titles (dr, prof, mr, ms); match if any token ≥ 4 chars has Levenshtein ≤ 1 → 1 |
| `s_title` | R-H5 | title tokens (≥ 4 chars, minus stopwords like *and, of, the, systems, analysis, lab*). **Amended 2026-12-16 after device eval:** a token is *generic* if it is in a config list of common words (`genericTitleWords`: data, information, application(s), advanced, network(s), security, testing, coding, engineering, software, competitive, …) or appears in ≥ 2 of the user's (distinct) course titles; otherwise *specific*. Full title phrase → 1; ≥ 1 specific token found → share of the course's specific tokens found, min 0.6; only generic tokens → 0.5 if ≥ 2 distinct generic tokens of that course appear adjacent in the text ("network security"), else 0 |
| `s_time` | R-H6 | from section D (already reduced for screenshots; 0 for chat/download sources) |
| `s_kw` | R-H7 | cosine similarity between TF-IDF vector of OCR text and the class **keyword profile** (title tokens + syllabus text if added + OCR text of items the user confirmed/auto-filed with high confidence). Cap influence until the profile has ≥ 5 items (multiply by `min(1, n/5)`) |
| `s_neighbor` | R-H8 | another study item taken within ±20 min (same source group) is already filed to `c` with status `auto`/`user` → 1; within ±60 min → 0.5 |
| `s_recent_user` | R-H10 | user manually moved an item taken within ±60 min to `c` → 1 (the "remember last choice" rule) |

**R-H9 — Theory vs lab (same base code, e.g. BCSE301L / BCSE301P):**
1. If time matches one of them → that one.
2. Else words `lab, experiment, exercise, record, observation, viva, program output, aim:, procedure` → P (lab).
3. Else words `CAT, module, unit, syllabus` → L (theory).
4. Else → L, but mark `ambiguous_lp` (UI shows both under one course anyway).

**Weighted score (R-H11)** — start values, tune on evals:

```
score(c) = 6.0·s_classid
         + 3.0·s_code
         + 0.8·s_slot
         + 1.5·s_faculty
         + 1.2·s_title
         + 2.5·s_time
         + 2.0·s_kw
         + 1.0·s_neighbor
         + 1.5·s_recent_user
```

Keep the per-signal breakdown in the DB (`assign_debug` JSON) — it powers the "Why is this here?" sheet in the UI and the eval ablations.

---

## I. Decision

Let `best` and `second` be the top two scores.

| ID | condition | outcome |
|---|---|---|
| R-I1 | `s_classid = 1` for exactly one class | `auto` → that class (definitive) |
| R-I2 | text contains course codes of **≥ 3 different user classes** (exam schedule, full timetable, CAT seating list) | `general`, doc type `schedule`; link to all mentioned classes (many-to-many `media_links`), run date extraction per class |
| R-I3 | `best ≥ 3.0` **and** `best − second ≥ 1.0` | `auto` → best |
| R-I4 | camera photo in a core window of class c, no overlap (R-D3), no content signal pointing to another class (`s_code`/`s_title`/`s_faculty` of another class = 0), **AND the photo passes the class-presence gate (section D2)** | `auto` → c (time-only is allowed for camera photos — most board photos have no course code on them). If the presence gate fails: ignored when it looks personal; ignored when it has text but no academic evidence (R-F4 amended 2026-12-16); otherwise `inbox` |
| R-I5 | `best ≥ 1.5` but R-I3/R-I4 not met | `inbox` with top-2 suggestions shown as one-tap buttons |
| R-I6 | `best < 1.5` but study material (section F said yes) | `inbox`, no suggestion |
| R-I7 | not study material | `ignored` (visible under Settings → "Ignored photos" so the user can rescue) |
| R-I8 | **conflict:** time says class A but text has an exact course code of class B | code wins for screenshots; for camera photos → `inbox` with A and B as suggestions (rare, but e.g. a photo of a friend's notebook during class) |
| R-I9 | course code found that is **not** in the user's timetable (e.g. a friend's course, a previous semester) | ignore that code as a signal; if nothing else matches → `ignored` for screenshots, `inbox` for camera photos in a window |
| R-I10 | **(new 2026-12-16)** top two classes are the theory (L) and lab (P) of the same base code, `best ≥ 3.0`, and R-I3's margin fails only because of each other (no third class within the margin) | `auto` → the class chosen by R-H9 (time → lab words → theory words → default L, tag `ambiguous_lp`); `media_links` to **both** classes so it shows under the course either way |

Store `assign_confidence = sigmoid(best − 3)` and `assign_source` = the strongest signal name.

---

## J. Doc type

Evaluate rules top-down, first match wins. Use normalised text + source.

| doc_type | ID | rule |
|---|---|---|
| `syllabus` | R-J1 | ≥ 2 of: `course objectives`, `course outcomes`, `module 1`… `module 7`, `text book(s)`, `reference book(s)`, `L T P J C`, `mode of evaluation`, `prerequisite` |
| `rubric` | R-J2 | ≥ 2 of: `rubric`, `marks`, `weightage`, `component`, `CAT`, `DA`, `quiz`, `assessment`, `total`, plus a number/percentage pattern like `\d{1,2}\s?(marks|%)` |
| `schedule` | R-J3 | a date pattern (see L) **and** one of `quiz, CAT, FAT, DA, submission, deadline, due, presentation, review, viva, exam, test, lab exam` |
| `important_topics` | R-J4 | `important`, `imp`, `expected`, `focus on`, `will come`, `sure question`, `repeated` |
| `question` | R-J5 | ≥ 2 lines starting with `Q\d`, `\d+[.)]`, or containing `explain|define|derive|prove|differentiate|what is|write a`, or ending in `?` |
| `announcement` | R-J6 | chat screenshot (R-F6) with academic keyword, or `class cancelled|no class|extra class|venue changed|rescheduled|postponed` |
| `slide` | R-J7 | camera or screenshot; text mostly typed (ML Kit confidence ≥ 0.8), has a short title line on top + bullet-like lines, landscape/16:9 content box |
| `board` | R-J8 | camera photo, low OCR confidence (< 0.6) or little text, inside a session window |
| `notes` | R-J9 | camera photo of paper (portrait, light background, handwriting confidence low) outside the above |
| `document` | R-J10 | screenshot/download with long typed text not matching above (PDF page, VTOP page) |
| `other` | R-J11 | fallback |

An image may also get **tags** in addition to doc_type: `has_date`, `has_marks`, `blurry`, `handwritten`, `ambiguous_lp`, `clock_suspect`.

---

## K. Exam portion tag

From the `periods` table (`kind = exam`): CAT1, CAT2, FAT dates.

| ID | rule |
|---|---|
| R-K1 | `taken_at` < CAT-1 start → `CAT1` portion |
| R-K2 | CAT-1 end ≤ `taken_at` < CAT-2 start → `CAT2` portion |
| R-K3 | ≥ CAT-2 end → `post_CAT2` (FAT-only material) |
| R-K4 | FAT view shows all portions |
| R-K5 | doc types `syllabus`, `rubric` are pinned to **all** portions regardless of date |
| R-K6 | if exam dates are not set yet → no portion tag; UI shows "Set your CAT dates" prompt |
| R-K8 | camera photos taken inside an exam period are not time-matched (no classes on exam days); screenshots are still processed. Exam days themselves count as part of that exam's portion (end date inclusive) |
| R-K7 | non-camera items (WhatsApp, screenshots) use `taken_at` too — a forwarded board photo may arrive late; if its text contains a date of a class day, use that date instead (optional, v2) |

---

## L. Date extraction → deadline suggestions

**R-L1 — Patterns** (case-insensitive, IST):
- `18 Nov`, `18th November`, `Nov 18`, `18/11`, `18-11-2026`, `18.11.26`
- relative: `today, tomorrow, day after tomorrow, monday…sunday, next <day>, this <day>`
- VIT-specific: `next class` (= next session of that class), `before CAT-1` (= day before CAT-1 start)
- times: `9 am`, `14:00`, `after lunch` (= 14:00), slot names (`in F1` → that slot's start time)

**R-L2 — Year resolution:** a date without year → the next occurrence on or after `taken_at` (a "18/11" screenshot taken on 10 Nov means 18 Nov this year).

**R-L3 — Relative dates resolve against `taken_at`, not "now"** (a screenshot saying "quiz tomorrow" taken last week means last week's tomorrow — if that date is already past, don't suggest).

**R-L4 — Suggest a deadline card only if:** a date is found **and** an event word is within the same line or the next line (`quiz, CAT, FAT, DA, assignment, submission, deadline, due, presentation, review, viva, test, exam, lab exam, record`) **and** the resolved date is today or in the future.

**R-L5 — Kind** from the event word (quiz/DA/presentation/lab/exam/other). Title = the line containing the date, trimmed to 60 chars.

**R-L6 — Never auto-create.** Show "Add 'Quiz 2 — 18 Nov' to Embedded Systems?" with Add / Edit / Dismiss. Dismissed suggestions are remembered (same media + same date → never ask again).

**R-L7 — Duplicates:** if a deadline of the same class, same kind, same date already exists → don't suggest again; link this media as an extra source.

---

## M. Learning from corrections

| ID | rule |
|---|---|
| R-M1 | Any manual move sets `user_corrected = true`, `status = user`, `assign_source = user` and writes a row to `corrections(asset_id, from_class, to_class, at, signals_json)` — this is the eval dataset |
| R-M2 | Add the item's OCR text to the target class keyword profile; remove it from the old class profile |
| R-M3 | **Time-bias learning:** if the user moves ≥ 3 camera photos from the same weekday+slot to another class, store a per-user override `slot_override(weekday, start_min) → class_id` (e.g. timetable says F1 but the class actually runs in another slot/room this semester) |
| R-M4 | When the user moves one item, offer "Move the other 6 photos from this lecture too?" for items in the same ±20 min group |
| R-M5 | Items in `inbox` older than 14 days stay there (no auto-decision), but are excluded from the badge count after 30 days Since 0.9.2 the Inbox asks about at most 15 cards (dated notices of the last 7 days first, then newest); the rest wait in "Older photos", and the badge counts cards. |

---

## N. When to re-run

| trigger | what re-runs | never touches |
|---|---|---|
| App open (incremental scan) | A→L for new assets | `user_corrected` items |
| Timetable re-import | D, H, I for non-user items whose class changed/disappeared (those go to `inbox`, not deleted) | `user_corrected` items |
| Exam dates changed | K only | — |
| User correction | M, then H/I for neighbours within ±60 min that are still `auto`/`inbox` | `user_corrected` items |
| Pipeline/model version bump | full re-score of `auto`/`inbox`/`ignored` items (store `pipeline_version` per row) | `user_corrected` items |

---

## O. Performance rules

- R-O1 First launch: run A–D on **all** assets first (metadata only, seconds) and show "Found N likely class photos" immediately; then E→L in background batches of 25, newest first, with a progress bar.
- R-O2 OCR only assets that survived C and E.
- R-O3 All pixel work in isolates on downscaled images; never block the UI thread.
- R-O4 Cache thumbnails; cap cache size (Settings shows usage).
- R-O5 Process while charging when possible (WorkManager constraint), but never depend on it.

---

## P. Test cases (write these as unit tests with fake metadata + fake OCR text)

Using the fixture timetable (Winter 2026-27):

| # | input | expected |
|---|---|---|
| 1 | Camera photo, Mon 08:20, no text | `auto` → BCSE305L (A1, SJT617), doc `board`, R-I4 |
| 2 | Camera photo, Mon 08:55 (between A1 end 08:50+15 and F1 start 09:00−10) | overlap → needs content; with no text → `inbox` [BCSE305L, BCSE301L] |
| 3 | Camera photo, Tue 14:30, text "Experiment 4 AES key expansion" | L37+L38 merged block → `auto` → BCSE309P |
| 4 | Screenshot Sun 22:10, text "BCSE318L Data Privacy – Quiz 2 on 18 Nov, Module 3–4" | `auto` → BCSE318L, doc `schedule`, deadline suggestion Quiz · 18 Nov |
| 5 | WhatsApp image Wed 23:00, board photo, text "Penetration testing phases – reconnaissance, scanning" | content only → `s_title`+`s_kw` → `auto`/`inbox` BCSE319L depending on score (not lab: no lab words) |
| 6 | Screenshot of CAT-1 exam timetable listing BCSE301L, BCSE305L, BCSE309L, BCSE317L | `general`, doc `schedule`, linked to 4 classes, 4 deadline suggestions |
| 7 | Selfie, Thu 10:05 (inside G1 window), face 30% of frame, no text | `ignored` (R-F1) |
| 8 | Meme screenshot "POV: CAT tomorrow" | `ignored` (R-F7) — despite "CAT" |
| 9 | Screenshot "BCSE 3O1L Software Engineering rubric: DA 10 marks, Quiz 10 marks" | code repaired to BCSE301L → `auto` → BCSE301L, doc `rubric` |
| 10 | Camera photo Sat 10:00 (no class), text "Fourier… embedded timers" | content → BCSE305L via keywords, or `inbox` if profile < 5 items |
| 11 | Two identical board photos 5 s apart | one primary, one `duplicate` |
| 12 | Camera photo Fri 10:10 (TA1 BCSE305L window) but text contains "BCSE320L" | R-I8 conflict → `inbox` [BCSE305L, BCSE320L] |
| 13 | Screenshot "Software Engineering lab record submission next class" | base match → R-H9 lab words → BCSE301P; deadline = next BCSE301P session (Thu 15:51) |
| 14 | User moves item #5 to BCSE320L | `user_corrected`; re-scan never moves it back; keyword profile updated |
| 15 | Photo taken during a `pause` period (FAT week), camera | `excluded` (R-C5); a screenshot in the same week is processed |
| 16 | Course code BCSE302L (not in timetable) in a screenshot, nothing else | `ignored` (R-I9) |
| 17 | Camera photo Mon 08:20 (A1 window), labels = food, no text, on a date marked holiday | `excluded`/`ignored` (R-D2.3) — NOT filed to BCSE305L |
| 18 | Camera photo Mon 08:20, labels = food/plate, no text, normal working day | `ignored` (R-D2.2) |
| 19 | Camera photo Tue 09:10 (G1 window), EXIF GPS 300 km from campus | `s_time = 0` (R-D2.4) → content only → `ignored` if no study content |
| 20 | Wed: 4 camera photos in class windows, all labelled person/scenery | day `likely_absent` (R-D2.5); none time-filed |
| 21 | User marks Thu D1 "Cancelled today"; photo at 08:15 Thu with no text | not time-filed (R-D2.6) |
| 22 | Two photos in Fri C1 window: one slide with text, one diagram-only board (no text, label = whiteboard-ish low confidence) | first auto-filed; second time-filed thanks to cluster bonus (R-D2.8) → both BCSE317L |

---

## Q. Eval logging (for the README)

For every processed item store: source, all signal values, final decision, confidence, pipeline_version. With `corrections` this gives:
- auto-file accuracy = 1 − (corrected auto items / auto items)
- Inbox rate
- ablation: re-score the same items with time-only, code-only, time+code, all signals
- study-material precision/recall on a hand-labelled set of ~300 gallery images
