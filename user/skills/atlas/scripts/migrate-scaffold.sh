#!/usr/bin/env bash
# Migration step 1. Lists the old layout's files, has atlas.sh install the project core and the chosen packs
# in the chosen mode, copies the old mockups and breakroom notes into .atlas/, and writes the inventory and the
# standards diff the later steps work from. Nothing old is moved or deleted here; a Atlas file whose name is
# already taken (an old agent with the same name) lands in .atlas/docs/atlas-incoming/ for a merge. Git is
# only read, apart from the .git/info/exclude block and, in team mode, the .gitignore lines atlas.sh writes.
#
# Usage, from the project root: bash migrate-scaffold.sh <atlas-dir> <solo|team> "<packs>"

set -u

atlas=${1:-}
mode=${2:-}
packs=${3:-}
skill_dir=$(cd "$(dirname "$0")/.." && pwd)
legacy="$skill_dir/legacy/migrate"
work=.atlas/docs/migration

fail() { echo "scaffold: $*" >&2; exit 1; }

# -- Preflight --

[ -n "$atlas" ] && [ -n "$mode" ] || fail "usage: migrate-scaffold.sh <atlas-dir> <solo|team> \"<packs>\""
[ -f "$atlas/atlas.sh" ] && [ -f "$atlas/VERSION" ] || fail "'$atlas' is not Atlas (no atlas.sh or VERSION)"
case "$mode" in solo|team) ;; *) fail "the mode is solo or team, not '$mode'" ;; esac
if [ ! -f .claude/META-PROMPT.md ] && [ ! -d .claude/standards ] && ! ls docs/app-*.md >/dev/null 2>&1; then
  fail "no old layout here (.claude/META-PROMPT.md, .claude/standards/, docs/app-*.md). Run from the project root."
fi
[ -e .atlas ] && fail ".atlas/ already exists. To continue a migration, read $work/inventory.md instead."

in_git=0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && in_git=1
tracked() { [ $in_git = 1 ] && git ls-files --error-unmatch -- "$1" >/dev/null 2>&1; }

