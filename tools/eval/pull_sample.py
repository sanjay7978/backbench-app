#!/usr/bin/env python3
"""Pick a random eval sample from the phone's gallery and copy it here.

    python3 tools/eval/pull_sample.py --db <copy of backbench.sqlite> \
        [--camera 80 --screenshot 50 --whatsapp 50 --other 20] [--seed 7] \
        [--after 2026-12-02] [--class-time]

--after keeps photos taken on or after that IST date. --class-time keeps
only camera photos taken inside a timetable session window (10 min before
to 15 min after, the R-D1 windows) - a targeted pull of likely class photos;
it uses the timetable only, never a pipeline decision.

The sample is drawn from the photos the app has already scanned (media_items,
i.e. inside the semester range), stratified by source and random within each
source: no pipeline decision is used to pick photos, so the baseline is not
biased towards what the pipeline already gets right.

Writes
  test/fixtures/photos/<asset_id>__<file name>   copies (git-ignored)
  test/fixtures/photos/labels.csv                 new rows with source and
                                                  taken_at filled in; existing
                                                  rows are kept as they are
Needs adb (Android SDK platform-tools) and one phone connected.
"""

from __future__ import annotations

import argparse
import csv
import os
import pathlib
import random
import shutil
import sqlite3
import subprocess
import sys
from datetime import datetime, timedelta, timezone

ROOT = pathlib.Path(__file__).resolve().parents[2]
PHOTOS = ROOT / "test/fixtures/photos"
LABELS = PHOTOS / "labels.csv"
COLUMNS = ["file", "source", "taken_at", "is_study", "course", "type", "duplicate_of", "scenario_ids"]
ADB = shutil.which("adb") or os.path.expanduser("~/Library/Android/sdk/platform-tools/adb")


def adb(*args: str) -> str:
    return subprocess.check_output([ADB, *args], text=True)


def media_store(ids: list[str]) -> dict[str, dict]:
    """_data path + times from the phone's MediaStore, by asset id."""
    out: dict[str, dict] = {}
    for i in range(0, len(ids), 50):
        chunk = ids[i:i + 50]
        res = adb("shell", "content", "query", "--uri", "content://media/external/images/media",
                  "--projection", "_id:_data:datetaken:date_added",
                  "--where", f"\"_id IN ({','.join(chunk)})\"")
        for line in res.splitlines():
            if not line.startswith("Row:"):
                continue
            fields = {}
            for part in line.split(", "):
                if "=" in part:
                    k, v = part.split("=", 1)
                    fields[k.strip().split(" ")[-1]] = v
            out[fields["_id"]] = fields
    return out


def taken_at(f: dict) -> str:
    """ISO UTC time: DATE_TAKEN (ms) if set, else DATE_ADDED (s)."""
    ms = f.get("datetaken", "NULL")
    ts = int(ms) / 1000 if ms not in ("NULL", "", "0") else int(f.get("date_added", "0"))
    return datetime.fromtimestamp(ts, timezone.utc).isoformat().replace("+00:00", "Z")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--db", type=pathlib.Path, required=True)
    ap.add_argument("--camera", type=int, default=80)
    ap.add_argument("--screenshot", type=int, default=50)
    ap.add_argument("--whatsapp", type=int, default=50)
    ap.add_argument("--other", type=int, default=20, help="every other source together")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--after", help="IST date YYYY-MM-DD: only photos taken on or after it")
    ap.add_argument("--class-time", action="store_true",
                    help="camera photos only inside a timetable session window")
    a = ap.parse_args()

    con = sqlite3.connect(f"file:{a.db}?mode=ro", uri=True)
    full = con.execute("SELECT asset_id, source, taken_at FROM media_items ORDER BY asset_id").fetchall()
    sessions = con.execute("SELECT weekday, start_min, end_min FROM sessions").fetchall()
    con.close()
    rows = [(a_, s_) for a_, s_, _ in full]
    ist = timezone(timedelta(hours=5, minutes=30))

    def taken_ist(t):
        # drift stores DateTime as ISO-8601 text here (store_date_time_values_as_text)
        # or as unix seconds; accept both.
        if t is None:
            return None
        if isinstance(t, (int, float)) or str(t).isdigit():
            return datetime.fromtimestamp(int(t), ist)
        return datetime.fromisoformat(str(t).replace("Z", "+00:00")).astimezone(ist)

    def in_class(t):
        if t is None:
            return False
        m = t.hour * 60 + t.minute
        return any(t.isoweekday() == wd and st - 10 <= m <= en + 15 for wd, st, en in sessions)

    keep = set()
    after = datetime.strptime(a.after, "%Y-%m-%d").replace(tzinfo=ist) if a.after else None
    for aid, src, t in full:
        ti = taken_ist(t)
        if after and (ti is None or ti < after):
            continue
        if a.class_time and src == "camera" and not in_class(ti):
            continue
        keep.add(aid)
    rows = [(a_, s_) for a_, s_ in rows if a_ in keep]

    existing: list[dict] = []
    if LABELS.exists():
        with LABELS.open(newline="", encoding="utf-8") as f:
            existing = [r for r in csv.DictReader(f) if r.get("file")]
    have = {r["file"].split("__", 1)[0] for r in existing}

    by_source: dict[str, list[str]] = {"camera": [], "screenshot": [], "whatsapp": [], "other": []}
    for aid, src in rows:
        if aid not in have:
            by_source[src if src in by_source else "other"].append(aid)
    rng = random.Random(a.seed)
    want = {"camera": a.camera, "screenshot": a.screenshot, "whatsapp": a.whatsapp, "other": a.other}
    picked = []
    for src, ids in by_source.items():
        picked += rng.sample(ids, min(want[src], len(ids)))

    ms = media_store(picked)
    PHOTOS.mkdir(parents=True, exist_ok=True)
    src_of = dict(rows)
    new_rows = []
    for aid in picked:
        f = ms.get(aid)
        if not f:
            print(f"skip {aid}: not in MediaStore any more", file=sys.stderr)
            continue
        name = f"{aid}__{pathlib.PurePosixPath(f['_data']).name}"
        dest = PHOTOS / name
        if not dest.exists():
            subprocess.run([ADB, "pull", f["_data"], str(dest)], check=True, stdout=subprocess.DEVNULL)
        new_rows.append({"file": name, "source": src_of[aid], "taken_at": taken_at(f),
                         "is_study": "", "course": "", "type": "", "duplicate_of": "", "scenario_ids": ""})

    with LABELS.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=COLUMNS)
        w.writeheader()
        for r in sorted(existing + new_rows, key=lambda r: r["taken_at"]):
            w.writerow({k: r.get(k, "") for k in COLUMNS})
    print(f"pulled {len(new_rows)} photos; labels.csv has {len(existing) + len(new_rows)} rows")
    return 0


if __name__ == "__main__":
    sys.exit(main())
