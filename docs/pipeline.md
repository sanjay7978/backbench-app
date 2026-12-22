# Backbench photo-sorting pipeline (final)

Dec 21, 2026 · @Sarath

## Summary

The final pipeline replaces hard yes/no gates with **evidence that every stage adds to, and one decision at the end**. Each photo gets two numbers, P(study) and P(course), built from time, source, scene, board, text, faculty, session and user feedback. Photos land in one of three buckets: auto-file, one-tap review, or ignore (always undoable). Nothing is silently deleted.

Target: **at least 97% recall on study material** with review prompts on under 10% of photos. Everything runs on the phone except an optional, opt-in vision-LLM step for the 5–10% of photos that are handwritten or ambiguous.

### Design principles

1. **Soft evidence, not hard gates.** A single weak signal (a person label, a missing course word, a soft photo) can lower a score but never drop a photo by itself. Hard excludes are kept only for things that can never be study material: videos, stickers, tiny images, never-scan folders.
2. **Find the board first.** Blur, OCR, face and label checks run on the detected board or screen region, not on the whole frame with heads and backpacks in it.
3. **Content beats the clock when content is strong.** The timetable is a prior. A slide that says “Phases of compiler” goes to Compiler Design even if it was shot in the DBMS slot.
4. **Courses are profiles, not titles.** Each course carries its code, title, syllabus module topics, faculty, venue and slots, and grows a vocabulary from its own filed photos.
5. **Read before you dedupe.** Duplicates are judged on image similarity **and** text similarity, after OCR (fixes R-E4).
6. **Photos come in sessions.** Shots taken minutes apart in one class share a course; one strong photo can carry its weak neighbours.
7. **Every correction teaches.** Review taps train a small per-user model on top of image embeddings.
8. **Measure everything.** A labelled test set and a metrics script decide every threshold. No threshold in this doc is final until the test set says so.

## Scenario catalogue

These are the 65 cases the sorter must handle, grouped by where they break things. The last column is the stage that handles each one (stages are specified below). Every row should have at least 5 photos in the test set.

### A. Where the photo came from and when

| # | Scenario | Risk | Expected result | Handled in |
| --- | --- | --- | --- | --- |
| A1 | Camera photo during class | None | Auto-file to that slot’s course | S2, S8 |
| A2 | Camera photo 0–10 min before / 0–15 min after class | Boundary | Course of the adjacent class, lower prior | S2 |
| A3 | Back-to-back classes, photo in the 10-min gap | Two candidates | Prior split between both; content decides | S2, S8 |
| A4 | Lab session (100 min), photo of a monitor or lab manual | Theory/lab confusion | Lab component of the course (e.g. BCSE301P) | S2, S7 |
| A5 | Extra class or rescheduled class not in timetable | No prior | Content only; user can add the extra class once | S2, S7 |
| A6 | Class cancelled / holiday, photo taken anyway | False prior | Prior off for that slot | S2 |
| A7 | Photo of a friend’s notebook taken in the evening | No prior | Content only | S7, S8 |
| A8 | WhatsApp forward of today’s board, received at night | Time = received, not taken | Same-day prior over today’s courses, content decides | S1, S2 |
| A9 | WhatsApp forward days later, before CAT/FAT | Weak time | Content only, tagged to exam period | S1, S7 |
| A10 | Same board photo received from 3 groups | Duplicates | One kept | S9 |
| A11 | Telegram / Instagram / Downloads image | Weak time | Content only | S1 |
| A12 | Screenshot of slides opened from VTOP, Drive or Classroom | Time = when viewed | Content only, small time bonus | S1, S7 |
| A13 | Screenshot of a board photo (screenshot of an image viewer) | Double source | Treated as the underlying photo, dedupe with original | S9 |
| A14 | Photo edited or cropped in Google Photos / Gallery | New file, maybe new date | Keep EXIF DateTimeOriginal if present | S1 |
| A15 | Phone restored from backup, all dates reset | File dates wrong | Trust EXIF only; flag mass-same-date imports | S1 |
| A16 | Wrong phone clock or timezone (travel, manual time) | Wrong slot | Use EXIF OffsetTime; detect big offsets | S1 |
| A17 | Third-party camera app (GCam, Samsung, OnePlus folders) | Source not detected | Folder + EXIF Make/Model rules | S1 |
| A18 | Cloud-only photos (Google Photos not on device) | Not in MediaStore | Out of scope; say so in onboarding | S0 |
| A19 | Weekend or exam-week photo | No class | Content only | S2 |

