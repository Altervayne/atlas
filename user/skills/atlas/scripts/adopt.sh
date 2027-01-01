#!/usr/bin/env bash
# Update step 2. Hands a project set up without atlas.sh to it: the pre-split layout after step 1, or a knowledge
# base made by hand, either in .ai/ (the 2.x name) or already in .atlas/. Writes the manifest atlas.sh needs,
# recording every file still identical to the stock pre-split version as untouched, so the update that follows
# refreshes it instead of asking for a merge; every other file is left for atlas.sh to compare. A project in
# .ai/ is then moved to .atlas/ by atlas.sh move. Last, sets the mode through atlas.sh mode, which writes the
# .git/info/exclude block and, in team mode, the .gitignore lines. Never writes git.
#
# Usage, from the project root: bash adopt.sh <atlas-dir> <solo|team> "<packs>"
# Then run: bash <atlas-dir>/atlas.sh update --dry-run, and the update itself.

set -u

tk=${1:-}
mode=${2:-}
packs=${3:-}
legacy="$(cd "$(dirname "$0")/../legacy/update" && pwd)"

fail() { echo "adopt: $*" >&2; exit 1; }
sum() { cksum < "$1" | awk '{ print $1 "-" $2 }'; }
same() { diff -q --strip-trailing-cr "$1" "$2" >/dev/null 2>&1; }

[ -n "$tk" ] && [ -n "$mode" ] || fail "usage: adopt.sh <atlas-dir> <solo|team> \"<packs>\""
[ -f "$tk/atlas.sh" ] || fail "'$tk' is not Atlas (no atlas.sh)"
case "$mode" in solo|team) ;; *) fail "the mode is solo or team, not '$mode'" ;; esac
for m in .claude/atlas.txt .claude/toolkit.txt; do
  [ -f "$m" ] && fail "$m exists: this project is already on atlas.sh; run atlas.sh update (it moves a 2.x project first)"
done

# Which folder holds the knowledge base. Both at once is a half-done move, for the owner to settle by hand.
if [ -f .ai/overview/root-overview.md ] && [ -e .atlas ]; then
  fail "both .ai/ and .atlas/ are here: keep one (move or merge the other by hand), then run adopt again"
elif [ -f .ai/overview/root-overview.md ]; then kb=.ai
elif [ -f .atlas/overview/root-overview.md ]; then kb=.atlas
else
  fail "no .atlas/overview/root-overview.md (or .ai/): nothing to adopt; run /atlas install"
fi
for f in .ai/master-prompt.md .ai/standards/dispatching.md .claude/hooks .claude/skills/manager .claude/skills/handoff; do
  [ -e "$f" ] && fail "$f is still here: the pre-split files go first (atlas update step 1)"
done
if grep -qE 'require-agent-model|require-readonly-git|session-handoff|git-policy' .claude/settings.json 2>/dev/null; then
  fail ".claude/settings.json still registers Atlas's hooks, which live at user level now: they go first (atlas update step 1)"
fi

# The stock files, recorded with the project's own checksum, so a line-ending difference still reads as untouched.
# The stock copies sit under .ai/; a knowledge base already in .atlas/ is compared under that name.
lines=$(
  cd "$legacy" && find . -type f | sed 's|^\./||' | sort | while IFS= read -r rel; do
    case "$rel" in .claude/settings.json) continue ;; esac
    here=$rel
    [ "$kb" = .atlas ] && here=${rel/#.ai\//.atlas/}
    [ -f "$OLDPWD/$here" ] && same "$rel" "$OLDPWD/$here" && echo "file: $(sum "$OLDPWD/$here") $(sum "$rel") $here"
  done
)
n=0
[ -n "$lines" ] && n=$(printf '%s\n' "$lines" | wc -l | tr -d ' ')

# A project in .ai/ gets the 2.x manifest, which atlas.sh move renames with the folder; one in .atlas/ gets
# Atlas's manifest at once.
if [ "$kb" = .ai ]; then manifest=.claude/toolkit.txt; else manifest=.claude/atlas.txt; fi
mkdir -p .claude
{
  echo "# Atlas in this project."
  echo "# Written by atlas update's adopt.sh, before the first atlas.sh update rewrites it."
  echo "version: adopted"
  echo "source: $tk"
  echo "packs: core $packs"
  [ -n "$lines" ] && printf '%s\n' "$lines"
} > "$manifest"
echo "adopt: wrote $manifest, $n stock file(s) recorded as untouched."

if [ "$kb" = .ai ]; then
  bash "$tk/atlas.sh" move || fail "atlas.sh move failed (above): $manifest is written, .ai/ may be partly moved; read the message before running anything else"
fi

# The mode: atlas.sh rewrites the exclude block, and in team mode the .gitignore lines.
bash "$tk/atlas.sh" mode "$mode" || fail "atlas.sh mode $mode failed (above)"
exit 0
