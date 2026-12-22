# Phase 6b — TinyCLIP scene model in the app

Spec: docs/pipeline.md S3, "Is it study material?" (`scene_academic`,
`scene_personal`), build-order step 6. Benchmark and model choice:
docs/plans/P6a.md. Pipeline version 17 → 18. No schema change.

## Decisions (agreed 2026-12-22)

- Package `flutter_onnxruntime` (latest stable; ≥ 1.5.1 for Play's 16 KB
  pages; ProGuard keep rule for `ai.onnxruntime` if minify is on).
- Model bundled in the APK: `assets/models/tinyclip_vision_int8.onnx`
  (9 MB, image tower of TinyCLIP-ViT-8M-16-Text-3M-YFCC15M int8, MIT),
  prompt embeddings `assets/models/scene_prompts.json` (20 scenes × 512,
  computed offline by tools/eval/scene/export), licence
  `assets/models/LICENSE-TinyCLIP.txt` registered in the app's licence page.
- Scene results go in the evidence features JSON; the 512-d embedding is not
  stored yet (schema 9 later, for dedupe / learning).
- No weight tuning. ML Kit labels stay as the backup signal.

## 1. SceneClassifier (lib/features/ingestion/scene/)

- `abstract class SceneClassifier { Future<SceneResult?> classify(Uint8List
  imageBytes); }` — platform code behind an interface (iOS later).
- `SceneResult { Map<String,double> scenes; double academic, screen,
  personal, other; String top; }`.
- Pure Dart, unit-tested: preprocessing (decode, shortest side 224 bicubic,
  centre crop, CLIP mean/std, NCHW float32 — `image` package, run in an
  isolate) and scoring (L2-normalise the embedding, logits = 100 · T·e,
  softmax, sum per group) from `scene_prompts.json`.
- `OnnxSceneClassifier`: loads the asset once, runs `image_embeds`. If the
  model fails to load or run, log it and return null (the photo falls back
  to ML Kit labels), never crash the scan.

## 2. Pipeline

- Phase 3 (reading): classify every photo it reads, from a thumbnail with
  shortest side ≥ 256 px, next to OCR/labels/faces.
- Features: new `clip_academic`, `clip_screen`, `clip_personal`,
  `clip_other`, `clip_top` (null when the model did not run).
  `scene_academic` / `scene_personal` used by fusion = the TinyCLIP group
  probabilities when present, else the ML Kit values as today.
- Early-exit rule (decision, not yet a compute skip): `clip_personal ≥
  PipelineConfig.sceneEarlyExitPersonal` (0.9, spec value) and OCR text
  shorter than `studyMinChars` → ignore. OCR still runs for every photo in
  this phase; skipping it is a later speed step.
- Screenshots and forwards are never ignored on the scene alone (P6a: study
  screenshots look like chats/portals); existing text rules keep them.

## 3. Tests

- Preprocess (size, normalisation on a synthetic image), scoring (a fake
  embedding equal to one scene's text vector → that scene on top; groups
  sum to 1), asset JSON loads (20 scenes, 512 dims).
- Fallback: classifier returns null → features use ML Kit values.
- Regression: un-skip the LitCoder cases in
  test/fixtures/sorting/false_positive_cases.json by adding their TinyCLIP
  group values from the P6a run (numbers only); they must end in ignore.

## 4. Acceptance

`flutter analyze` clean, `flutter test` green, eval on the vivo with
syllabi: v17 vs v18 (+ scan time). No scenario may get worse.

## Implementation notes

- Package `flutter_onnxruntime` 1.10.0. Android: `-keep class ai.onnxruntime.**`
  added to `android/app/proguard-rules.pro` (release already uses it);
  minSdk stays Flutter's default. Model assets registered in `pubspec.yaml`;
  the MIT licence is added to the licence page in `lib/main.dart`.
- Code: `lib/features/ingestion/scene/` (interface + result, preprocess,
  scoring, ONNX implementation). Preprocessing runs in `Isolate.run`; the
  session is created lazily once; any failure returns null and is logged.
- Where it runs: `MlKitContentAnalyzer.analyze` (phase 3) starts the
  classifier on the same downscaled file the OCR reads (long side
  `readMaxSide`, so the shortest side is well above 256 px), in parallel with
  labeling/OCR/faces. The eval harness builds the analyser with the same
  classifier. The phase 3 timing log shows `scene (parallel)` ms/photo.
- Flow: result -> `scanner._storeContent` -> `saveContent(clipJson)` ->
  `assign_debug.clip` (no schema change; replaced on every re-read, removed
  when the model did not run) -> `SortItem.clip` -> `buildFeatures`.