### B. What is in the photo (study material that must be kept)

| # | Scenario | Risk | Expected result | Handled in |
| --- | --- | --- | --- | --- |
| B1 | Projected slide, clean | None | Auto-file | S4, S5 |
| B2 | Projected Word doc / IDE / terminal (gcd sample) | No course words | Syllabus-topic match | S7 |
| B3 | Slide with lecturer standing in front (CO1 sample) | Person label | Person ignored when a board is present | S3, S4 |
| B4 | Slide with little text, mostly a diagram (compiler sample) | Low text, soft | Diagram words + session context | S4, S7, S8 |
| B5 | Admin slide: office hours, faculty contact (Open Hours sample) | No academic words | Faculty / venue match; type = course info | S7 |
| B6 | Handwritten whiteboard (FAT weightage sample) | OCR fails | Escalate to vision LLM; type = announcement | S5, S6 |
| B7 | Chalk on blackboard | Low contrast | Contrast boost on crop; escalate if needed | S4, S6 |
| B8 | Maths-heavy board (equations, matrices) | OCR garbage | Scene + session + escalate | S3, S6, S8 |
| B9 | Glare / moiré / projector hot-spot | Partial OCR | Glare mask, OCR on rest | S4 |
| B10 | Heads and shoulders blocking part of the board | Person label, cut text | Person ignored, partial OCR OK | S3, S4 |
| B11 | Photo taken at a steep angle from the back bench | Perspective | 4-point warp before OCR | S4 |
| B12 | Rotated / upside-down photo | OCR fails | EXIF orientation + try 90° rotations if OCR is empty | S4, S5 |
| B13 | Burst of 5 shots of the same slide | Duplicates | Sharpest kept | S9 |
| B14 | Consecutive slides of the same deck | Look alike (R-E4) | All kept: different text | S9 |
| B15 | Syllabus, course plan, rubric, assessment table | Many generic words | Type = course info | S7 |
| B16 | Announcement: quiz / CAT / FAT date, weightage, deadline | Small text | Type = announcement + date extraction | S7, S8 |
| B17 | Question paper / PYQ / question bank | No time | Content match; type = practice | S7 |
| B18 | Textbook page or printed handout | No time | Content match | S7 |
| B19 | Own handwritten notebook notes | Handwriting | Scene = notes; escalate | S3, S6 |
| B20 | Lab code / output on a monitor or own laptop screenshot | Code words | Course by language + lab slot | S7 |
| B21 | NPTEL / YouTube lecture screenshot on a course topic | Not from class | Course by topic, tag external | S7 |
| B22 | Content from an unregistered course (friend’s subject) | No good match | Other study | S8 |
| B23 | Topic shared by two courses (e.g. hashing in DBMS and Crypto) | Ambiguous | Time prior + session decide; else review. Give each course its unique topic phrases (e.g. multi-head Turing machine → TOC) | S7, S8 |
| B24 | Same faculty teaches two of the user’s courses | Faculty ambiguous | Faculty only narrows, slot/content decide | S7 |
| B25 | Theory and lab of the same course code | Which bucket | One subject, component tag | S7 |

### C. Look-alikes that must not be filed as study material

