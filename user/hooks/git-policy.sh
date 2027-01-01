#!/usr/bin/env bash
# PreToolUse hook on the shell tools: holds git to the project's choice, the "git:" line of .claude/atlas.txt.
#   read-only  read-only git only; every write belongs to the owner. The default when the line is missing.
#   branch     also stage and commit on a working branch, never on the default branch; create and switch
#              branches; never push, pull, merge, rebase, reset, stash, tag, delete a branch, or force.
#   free       no rule from Atlas; the harness's own permissions apply.
# A project without .claude/atlas.txt is not Atlas's: the hook lets everything through. Unknown
# subcommands are refused under read-only and branch, so a new write command cannot slip through. Pure bash:
# no process is started, so the hook costs nothing on the commands it lets through.

proj=${CLAUDE_PROJECT_DIR:-.}
manifest="$proj/.claude/atlas.txt"
# A project not yet moved from 2.x keeps its choice in the old manifest until atlas.sh move renames it.
[ -f "$manifest" ] || manifest="$proj/.claude/toolkit.txt"
[ -f "$manifest" ] || exit 0
rule=read-only
while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in "git: "*) rule=${line#git: }; rule=${rule%$'\r'}; break ;; esac
done < "$manifest"
[ "$rule" = free ] && exit 0

input=$(cat)
cmd=$(printf '%s' "$input" | grep -oE '"command"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"')
[ -z "$cmd" ] && exit 0
# The command text alone, without its JSON key and quotes, so a last argument ends at a space.
cmd=${cmd#*:}; cmd=${cmd#*\"}; cmd="${cmd%\"} "
# A newline in the command is still JSON-escaped here: make it a separator, so a git write on the next line
# is read as its own invocation instead of as arguments of the one before.
cmd=${cmd//\\r/ }; cmd=${cmd//\\n/ ; }; cmd=${cmd//\\t/ }

readers=' status diff log show blame ls-files ls-tree rev-parse rev-list grep describe shortlog cat-file name-rev merge-base for-each-ref show-ref reflog whatchanged help version check-ignore check-attr count-objects var ls-remote '
# Under branch: the writes allowed, and the ones that stage or commit (refused on the default branch).
writers=' add commit switch checkout branch restore mv rm '
stagers=' add commit restore mv rm '

refuse() {
  if [ "$rule" = branch ]; then
    echo "Refused: $1 This project lets agents commit on a working branch only (.atlas/standards/essentials.md section 4): stage and commit there, and leave pushing, merging, and anything that rewrites or deletes history to the owner." >&2
  else
    echo "Refused: $1 Git writes are the owner's alone in this project (.atlas/standards/essentials.md section 4). Use plain file operations, leave changes unstaged, and tell the owner what to review." >&2
  fi
  exit 2
}

# Subcommands that write in general but only read in these forms: branch with listing flags only (a bare name
# would create one), remote listing or reading one remote, config reading a value. Anything else is not read-only.
ro_form() { # <sub> <args>: 0 when this invocation only reads
  local a
  local -a w
  read -r -a w <<< "$2"
  case "$1" in
    branch)
      for a in ${w[@]+"${w[@]}"}; do
        case "$a" in --show-current|--list|-l|-a|--all|-r|--remotes|-v|-vv|--verbose|--no-color) ;; *) return 1 ;; esac
      done
      return 0 ;;
    remote)
      case "${w[0]:-}" in
        ""|-v|--verbose) [ ${#w[@]} -le 1 ] ;;
        get-url|show) [ ${#w[@]} -le 3 ] ;;
        *) return 1 ;;
      esac ;;
    config) case "${w[0]:-}" in --get|--get-all|--get-regexp|--list|-l) return 0 ;; *) return 1 ;; esac ;;
    *) return 1 ;;
  esac
}

# The branch HEAD points to, and the project's default branch, read from .git without starting git.
current_branch() {
  local gitdir="$proj/.git" head=""
  if [ -f "$gitdir" ]; then IFS= read -r head < "$gitdir"; gitdir=${head#gitdir: }; gitdir=${gitdir%$'\r'}; fi
  [ -f "$gitdir/HEAD" ] || return 1
  IFS= read -r head < "$gitdir/HEAD"
  case "$head" in "ref: refs/heads/"*) BRANCH=${head#ref: refs/heads/}; BRANCH=${BRANCH%$'\r'} ;; *) return 1 ;; esac
  local common=$gitdir
  [ -f "$gitdir/commondir" ] && { IFS= read -r common < "$gitdir/commondir"; case "$common" in /*|?:*) ;; *) common="$gitdir/$common" ;; esac; }
  DEFAULT=" main master "
  if [ -f "$common/refs/remotes/origin/HEAD" ]; then
    IFS= read -r head < "$common/refs/remotes/origin/HEAD"
    head=${head#ref: refs/remotes/origin/}; DEFAULT=" ${head%$'\r'} "
  fi
  return 0
}

# Each git invocation: its subcommand and the arguments up to the next shell separator. The program may be
# named by a path (/usr/bin/git) or with .exe.
re='(^|[^[:alnum:]_.-])([^[:space:];&|"]*/)?git(\.exe)?(\\")?(([[:space:]]+(-C|-c|--git-dir|--work-tree)[[:space:]]+(\\"[^"\\]*\\"|[^[:space:]]+)|[[:space:]]+-[^[:space:]]+)*)[[:space:]]+([a-z][a-z-]*)([^;&|]*)'
rest=$cmd
while [[ "$rest" =~ $re ]]; do
  sub=${BASH_REMATCH[9]} args=" ${BASH_REMATCH[10]} "
  rest=${rest#*"${BASH_REMATCH[0]}"}
  case "$readers" in *" $sub "*) continue ;; esac
  ro_form "$sub" "$args" && continue
  [ "$rule" = branch ] || refuse "'git $sub' is not read-only."
  case "$writers" in *" $sub "*) ;; *) refuse "'git $sub' is not allowed on a working branch." ;; esac
  [[ "$args" =~ [[:space:]](--force|--force-with-lease|-f|--amend|--no-verify|--discard-changes)[[:space:]=] ]] && refuse "'git $sub ${BASH_REMATCH[1]}' forces, rewrites, or skips a check."
  case "$sub" in
    branch) [[ "$args" =~ [[:space:]](-d|-D|--delete|-m|-M|--move|-c|-C|--copy|-u|--set-upstream-to|--unset-upstream|--edit-description)[[:space:]=] ]] && refuse "'git branch ${BASH_REMATCH[1]}' changes an existing branch." ;;
    checkout) [[ "$args" =~ [[:space:]]-b[[:space:]] ]] || refuse "'git checkout' can discard work; create a branch with 'git switch -c <name>' or 'git checkout -b <name>'." ;;
    restore) [[ "$args" =~ [[:space:]](--staged|-S)[[:space:]] ]] && ! [[ "$args" =~ [[:space:]](--worktree|-W)[[:space:]] ]] || refuse "'git restore' without --staged discards work in files." ;;
  esac
  case "$stagers" in
    *" $sub "*)
      current_branch || refuse "HEAD is not on a branch, so there is nowhere safe to commit."
      case "$DEFAULT" in *" $BRANCH "*) refuse "'git $sub' on $BRANCH, the default branch: switch to a working branch first ('git switch -c <name>')." ;; esac ;;
  esac
done

exit 0