# Copies every file of <src> that does not exist yet under <dst>.
copy_missing() {
  (cd "$1" && find . -type f) | while IFS= read -r f; do
    f=${f#./}
    [ -e "$2/$f" ] && continue
    mkdir -p "$2/$(dirname "$f")"
    cp "$1/$f" "$2/$f"
  done
}

# Same content, ignoring CRLF versus LF.
same() { diff -q --strip-trailing-cr "$1" "$2" >/dev/null 2>&1; }

# -- Old files, listed before anything new lands beside them --

old_files=$(
  for f in .claude/META-PROMPT.md CLAUDE.md CLAUDE.local.md .claude/CLAUDE.md; do [ -f "$f" ] && echo "$f"; done
  for d in .claude/standards .claude/breakroom .claude/agents docs; do [ -d "$d" ] && find "$d" -type f; done
)
old_files=$(printf '%s\n' "$old_files" | sed '/^$/d' | sort)

# -- The atlas: project core and packs, through atlas.sh --

log=$(mktemp)
trap 'rm -f "$log"' EXIT
bash "$atlas/atlas.sh" install --mode "$mode" --packs "$packs" --migrating > "$log" 2>&1 \
  || { cat "$log" >&2; fail "atlas.sh refused the install (above); nothing was copied"; }
mkdir -p "$work"

# -- The old mockups and breakroom notes: project content, copied as they are --

if [ -d docs/mockups ]; then
  mkdir -p .atlas/mockups
  [ -f docs/mockups/README.md ] && cp docs/mockups/README.md .atlas/mockups/README.md
  copy_missing docs/mockups .atlas/mockups
fi

if [ -d .claude/breakroom ]; then
  mkdir -p .atlas/breakroom
  [ -f .claude/breakroom/README.md ] && cp .claude/breakroom/README.md "$work/legacy-breakroom-readme.md"
  copy_missing .claude/breakroom .atlas/breakroom
fi

# -- Inventory: every old file, the step that owns it, and its status --

route() {
  case "$1" in
    .claude/META-PROMPT.md|.claude/standards/*) echo "3" ;;
    docs/app-overview.md|docs/app-index.md) echo "5" ;;
    docs/app-roadmap.md|docs/archive/*) echo "6" ;;
    docs/mockups/*|.claude/breakroom/*) echo "2" ;;
    .claude/agents/*|CLAUDE.md|CLAUDE.local.md|.claude/CLAUDE.md) echo "7" ;;
    docs/*) echo "6" ;;
    *) echo "review" ;;
  esac
}

{
  echo "# Migration Inventory"
  echo
  echo "Every file of the old layout. A step marks its rows \`done -> <destination>\` (or \`dropped - <reason>\`)"
  echo "as it goes. No row may stay \`pending\` before the cleanup. Steps: 2 copied by scaffold, 3 standards,"
  echo "5 overview and index split, 6 roadmap, history, and working docs, 7 agents and references."
  echo
  echo "| File | Lines | Tracked | Step | Status |"
  echo "| --- | --- | --- | --- | --- |"
  printf '%s\n' "$old_files" | while IFS= read -r f; do
    [ -n "$f" ] || continue
    lines=$(wc -l < "$f" | tr -d ' ')
    t=no; tracked "$f" && t=yes
    step=$(route "$f")
    status=pending
    case "$f" in
      docs/mockups/*) status="done -> .atlas/mockups/${f#docs/mockups/}" ;;
      .claude/breakroom/README.md) status="done -> replaced by the new README; old one in $work/legacy-breakroom-readme.md" ;;
      .claude/breakroom/*) status="done -> .atlas/breakroom/${f#.claude/breakroom/}" ;;
    esac
    echo "| \`$f\` | $lines | $t | $step | $status |"
  done
} > "$work/inventory.md"

# -- Standards customizations: each old standard against the stock old toolkit --

stock="META-PROMPT.md:.claude/META-PROMPT.md
standards/code-standards.md:.claude/standards/code-standards.md
standards/comment-standards.md:.claude/standards/comment-standards.md
standards/documenting-standards.md:.claude/standards/documenting-standards.md
standards/dispatching-standards.md:.claude/standards/dispatching-standards.md
standards/mockup-standards.md:.claude/standards/mockup-standards.md"

{
  echo "# Standards Customizations"
  echo
  echo "Each old standard diffed against the stock old toolkit. \`+\` lines are the project's own additions or"
  echo "edits: port them. \`-\` lines are stock text the project removed or reworded: weigh whether that change"
  echo "still applies to the new standard."
  echo
  printf '%s\n' "$stock" | while IFS=: read -r base proj; do
    if [ ! -f "$proj" ]; then
      echo "## \`$proj\`: absent in this project"
    elif same "$legacy/$base" "$proj"; then
      echo "## \`$proj\`: stock, nothing to port"
    else
      echo "## \`$proj\`"
      echo
      echo '```diff'
      diff -u --strip-trailing-cr "$legacy/$base" "$proj" | tail -n +3
      echo '```'
    fi
    echo
  done
  if [ -d .claude/standards ]; then
    find .claude/standards -type f | sort | while IFS= read -r f; do
      case "$stock" in *":$f"*) continue ;; esac
      echo "## \`$f\`: not in the stock toolkit, port it whole"
      echo
    done
  fi
} > "$work/customizations.md"

# -- Summary --

pending=$(grep -c '| pending |' "$work/inventory.md")
grep -E '^(merge|gitignore|atlas:) ' "$log"
echo "Inventory: $work/inventory.md ($pending files pending)."
echo "Standards diff: $work/customizations.md"
[ $in_git = 1 ] || echo "Not a git repository: every file reported as untracked."
exit 0
