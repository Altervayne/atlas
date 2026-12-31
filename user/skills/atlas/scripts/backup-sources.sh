#!/usr/bin/env bash
# Install cleanup, run only after the owner approves it. Moves the untracked docs and planning notes the
# install fully handled (inventory status done or dropped) into .atlas/_migration-backup/<date>/, paths kept, and
# the install's working files with them. Tracked files, instruction files, Claude config, and memory are never
# touched. With --workfiles-only, moves only the working files.
#
# Usage, from the project root: bash backup-sources.sh [--workfiles-only]

set -u

inv=.atlas/docs/migration/inventory.md
[ -f .atlas/overview/root-overview.md ] && [ -f "$inv" ] \
  || { echo "backup-sources: run from the project root, while $inv still exists" >&2; exit 1; }

dest=".atlas/_migration-backup/$(date +%Y-%m-%d)"
in_git=0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && in_git=1
tracked() { [ $in_git = 1 ] && git ls-files --error-unmatch -- "$1" >/dev/null 2>&1; }
trim() { local s=$1; s=${s#"${s%%[![:space:]]*}"}; printf '%s' "${s%"${s##*[![:space:]]}"}"; }

moved=0
left=0
if [ "${1:-}" != --workfiles-only ]; then
  while IFS='|' read -r _ src kind _ _ _ status _; do
    src=${src#*\`}; src=${src%%\`*}
    kind=$(trim "$kind")
    status=$(trim "$status")
    case "$kind" in docs|planning) ;; *) continue ;; esac
    case "$src" in /*|[A-Za-z]:*|*/) continue ;; esac
    [ -f "$src" ] || continue
    case "$status" in
      done*|dropped*)
        if tracked "$src"; then continue; fi
        mkdir -p "$dest/$(dirname "$src")"
        mv "$src" "$dest/$src"
        rmdir -p "$(dirname "$src")" 2>/dev/null
        moved=$((moved + 1))
        ;;
      *) tracked "$src" || left=$((left + 1)) ;;
    esac
  done < <(grep '^| `' "$inv")
fi

mkdir -p "$dest"
mv .atlas/docs/migration "$dest/install-workfiles"

echo "Moved $moved untracked source(s) and the install work files to $dest/."
[ "$left" = 0 ] || echo "$left untracked source(s) left in place: their inventory status is not done or dropped (see $dest/install-workfiles/inventory.md)."
echo "Tracked files, instruction files, Claude config, and memory were not touched."
echo "Delete $dest/ once the new layout has proven itself."
exit 0
