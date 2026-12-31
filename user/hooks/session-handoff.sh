#!/usr/bin/env bash
# SessionStart hook on /clear and compaction, registered in the owner's user settings: when the handoff skill
# left .atlas/docs/handoff.md, loads the Manager's operating prompt, the owner's preferences, and the handoff into
# the new context window. Registered three times, one part each, because each hook's output is capped at
# 10,000 characters. Reads only; the resumed Manager retires the file. Does nothing without the handoff file,
# so it stays silent in every project without .atlas/.
#
# Usage: session-handoff.sh prompt | prefs | note

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
handoff=.atlas/docs/handoff.md
# A project not yet moved from 2.x keeps it in .ai/.
[ -f "$handoff" ] || [ ! -f .ai/docs/handoff.md ] || handoff=.ai/docs/handoff.md
[ -f "$handoff" ] || exit 0

manager="$HOME/.claude/skills/manager"

case "${1:-}" in
  prompt)
    echo "# Operating prompt: $manager/master-prompt.md, loaded for a handoff"
    echo
    echo "Files this prompt names as \"beside this prompt\" are in $manager/."
    echo
    cat "$manager/master-prompt.md"
    ;;
  prefs)
    [ -f "$manager/preferences.md" ] || exit 0
    echo "# The owner's preferences: $manager/preferences.md, loaded for a handoff"
    echo
    cat "$manager/preferences.md"
    ;;
  note)
    d=${handoff%/handoff.md}
    sed "s#\.atlas/docs/#$d/#g" <<'NOTE'
# Resuming from a handoff

You are the Manager, resuming mid-task. The previous context window handed off through `.atlas/docs/handoff.md`, below; your operating prompt and the owner's preferences, from the `manager` skill folder at user level, are loaded beside it (if one shows only as a file path, read that file). Memory and CLAUDE.md are loaded as usual.

1. Move `.atlas/docs/handoff.md` to `.atlas/docs/handoff-last.md` first, overwriting it, so a later /clear does not load it again.
2. Skip the master prompt's rehydration (its section 2) and its closing question: the handoff says where we are. Read your manual, `dispatching.md` in the same skill folder, before your first dispatch.
3. Compare the git state at the end with the handoff's section 5. If the owner committed or changed files since, say so.
4. Reopen the files in the handoff's section 8 only as the work reaches them.
5. If a conversation summary is also present (after /compact), the handoff wins where they disagree.
6. In your first reply, say in two lines where we are and the next step, then carry on unless that step is the owner's.

NOTE
    cat "$handoff"
    echo
    echo "## Git state at resume"
    echo
    echo '```'
    echo "branch: $(git branch --show-current 2>/dev/null)"
    git status --short 2>/dev/null | head -n 30
    echo '```'
    ;;
esac

exit 0
