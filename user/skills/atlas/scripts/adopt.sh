#!/usr/bin/env bash
# Update step 2. Hands a project set up before atlas.sh (the pre-split layout, or .ai/ installed by hand) to
# atlas.sh, by writing the .claude/toolkit.txt it needs. A file still identical to the stock pre-split
# version is recorded as untouched, so the update that follows refreshes it instead of asking for a merge;
# every other file is left for atlas.sh to compare. Then sets the mode. Writes .claude/toolkit.txt, and
# through atlas.sh the .git/info/exclude block and, in team mode, .gitignore. Never writes git.
#
# Usage, from the project root: bash adopt.sh <toolkit-dir> <solo|team> "<packs>"
# Then run: bash <toolkit-dir>/atlas.sh update --dry-run, and the update itself.

set -u

tk=${1:-}
mode=${2:-}
packs=${3:-}
manifest=.claude/toolkit.txt
legacy="$(cd "$(dirname "$0")/../legacy/update" && pwd)"

fail() { echo "adopt: $*" >&2; exit 1; }
sum() { cksum < "$1" | awk '{ print $1 "-" $2 }'; }
same() { diff -q --strip-trailing-cr "$1" "$2" >/dev/null 2>&1; }

[ -n "$tk" ] && [ -n "$mode" ] || fail "usage: adopt.sh <toolkit-dir> <solo|team> \"<packs>\""
[ -f "$tk/atlas.sh" ] || fail "'$tk' is not the toolkit (no atlas.sh)"
case "$mode" in solo|team) ;; *) fail "the mode is solo or team, not '$mode'" ;; esac
[ -f "$manifest" ] && fail "$manifest exists: this project is already adopted; run atlas.sh update"
[ -f .ai/overview/root-overview.md ] || fail "no .ai/overview/root-overview.md: nothing to adopt; run /atlas install"
for f in .ai/master-prompt.md .ai/standards/dispatching.md .claude/hooks .claude/skills/manager .claude/skills/handoff; do
  [ -e "$f" ] && fail "$f is still here: the pre-split files go first (atlas update step 1)"
done
if grep -qE 'require-agent-model|require-readonly-git|session-handoff' .claude/settings.json 2>/dev/null; then
  fail ".claude/settings.json still registers the toolkit hooks: they go first (atlas update step 1)"
fi

# The stock files, recorded with the project's own checksum, so a line-ending difference still reads as untouched.
n=0
lines=$(
  cd "$legacy" && find . -type f | sed 's|^\./||' | sort | while IFS= read -r rel; do
    case "$rel" in .claude/settings.json) continue ;; esac
    [ -f "$OLDPWD/$rel" ] && same "$rel" "$OLDPWD/$rel" && echo "file: $(sum "$OLDPWD/$rel") $(sum "$rel") $rel"
  done
)
[ -n "$lines" ] && n=$(printf '%s\n' "$lines" | wc -l | tr -d ' ')

mkdir -p .claude
{
  echo "# The agent toolkit in this project."
  echo "# Written by atlas update's adopt.sh, before the first atlas.sh update rewrites it."
  echo "version: adopted"
  echo "source: $tk"
  echo "packs: core $packs"
  [ -n "$lines" ] && printf '%s\n' "$lines"
} > "$manifest"
echo "adopt: wrote $manifest, $n stock file(s) recorded as untouched."

# The mode: atlas.sh rewrites the exclude block, and in team mode the .gitignore lines.
bash "$tk/atlas.sh" mode "$mode" || fail "atlas.sh mode $mode failed (above)"
exit 0
