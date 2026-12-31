#!/usr/bin/env bash
# Migration cleanup, run only after the owner approves it. Moves the old layout's untracked files and the
# migration's working files into .atlas/_migration-backup/<date>/, paths kept, so nothing is lost and the
# project tree is clean. Tracked files are listed and never touched: removing them is the owner's call.
#
# Usage, from the project root: bash backup-legacy.sh

set -u

[ -f .claude/atlas.txt ] && [ -f .atlas/overview/root-overview.md ] || { echo "backup-legacy: run from a migrated project root" >&2; exit 1; }

dest=".atlas/_migration-backup/$(date +%Y-%m-%d)"
in_git=0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && in_git=1
tracked() { [ $in_git = 1 ] && git ls-files --error-unmatch -- "$1" >/dev/null 2>&1; }

moved=0
kept=0
while IFS= read -r f; do
  if tracked "$f"; then
    echo "TRACKED, left in place: $f"
    kept=$((kept + 1))
  else
    mkdir -p "$dest/$(dirname "$f")"
    mv "$f" "$dest/$f"
    moved=$((moved + 1))
  fi
done < <(
  [ -f .claude/META-PROMPT.md ] && echo .claude/META-PROMPT.md
  for d in .claude/standards .claude/breakroom docs; do [ -d "$d" ] && find "$d" -type f; done
)

if [ -d .atlas/docs/migration ]; then
  mkdir -p "$dest"
  mv .atlas/docs/migration "$dest/migration-workfiles"
fi

for d in .claude/standards .claude/breakroom docs; do
  [ -d "$d" ] && find "$d" -depth -type d -empty -delete
done

echo "Moved $moved old file(s) and the migration work files to $dest/."
[ "$kept" = 0 ] || echo "$kept tracked file(s) left in place: the owner decides whether to remove them."
grep -qxE '/?docs/?' .gitignore 2>/dev/null && [ ! -d docs ] \
  && echo ".gitignore still ignores docs/, which no longer exists: the owner may drop that line."
echo "Delete $dest/ once the new layout has proven itself."
exit 0
