"""Backbench prototype: parse a copy-pasted VTOP Time Table page into structured JSON."""
import re, json, sys

COURSE_RE = re.compile(r'^([A-Z]{4}\d{3}[A-Z])\s*-\s*(.+)$')
CLASS_ID_RE = re.compile(r'^VL\d{10,}$')
CELL_RE = re.compile(r'^([A-Z]+\d+)-([A-Z]{4}\d{3}[A-Z])-([A-Z]+)-([A-Z0-9]+)-(\w+)$')
DAYS = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]

def parse_courses(lines):
    courses, i = [], 0
    while i < len(lines):
        m = COURSE_RE.match(lines[i])
        if not m:
            i += 1; continue
        c = {"code": m.group(1), "title": m.group(2).strip()}
        j = i + 1
        if j < len(lines) and lines[j].startswith("("):
            c["type"] = lines[j].strip("() ").strip(); j += 1
        while j < len(lines) and not CLASS_ID_RE.match(lines[j]) and not COURSE_RE.match(lines[j]):
            j += 1
        if j < len(lines) and CLASS_ID_RE.match(lines[j]):
            c["class_id"] = lines[j]
            c["slots"] = lines[j+1].rstrip(" -").split("+")
            c["venue"] = lines[j+2]
            c["faculty"] = lines[j+3].rstrip(" -").strip()
            c["school"] = lines[j+4]
            i = j + 5
        else:
            i = j
        courses.append(c)
    return courses

def parse_grid(raw_lines):
    rows = [l.split("\t") for l in raw_lines if "\t" in l]
    times = {}
    sessions, day, kind = [], None, None
    for idx, r in enumerate(rows):
        r = [x.strip() for x in r]
        if r[0] in ("THEORY", "LAB") and len(r) > 1 and r[1] == "Start":
            kind = r[0]
            end = [x.strip() for x in rows[idx + 1]][1:]
            times[kind] = list(zip(r[2:], end))
        elif r[0] in DAYS:
            day, cells, k = r[0], r[2:], r[1]
            sessions += collect(day, k, cells, times)
        elif r[0] == "LAB" and day:
            sessions += collect(day, "LAB", r[1:], times)
    return sessions

def collect(day, kind, cells, times):
    out = []
    for col, cell in enumerate(cells):
        m = CELL_RE.match(cell)
        if m and col < len(times.get(kind, [])):
            start, end = times[kind][col]
            out.append({"day": day, "start": start, "end": end, "slot": m.group(1),
                        "code": m.group(2), "kind": m.group(3), "venue": m.group(4)})
    return out

if __name__ == "__main__":
    raw = open(sys.argv[1], encoding="utf-8").read().splitlines()
    lines = [l.strip() for l in raw if l.strip()]
    data = {"courses": parse_courses(lines), "sessions": parse_grid(raw)}
    print(json.dumps(data, indent=2))
