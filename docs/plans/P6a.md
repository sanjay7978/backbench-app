# Phase 6a — scene model offline benchmark (TinyCLIP vs ML Kit)

Build-order step 6, part a: decide whether a zero-shot image–text model beats
ML Kit image labels as the scene signal, before adding any package.

## Model choice

MobileCLIP (the spec's first pick) is under Apple's research-only weights
licence, which does not allow a commercial product, so it is out.
TinyCLIP ViT-8M/16 Text-3M (YFCC15M, Microsoft) is MIT-licensed:
`onnx-community/TinyCLIP-ViT-8M-16-Text-3M-YFCC15M-ONNX` (combined
image + text model: fp32 94 MB, int8 24 MB; the app needs only the image
tower, text embeddings for the prompts are precomputed).

## Method

`tools/eval/scene/tinyclip_bench.py`: the 19 scenes of docs/pipeline.md S3
with 3 prompt variants each (averaged), grouped academic / screen /
personal / other; 224 px centre crop, CLIP normalisation. P(academic) =
sum of the academic scenes. Labelled set: 410 photos, 38 study (incl. PREV).
ML Kit `sceneAcademic` from the v17 eval run (270 photos that have it, 10
study).

## Results

| | TinyCLIP fp32 | TinyCLIP int8 | ML Kit |
|---|---|---|---|
| AUC study vs not (ML Kit subset, n=270) | 0.915 | 0.900 | 0.823 |
| at 0.3: recall / photos kept | 0.90 / 34 | 0.90 / 40 | 0.70 / 119 |
| AUC study vs not (all 410) | 0.814 | 0.799 | — |
| LitCoder laptop screens: mean academic | 0.06 | 0.04 | 0.35–0.67 |
| Mac CPU per photo | 42 ms | 36 ms | — |

- Personal photos are clear: people 0.89–0.90 personal, chats 0.99 other.
- Early exit (personal ≥ 0.9) would skip ~115 of 410 photos and no study
  photo.
- All 10 LitCoder screens fall below 0.3 academic (ML Kit put 9 of them at
  0.62–0.67): the C12 false positives go away.
- Misses: 10 study screenshots (9 `reference`, e.g. web/assistant answers,
  plus 1000217390) score ~0 academic; they look like chats or portal pages.
  The scene model must not gate screenshots on its own: text keeps them
  (as now), and the early exit needs "no text" too (spec S3).

## Verdict

Go: TinyCLIP int8 beats ML Kit clearly on separation and on the laptop
screens, at an affordable cost. Next (6b, needs approval): package
`flutter_onnxruntime`, image-tower-only model bundled in the APK, scene
softmax into `PhotoEvidence`, ML Kit labels kept as a backup signal.
