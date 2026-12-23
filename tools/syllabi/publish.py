#!/usr/bin/env python3
"""Publishes course syllabi for every Backbench user.

  python3 tools/syllabi/publish.py <folder>            # show what would change
  python3 tools/syllabi/publish.py <folder> --publish  # upload it

<folder> holds one text file per course, named by its code (BCSE301L.txt): the
text of the VIT syllabus PDF, e.g. from `pdftotext file.pdf BCSE301L.txt`.
Only new and changed courses are uploaded. Needs supabase/course_syllabi.sql
and the project URL and service key in ~/.backbench/ (as for the calendar).
"""
import json
import re
import sys
import urllib.request
from pathlib import Path

CODE = re.compile(r"[A-Z]{4}\d{3}[A-Z]")
# What the app's parser looks for (lib/features/subjects/syllabus).
TOPICS = re.compile(r"module\s*:\s*\d|experiments", re.I)
KEYS = Path.home() / ".backbench"


def call(method, path, body=None):
    key = (KEYS / "supabase_service_key").read_text().strip()
    url = (KEYS / "supabase_url").read_text().strip().rstrip("/")
    req = urllib.request.Request(
        f"{url}/rest/v1/{path}",
        method=method,
        data=None if body is None else json.dumps(body).encode(),
        headers={
            "apikey": key,
            "Authorization": f"Bearer {key}",
            "Content-Type": "application/json",
            "Prefer": "resolution=merge-duplicates,return=minimal",
        },
    )
    with urllib.request.urlopen(req, timeout=20) as res:
        text = res.read().decode()
    return json.loads(text) if text else None


def main():
    args = [a for a in sys.argv[1:] if a != "--publish"]
    if len(args) != 1:
        sys.exit(__doc__)
    online = {
        r["course_code"]: r
        for r in call("GET", "course_syllabi?select=course_code,version,syllabus")
    }
    rows = []
    for f in sorted(Path(args[0]).glob("*.txt")):
        code, text = f.stem.upper(), f.read_text().replace("\f", "\n").strip()
        if not CODE.fullmatch(code):
            print(f"skipped {f.name}: not named like a course code")
        elif not TOPICS.search(text):
            print(f"skipped {f.name}: no modules or experiments found")
        elif code not in online:
            rows.append({"course_code": code, "version": 1, "syllabus": text})
            print(f"new      {code}")
        elif online[code]["syllabus"] != text:
            v = online[code]["version"] + 1
            rows.append({"course_code": code, "version": v, "syllabus": text})
            print(f"changed  {code} -> version {v}")
    print(f"{len(online)} online, {len(rows)} to upload")
    if rows and "--publish" in sys.argv:
        call("POST", "course_syllabi?on_conflict=course_code", rows)
        print("uploaded")


if __name__ == "__main__":
    main()
