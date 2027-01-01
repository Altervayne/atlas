#!/usr/bin/env bash
# Install step 1. Lists every source of project knowledge the later steps fold in (agent instruction files,
# Claude config, docs, planning notes, and the cross-session memory), then has atlas.sh install the project
# core and the chosen packs in the chosen mode, and writes the inventory. Nothing that exists is moved or
# deleted here; a Atlas file whose name is already taken lands in .atlas/docs/atlas-incoming/ for a merge.
# Git is only read, apart from the .git/info/exclude block and, in team mode, the .gitignore lines that
# atlas.sh writes.
#
# Usage, from the project root: bash install-scaffold.sh [--git read-only|branch|free] <atlas-dir> <solo|team> "<packs>" [memory-dir]

set -u

gitrule=read-only
if [ "${1:-}" = --git ]; then gitrule=${2:-}; shift 2; fi
atlas=${1:-}
mode=${2:-}
packs=${3:-}
mem=${4:-}
work=.atlas/docs/migration

fail() { echo "scaffold: $*" >&2; exit 1; }

# -- Preflight --

[ -n "$atlas" ] && [ -n "$mode" ] || fail "usage: install-scaffold.sh <atlas-dir> <solo|team|team-shared> \"<packs>\" [memory-dir]"
[ -f "$atlas/atlas.sh" ] && [ -f "$atlas/VERSION" ] || fail "'$atlas' is not Atlas (no atlas.sh or VERSION)"
# team-shared: team mode with the working folders committed too (atlas.sh --working shared).
working=private
case "$mode" in solo|team) ;; team-shared) mode=team; working=shared ;; *) fail "the mode is solo, team or team-shared, not '$mode'" ;; esac
if [ -f .claude/META-PROMPT.md ] || [ -d .claude/standards ] || ls docs/app-*.md >/dev/null 2>&1; then
  fail "this project is on the old toolkit layout (.claude/META-PROMPT.md, .claude/standards/, docs/app-*.md): run /atlas migrate instead."
fi
[ -f .ai/master-prompt.md ] && fail "this project is on the pre-split toolkit layout (.ai/master-prompt.md): run /atlas update instead."
[ -f "$work/inventory.md" ] && fail "an install is under way: read $work/inventory.md and go on from there."
[ -e .atlas ] && fail ".atlas/ already exists: a team clone takes the atlas install join path, anything else goes through /atlas update."

# Claude Code keeps a project's memory under the project's path with every other character turned into a dash.
if [ -z "$mem" ]; then
  here=$(pwd -W 2>/dev/null || pwd)
  mem="$HOME/.claude/projects/$(printf '%s' "$here" | sed 's/[^A-Za-z0-9]/-/g')/memory"
fi
mem=${mem%/}
[ -d "$mem" ] || mem=
# Agents read the inventory with Windows tools on Windows: give them a path those tools open.
[ -n "$mem" ] && command -v cygpath >/dev/null 2>&1 && mem=$(cygpath -m "$mem")

in_git=0
tracked_list=
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  in_git=1
  tracked_list=$(git ls-files -z | tr '\0' '\n')
fi
tracked() { [ $in_git = 1 ] && printf '%s\n' "$tracked_list" | grep -qxF -- "$1"; }

# -- Sources, listed before anything new lands beside them --

# Prints the kind of a project file (rules, planning, docs), or nothing when it is not a source.
classify() {
  local f=$1 lb ext
  lb=$(basename "$f" | tr 'A-Z' 'a-z')
  case "$f" in
    .github/ISSUE_TEMPLATE/*|*PULL_REQUEST_TEMPLATE*) return ;;
    CLAUDE.md|*/CLAUDE.md|CLAUDE.local.md|*/CLAUDE.local.md|AGENTS.md|*/AGENTS.md|GEMINI.md|*/GEMINI.md|CONVENTIONS.md|\
.cursorrules|.cursor/rules/*|.windsurfrules|.windsurf/rules/*|.clinerules|.clinerules/*|.roo/rules*/*|\
.github/copilot-instructions.md|.github/instructions/*|.junie/guidelines.md)
      echo rules; return ;;
  esac
  case "$lb" in license*|licence*|copying*|notice*|code_of_conduct*|third_party_notices*) return ;; esac
  ext=${lb##*.}
  case "$ext" in md|mdx|markdown|rst|adoc|org|txt) ;; *) return ;; esac
  # Plain text counts only where it is clearly prose: a docs folder or a telling name.
  if [ "$ext" = txt ]; then
    case "/$f" in
      */docs/*|*/doc/*|*/notes/*|*/plans/*|*/specs/*|*/wiki/*) ;;
      *) case "$lb" in readme*|todo*|notes*|roadmap*|backlog*|ideas*|changelog*) ;; *) return ;; esac ;;
    esac
  fi
  case "$lb" in
    todo*|roadmap*|backlog*|notes*|ideas*|scratch*|wip.*|plan.*|*-plan.*|*_plan.*|*-study.*|*_study.*|*-spec.*|*-notes.*)
      echo planning; return ;;
  esac
  case "/$f" in
    */plans/*|*/notes/*|*/specs/*|*/todo/*|*/scratch/*|*/drafts/*|*/rfcs/*) echo planning; return ;;
  esac
  echo docs
}

prune=()
for d in node_modules .git .atlas .claude vendor dist build out target .venv venv __pycache__ .next .nuxt \
         .svelte-kit .turbo coverage Pods .gradle .dart_tool bin obj Library Temp third_party fixtures \
         __fixtures__ testdata __snapshots__ site _site; do
  prune+=(-name "$d" -o)
done
unset 'prune[${#prune[@]}-1]'

raw=$(mktemp)
log=$(mktemp)
trap 'rm -f "$raw" "$log"' EXIT

# One line per source: kind, tracked, chars, path.
add() {
  local t=no
  tracked "$2" && t=yes
  printf '%s\t%s\t%s\t%s\n' "$1" "$t" "$(wc -m < "$2" | tr -d ' ')" "$2" >> "$raw"
}

find . -maxdepth 6 -type d \( "${prune[@]}" \) -prune -o -type f -print | sed 's|^\./||' | sort | while IFS= read -r f; do
  k=$(classify "$f")
  [ -n "$k" ] && add "$k" "$f"
done

for f in .claude/CLAUDE.md; do [ -f "$f" ] && add rules "$f"; done
[ -d .claude/rules ] && find .claude/rules -type f | sort | while IFS= read -r f; do add rules "$f"; done
{
  [ -f .claude/settings.json ] && echo .claude/settings.json
  [ -d .claude/agents ] && find .claude/agents -type f -name '*.md'
  [ -d .claude/commands ] && find .claude/commands -type f
  [ -d .claude/skills ] && find .claude/skills -mindepth 2 -maxdepth 2 -name SKILL.md
} | sort | while IFS= read -r f; do add claude "$f"; done

memtype() { awk 'NR == 1 && /^---/ { f = 1; next } f && /^---/ { exit } f && /^[[:space:]]*type:/ { sub(/^[[:space:]]*type:[[:space:]]*/, ""); print; exit }' "$1"; }
if [ -n "$mem" ]; then
  find "$mem" -maxdepth 1 -type f -name '*.md' ! -name MEMORY.md | sort | while IFS= read -r f; do
    add "memory:$(memtype "$f")" "$f"
  done