| # | Scenario | Risk | Expected result | Handled in |
| --- | --- | --- | --- | --- |
| C1 | Selfie in class, board in the background | Time match + board | Ignore (large frontal face, board small) | S3, S5, S8 |
| C2 | Group photo in the classroom | Time match | Ignore | S3, S5 |
| C3 | Canteen food in a break between classes | Near a slot | Ignore | S3 |
| C4 | Meme that mentions a subject (“DBMS be like”) | Course words | Ignore (scene = meme) | S3 |
| C5 | Chat screenshot about a quiz date | Course words, real info | Not study material; offer as announcement in review | S3, S7 |
| C6 | VTOP marks / attendance / timetable page | Many course codes | Type = portal; not filed per course | S7 |
| C7 | FFCS registration page | Many course codes | Ignore | S7 |
| C8 | Hall ticket, fee receipt, ID card | Course codes, personal data | Type = documents; never shared | S7 |
| C9 | Club poster “Workshop on cryptography” | Course words | Ignore (scene = poster) | S3, S7 |
| C10 | Social-media screenshot of a tech post | Course words | Ignore unless strong topic + user keeps it | S3, S7 |
| C11 | Shopping, payments, maps screenshots | Numbers and dates | Ignore | S3 |
| C12 | Photo of a friend at a desk with a laptop | Time match, screen present | Ignore unless the screen dominates | S3, S4 |

### D. System and data conditions

| # | Scenario | Risk | Expected result | Handled in |
| --- | --- | --- | --- | --- |
| D1 | First run: 5,000+ old photos | Slow, battery | Backfill in background, newest first | S0 |
| D2 | New photo during the day | Latency | Process within minutes | S0 |
| D3 | User grants “Selected photos” only (Android 14+) | Partial library | Work on what’s granted; prompt to widen | S0 |
| D4 | Low-end phone (4 GB RAM, no NPU) | Slow models | Smaller models, CPU path, defer heavy steps to charging | S0, S3 |
| D5 | No internet / user declines cloud step | No escalation | Those photos go to review | S6 |
| D6 | Timetable changes mid-semester (slot swap) | Old prior | Versioned timetable with effective dates | S2 |
| D7 | Photo deleted or moved after filing | Dangling entry | MediaStore sync removes it | S0 |
| D8 | Shared space: 30 classmates upload the same slide | Duplicates, faces | Cross-user dedupe; blur faces before upload | S9, S10 |
| D9 | User files a photo by hand, against the model | Conflict | User wins, always; becomes training data | S10 |

## Final pipeline at a glance

*Diagram: Every stage adds evidence; only S8 decides (Backbench sorting pipeline · 11 stages, 3 outcomes)*

Photos flow down the left column; only hard excludes and obvious personal photos leave early. S6 runs only for flagged photos, and S10 feeds every confirmed answer back into scoring.

## Stage-by-stage spec

Each stage writes its outputs into one `PhotoEvidence` record per photo (Drift/SQLite). Stages never delete; only S8 decides. Thresholds marked *(tune)* are starting values to be fixed with the test set.

### S0. Ingest and index

- **Source of photos:** MediaStore query on `READ_MEDIA_IMAGES`, incremental by `GENERATION_MODIFIED` (Android 11+) or `DATE_MODIFIED`. Handle `READ_MEDIA_VISUAL_USER_SELECTED` (Android 14 partial access): work on what is granted and show a “Give access to more photos” banner.
- **Exact duplicates across folders:** key = size + SHA-1 of the first 64 KB. Same key = same file in two places; keep the camera copy.
- **Scheduling:** WorkManager. New photos: within \~15 min, unmetered or not. Backfill of old photos: newest first, only while charging or idle, in batches of 50, resumable.
- **Model tiering:** at first launch, benchmark one embedding pass. Under \~150 ms per image *(tune)* = full path; slower = skip the detector on photos the scene model already calls personal at high confidence.

### S1. Provenance and time trust

- **Source:** from `RELATIVE_PATH` and filename. `DCIM/Camera`, `DCIM/100ANDRO`, GCam / OEM folders + EXIF Make/Model = **camera**. `Pictures/Screenshots`, `DCIM/Screenshots` = **screenshot**. `WhatsApp/Media/WhatsApp Images`, `Android/media/com.whatsapp/...`, `IMG-YYYYMMDD-WAxxxx` = **whatsapp**. Then telegram, instagram, downloads, other.
- **Taken time:** EXIF `DateTimeOriginal` + `OffsetTimeOriginal` when present, else `DATE_TAKEN`, else file date. WhatsApp strips EXIF, so its only reliable date is the **day** in the filename (the time is when it was received).
- **Time trust** `τ` in \[0, 1\]: camera with EXIF 1.0 · camera without EXIF 0.8 · screenshot 0.4 *(tune)* · WhatsApp same-day 0.25 (day-level only) · other 0.
- **Sanity checks:** camera photo without EXIF whose date equals the folder’s mass-restore date → τ = 0 (A15). Offset differing from IST by over 1 h → use the offset given (A16).
- **Hard excludes (unchanged from current build):** video, GIF, sticker/webp-animated, shortest side < 300 px, outside semester dates, never-scan folders. Holidays no longer exclude camera photos; they only switch off the prior (A6).

