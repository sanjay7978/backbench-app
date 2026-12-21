#!/usr/bin/env python3
"""Score a pipeline run against the labelled eval set.

    python3 tools/eval.py [--run build/eval/run.json]
                          [--labels test/fixtures/photos/labels.csv]
                          [--history eval_history] [--no-save]

Inputs
  run.json    written by integration_test/eval_run_test.dart (one entry per
              scanned photo: stage outputs + final status/class).
  labels.csv  ground truth: file, source, taken_at, is_study, course, type,
              duplicate_of, scenario_ids. `file` is "<asset_id>__<name>".

Definitions (docs/pipeline.md, "Evaluation harness and targets")
  kept          status auto | inbox | general  (the photo is visible in the app)
  study P / R   over photos that are not labelled duplicates; a distinct
                study photo hidden as a duplicate counts as a miss
  auto P        share of auto-filed photos that are study material
  course acc    auto-filed study photos with a labelled course: filed class's
                course code == label (exact, and base code without L/P/E)
  review rate   status inbox / all labelled photos
  ignore rate   status ignored | excluded | not scanned / all labelled photos
  duplicates    positive = status duplicate; truth = duplicate_of set;
                recall only over copies the scan reached
  scenario      pass / review / fail per photo, see outcome()

Each run is saved to eval_history/<UTC timestamp>.json (metrics + scenario
table + pipeline version + git commit), so runs can be compared over time.
Standard library only.
"""

from __future__ import annotations

import argparse
import csv
import datetime as dt
import json
import pathlib
import re
import subprocess
import sys
from collections import Counter, defaultdict

ROOT = pathlib.Path(__file__).resolve().parent.parent
KEPT = {"auto", "inbox", "general"}
DROPPED = {"ignored", "excluded", "not_scanned", "pending"}

# Targets from docs/pipeline.md.
TARGETS = {
    "study_recall": 0.97,
    "study_precision_auto": 0.95,
    "course_accuracy_auto": 0.97,
    "review_rate": 0.10,  # at most
    "duplicate_precision": 0.99,
}


def asset_id(file: str) -> str:
    return file.split("__", 1)[0]


def truthy(v: str) -> bool:
    return v.strip().lower() in {"1", "true", "yes", "y"}


def base_code(code: str) -> str:
    return re.sub(r"[A-Z]$", "", code.strip().upper())


def ratio(num: int, den: int) -> float | None:
    return None if den == 0 else num / den


def load_labels(path: pathlib.Path) -> list[dict]:
    with path.open(newline="", encoding="utf-8") as f:
        rows = [r for r in csv.DictReader(f) if r.get("file", "").strip()]
    for r in rows:
        r["asset_id"] = asset_id(r["file"])
        r["course"] = r.get("course", "").strip().upper()
        # PREV = study material of an earlier semester: should not be filed
        # this semester, so it counts as "should not be kept".
        r["study"] = truthy(r.get("is_study", "")) and r["course"] != "PREV"
        r["dup_of"] = asset_id(r["duplicate_of"]) if r.get("duplicate_of", "").strip() else ""
        r["scenarios"] = [s.strip() for s in re.split(r"[;, ]+", r.get("scenario_ids", "")) if s.strip()]
    return rows


def predicted(photo: dict | None, classes: dict) -> dict:
    """The run's answer for one photo, flattened."""
    if photo is None:
        return {"status": "not_scanned", "course": "", "suggested": "", "rule": "", "dup_of": ""}

    def code(cid):
        return (classes.get(cid) or {}).get("course_code", "") if cid else ""

    decision = ((photo.get("debug") or {}).get("decision") or {}) if isinstance(photo.get("debug"), dict) else {}
    tags = photo.get("tags") or []
    rule = decision.get("rule") or next((t for t in tags if isinstance(t, str) and t.startswith("R-")), "")
    return {
        "status": photo["status"],
        "course": code(photo.get("class_id")),
        "suggested": code(photo.get("suggested_class_id")),
        "second": code(photo.get("second_suggested_class_id")),
        "rule": rule,
        "dup_of": photo.get("duplicate_of") or "",
    }


def outcome(label: dict, pred: dict) -> str:
    """pass / review / fail for one photo."""
    s = pred["status"]
    if label["dup_of"] and label["study"]:
        return "pass" if s == "duplicate" else ("review" if s in KEPT else "fail")
    if not label["study"]:  # a non-study copy is right when hidden either way
        if s in DROPPED or s == "duplicate":
            return "pass"
        return "review" if s == "inbox" else "fail"
    # Study material.
    if s not in KEPT:
        return "fail"  # lost: ignored, excluded, hidden as a duplicate
    if not label["course"] or label["course"] in {"*", "GENERAL", "OTHER"}:
        return "review" if s == "inbox" else "pass"
    if s == "auto":
        return "pass" if pred["course"] == label["course"] else "fail"
    if s == "general":
        return "review"
    return "review"  # inbox


