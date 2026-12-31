#!/usr/bin/env bash
# PreToolUse hook on the shell tools: lets read-only git through and refuses every other git subcommand.
# Every git write (stage, commit, merge, branch, mv, rm, ...) belongs to the owner. Unknown subcommands are
# refused too, so a new write command cannot slip through.

input=$(cat)
cmd=$(printf '%s' "$input" | grep -oE '"command"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"')
[ -z "$cmd" ] && exit 0

allowed=' status diff log show blame ls-files ls-tree rev-parse rev-list grep describe shortlog cat-file name-rev merge-base for-each-ref show-ref reflog whatchanged help version '

# Each git invocation, skipping global options such as -C <path> or --no-pager, down to its subcommand.
subs=$(printf '%s' "$cmd" \
  | grep -oE '(^|[^[:alnum:]_./-])git([[:space:]]+(-C|-c|--git-dir|--work-tree)[[:space:]]+(\\"[^"\\]*\\"|[^[:space:]]+)|[[:space:]]+-[^[:space:]]+)*[[:space:]]+[a-z][a-z-]*' \
  | grep -oE '[a-z][a-z-]*$')

for sub in $subs; do
  case "$allowed" in
    *" $sub "*) ;;
    *)
      echo "Refused: 'git $sub' is not read-only. Git writes are the owner's alone (.ai/standards/essentials.md section 4). Use plain file operations, leave changes unstaged, and tell the owner what to review." >&2
      exit 2
      ;;
  esac
done

exit 0
