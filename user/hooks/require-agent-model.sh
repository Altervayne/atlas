#!/usr/bin/env bash
# PreToolUse hook on the Agent tool, registered in the owner's user settings: refuses any dispatch that does
# not name its model. Without an explicit model the subagent inherits the Manager's, which is never the
# cheapest tier. Forks always inherit the parent's model, so they pass through.
# Does nothing in a project without .atlas/: the rule belongs to Atlas, not to every repo on the machine.

[ -d "${CLAUDE_PROJECT_DIR:-.}/.atlas" ] || [ -d "${CLAUDE_PROJECT_DIR:-.}/.ai" ] || exit 0

input=$(cat)

if printf '%s' "$input" | grep -Eq '"subagent_type"[[:space:]]*:[[:space:]]*"fork"'; then
  exit 0
fi

if printf '%s' "$input" | grep -Eq '"model"[[:space:]]*:[[:space:]]*"[^"]+"'; then
  exit 0
fi

echo "Dispatch refused: pass an explicit model (haiku, sonnet, or opus), chosen per the Manager's manual (dispatching.md, section 3)." >&2
exit 2