### S2. Timetable prior

- **Inputs:** VTOP timetable (course code, component L/P/E, slot, venue, faculty), academic calendar (instruction days, holidays, CAT/FAT windows), and user edits (“extra class”, “cancelled”). Store timetable versions with effective-from dates (D6).
- **Slot windows:** theory \~50 min, lab \~100 min (read actual times from the imported slots; don’t hard-code). Window weight: 1.0 inside, 0.6 for 10 min before, 0.7 for 15 min after, linear between back-to-back classes (A3).
- **Output:** a distribution `prior(c)` over the user’s courses + `none`, mixed with a flat prior by trust: `prior = τ · slot_dist + (1 − τ) · flat`. WhatsApp same-day: `slot_dist` = the courses held that day, equally.
- **Session clusters:** photos with τ ≥ 0.8 less than 12 min apart *(tune)* form a session. Sessions are used in S8.

### S3. Scene understanding (whole frame, 256–384 px)

- **Model:** an image–text embedding model on device. Start with MobileCLIP-S0 (smallest, fast); try a LiteRT SigLIP 2 / PE-Core base build if accuracy needs it. Text embeddings for the prompts are computed offline and shipped as a constant matrix.
- **Scene prompts (zero-shot, \~20):** projected slides in a classroom · whiteboard with handwriting · chalk blackboard · computer screen with code · printed document or question paper · handwritten notebook page · textbook page · selfie · group photo · food · meme · chat screenshot · social media post · event poster · shopping or payment app · web portal page · landscape · pet · ID card or receipt. Use 3–4 prompt variants per class and average.
- **Output:** `scene` softmax + the 512-d embedding (kept for S9 and S10).
- **Early exit:** personal scene ≥ 0.9 *(tune)* and S5’s quick text count = 0 → mark *ignore* and skip S4–S7. Saves most of the cost on a typical gallery.
- ML Kit’s base labeler (it has Whiteboard and Blackboard labels) can stay as a cheap backup signal on low-end phones, but it no longer gates anything.

### S4. Board region, rectification, quality

- **Detector:** a small detector or segmenter (YOLO-nano class, TFLite, \~3–6 MB) fine-tuned on 400–600 labelled photos with classes `projector_screen`, `whiteboard`, `blackboard`, `monitor`, `paper`. Until it’s trained, fall back to OpenCV: largest bright convex quadrilateral covering 10–90% of the frame.
- **Rectify:** 4-point perspective warp to a flat crop, long side 1600–2000 px. Fix EXIF orientation first.
- **Clean-up for OCR:** CLAHE contrast on the crop; for blackboards, invert; mask saturated glare blobs (B9).
- **Quality on the crop only:** variance of Laplacian normalised by crop size, exposure histogram. Quality now lowers confidence and picks the best of a burst. It drops a photo only if it is unreadable **and** has no other evidence.
- **Outputs:** `board_type`, `board_area_ratio`, `crop`, `sharpness`, `glare_ratio`.

### S5. Reading

- **OCR:** ML Kit Text Recognition v2 (Latin) on the crop at full resolution; if no crop, on the full frame. Keep lines, boxes and confidences. If OCR returns under 10 characters, retry at 90° and 270° (B12).
- **Zones:** footer (bottom 12%) and header (top 15%) text parsed separately: slide footers often carry the course code and faculty name (CO1 sample).
- **Extractors (regex + small dictionaries):** course code `\b[A-Z]{4}\d{3}[LPEJ]?\b`; slot ids `[A-G][1-2]`, `L\d{1,2}`; faculty names from the timetable (fuzzy, edit distance ≤ 2); venues (`PRP 312`, `SJT`, `TT`, `SMV`); dates and relative dates (`10th Friday`, `next week`); exam words (Quiz, CAT, FAT, DA, Review) next to numbers or marks (`30M`, `10 marks`); `Module n`, `CO1`. Also the user's own name and registration number, which set the own-work flag.
- **Faces:** ML Kit face detection on the full frame: largest face area ratio, whether it is frontal (head Euler Y within ±20°), face count.
- **Escalation flag:** set when board type is whiteboard/blackboard/paper and (OCR chars < 60 or mean line confidence < 0.6) *(tune)*, or when S8 later lands in review.

