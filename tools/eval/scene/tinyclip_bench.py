"""Zero-shot TinyCLIP scene benchmark vs ML Kit scene_academic on the labelled set.

Usage: python -I bench.py <model.onnx> <model_dir> <photos_dir> <labels.csv> <eval_run.json> <out.json>
Prints AUC / precision-recall for study vs not-study and a type x scene table.
"""
import csv
import json
import sys
import time
from pathlib import Path

import numpy as np
import onnxruntime as ort
from PIL import Image, ImageOps
from tokenizers import Tokenizer

model_path, model_dir, photos_dir, labels_csv, run_json, out_json = sys.argv[1:7]

# docs/pipeline.md S3 scene list, 3 prompt variants each. group: academic /
# screen / personal / other.
SCENES = {
    "slides": ("academic", ["a photo of projected slides in a classroom", "a lecture slide on a projector screen", "a presentation slide shown in a lecture hall"]),
    "whiteboard": ("academic", ["a whiteboard with handwriting", "a photo of a whiteboard in a classroom", "notes written on a whiteboard"]),
    "blackboard": ("academic", ["a chalk blackboard with writing", "a photo of a blackboard in a classroom", "equations written in chalk on a board"]),
    "document": ("academic", ["a printed document or question paper", "a photo of a printed exam paper", "a page of printed text"]),
    "notebook": ("academic", ["a handwritten notebook page", "handwritten notes on paper", "a page of class notes written by hand"]),
    "textbook": ("academic", ["a textbook page", "a page from a textbook with diagrams", "a photo of an open book"]),
    "code_screen": ("screen", ["a computer screen with code", "a laptop screen showing a coding website", "a monitor displaying program code"]),
    "selfie": ("personal", ["a selfie", "a close-up selfie of a person", "a person taking a selfie"]),
    "group": ("personal", ["a group photo of friends", "a group of people posing for a photo", "people smiling at the camera"]),
    "food": ("personal", ["a photo of food", "a plate of food", "a meal on a table"]),
    "menu": ("personal", ["a restaurant menu", "a food menu board with prices", "a canteen price list"]),
    "meme": ("other", ["a meme", "a funny meme with text", "an internet meme image"]),
    "chat": ("other", ["a chat screenshot", "a screenshot of a messaging app conversation", "a WhatsApp chat screenshot"]),
    "social": ("other", ["a social media post", "a screenshot of an Instagram post", "a social media feed screenshot"]),
    "poster": ("other", ["an event poster", "a poster advertising an event", "a flyer for a college fest"]),
    "payment": ("other", ["a shopping or payment app screenshot", "a screenshot of a payment receipt in an app", "an online shopping app screen"]),
    "portal": ("other", ["a web portal page", "a screenshot of a university website table", "a student portal web page with a table"]),
    "landscape": ("personal", ["a landscape photo", "a photo of a building or street", "an outdoor scenery photo"]),
    "pet": ("personal", ["a photo of a pet", "a dog or a cat", "an animal"]),
    "id_receipt": ("other", ["an ID card or receipt", "a photo of an identity card", "a printed receipt"]),
}
names = list(SCENES)
groups = np.array([SCENES[n][0] for n in names])

sess = ort.InferenceSession(model_path, providers=["CPUExecutionProvider"])
tok = Tokenizer.from_file(str(Path(model_dir) / "tokenizer.json"))

# Text embeddings: average of the prompt variants per scene (computed once;
# the app would ship this matrix as a constant).
prompts = [p for n in names for p in SCENES[n][1]]
enc = [tok.encode(p) for p in prompts]
L = max(len(e.ids) for e in enc)
ids = np.array([e.ids + [0] * (L - len(e.ids)) for e in enc], dtype=np.int64)
mask = np.array([[1] * len(e.ids) + [0] * (L - len(e.ids)) for e in enc], dtype=np.int64)
dummy = np.zeros((1, 3, 224, 224), dtype=np.float32)
out = sess.run(["text_embeds"], {"input_ids": ids, "attention_mask": mask, "pixel_values": dummy})[0]
out = out / np.linalg.norm(out, axis=1, keepdims=True)
T = out.reshape(len(names), 3, -1).mean(axis=1)
T = T / np.linalg.norm(T, axis=1, keepdims=True)

MEAN = np.array([0.48145466, 0.4578275, 0.40821073], dtype=np.float32)
STD = np.array([0.26862954, 0.26130258, 0.27577711], dtype=np.float32)


def preprocess(path):
    im = ImageOps.exif_transpose(Image.open(path)).convert("RGB")
    w, h = im.size
    s = 224 / min(w, h)
    im = im.resize((max(224, round(w * s)), max(224, round(h * s))), Image.BICUBIC)
    w, h = im.size
    l, t = (w - 224) // 2, (h - 224) // 2
    im = im.crop((l, t, l + 224, t + 224))
    a = (np.asarray(im, dtype=np.float32) / 255.0 - MEAN) / STD
    return a.transpose(2, 0, 1)


