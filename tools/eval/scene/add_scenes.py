#!/usr/bin/env python3
"""Adds scenes to assets/models/scene_prompts.json without touching the others.

  python3 tools/eval/scene/add_scenes.py <model_int8.onnx> <tokenizer.json>

The two files are the text half of the app's scene model (MIT), from
huggingface.co/onnx-community/TinyCLIP-ViT-8M-16-Text-3M-YFCC15M-ONNX. Needs
numpy, onnxruntime and tokenizers<1. First re-computes the scenes already in
the file and stops if they differ, so a wrong model cannot slip in.
"""
import json
import sys
from pathlib import Path

import numpy as np
import onnxruntime as ort
from tokenizers import Tokenizer

FILE = Path(__file__).resolve().parents[3] / "assets/models/scene_prompts.json"

# v23: the model has to pick one of its scenes, so without these a shoe or an
# X-ray becomes a "document". Everyday things people photograph or screenshot
# that are not class material, by kind; not a list of photos that went wrong.
NEW = {
    "object": ("personal", ["a photo of an everyday object", "a product on a table", "a household item"]),
    "clothing": ("personal", ["a photo of clothes", "a pair of shoes", "someone's legs and feet"]),
    "room": ("personal", ["a room with furniture", "the floor or a wall of a building", "a bedroom"]),
    "vehicle": ("personal", ["a photo of a car", "a motorbike on the road", "the inside of a vehicle"]),
    "cover": ("personal", ["the front cover of a book", "a decorated notebook cover", "product packaging with a logo"]),
    "game": ("other", ["a video game screenshot", "a mobile game screen with a score", "a game result screen"]),
    "medical": ("other", ["an X-ray image", "a medical scan", "a medical test report"]),
    "phone_screen": ("other", ["a phone lock screen", "a phone home screen with app icons", "a phone wallpaper"]),
    "app_page": ("other", ["a screenshot of a mobile app", "a news article on a phone", "a map or tracking page in an app"]),
}


def main():
    model, tokenizer = sys.argv[1:3]
    sess = ort.InferenceSession(model)
    tok = Tokenizer.from_file(tokenizer)
    data = json.loads(FILE.read_text())

    def embed(scenes):
        enc = [tok.encode(p) for s in scenes for p in s["prompts"]]
        n = max(len(e.ids) for e in enc)
        ids = np.array([e.ids + [0] * (n - len(e.ids)) for e in enc], np.int64)
        mask = np.array([[1] * len(e.ids) + [0] * (n - len(e.ids)) for e in enc], np.int64)
        image = np.zeros((1, 3, 224, 224), np.float32)
        t = sess.run(["text_embeds"], {"input_ids": ids, "attention_mask": mask, "pixel_values": image})[0]
        t = t / np.linalg.norm(t, axis=1, keepdims=True)
        t = t.reshape(len(scenes), 3, -1).mean(axis=1)
        return t / np.linalg.norm(t, axis=1, keepdims=True)

    old = [s for s in data["scenes"] if s["name"] not in NEW]
    kept = [e for s, e in zip(data["scenes"], data["text_embeds"]) if s["name"] not in NEW]
    # int8 models quantise per batch, so allow a small difference.
    same = (embed(old) * np.array(kept)).sum(axis=1)
    print(f"existing scenes: {len(old)}, worst similarity to the file {same.min():.5f}")
    if same.min() < 0.999:
        sys.exit("not the model these prompts were made with; nothing written")

    new = [{"name": n, "group": g, "prompts": p} for n, (g, p) in NEW.items()]
    data["scenes"] = old + new
    data["text_embeds"] = kept + [[round(float(v), 6) for v in row] for row in embed(new)]
    FILE.write_text(json.dumps(data))
    print(f"wrote {len(data['scenes'])} scenes")


if __name__ == "__main__":
    main()