### S6. Escalation: vision LLM (optional, 5–10% of photos)

- **On-device first:** if the phone supports Gemini Nano via the ML Kit GenAI Prompt API (alpha; mostly recent flagships), send the crop + a fixed prompt there.
- **Else, opt-in cloud:** your own tiny backend proxy (key never in the app) calling a cheap vision model. Send **only the crop**, never the full frame. Cache by file hash so each photo is sent at most once.
- **Prompt contract:** return JSON `{text, kind: slide|board_notes|announcement|question_paper|notes|other, course_hints[], dates[], is_personal}`. Give it the user’s course list with titles and top syllabus topics so it can name a course; S7 still decides.
- **Caveats:** check the provider’s free-tier terms. Some free tiers use submitted data to improve products, and quotas are per project, shared by all your users. Fine for development and labelling; for real users plan a small budget or keep it opt-in with a daily cap.
- If off, unavailable or failed → photo goes to review with what S5 had (D5).

### S7. Evidence scoring

**Course profiles** (built at timetable import, updated over time):

- code, title, component; syllabus module titles and topic phrases (from the VIT course syllabus PDFs; user can paste or upload once, shared spaces can share them); faculty name(s); venue; distinctive vocabulary learned from the course’s own filed photos (top TF-IDF terms, capped).

**Per-course text scores:**

- `id_hit(c)`: course code in text = strong; code in footer = strongest.
- `fac_hit(c)`, `venue_hit(c)`: faculty or venue match (weak if that faculty teaches 2+ of the user’s courses, B24).
- `bm25(c)`: OCR text vs the course profile, IDF computed across **only the user’s courses**, so shared words like “module” or “algorithm” carry little weight and “lexical” or “multiplicative inverse” carry a lot.
- `sem(c)`: cosine similarity between a small on-device text embedding (multilingual-e5-small or all-MiniLM class, quantised) of the OCR text and each course’s topic embedding.
- `img(c)`: similarity of the photo embedding to the centroid of the course’s filed photos (same room, same projector, same lecturer’s slide template). Only after ≥ 5 confirmed photos.

**Photo type** (from scene + extractors): `material` · `announcement` · `course_info` (syllabus, rubric, office hours) · `practice` (PYQ) · `portal` (VTOP pages: 3+ distinct course codes, C6) · `document` (hall ticket, receipt: C8) · `personal` · `other_study`.

### S8. Decision (per day, then per session)

See the next section for the scoring formula and thresholds. Order of work inside a day:

1. Score every photo alone.
2. **Session propagation:** within a session, if one photo has P(course=c) ≥ 0.9, add a session bonus for c to its neighbours (they were shot in the same room minutes apart). Do not propagate P(study): a selfie next to a slide stays a selfie.
3. **Presence:** a day where all class-time camera photos score personal → “likely absent” flag for those slots (kept from current build, now as a soft bonus not a gate).
4. Re-score, assign buckets, extract announcements.

### S9. Dedupe and consolidation (after reading)

- Candidate pairs: same day, within 10 min *(tune)*, or the same exact-hash key, or cross-source (camera + WhatsApp copy of the same picture).
- Duplicate only if **image** cosine ≥ 0.95 *(tune)* **and** OCR text similarity (token Jaccard or normalised edit distance) ≥ 0.8 *(tune)*. Two slides of the same deck share a template but not text, so they survive (B14, fixes R-E4). If both have under 20 OCR characters, fall back to image similarity ≥ 0.97 *(tune)*.
- Keep: camera original > highest-resolution copy > sharpest crop. Others become `duplicate` (hidden, recoverable).
- Shared spaces: the same rule across users, so 30 uploads of one slide show once with “+29 others” (D8).

