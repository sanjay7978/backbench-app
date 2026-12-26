#!/usr/bin/env bash
# Rebuilds the pictures in docs/readme/ (macOS, needs Google Chrome
# and ffmpeg):
#   tools/readme/build.sh
# Run it after a visible change to the app.
set -euo pipefail
cd "$(dirname "$0")/../.."
here="$PWD/tools/readme"
work="$PWD/build/readme"
out="$PWD/docs/readme"
chrome="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
mkdir -p "$work" "$out"

shot() { # <page> <width> <height> <scale> <png>
  "$chrome" --headless=new --disable-gpu --hide-scrollbars \
    --allow-file-access-from-files --user-data-dir="$work/chrome-$(basename "$5" .png)" \
    --default-background-color=00000000 --force-device-scale-factor="$4" \
    --virtual-time-budget=4000 --window-size="$2,$3" --screenshot="$5" "$1" \
    2>/dev/null
}

# 1. The drawn photos. The JPEG is committed, so this only runs after an edit.
if [ "$here/photos.html" -nt "$here/photos.jpg" ]; then
  shot "file://$here/photos.html" 2560 1920 1 "$work/photos.png"
  sips -s format jpeg -s formatOptions 82 "$work/photos.png" \
    --out "$here/photos.jpg" >/dev/null
fi

# 2. The app's real screens, and the scoring example from its real sorter.
SHOTS="/timetable,/import" README_OUT="$work" flutter test tools/readme/render.dart
{ printf 'example('; cat "$work/example.json"; printf ')'; } > "$work/example.js"

# 3. The composed pictures.
art="file://$here/art.html?out=file://$work"
shot "$art&fig=hero" 1600 820 1.25 "$out/hero.png" &
shot "$art&fig=social" 1280 640 1 "$out/social-preview.png" &
for theme in light dark; do
  shot "$art&fig=example&theme=$theme" 1600 1127 1.25 "$out/example-$theme.png" &
  shot "$art&fig=widgets&theme=$theme" 390 810 1.6667 "$out/widgets-$theme.png" &
  for s in home subject inbox search timetable import; do
    sips -Z 1350 "$work/$s-$theme.png" --out "$out/$s-$theme.png" >/dev/null
  done
done
wait

# 4. The moving picture: 192 frames, 20 on each page. Needs ffmpeg.
for n in 0 1 2 3 4 5 6 7 8 9; do
  shot "file://$here/demo.html?out=file://$work&page=$n" 3600 2800 1 "$work/demo-$n.png" &
  [ $((n % 5)) -ne 4 ] || wait # five browsers at a time
done
wait
ffmpeg -v error -y -framerate 1 -i "$work/demo-%d.png" -frames:v 192 \
  -vf "untile=4x5,setpts=N/20/TB,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=none:diff_mode=rectangle" \
  -r 20 "$out/demo.gif"
