#!/usr/bin/env python3
"""Register photos you copied into test/fixtures/photos/ by hand.

    python3 tools/eval/register_photos.py [--dry-run]

The eval harness scans the ORIGINAL photo in the phone's gallery (so the
metadata is exactly what the phone sees), which means every eval photo must
be in the connected phone's gallery. For each file in test/fixtures/photos/
whose name does not start with "<asset id>__", this looks the file up in the
phone's MediaStore by file name (and size, when two share a name), renames it
to "<asset id>__<name>" and appends a labels.csv row with source and taken_at
filled in (the label columns stay empty for review).

Files that are not in this phone's gallery are listed and left alone: copy
them to the phone first (e.g. into DCIM/ or Pictures/) and run this again.
Needs adb and one phone connected.
"""

from __future__ import annotations

import argparse
import csv
import os
import pathlib
import re
import shutil
import subprocess
import sys
from datetime import datetime, timezone

ROOT = pathlib.Path(__file__).resolve().parents[2]
PHOTOS = ROOT / "test/fixtures/photos"
LABELS = PHOTOS / "labels.csv"
COLUMNS = ["file", "source", "taken_at", "is_study", "course", "type", "duplicate_of", "scenario_ids"]
ADB = shutil.which("adb") or os.path.expanduser("~/Library/Android/sdk/platform-tools/adb")
IMAGE_EXT = {".jpg", ".jpeg", ".png", ".webp", ".heic", ".heif"}
REGISTERED = re.compile(r"^\d+__")


def media_rows(name: str) -> list[dict]:
    """MediaStore rows whose display name is [name]."""
    safe = name.replace("'", "''")
    res = subprocess.check_output(
        [ADB, "shell", "content", "query", "--uri", "content://media/external/images/media",
         "--projection", "_id:_data:_size:datetaken:date_added:relative_path",
         "--where", f"\"_display_name='{safe}'\""], text=True)
    rows = []
    for line in res.splitlines():
        if not line.startswith("Row:"):
            continue
        f = {}
        # relative_path and _data never contain ", " on Android, so this split is safe.
        for part in line.split(", "):
            if "=" in part:
                k, v = part.split("=", 1)
                f[k.strip().split(" ")[-1]] = v
        rows.append(f)
    return rows


def source_of(rel: str, name: str) -> str:
    """Same folder rules as the app's source detection (R-B), simplified."""
    p = rel.lower()
    if "screenshot" in p or name.lower().startswith("screenshot"):
        return "screenshot"
    if "whatsapp" in p or re.match(r"IMG-\d{8}-WA\d+", name):
        return "whatsapp"
    if any(a in p for a in ("telegram", "signal", "instagram", "snapchat")):
        return "otherChat"
    if "download" in p:
        return "download"
    if p.startswith("dcim/"):
        return "camera"
    return "other"


def taken_at(f: dict) -> str:
    ms = f.get("datetaken", "NULL")
    ts = int(ms) / 1000 if ms not in ("NULL", "", "0") else int(f.get("date_added", "0"))
    return datetime.fromtimestamp(ts, timezone.utc).isoformat().replace("+00:00", "Z")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--dry-run", action="store_true")
    a = ap.parse_args()

    with LABELS.open(newline="", encoding="utf-8") as f:
        rows = [r for r in csv.DictReader(f) if r.get("file")]
    known = {r["file"].split("__", 1)[0] for r in rows}

    todo = sorted(p for p in PHOTOS.iterdir()
                  if p.is_file() and p.suffix.lower() in IMAGE_EXT and not REGISTERED.match(p.name))
    added, missing, ambiguous = [], [], []
    for p in todo:
        cands = media_rows(p.name)
        if len(cands) > 1:
            size = str(p.stat().st_size)
            cands = [c for c in cands if c.get("_size") == size] or cands
        if not cands:
            missing.append(p.name)
            continue
        if len(cands) > 1:
            ambiguous.append(p.name)
            continue
        c = cands[0]
        if c["_id"] in known:
            print(f"already in labels.csv: {p.name} (asset {c['_id']})")
            continue
        new = f"{c['_id']}__{p.name}"
        row = {"file": new, "source": source_of(c.get("relative_path", ""), p.name), "taken_at": taken_at(c),
               "is_study": "", "course": "", "type": "", "duplicate_of": "", "scenario_ids": ""}
        if not a.dry_run:
            p.rename(PHOTOS / new)
        rows.append(row)
        known.add(c["_id"])
        added.append(new)

    if added and not a.dry_run:
        rows.sort(key=lambda r: r["taken_at"])
        with LABELS.open("w", newline="", encoding="utf-8") as f:
            w = csv.DictWriter(f, fieldnames=COLUMNS)
            w.writeheader()
            for r in rows:
                w.writerow({k: r.get(k, "") for k in COLUMNS})

    print(f"registered {len(added)} photo(s){' (dry run)' if a.dry_run else ''}; labels.csv has {len(rows)} rows")
    if missing:
        print(f"\nNot in this phone's gallery ({len(missing)}): copy them to the phone and run again")
        for n in missing:
            print("  ", n)
    if ambiguous:
        print(f"\nSeveral gallery photos share the name and size ({len(ambiguous)}): rename the copy and run again")
        for n in ambiguous:
            print("  ", n)
    return 0


if __name__ == "__main__":
    sys.exit(main())