### S10. Feedback and learning

- Every review answer, move or un-ignore is a label: `(embedding, ocr_features, course, type)`.
- **Per-user head:** a logistic-regression layer on the image embedding + text features, trained on device after every 20 new labels; it adds a term to the S8 score. Starts at zero weight, grows with labels.
- **Profile growth:** confirmed photos add vocabulary to their course profile and update `img(c)` centroids.
- **Global improvements (opt-in):** users can donate labelled crops (faces blurred) to improve the shipped detector and fusion weights in the next release.
- **Privacy for sharing:** before a photo goes to a shared space, blur detected faces and drop EXIF location.

## Fusion scoring and decision rules

Two logistic models combine all evidence: one for “is this study material”, one for “which course”. Their weights are **learned offline** from the labelled test set (Python, scikit-learn), then shipped as a small JSON of numbers. Hand-set weights are only a starting point until then.

### Is it study material?

```latex
\mathrm{logit}\,P(\text{study}) = b_0 + w_1 \cdot \text{scene}_{\text{academic}} - w_2 \cdot \text{scene}_{\text{personal}} + w_3 \cdot \text{board\_area} + w_4 \cdot \log(1+\text{ocr\_chars}) + w_5 \cdot \max_c \text{text\_match}(c) - w_6 \cdot \text{selfie} + w_7 \cdot \tau \cdot \text{in\_slot} + w_8 \cdot \text{llm\_kind} + w_9 \cdot \text{user\_head}
```

- `selfie` = largest frontal face area ratio × (1 − board\_area). A lecturer at the side of a big screen scores low; a selfie with a small board behind scores high (C1 vs B3).
- `scene_personal` is ignored when board\_area ≥ 0.15 *(tune)*: heads in front of a board are not a personal photo.
- For screenshots and forwards, `τ · in_slot` is near zero, so the text and scene terms must carry the decision on their own. This replaces the old “must show a course code” rule with a softer one.

### Which course?

```latex
\mathrm{score}(c) = \log \mathrm{prior}(c) + a_1 \cdot \text{id\_hit}(c) + a_2 \cdot \text{fac\_hit}(c) + a_3 \cdot \text{bm25}(c) + a_4 \cdot \text{sem}(c) + a_5 \cdot \text{img}(c) + a_6 \cdot \text{session}(c) + a_7 \cdot \text{llm\_hint}(c) + a_8 \cdot \text{user\_head}(c)
```

P(course = c) is the softmax of `score(c)` over the user’s courses plus `other_study`. Because the prior is a log term, strong content overrides the timetable; weak content leaves the timetable in charge.

### Buckets

| Condition | Bucket | What the user sees |
| --- | --- | --- |
| P(study) ≥ 0.85 and top P(course) ≥ 0.80 | **Auto-file** | Photo appears in the course, no prompt |
| P(study) ≥ 0.85 and top P(course) < 0.80 | **Review: course** | “Compiler Design or DBMS?” with the top 2–3 courses |
| 0.35 ≤ P(study) < 0.85 | **Review: keep?** | “Is this class material?” with a guess for the course |
| P(study) < 0.35 | **Ignore** | Hidden in an “Ignored” list, one tap to restore |
| type = announcement | Filed + **calendar suggestion** | “Quiz 3 on Friday the 10th for \<course>? Add reminder” (never added without a tap) |
| type = portal or document | **Academics** folder | Not filed per course, never shared |

All thresholds *(tune)*: pick them on the test set so study recall ≥ 97% and review volume ≤ 10%.

### Review queue rules

- Batch review once a day (e.g. 8 pm notification: “6 photos need a quick look”), not one prompt per photo.
- Order by value: announcements first, then today’s class photos, then old backfill.
- One answer applies to the whole session it belongs to (“apply to 4 similar photos”).
- Cap: if the queue would exceed 15 a day, auto-file the most confident and leave the rest for the weekend.

## The five sample photos, end to end

All five are filed by the final pipeline; under the current build, three are likely lost and one is lost if it arrives via WhatsApp.