def compute(labels: list[dict], run: dict) -> dict:
    classes = run.get("classes", {})
    photos = {p["asset_id"]: p for p in run.get("photos", [])}
    rows = []
    for lab in labels:
        pred = predicted(photos.get(lab["asset_id"]), classes)
        rows.append((lab, pred, outcome(lab, pred)))

    n = len(rows)
    status = Counter(p["status"] for _, p, _ in rows)

    distinct = [(l, p) for l, p, _ in rows if not l["dup_of"]]
    tp = sum(1 for l, p in distinct if l["study"] and p["status"] in KEPT)
    fp = sum(1 for l, p in distinct if not l["study"] and p["status"] in KEPT)
    fn = sum(1 for l, p in distinct if l["study"] and p["status"] not in KEPT)
    auto = [(l, p) for l, p in distinct if p["status"] == "auto"]
    auto_study = sum(1 for l, _ in auto if l["study"])

    graded = [(l, p) for l, p in auto if l["study"] and l["course"] and l["course"] not in {"*", "GENERAL", "OTHER"}]
    exact = sum(1 for l, p in graded if p["course"] == l["course"])
    base = sum(1 for l, p in graded if base_code(p["course"]) == base_code(l["course"]))

    # Top-1 including the Inbox suggestion: how often the right course is offered.
    offered = [(l, p) for l, p in distinct if l["study"] and l["course"] and l["course"] not in {"*", "GENERAL", "OTHER"}
               and p["status"] in {"auto", "inbox"}]
    top1 = sum(1 for l, p in offered if (p["course"] if p["status"] == "auto" else p["suggested"]) == l["course"])

    confusion: dict[str, Counter] = defaultdict(Counter)
    for l, p in graded:
        confusion[l["course"]][p["course"] or "-"] += 1

    dup_pred = [(l, p) for l, p, _ in rows if p["status"] == "duplicate"]
    # Recall only over copies the scan reached (not excluded / out of range).
    dup_true = [(l, p) for l, p, _ in rows if l["dup_of"] and p["status"] not in {"not_scanned", "excluded"}]
    dup_tp = sum(1 for l, _ in dup_pred if l["dup_of"])

    lost_by_rule = Counter(p["rule"] or p["status"] for l, p, _ in rows
                           if l["study"] and not l["dup_of"] and p["status"] not in KEPT)

    scen: dict[str, Counter] = defaultdict(Counter)
    for l, _, o in rows:
        for s in l["scenarios"] or ["(none)"]:
            scen[s][o] += 1

    def scen_key(s):
        m = re.match(r"([A-Z]+)(\d+)$", s)
        return (m.group(1), int(m.group(2))) if m else ("~", 0, s)

    metrics = {
        "n_labelled": n,
        "n_study": sum(1 for l, _ in distinct if l["study"]),
        "status_counts": dict(status),
        # Phase 2+: the S8 bucket behind each status (absent in older runs).
        "bucket_counts": dict(Counter(photos[l["asset_id"]].get("bucket") or "-"
                                      for l in labels if l["asset_id"] in photos)),
        "study_precision_kept": ratio(tp, tp + fp),
        "study_recall": ratio(tp, tp + fn),
        "study_precision_auto": ratio(auto_study, len(auto)),
        "course_accuracy_auto": ratio(exact, len(graded)),
        "course_accuracy_auto_base": ratio(base, len(graded)),
        "course_top1_incl_inbox": ratio(top1, len(offered)),
        "review_rate": ratio(status["inbox"], n),
        "ignore_rate": ratio(sum(status[s] for s in DROPPED), n),
        "auto_rate": ratio(status["auto"], n),
        "duplicate_precision": ratio(dup_tp, len(dup_pred)),
        "duplicate_recall": ratio(sum(1 for _, p in dup_true if p["status"] == "duplicate"), len(dup_true)),
        "lost_study_by_rule": dict(lost_by_rule.most_common()),
        "course_confusion": {k: dict(v) for k, v in sorted(confusion.items())},
    }
    table = [
        {"scenario": s, "n": sum(c.values()), "pass": c["pass"], "review": c["review"], "fail": c["fail"]}
        for s, c in sorted(scen.items(), key=lambda kv: scen_key(kv[0]))
    ]
    failures = [
        {"file": l["file"], "scenarios": l["scenarios"], "is_study": l["study"], "course": l["course"],
         "status": p["status"], "pred_course": p["course"] or p["suggested"], "rule": p["rule"]}
        for l, p, o in rows if o == "fail"
    ]
    unlabelled = sorted(set(photos) - {l["asset_id"] for l in labels})
    return {"metrics": metrics, "scenarios": table, "failures": failures, "unlabelled_in_run": unlabelled}


