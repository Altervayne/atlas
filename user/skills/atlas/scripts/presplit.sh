#!/usr/bin/env bash
# Update step 1, pre-split layout only. Lists the files the old layout kept in the project that now live at user
# level (the master prompt, the manual, the hooks, the manager and handoff skills) and the hook registrations in
# .claude/settings.json, and says for each whether it is the stock version or was changed here. Reads only.
#
# Usage, from the project root: bash presplit.sh

set -u

legacy="$(cd "$(dirname "$0")/../legacy" && pwd)"
[ -f .ai/master-prompt.md ] || { echo "presplit: no .ai/master-prompt.md here: not the pre-split layout" >&2; exit 1; }

# Same content, ignoring CRLF versus LF.
same() { diff -q --strip-trailing-cr "$1" "$2" >/dev/null 2>&1; }
tracked() { git ls-files --error-unmatch -- "$1" >/dev/null 2>&1; }

stock=0 edited=0
report() { # <project path> <legacy path>
  local t=""
  tracked "$1" && t=" (tracked)"
  if [ ! -f "$2" ]; then
    echo "extra     $1$t: not from the toolkit; read it before removing its folder"
    edited=$((edited + 1))
  elif same "$1" "$2"; then
    echo "stock     $1$t"
    stock=$((stock + 1))
  else
    echo "edited    $1$t: diff -u --strip-trailing-cr \"$2\" \"$1\""
    edited=$((edited + 1))
  fi
}

echo "Files that move to user level:"
for f in .ai/master-prompt.md .ai/standards/dispatching.md; do
  [ -f "$f" ] && report "$f" "$legacy/$f"
done
for d in .claude/hooks .claude/skills/manager .claude/skills/handoff; do
  [ -d "$d" ] || continue
  while IFS= read -r f; do report "$f" "$legacy/$f"; done < <(find "$d" -type f | sort)
done

echo
echo "Hook registrations in .claude/settings.json:"
if [ ! -f .claude/settings.json ]; then
  echo "none      no .claude/settings.json"
elif same .claude/settings.json "$legacy/.claude/settings.json"; then
  echo "stock     .claude/settings.json holds only the toolkit's hooks: the whole file can go"
else
  n=$(grep -cE 'require-agent-model|require-readonly-git|session-handoff' .claude/settings.json)
  if [ "$n" = 0 ]; then
    echo "none      .claude/settings.json registers none of the toolkit's hooks"
  else
    echo "edited    .claude/settings.json: $n line(s) name a toolkit hook; remove those entries and keep the rest"
  fi
fi

echo
echo "presplit: $stock stock, $edited edited or extra."
[ "$edited" = 0 ] || echo "presplit: show the owner each edited file's diff before anything is removed."
exit 0