| Sample | Key evidence | Decision |
| --- | --- | --- |
| **gcd / multiplicative inverse** (projected Word doc, glare, heads in front) | S3: projected screen. S4: screen crop, glare masked. S5: “gcd”, “extended Euclidean algorithm”, “multiplicative inverse”. S7: BM25 + semantic match to the crypto course’s number-theory module, even with no title word. | Auto-file to the crypto course, also when it arrives as a WhatsApp forward |
| **All experiments mapped to CO1** (lecturer + backpack in frame) | S3: projected slides; person ignored because board\_area is large. S5: footer parsed separately reads the BCSE301 Software Engineering code; table words “SRS”, “use case”, “DFD”. S7: id\_hit + BM25. | Auto-file to Software Engineering Lab; type = course\_info (assessment plan) |
| **Open Hours slide** (lecturer large in frame) | S5: faculty name “P. Sudhakar” and venue “PRP 312 G” match the timetable; “SCOPE – VIT” footer. Lecturer’s face is small next to the screen, so selfie score is low. | Auto-file to the course that faculty teaches; type = course\_info. Review only if he teaches two of the user’s courses |
| **Phases of compiler** (soft, little text) | S4: blur measured on the screen crop, not the whole frame, so it passes. S5: “Lexical analysis”, “Syntax analysis”, “Symbol table”. S7: strong BM25 on compiler terms. S8: session bonus from sharper photos in the same class. | Auto-file to Compiler Design |
| **FAT weightage whiteboard** (handwritten) | S3: whiteboard. S5: OCR weak → escalation flag. S6: vision LLM reads “FAT: Mod 1–10M … Mod 3–30M … Quiz 3 (10th Friday), ARM Prog next week”. S7: “ARM” matches the microprocessor/embedded course; time prior agrees. | Filed + **announcement**: module weightage saved to the course, Quiz 3 reminder suggested. Without S6: review card “Embedded/Microprocessors announcement?” |

## Evaluation harness and targets

The pipeline is only as good as the test set that tunes it: build this before changing any model.

### Test set

- **Size:** 1,000+ real gallery images from you and 4–6 classmates, one full semester each, unfiltered (selfies, memes and forwards included). Get written OK from each person; strip faces before storing outside their phone.
- **Coverage:** at least 5 photos for every scenario row above; tag each photo with its scenario ids.
- **Labels per photo:** `is_study`, `course`, `type`, `is_duplicate_of`, plus the photo’s metadata (source, timestamps) exactly as the phone sees it.
- **Speed-up:** run S6’s vision LLM over the set to pre-label, then correct by hand in a simple web labeller. Never trust the pre-labels without review.
- **Split:** by person and by week, never randomly, so the same class session never sits in both train and test.

### Harness

- Export the Dart pipeline’s stage outputs for every test photo (run on a real Android device via an integration test), then score in Python.
- Report per run: study precision / recall, course accuracy on study photos, confusion matrix across courses, review rate, ignore rate, duplicate precision / recall, and a per-scenario pass table.
- **Regression gate:** every bug found (like R-E4) becomes labelled photos in the set; a change ships only if no scenario row gets worse.

### Targets

| Metric | Target |
| --- | --- |
| Study-material recall | ≥ 97% |
| Study-material precision (auto-filed only) | ≥ 95% |
| Course accuracy on auto-filed photos | ≥ 97% |
| Review prompts | ≤ 10% of photos |
| Duplicate precision (never hide a distinct slide) | ≥ 99% |
| Announcement detection recall | ≥ 90% |

## Performance, privacy and Play Store policy

### Cost per photo (budget, mid-range Android)

| Stage | Runs on | Rough budget |
| --- | --- | --- |
| S0–S2 metadata, timetable | every photo | < 5 ms |
| S3 scene embedding (256–384 px) | every photo not excluded | 30–150 ms |
| S4 detector + warp | photos not early-exited | 30–80 ms |
| S5 OCR + face + extractors | photos not early-exited | 150–400 ms |
| S6 vision LLM | \~5–10% | 1–5 s, network or Nano |
| S7–S9 scoring, dedupe | every surviving photo | < 20 ms |

These are planning estimates, not measurements: benchmark on 2–3 real phones (one budget Redmi/Realme class) in week 1. A 5,000-photo backfill at \~300 ms average is under 30 minutes of compute, spread over charging sessions.

