#!/usr/bin/env bash
# Screenshots every scene, state and theme of a mockup built on the mockup template, with the
# headless Chromium of Playwright (render.py beside this script). Needs Python 3 and the playwright
# package with its Chromium; never the installed Edge or Chrome.
#
#   bash render.sh <page.html> [--size 1440x900] [--out <folder>] [--themes "light dark"]
#
# Scene and state ids come from the page's data-scene and data-state attributes, and each one
# opens through ?scene=&state=&theme=, as the template does. A page without data-scene is
# rendered once per theme.
set -u

page="" size="1440x900" out="" themes="light dark"
while [ $# -gt 0 ]; do
  case "$1" in
    --size) size="$2"; shift 2 ;;
    --out) out="$2"; shift 2 ;;
    --themes) themes="$2"; shift 2 ;;
    -*) echo "render: unknown option $1" >&2; exit 2 ;;
    *) page="$1"; shift ;;
  esac
done
[ -n "$page" ] && [ -f "$page" ] || { echo "usage: render.sh <page.html> [--size WxH] [--out dir] [--themes \"light dark\"]" >&2; exit 2; }
[ -n "$out" ] || out="$(dirname "$page")/renders"
mkdir -p "$out"
out="$(cd "$out" && pwd)"  # absolute: the browser does not run in this folder

py=""
for c in python3 python; do
  # The Windows Store stand-in for python answers no version: skip it.
  command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys' >/dev/null 2>&1 && { py=$c; break; }
done
[ -n "$py" ] || { echo "render: needs Python 3 and Playwright: python -m pip install playwright, then python -m playwright install chromium" >&2; exit 1; }

# Paths as the browser sees them: Windows paths under Git Bash, plain paths elsewhere.
native() { if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else echo "$1"; fi; }
abs="$(cd "$(dirname "$page")" && pwd)/$(basename "$page")"
url="file:///$(native "$abs" | sed -e 's|^/||' -e 's| |%20|g')"

# Every data-state inside a data-scene section, as scene:state, in page order.
pairs="$(grep -o 'data-\(scene\|state\)="[^"]*"' "$page" | awk -F'"' '
  /^data-scene/ { scene = $2; next }
  scene != "" && !seen[scene ":" $2]++ { print scene ":" $2 }')"
[ -n "$pairs" ] || pairs="page:page"

w="${size%x*}" h="${size#*x}"
case "$w$h" in *[!0-9]*|"") echo "render: --size is WIDTHxHEIGHT, not $size" >&2; exit 2 ;; esac
shots=()
for pair in $pairs; do
  scene="${pair%%:*}" state="${pair#*:}"
  for theme in $themes; do
    if [ "$pair" = "page:page" ]; then query="?theme=$theme" name="$theme"; else query="?scene=$scene&state=$state&theme=$theme" name="$scene--$state--$theme"; fi
    file="$out/$name.png"
    rm -f "$file"
    shots+=("$url$query" "$(native "$file")")
  done
done
# render.py prints each file it writes and says which shots failed.
"$py" "$(native "$(cd "$(dirname "$0")" && pwd)/render.py")" "$w" "$h" "${shots[@]}" | tee "$out/.written"
status=${PIPESTATUS[0]}
count=$(wc -l < "$out/.written" | tr -d ' '); rm -f "$out/.written"
echo "render: $count image(s) in $out"
exit "$status"