fi

# -- The atlas: project core and packs, through atlas.sh --

bash "$atlas/atlas.sh" install --mode "$mode" --working "$working" --git "$gitrule" --packs "$packs" > "$log" 2>&1 \
  || { cat "$log" >&2; fail "atlas.sh refused the install (above); nothing was copied"; }
mkdir -p "$work"

# -- Inventory --

# Tracked docs in a folder holding more than five of them collapse into one row: they stay where they are.
rows=$(awk -F'\t' '
  NR == FNR { if ($1 == "docs" && $2 == "yes") { d = $4; sub(/\/[^\/]*$/, "", d); if (d == $4) d = "."; n[d]++ } next }
  {
    if ($1 == "docs" && $2 == "yes") {
      d = $4; sub(/\/[^\/]*$/, "", d); if (d == $4) d = "."
      if (n[d] > 5) { if (!(d in seen)) order[++k] = d; seen[d] = 1; c[d] += $3; next }
    }
    print
  }
  END { for (i = 1; i <= k; i++) printf "docs\tyes\t%s\t%s/ (%d files)\n", c[order[i]], order[i], n[order[i]] }
' "$raw" "$raw")

step_of() {
  case "$1" in
    rules|memory:feedback|memory:user|memory:) echo 2 ;;
    memory:*|docs) echo 4 ;;
    planning) echo 5 ;;
    claude) echo 6 ;;
  esac
}

{
  echo "# Install Inventory"
  echo
  echo "Every source of project knowledge the install found. A step marks its rows as it goes; no row may stay \`pending\` before the cleanup. Steps: 2 rules, 4 overview and index, 5 roadmap and working docs, 6 Claude config. Status values and how each kind is handled: `/atlas install`'s install-reference.md, sections A, B, and D."
  echo
  if [ -n "$mem" ]; then echo "Memory directory: \`$mem\`"; else echo "Memory directory: none found."; fi
  echo
  echo "| Source | Kind | Chars | Tracked | Step | Status |"
  echo "| --- | --- | --- | --- | --- | --- |"
  printf '%s\n' "$rows" | while IFS=$'\t' read -r kind t chars f; do
    [ -n "$kind" ] || continue
    step=$(step_of "$kind")
    status=pending
    case "$kind" in memory:) kind=memory ;; esac
    [ "$kind" = docs ] && [ "$t" = yes ] && status="kept - tracked; read and linked as needed in step 4"
    case "$f" in
      *" files)") src="\`${f% (*}\` (${f##* (}" ;;
      *) src="\`$f\`" ;;
    esac
    printf '%s\t| %s | %s | %s | %s | %s | %s |\n' "$step" "$src" "$kind" "$chars" "$t" "$step" "$status"
  done | sort -s -t$'\t' -k1,1n | cut -f2-
} > "$work/inventory.md"

# -- Summary --

pending=$(grep -c '| pending |' "$work/inventory.md")
grep -E '^(merge|gitignore|atlas:) ' "$log"
echo "Inventory: $work/inventory.md ($pending sources pending)."
for k in rules memory docs planning claude; do
  n=$(grep -cE "^\| [^|]+ \| $k(:[a-z]*)? \|" "$work/inventory.md")
  [ "$n" = 0 ] || echo "  $k: $n"
done
if [ -n "$mem" ]; then echo "Memory read from: $mem"; else echo "No memory directory found: pass it as the fourth argument if this project has one."; fi
[ $in_git = 1 ] || echo "Not a git repository: every file reported as untracked."
exit 0