- Features: `scene_academic` / `scene_personal` = clip groups when present,
  else ML Kit. `clip_academic/screen/personal/other/top` in the features JSON
  (null when absent). Early exit: `sceneEarlyExit` in fusion.dart, passed to
  `decideBucket(earlyExit:)`; `PipelineConfig.sceneEarlyExitPersonal = 0.9`.
  Pipeline version 18.
- Regression fixture: TinyCLIP values added to all 29 cases that have
  features. Seven previously skipped cases now end in ignore. Four stay
  skipped; two of them (1000215239, 1000215764) passed before and now fail
  because TinyCLIP reads those screenshots as a whiteboard (0.99). Not tuned.

## Eval (2026-12-22, with syllabi; run big_v18_syl)

| metric | v17 | v18 |
|---|---|---|
| study recall | 71.4% | 85.7% |
| study precision (auto) | 66.7% | 50.0% |
| course accuracy (auto) | 100% | 100% |
| review rate | 17.6% | 18.8% |
| scan time (316 photos) | ~121 s | 108 s |

Scene ran on 270 of 316 photos; ~270–340 ms per photo on the vivo, in
parallel with OCR/faces (faces ~400–870 ms stay the slowest step).

- Better: the glare-washed Embedded slide 1000214543 is no longer lost
  (B5/B9); C12 laptop screens +4 pass, C11 +2, C8 +1; food photos with no
  text are now ignored by the early exit.
- Worse: C3 (canteen food) 7 pass → review: text-heavy food photos
  (menus / price boards, 267–584 OCR chars) score whiteboard/blackboard
  0.99 — the prompt set has no "menu" scene. A12/C10: social-media
  screenshot 1000214591 is now auto-filed (P(study) 0.86): TinyCLIP gives it
  "other" (chat/social) ≈ 1.0, but fusion only uses academic and personal,
  and its ML Kit personal penalty is gone.

## Fixes after the first eval (agreed 2026-12-22)

- Scene list: added `menu` ("a restaurant menu", "a food menu board with
  prices", "a canteen price list"), group personal; 20 scenes now. Offline:
  food photos' mean academic 0.22 → 0.12; study recall unchanged.
- `sceneOtherNoAuto`: a screenshot or forward with TinyCLIP "other" ≥ 0.9
  (`PipelineConfig.sceneOtherNoAuto`, the early-exit cut-off) is never
  auto-filed; an auto result becomes review_keep (suggestion kept, no
  announcement flag).
- Regression fixture refreshed with the 20-scene values; 1000215239 passes
  again (menu); 1000215764 stays skipped.

## Eval after the fixes (2026-12-22, with syllabi; run big_v19_syl, pipeline v19)

| metric | v17 | v18 | v19 |
|---|---|---|---|
| study recall | 71.4% | 85.7% | 85.7% |
| study precision (auto) | 66.7% | 50.0% | 100% |
| wrong auto-files | 1 | 2 | 0 |
| course accuracy (auto) | 100% | 100% | 100% |
| review rate | 17.6% | 18.8% | 18.8% |
| scan time (316 photos) | ~121 s | 108 s | 112 s |

v17 → v19: no new failures; fixed the glare slide 1000214543 (lost before)
and the advice-thread chat 1000214573 (auto-filed since v15). Better: C8 +1,
C11 +2, C12 +4 pass. Still worse (pass → review, no new fails): C3 4 (text-
heavy food photos still read as boards: 1000214877, 1000216346, 1000217252;
WhatsApp scene photos with no text read as slides: 1000214406, 1000215484;
net 4 after other C3 photos improved) and C10 1.

## Decision (2026-12-22)

Phase 6 accepted at v19: no wrong auto-files and no new failures; the
remaining C3/C10 pass → review moves are accepted as extra review cards.

## Speed: early exit skips face detection (2026-12-22)

Phase 3 now waits for the scene result (started before labeling) before
face detection, and skips faces when `sceneMakesFacesMoot`: TinyCLIP
personal ≥ 0.9 and raw OCR text shorter than `studyMinChars` — exactly the
photos `sceneEarlyExit` ignores, so no decision changes. OCR and labels
still run for every photo (text is needed to know the exit is safe).

Eval (run big_v19b_syl): every photo gets the same bucket, class and
suggestion as v19. Scan of 316 photos 112 s → 102 s; face detection
averages 228 ms per read photo (it was the slowest step at 400–870 ms in
the v18 batches). One run each, so the timing is indicative.
