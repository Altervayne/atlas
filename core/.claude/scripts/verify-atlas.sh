#!/usr/bin/env bash
# Checks .atlas/ and .claude/ against the layout and mode rules and prints every failure. Run by the install, by
# the skills that reshape .atlas/, and safe to run any time as a health check. Reads only. Exit 0 when clean, 1 on
# failure. The mode (solo or team) is not stored anywhere: it is worked out from git and printed.
#
# Usage, from the project root: bash .claude/scripts/verify-atlas.sh [memory-dir]

set -u

mem=${1:-}
fails=0
warns=0
fail() { echo "FAIL  $*"; fails=$((fails + 1)); }
warn() { echo "WARN  $*"; warns=$((warns + 1)); }

[ -f .atlas/overview/root-overview.md ] || { echo "FAIL  no .atlas/overview/root-overview.md: not a project root set up for .atlas/"; exit 1; }

# Paths that hold records or leftovers, not live docs.
skip='^\.atlas/(docs/migration|_migration-backup|roadmap/history)/'

# -- Old path references --

# The old Atlas's own paths. docs/archive and docs/mockups are only stale when the project has no such folder of its own.
stale='\.claude/standards|(code|comment|documenting|dispatching|mockup)-standards\.md|docs/app-(index|overview|roadmap)|META-PROMPT|\.claude/breakroom|\.ai/master-prompt\.md|\.ai/standards/dispatching\.md'
[ -e docs/archive ] || stale="$stale|docs/archive"
[ -e docs/mockups ] || stale="$stale|docs/mockups"
targets=()
for t in .atlas .claude/agents .claude/skills CLAUDE.md CLAUDE.local.md .claude/CLAUDE.md; do [ -e "$t" ] && targets+=("$t"); done
[ -n "$mem" ] && [ -d "$mem" ] && targets+=("$mem")
while IFS= read -r hit; do
  fail "old path reference: $hit"
done < <(grep -rnE "$stale" "${targets[@]}" 2>/dev/null | grep -vE "$skip")

# -- Forbidden glyphs: dashes, smart quotes, ellipsis, bullets, arrows, comparison and multiplication signs, emoji --

glyphs=$'\xe2\x80[\x93\x94\x98\x99\x9c\x9d\xa2\xa6]|\xe2\x86[\x90-\x9f]|\xe2\x89[\xa4\xa5]|\xc3\x97|\xc2\xb7|\xf0\x9f'
while IFS= read -r hit; do
  case "$hit" in
    .atlas/breakroom/*|.atlas/mockups/*) warn "non-ASCII glyph: ${hit:0:160}" ;;
    *) fail "non-ASCII glyph: ${hit:0:160}" ;;
  esac
done < <(LC_ALL=C grep -rnIE "$glyphs" .atlas .claude/agents 2>/dev/null | grep -vE "$skip")

# -- Budgets, in characters: what a file costs in context, whatever its line wrapping --

# The numbers live in budgets.txt beside this script. For each file: its own line, else a pattern line on its
# folder, else the deepest folder line above it.
budgets="$(dirname "$0")/budgets.txt"
if [ -f "$budgets" ]; then
  while IFS=$'\t' read -r f limit; do
    n=$(wc -m < "$f" | tr -d ' ')
    [ "$n" -le "$limit" ] || fail "$f is $n characters, over its $limit-character budget: split or trim it"
  done < <(
    { grep -vE '^[[:space:]]*(#|$)' "$budgets" | sed 's/^/B\t/'
      find .atlas -type f -name '*.md' 2>/dev/null | sed 's/^/F\t/'; } |
    awk -F'\t' '
      $1 == "B" { split($2, kv, /:[[:space:]]*/); p = kv[1]; v = kv[2]
                  if (p ~ /\/$/) dir[p] = v; else if (p ~ /\*/) pat[p] = v; else exact[p] = v; next }
      {
        f = $2; if (f in exact) { print f "\t" exact[f]; next }
        d = f; sub(/[^\/]*$/, "", d); b = substr(f, length(d) + 1); best = ""; lim = ""
        for (p in pat) { pd = p; sub(/[^\/]*$/, "", pd); g = substr(p, length(pd) + 1); gsub(/\./, "\\.", g); gsub(/\*/, ".*", g)
          if (index(f, pd) == 1 && b ~ ("^" g "$") && length(pd) > length(best)) { best = pd; lim = pat[p] } }
        if (lim == "") for (p in dir) if (index(f, p) == 1 && length(p) > length(best)) { best = p; lim = dir[p] }
        if (lim != "") print f "\t" lim
      }')