ids1 = ids[:1]
mask1 = mask[:1]
labels = {r["file"].split("__")[0]: r for r in csv.DictReader(open(labels_csv))}
files = {p.name.split("__")[0]: p for p in Path(photos_dir).iterdir() if p.suffix.lower() in (".jpg", ".jpeg", ".png", ".webp")}
mlkit = {}
for p in json.load(open(run_json))["photos"]:
    ev = p.get("evidence") or {}
    if ev.get("sceneAcademic") is not None:
        mlkit[p["asset_id"]] = ev["sceneAcademic"]

rows = []
t0 = time.time()
for aid, r in labels.items():
    f = files.get(aid)
    if f is None:
        continue
    try:
        x = preprocess(f)[None]
    except Exception as e:  # unreadable file
        print("skip", aid, e)
        continue
    emb = sess.run(["image_embeds"], {"pixel_values": x, "input_ids": ids1, "attention_mask": mask1})[0][0]
    emb = emb / np.linalg.norm(emb)
    logits = 100.0 * T @ emb
    pr = np.exp(logits - logits.max())
    pr /= pr.sum()
    g = {k: float(pr[groups == k].sum()) for k in ("academic", "screen", "personal", "other")}
    rows.append({
        "asset_id": aid, "is_study": r["is_study"] == "1", "type": r["type"],
        "top": names[int(pr.argmax())], "groups": g, "mlkit_academic": mlkit.get(aid),
    })
ms = (time.time() - t0) / max(1, len(rows)) * 1000


def auc(scores, pos):
    pairs = sorted(zip(scores, pos))
    ranks, i = {}, 0
    while i < len(pairs):
        j = i
        while j < len(pairs) and pairs[j][0] == pairs[i][0]:
            j += 1
        for k in range(i, j):
            ranks[k] = (i + j + 1) / 2
        i = j
    npos = sum(pos)
    nneg = len(pos) - npos
    sp = sum(ranks[k] for k, (_, y) in enumerate(pairs) if y)
    return (sp - npos * (npos + 1) / 2) / (npos * nneg) if npos and nneg else float("nan")


def pr_at(scores, pos, thr):
    tp = sum(1 for s, y in zip(scores, pos) if s >= thr and y)
    fp = sum(1 for s, y in zip(scores, pos) if s >= thr and not y)
    fn = sum(1 for s, y in zip(scores, pos) if s < thr and y)
    return tp / max(1, tp + fp), tp / max(1, tp + fn), tp + fp


both = [r for r in rows if r["mlkit_academic"] is not None]
print(f"photos: {len(rows)} (study {sum(r['is_study'] for r in rows)}), with ML Kit score: {len(both)}; {ms:.0f} ms/photo on Mac CPU")
for name, rs in (("all", rows), ("ML Kit subset", both)):
    pos = [r["is_study"] for r in rs]
    clip = [r["groups"]["academic"] for r in rs]
    print(f"\n[{name}] n={len(rs)} study={sum(pos)}")
    print(f"  AUC study vs not: TinyCLIP academic {auc(clip, pos):.3f}", end="")
    if name != "all":
        print(f" | ML Kit academic {auc([r['mlkit_academic'] for r in rs], pos):.3f}")
    else:
        print()
    for thr in (0.3, 0.5, 0.7):
        p, rc, n = pr_at(clip, pos, thr)
        line = f"  thr {thr}: TinyCLIP P {p:.2f} R {rc:.2f} (kept {n})"
        if name != "all":
            p2, r2, n2 = pr_at([r["mlkit_academic"] for r in rs], pos, thr)
            line += f" | ML Kit P {p2:.2f} R {r2:.2f} (kept {n2})"
        print(line)

print("\nlabel type -> mean group prob (academic / screen / personal / other), top scenes")
by = {}
for r in rows:
    by.setdefault(r["type"], []).append(r)
for t, rs in sorted(by.items(), key=lambda kv: -len(kv[1])):
    m = {k: np.mean([r["groups"][k] for r in rs]) for k in ("academic", "screen", "personal", "other")}
    tops = {}
    for r in rs:
        tops[r["top"]] = tops.get(r["top"], 0) + 1
    tt = ", ".join(f"{k} {v}" for k, v in sorted(tops.items(), key=lambda kv: -kv[1])[:3])
    print(f"  {t:12} n={len(rs):3}  {m['academic']:.2f} / {m['screen']:.2f} / {m['personal']:.2f} / {m['other']:.2f}   {tt}")

json.dump({"ms_per_photo": ms, "rows": rows}, open(out_json, "w"))
