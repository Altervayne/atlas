#!/usr/bin/env bash
# SessionStart hook on /clear and compaction: when the handoff skill left .ai/docs/handoff.md, loads the
# Manager's operating prompt and the handoff into the new context window. Registered twice, one part each,
# because each hook's output is capped at 10,000 characters. Reads only; the resumed Manager retires the file.
#
# Usage: session-handoff.sh prompt | note

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
handoff=.ai/docs/handoff.md
[ -f "$handoff" ] || exit 0

case "${1:-}" in
  prompt)
    echo "# Operating prompt: .ai/master-prompt.md, loaded for a handoff"
    echo
    cat .ai/master-prompt.md
    ;;
  note)
    cat <<'EOF'
# Resuming from a handoff

You are the Manager, resuming mid-task. The previous context window handed off through `.ai/docs/handoff.md`, below; your operating prompt, `.ai/master-prompt.md`, is loaded beside it (if it shows only as a file path, read that file). Memory and CLAUDE.md are loaded as usual.

1. Move `.ai/docs/handoff.md` to `.ai/docs/handoff-last.md` first, overwriting it, so a later /clear does not load it again.
2. Skip the master prompt's rehydration (its section 2) and its closing question: the handoff says where we are.
3. Compare the git state at the end with the handoff's section 5. If the owner committed or changed files since, say so.
4. Reopen the files in the handoff's section 8 only as the work reaches them.
5. If a conversation summary is also present (after /compact), the handoff wins where they disagree.
6. In your first reply, say in two lines where we are and the next step, then carry on unless that step is the owner's.

EOF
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