def pct(v):
    return "  n/a" if v is None else f"{100 * v:5.1f}%"


def report(res: dict, run: dict) -> str:
    m = res["metrics"]
    out = [
        f"Eval run: pipeline v{run.get('pipeline_version')}  ·  {m['n_labelled']} labelled photos "
        f"({m['n_study']} study)  ·  scan {run.get('scan_ms', 0) / 1000:.0f} s"
        f"  ·  syllabi {len(run.get('syllabi_loaded') or [])}",
        "",
        f"{'metric':32} {'value':>7}   target",
    ]

    def line(name, key, target=None, at_most=False):
        v = m[key]
        t = "" if target is None else (f"<= {100 * target:.0f}%" if at_most else f">= {100 * target:.0f}%")
        ok = "" if target is None or v is None else ("  ok" if (v <= target if at_most else v >= target) else "  MISS")
        out.append(f"{name:32} {pct(v):>7}   {t}{ok}")

    line("Study recall", "study_recall", TARGETS["study_recall"])
    line("Study precision (kept)", "study_precision_kept")
    line("Study precision (auto-filed)", "study_precision_auto", TARGETS["study_precision_auto"])
    line("Course accuracy (auto-filed)", "course_accuracy_auto", TARGETS["course_accuracy_auto"])
    line("  same course, any L/P", "course_accuracy_auto_base")
    line("Right course offered (auto+inbox)", "course_top1_incl_inbox")
    line("Auto-file rate", "auto_rate")
    line("Review rate (Inbox)", "review_rate", TARGETS["review_rate"], at_most=True)
    line("Ignore rate", "ignore_rate")
    line("Duplicate precision", "duplicate_precision", TARGETS["duplicate_precision"])
    line("Duplicate recall", "duplicate_recall")
    out += ["", "Status counts: " + ", ".join(f"{k} {v}" for k, v in sorted(m["status_counts"].items()))]
    if set(m.get("bucket_counts", {})) - {"-"}:
        out.append("Buckets: " + ", ".join(f"{k} {v}" for k, v in sorted(m["bucket_counts"].items())))
    if m["lost_study_by_rule"]:
        out.append("Study photos lost, by rule: " + ", ".join(f"{k} {v}" for k, v in m["lost_study_by_rule"].items()))
    out += ["", f"{'scenario':10} {'n':>4} {'pass':>5} {'review':>7} {'fail':>5} {'pass%':>7}"]
    for r in res["scenarios"]:
        out.append(f"{r['scenario']:10} {r['n']:>4} {r['pass']:>5} {r['review']:>7} {r['fail']:>5} "
                   f"{pct(ratio(r['pass'], r['n'])):>7}")
    if res["unlabelled_in_run"]:
        out += ["", f"{len(res['unlabelled_in_run'])} scanned photos have no label row."]
    if run.get("missing_from_gallery"):
        out.append(f"{len(run['missing_from_gallery'])} eval photos are no longer in the gallery.")
    return "\n".join(out)


def git_commit() -> str:
    try:
        return subprocess.check_output(["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, text=True).strip()
    except Exception:
        return ""


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--run", type=pathlib.Path, default=ROOT / "build/eval/run.json")
    ap.add_argument("--labels", type=pathlib.Path, default=ROOT / "test/fixtures/photos/labels.csv")
    ap.add_argument("--history", type=pathlib.Path, default=ROOT / "eval_history")
    ap.add_argument("--no-save", action="store_true", help="do not write to eval_history/")
    ap.add_argument("--tag", default="", help="short label saved with the run, e.g. no-syllabus")
    a = ap.parse_args()

    run = json.loads(a.run.read_text(encoding="utf-8"))
    labels = load_labels(a.labels)
    if not labels:
        print(f"no labelled rows in {a.labels}", file=sys.stderr)
        return 1
    res = compute(labels, run)
    print(report(res, run))

    if not a.no_save:
        a.history.mkdir(parents=True, exist_ok=True)
        stamp = dt.datetime.now(dt.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
        suffix = f"_{a.tag}" if a.tag else ""
        path = a.history / f"{stamp}{suffix}.json"
        n = 2
        while path.exists():  # never overwrite a saved run
            path = a.history / f"{stamp}{suffix}_{n}.json"
            n += 1
        path.write_text(json.dumps({
            "saved_at": stamp,
            "tag": a.tag,
            "git_commit": git_commit(),
            "pipeline_version": run.get("pipeline_version"),
            "run_at": run.get("run_at"),
            "scan_ms": run.get("scan_ms"),
            "labels_file": str(a.labels.relative_to(ROOT)) if a.labels.is_relative_to(ROOT) else str(a.labels),
            **res,
        }, indent=2), encoding="utf-8")
        print(f"\nSaved {path.relative_to(ROOT) if path.is_relative_to(ROOT) else path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
