#!/usr/bin/env bash
# Runs the eval harness on the connected phone and scores it.
#
#   tools/eval/run_on_device.sh [device id]
#   NO_SCORE=1 tools/eval/run_on_device.sh   # run only, score later
#
# 1. pushes the eval photo ids (from labels.csv) to the app's external files
#    folder, 2. runs integration_test/eval_run_test.dart with flutter drive
#    (the report lands in build/eval/run.json), 3. runs tools/eval.py.
# The test scans a copy of the DB. --keep-app-running matters: without it
# flutter drive uninstalls the app when the test ends, wiping its data. As a
# second guard the script backs up the app DB to build/eval/ before running.
set -euo pipefail
cd "$(dirname "$0")/../.."

ADB=${ADB:-$(command -v adb || echo "$HOME/Library/Android/sdk/platform-tools/adb")}
DEVICE=${1:-$("$ADB" devices | awk 'NR>1 && $2=="device"{print $1; exit}')}
[ -n "$DEVICE" ] || { echo "no phone connected (adb devices)"; exit 1; }
PKG=com.sanjay.backbench.dev # the debug build, not the released app
LABELS=test/fixtures/photos/labels.csv

mkdir -p build/eval
tail -n +2 "$LABELS" | cut -d, -f1 | sed 's/__.*//' | grep -v '^$' > build/eval/eval_ids.txt
echo "eval: $(wc -l < build/eval/eval_ids.txt | tr -d ' ') photo ids"
"$ADB" -s "$DEVICE" shell mkdir -p "/sdcard/Android/data/$PKG/files"
"$ADB" -s "$DEVICE" push build/eval/eval_ids.txt "/sdcard/Android/data/$PKG/files/eval_ids.txt" >/dev/null

# Syllabus text per course (git-ignored, from the VIT syllabus PDFs). The
# test loads them into its scratch DB. NO_SYLLABUS=1 runs without them.
"$ADB" -s "$DEVICE" shell 'rm -rf /sdcard/Android/data/'"$PKG"'/files/eval_syllabus /sdcard/Android/data/'"$PKG"'/files/eval_syllabus_*'
if [ -z "${NO_SYLLABUS:-}" ] && ls test/fixtures/syllabus_text/*.txt >/dev/null 2>&1; then
  for f in test/fixtures/syllabus_text/*.txt; do
    "$ADB" -s "$DEVICE" push "$f" "/sdcard/Android/data/$PKG/files/eval_syllabus_$(basename "$f")" >/dev/null
  done
  echo "eval: $(ls test/fixtures/syllabus_text/*.txt | wc -l | tr -d ' ') syllabi pushed"
fi

BACKUP="build/eval/app_db_backup_$(date +%Y%m%d_%H%M%S).sqlite"
"$ADB" -s "$DEVICE" exec-out run-as "$PKG" cat app_flutter/backbench.sqlite > "$BACKUP" \
  || { echo "could not back up the app DB; not running"; exit 1; }
[ -s "$BACKUP" ] || { echo "app DB backup is empty; not running"; exit 1; }
echo "eval: app DB backed up to $BACKUP"

# Close the app first. --keep-app-running leaves the last run's test app
# open; installing over a running app on vivo then makes flutter drive's
# launch bring the OLD app forward, so the test never starts and drive waits
# forever.
"$ADB" -s "$DEVICE" shell am force-stop "$PKG"

# NO_SESSION=1 runs with session propagation off (ablation).
SESSION_DEFINE=()
[ -z "${NO_SESSION:-}" ] || SESSION_DEFINE=(--dart-define=NO_SESSION=true)

flutter drive -d "$DEVICE" --keep-app-running \
  ${SESSION_DEFINE[@]+"${SESSION_DEFINE[@]}"} \
  --dart-define-from-file=config/backend.json \
  --driver=test_driver/eval_driver.dart \
  --target=integration_test/eval_run_test.dart

[ -n "${NO_SCORE:-}" ] || python3 tools/eval.py
