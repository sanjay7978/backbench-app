import sys, json, numpy as np, onnxruntime as ort
from pathlib import Path
sys.argv = ['x', sys.argv[1]] + sys.argv[2:]
S = Path(sys.argv[1])
import importlib.util
# reuse SCENES / preprocessing from bench.py without running it
src = (S / 'scene_bench/bench.py').read_text().split('sess = ort.InferenceSession')[0]
src = src.replace('model_path, model_dir, photos_dir, labels_csv, run_json, out_json = sys.argv[1:7]', ''); ns = {}; exec(src, ns)
SCENES = ns['SCENES']; names = list(SCENES)
from tokenizers import Tokenizer
tok = Tokenizer.from_file(str(S / 'tinyclip_dl/tokenizer.json'))
full = ort.InferenceSession(str(S / 'tinyclip_dl/onnx/model_int8.onnx'))
vis = ort.InferenceSession(str(S / 'tinyclip_dl/vision_model_int8.onnx'))
prompts = [p for n in names for p in SCENES[n][1]]
enc = [tok.encode(p) for p in prompts]; L = max(len(e.ids) for e in enc)
ids = np.array([e.ids + [0]*(L-len(e.ids)) for e in enc], np.int64)
mask = np.array([[1]*len(e.ids) + [0]*(L-len(e.ids)) for e in enc], np.int64)
x = np.random.RandomState(0).randn(2, 3, 224, 224).astype(np.float32)
t, i_full = full.run(['text_embeds', 'image_embeds'], {'input_ids': ids, 'attention_mask': mask, 'pixel_values': x})
i_vis = vis.run(['image_embeds'], {'pixel_values': x})[0]
print('max |full - vision|:', float(np.abs(i_full - i_vis).max()))
t = t / np.linalg.norm(t, axis=1, keepdims=True)
T = t.reshape(len(names), 3, -1).mean(1); T = T / np.linalg.norm(T, axis=1, keepdims=True)
json.dump({
  'model': 'TinyCLIP-ViT-8M-16-Text-3M-YFCC15M (int8, image tower), MIT licence, onnx-community',
  'input': {'size': 224, 'mean': [0.48145466, 0.4578275, 0.40821073], 'std': [0.26862954, 0.26130258, 0.27577711], 'resize': 'shortest side 224 bicubic, centre crop', 'layout': 'NCHW float32'},
  'logit_scale': 100.0,
  'scenes': [{'name': n, 'group': SCENES[n][0], 'prompts': SCENES[n][1]} for n in names],
  'text_embeds': [[round(float(v), 6) for v in row] for row in T],
}, open(S / 'tinyclip_dl/scene_prompts.json', 'w'))
print('scenes', len(names), 'dim', T.shape[1])