### Model sizes

- Scene embedding model: aim ≤ 50 MB (int8/fp16). Download after install via Play Asset Delivery or a CDN so the APK stays small.
- Detector: ≤ 6 MB. Text embedding model: ≤ 30 MB quantised. ML Kit OCR and face models: bundled by ML Kit.

### Privacy

- Everything except S6 stays on the phone. S6 is opt-in, sends only the cropped board, never faces or the full frame, and is cached so a photo is sent once.
- Shared spaces: blur faces and strip EXIF before upload; uploader can delete their uploads anytime.
- Documents (hall tickets, receipts, IDs) are never uploaded or shared, even inside a course. **Own-work rule:** if OCR finds the user’s own name or registration number (e.g. their lab code on a monitor), the photo is filed normally but flagged own-work and never auto-shared to a class space; the user can share it by hand.

### Play Store photo permission

Broad photo access (`READ_MEDIA_IMAGES`) needs an approved Play Console declaration showing that core functionality needs it and the system photo picker is not enough. Backbench’s core job is automatic sorting of the whole gallery, which is the kind of persistent access the policy allows, but write the declaration around that one purpose and use the data for nothing else. Also support Android 14+ “Selected photos” access and a photo-picker path for users who refuse full access.

## Build order

Each step is shippable on its own and measured against the test set before the next.

1. **Test set + metrics harness.** 1,000 labelled photos, per-scenario report. Baseline the current build.
2. **`PhotoEvidence` record + soft scoring.** Turn every current gate into a feature; add the review and ignore buckets. Hand-set weights for now.
3. **Course profiles.** Syllabus topics, faculty, venue from the timetable; BM25 with IDF over the user’s courses; footer/header zone parsing. Biggest single gain.
4. **Dedupe after OCR** with the image + text rule (fixes R-E4).
5. **Session clusters and propagation.**
6. **Scene embedding model** (MobileCLIP-S0 first) replacing ML Kit labels as the gate; early exit for obvious personal photos.
7. **Board detection + warp + quality on crop.** OpenCV fallback first, then the trained detector once 400–600 photos are labelled.
8. **Learned fusion weights** from the test set (logistic regression), shipped as JSON.
9. **Announcement extraction** + calendar suggestions.
10. **S6 vision-LLM escalation**, opt-in, crop only, cached.
11. **Per-user learning** from review taps.
12. **Shared spaces:** cross-user dedupe, face blur, crowd-confirmed filing.

Steps 1–5 need no new models and should already rescue four of the five samples.

## Sources

- [ML Kit image labeling: base model label map (includes Whiteboard, Blackboard)](https://developers.google.com/ml-kit/vision/image-labeling/label-map)
- [ML Kit Text Recognition v2](https://developers.google.com/ml-kit/vision/text-recognition/v2)
- [ML Kit Digital Ink (strokes only, not photos)](https://developers.google.com/ml-kit/vision/digital-ink-recognition)
- [Apple MobileCLIP (S0 size and zero-shot accuracy)](https://github.com/apple/ml-mobileclip)
- [SigLIP 2 LiteRT build for Android](https://huggingface.co/mlboydaisuke/SigLIP2-base-patch16-224-LiteRT)
- [PE-Core LiteRT build, \~66 ms on Pixel 8a GPU](https://huggingface.co/mlboydaisuke/PE-Core-base-patch16-224-LiteRT)
- [ML Kit GenAI APIs and supported devices](https://developers.google.com/ml-kit/genai)
- [ML Kit GenAI Prompt API alpha announcement](https://android-developers.googleblog.com/2025/10/ml-kit-genai-prompt-api-alpha-release.html)
- [Gemini API pricing and free-tier data use](https://ai.google.dev/pricing)
- [Gemini API rate limits (per project)](https://ai.google.dev/gemini-api/docs/rate-limits)
- [WhatsApp strips EXIF; date lives in the filename](https://www.github.com/CookedApps/wa-date-restore)
- [Android 14 partial photo access](https://developer.android.com/about/versions/14/changes/partial-photo-video-access)
- [Google Play Photo and Video Permissions policy](https://support.google.com/googleplay/android-developer/answer/14115180)