else
  warn "$budgets is missing: budgets not checked"
fi

# -- Mirroring: overview/ and indexes/ hold the same domain folders --

idx=$(cd .atlas/indexes 2>/dev/null && find . -mindepth 1 -type d ! -path './shared' ! -path './shared/*' | sort)
ovr=$(cd .atlas/overview 2>/dev/null && find . -mindepth 1 -type d | sort)
while IFS= read -r d; do [ -n "$d" ] && fail "indexes/${d#./}/ has no mirror in overview/"; done \
  < <(comm -23 <(printf '%s\n' "$idx") <(printf '%s\n' "$ovr"))
while IFS= read -r d; do [ -n "$d" ] && fail "overview/${d#./}/ has no mirror in indexes/"; done \
  < <(comm -13 <(printf '%s\n' "$idx") <(printf '%s\n' "$ovr"))

# -- Routing: every domain file exists and its parent routes to it --

route_check() {
  local tree=$1 file=$2 root=$3 d parent
  while IFS= read -r d; do
    [ -n "$d" ] || continue
    d=${d#./}
    [ -f ".atlas/$tree/$d/$file" ] || { fail ".atlas/$tree/$d/ has no $file"; continue; }
    parent=$(dirname "$d")
    if [ "$parent" = "." ]; then
      grep -qF "$tree/$d/$file" ".atlas/$tree/$root" || fail ".atlas/$tree/$root does not route to $tree/$d/$file"
    else
      grep -qF "$(basename "$d")/$file" ".atlas/$tree/$parent/$file" 2>/dev/null \
        || fail ".atlas/$tree/$parent/$file does not route to its sub-domain $(basename "$d")"
    fi
  done
}
route_check indexes index.md root-index.md < <(printf '%s\n' "$idx")
route_check overview overview.md root-overview.md < <(printf '%s\n' "$ovr")

# -- Index entries point to paths that exist --

while IFS= read -r f; do
  while IFS= read -r p; do
    case "$p" in
      indexes/*|overview/*|roads/*|roadmap/*|docs/*|mockups/*|standards/*) target=".atlas/$p" ;;
      *) target=$p ;;
    esac
    [ -e "${target%/}" ] || fail "$f points to a missing path: $p"
  done < <(grep -oE '`[^` <>*]+/[^` <>*]*`' "$f" | tr -d '`')
done < <(find .atlas/indexes -name '*.md' 2>/dev/null)

# -- Roads: every hop names a file and a symbol that exist, and the index lists every road --

if [ -d .atlas/roads ]; then
  # The index without its comment blocks, which hold the format example.
  roads_index=$(sed '/<!--/,/-->/d' .atlas/roads/index.md 2>/dev/null)
  while IFS= read -r f; do
    while IFS=$'\t' read -r n p s; do
      [ -f "$p" ] || { fail "$f hop $n: no file $p"; continue; }
      grep -qF -- "$s" "$p" || fail "$f hop $n: $p no longer contains $s"
    done < <(sed -nE 's/^([0-9]+[a-z]?)\. .*`([^`]+)` : `([^`]+)`.*/\1\t\2\t\3/p' "$f")
    [[ "$roads_index" == *"\`${f#.atlas/}\`"* ]] || fail ".atlas/roads/index.md does not list ${f#.atlas/}"
  done < <(find .atlas/roads -name '*.md' ! -path .atlas/roads/index.md 2>/dev/null)
  while IFS= read -r p; do
    [ -f ".atlas/$p" ] || fail ".atlas/roads/index.md lists a missing road: $p"
  done < <(printf '%s\n' "$roads_index" | grep -oE '`roads/[^`]+\.md`' | tr -d '`')
fi

# -- History naming --

while IFS= read -r f; do
  rel=${f#.atlas/roadmap/history/}
  echo "$rel" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}/(feat|fix|refactor|perf|docs|chore)-[a-z0-9]+(-[a-z0-9]+)*\.md$' \
    || fail "history file breaks the naming rule (YYYY-MM-DD/<type>-<slug>.md): $f"
done < <(find .atlas/roadmap/history -type f ! -name .gitkeep 2>/dev/null)

# -- Template placeholders left unfilled --

for f in .atlas/indexes/root-index.md .atlas/indexes/shared.md .atlas/overview/root-overview.md .atlas/overview/general.md \
         .atlas/overview/tech-stack.md .atlas/roadmap/roadmap.md; do
  [ -f "$f" ] && grep -qE '<[a-z][^>]*>' "$f" && warn "$f still holds template placeholders"
done

# -- Migration inventory --

if [ -f .atlas/docs/migration/inventory.md ]; then
  while IFS= read -r row; do fail "inventory row still pending: $row"; done \
    < <(grep '| pending |' .atlas/docs/migration/inventory.md)
fi

# -- Agents and hooks --

for f in .claude/agents/*.md; do
  [ -f "$f" ] || continue
  awk 'NR == 1 && /^---/ { f = 1; next } f && /^---/ { exit } f' "$f" | grep -qE '^model:[[:space:]]*[a-z]' || fail "$f has no model in its frontmatter"
done

# The Manager core and the hooks live at user level, so they bind every session without touching the repository.
user="$HOME/.claude"
missing=$(for f in skills/manager/master-prompt.md skills/manager/dispatching.md skills/handoff/SKILL.md   hooks/require-agent-model.sh hooks/git-policy.sh hooks/require-playwright.sh hooks/session-handoff.sh; do [ -f "$user/$f" ] || echo "$f"; done)
[ -z "$missing" ] || fail "the user core is incomplete in $user: missing $(echo $missing)"
unreg=$(for h in require-agent-model git-policy require-playwright session-handoff; do grep -qF "$h.sh" "$user/settings.json" 2>/dev/null || echo "$h.sh"; done)
[ -z "$unreg" ] || fail "$user/settings.json does not register $(echo $unreg)"
grep -qF require-readonly-git.sh "$user/settings.json" 2>/dev/null && warn "$user/settings.json still registers require-readonly-git.sh, which git-policy.sh replaced in 2.8.0: remove that entry"
# The project's git choice, read by the git-policy hook.
gitline=$(grep -m1 '^git: ' .claude/atlas.txt 2>/dev/null | tr -d '\r')
case "${gitline#git: }" in read-only|branch|free) ;; "") warn ".claude/atlas.txt records no git choice: the hook treats it as read-only until the next update writes it" ;; *) fail ".claude/atlas.txt has an unknown git choice: $gitline (read-only, branch, or free)" ;; esac

# Leftovers from the layout where the Manager core and the hooks lived in the project. The project hooks would
# fire beside the user-level ones.
for f in .ai/master-prompt.md .ai/standards/dispatching.md .claude/hooks; do
  [ -e "$f" ] && warn "$f is a leftover from the project-level layout: atlas update removes it"
done
grep -qE 'require-agent-model|require-readonly-git|session-handoff' .claude/settings.json 2>/dev/null   && warn ".claude/settings.json still registers the Atlas hooks, which now run from user settings: atlas update removes them"

# -- Git: the mode, and what it allows --

# A path with a fixed name in each working folder: check-ignore answers for paths that do not exist yet.
# working: private
working='.atlas/docs/x .atlas/mockups/x .atlas/breakroom/x .atlas/_migration-backup/x'
# working: shared
# This project shares docs/ and mockups/ in team mode; only these stay private (.atlas/README.md).
working='.atlas.local/x .atlas/breakroom/x .atlas/_migration-backup/x .atlas/docs/handoff.md .atlas/mockups/x/renders/x'
# working: end
shared_scope='.atlas/README.md .atlas/overview .atlas/indexes .atlas/roads .atlas/roadmap/history .atlas/standards'

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  warn "not a git repository: mode checks skipped"
elif git check-ignore -q .atlas/overview/root-overview.md; then
  echo "mode: solo (.atlas/ is ignored)"
  src=$(git check-ignore -v .atlas/overview/root-overview.md | cut -d: -f1)
  case "$src" in
    *info/exclude) ;;
    *) warn ".atlas/ is ignored through $src, which teammates see; solo mode keeps it in .git/info/exclude" ;;
  esac
  n=$(git ls-files -- .atlas | wc -l | tr -d ' ')
  [ "$n" = 0 ] || fail "$n files under .atlas/ are tracked in a solo project: the owner should untrack them, or switch to team mode"
  partial=$(for p in $shared_scope; do [ -e "$p" ] && ! git check-ignore -q "$p/x" && ! git check-ignore -q "$p" && echo "$p"; done)
  [ -z "$partial" ] || fail "solo mode, but not ignored: $(echo $partial)"
else
  echo "mode: team (the shared part of .atlas/ is tracked or trackable)"
  for w in $working; do
# working: private
    git check-ignore -q "$w" || fail "team mode: ${w%/x}/ is not ignored; add it to .gitignore"
# working: shared
    git check-ignore -q "$w" || fail "team mode: private path ${w%/x} is not ignored; add it to .gitignore"
# working: end
  done
# working: private
  n=$(git ls-files -- .atlas/docs .atlas/mockups .atlas/breakroom .atlas/_migration-backup | wc -l | tr -d ' ')
  [ "$n" = 0 ] || fail "$n files in working folders are tracked: the owner should untrack them"
# working: shared
  n=$(git ls-files -- .atlas.local .atlas/breakroom .atlas/_migration-backup ':(glob).atlas/docs/handoff*.md' ':(glob).atlas/mockups/*/renders/**' | wc -l | tr -d ' ')
  [ "$n" = 0 ] || fail "$n files in private paths are tracked: the owner should untrack them"
# working: end
fi

# -- Atlas's own files: present, and kept out of git --

# .claude/atlas.txt records every file atlas.sh installed. Those under .claude/ are excluded one by one in
# .git/info/exclude, so the project's own agents and skills beside them stay as visible as before.
manifest=.claude/atlas.txt
if [ -f "$manifest" ]; then
  echo "packs: $(sed -n 's/^packs: //p' "$manifest")"
  while IFS= read -r f; do
    [ -e "$f" ] || warn "$f is missing: bash <atlas>/atlas.sh update puts it back"
  done < <(sed -n 's/^file: [^ ]* [^ ]* //p' "$manifest")
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    tracked_tk=""
    while IFS= read -r f; do
      [ -e "$f" ] || continue
      if git ls-files --error-unmatch -- "$f" >/dev/null 2>&1; then
        tracked_tk="$tracked_tk $f"
      elif ! git check-ignore -q "$f"; then
        warn "$f is a Atlas file but git does not ignore it: bash <atlas>/atlas.sh update rewrites the exclusions"
      fi
    done < <({ echo "$manifest"; sed -n 's/^file: [^ ]* [^ ]* //p' "$manifest"; } | grep '^\.claude/')
    if [ -n "$tracked_tk" ]; then
      warn "$(echo $tracked_tk | wc -w | tr -d ' ') Atlas files are tracked by git. Fine if the team shares them on purpose; else the owner untracks them with:"
      echo "      git rm --cached --$tracked_tk"
    fi
  fi
else
  warn "no $manifest: Atlas was not installed by atlas.sh, or an old install; atlas update adopts it"
fi
for f in .claude/skills/manager .claude/skills/handoff; do
  [ -e "$f" ] && warn "$f is a leftover from the project-level layout: the skill now lives in ~/.claude/skills, atlas update removes it"
done

# -- The shared part stands on its own --

# A link into a working folder breaks for every reader who does not have that folder. It fails in team mode,
# where others read the shared part, and warns in solo mode.
mode_team=0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && ! git check-ignore -q .atlas/overview/root-overview.md && mode_team=1
scope=()
for p in .atlas/README.md .atlas/overview .atlas/indexes .atlas/roads .atlas/roadmap/history; do [ -e "$p" ] && scope+=("$p"); done
while IFS= read -r hit; do
# working: private
  if [ "$mode_team" = 1 ]; then fail "shared file points into a working folder: ${hit:0:160}"
  else warn "shared file points into a working folder: ${hit:0:160}"; fi
done < <(grep -rnE '\.atlas/(docs|mockups|breakroom|_migration-backup)/[A-Za-z0-9_.-]' "${scope[@]}" 2>/dev/null)
# working: shared
  if [ "$mode_team" = 1 ]; then fail "shared file points into a private path: ${hit:0:160}"
  else warn "shared file points into a private path: ${hit:0:160}"; fi
done < <(grep -rnE '\.atlas\.local/|\.atlas/(breakroom|_migration-backup)/[A-Za-z0-9_.-]' "${scope[@]}" 2>/dev/null | grep -v '^\.atlas/README\.md:')
# working: end
if [ "$mode_team" = 1 ]; then
  while IFS= read -r hit; do
    warn "shared file uses Atlas's own vocabulary: ${hit:0:160}"
  done < <(grep -rnwE 'Manager|Overseer|breakroom|dispatching|toolkit' "${scope[@]}" 2>/dev/null | grep -v '^\.atlas/README\.md:')
fi

# -- Summary --

echo
echo "verify: $fails failure(s), $warns warning(s)."
[ "$fails" = 0 ]
