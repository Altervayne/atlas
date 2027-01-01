#!/usr/bin/env bash
# Atlas's installer. Installs the user core in ~/.claude, installs the project core and packs in a
# project, refreshes them, and switches a project between solo and team mode.
#
# Every file it installs is recorded with two checksums: the file as installed, and Atlas's version of it.
# An update then refreshes a file nobody changed, keeps a local edit when Atlas's version did not move,
# and when both moved, leaves Atlas's version in an incoming folder for a merge. A merged file, or a
# shared .atlas/ file a team committed before this clone installed, is recorded as "local": it never counts as
# untouched. Nothing changed by hand is ever overwritten. Git is only read; the one git file it writes is .git/info/exclude, and in team mode it
# adds lines to .gitignore, left unstaged.
#
# User commands run anywhere; the others run from the project root.
#   bash atlas.sh user [--add "x"] [--remove "x"] [--dry-run]   install or refresh the user core and user packs
#   bash atlas.sh user --resolve <path>...         record merged user-level files as current
#   bash atlas.sh packs [--tsv]                    list the project and user packs and what each needs
#   bash atlas.sh install [--mode solo|team] [--working private|shared] [--git read-only|branch|free]
#                           [--packs "ui art"] [--dry-run]
#   bash atlas.sh update [--add "art"] [--remove "panel"] [--working private|shared] [--git ...] [--dry-run]
#   bash atlas.sh resolve <path>...                record merged files as current
#   bash atlas.sh mode solo|team                   switch the mode
#   bash atlas.sh move [--dry-run]                 move a 2.x project (.ai/, .claude/toolkit.txt) to .atlas/; update
#                                                  does it first on its own, mode and resolve refuse until it is done
#   bash atlas.sh status [--tsv]                   version, mode, packs, and what an update would do
#   user, install, update, resolve, mode and move take --tsv too: tab-separated records, for tools such as Agent Atlas.
#   --working shared (team mode only): the working folders are committed too; only the private paths stay out.
#   --git: how agents may use git here. read-only (the default): the owner runs every write; branch: agents
#   may commit on a working branch, never on the default one, and never push or merge; free: no Atlas rule.
#
# The --tsv records of user, install, update, resolve, mode and move, one per line, fields split by a tab:
#   phase      checksums|sync                  where a run is, before its files are compared and before its actions
#   total      N                               files the run looks at, printed before "phase sync"
#   file       ACTION  PATH  [EXTRA]           add, update, kept, team, merge (EXTRA: the incoming copy), remove, left,
#                                              resolved, moved and renamed (the 3.0 move from .ai/), gitignore (EXTRA:
#                                              added-working-folders|shared-working-folders|removed-ai-line|renamed-ai-lines)
#   user-needs PIECES                          what a project's packs install at user level: user-core and pack names;
#                                              on a real run the user run's own records follow, behind a "user" column
#   summary    added N updated N kept N merge N removed N left N
#   warning    CODE  TEXT                      hooks-unregistered, hook-replaced, user-pack-removed, joining-team,
#                                              joining-shared, needs-migration (a dry run on the 2.x names), moved-tracked
#   mode       solo|team                       after a real install or update, and after mode
#   working    private|shared                  after a real install or update
#   git        read-only|branch|free           after a real install or update
#   packs      LIST                            after a real install, update or user run
#   trackable  PATH                            mode team: a file about to become trackable
#   flag       PATH  LINE                      mode team: a line to read before the first commit
#   untrack    COMMAND                         mode solo: the line the owner runs when .atlas/ was committed
#   error      CODE  MESSAGE                   before exit 1 (also on stderr as text). Codes: bad-argument, bad-mode,
#                                              unknown-pack, needed-by, core-required, manifest-exists, not-installed,
#                                              old-layout, pre-split-layout, no-git, no-file, no-paths, not-toolkit-file,
#                                              user-pack-missing, no-version, working-needs-team, bad-git, needs-move
# Paths are project-relative, or relative to ~/.claude at user level. Exit codes: 0 done, 1 error, 2 usage.

set -u

# Speed: under Git Bash every process start, and every $(...), costs a large fraction of a second. So the
# script reads files with bash itself, keeps what it read, and starts programs (cksum, find, cp, git) once
# per batch rather than once per file. Functions that would print a value set REPLY instead.

here=$PWD
case "$0" in */*) tk=${0%/*}; [ -n "$tk" ] || tk=/ ;; *) tk=. ;; esac
CDPATH= cd "$tk" && tk=$PWD
CDPATH= cd "$here"
# Paths shown to Windows tools need the drive form under Git Bash: /e/x is E:/x; anything else asks cygpath.
if command -v cygpath >/dev/null 2>&1; then
  if [[ "$tk" =~ ^/([a-zA-Z])(/.*)?$ ]]; then
    drive=${BASH_REMATCH[1]}; tk="${drive^^}:${BASH_REMATCH[2]:-/}"
  else
    tk=$(cygpath -m "$tk")
  fi
fi
version=
{ IFS= read -r -d '' version < "$tk/VERSION"; } 2>/dev/null
version=${version//[[:space:]]/}
user_dir="$HOME/.claude"
manifest=.claude/atlas.txt
incoming=.atlas/docs/atlas-incoming
working_lines='.atlas/docs/
.atlas/mockups/
.atlas/breakroom/
.atlas/_migration-backup/
.atlas/roadmap/roadmap.md'
# Team mode with the working folders shared: the .gitignore block that keeps out only the private paths.
shared_header='# Private to each contributor: never committed'
shared_block="$shared_header
.atlas.local/
.atlas/breakroom/
.atlas/_migration-backup/
.atlas/docs/handoff*.md

# Regenerated from each mockup's HTML by the render script
.atlas/mockups/*/renders/"
# private (the default) or shared: which text of the variant files a project gets, and which .gitignore block.
# Recorded in the manifest as "working: shared"; no line means private.
working=private
# read-only (the default), branch, or free: how agents may use git, and which text of the variant files a
# project gets. Always recorded in the manifest as "git: <choice>"; read by the user-level git-policy hook.
gitrule=read-only
mark_begin='# >>> atlas: managed block, rewritten by atlas.sh'
mark_end='# <<< atlas'
# The 2.x markers, read as the same block so a migrated project's exclude file keeps one block.
old_begin='# >>> agent toolkit: managed block, rewritten by toolkit.sh'
old_end='# <<< agent toolkit'

# --tsv: one tab-separated record per line instead of the human lines (see the end of the help).
tsv=0
# Errors go to stderr, and under --tsv also as a record on the real stdout (fd 3), even from inside $(...).
exec 3>&1
die() { # <code> <message>
  local code=$1; shift
  echo "atlas: $*" >&2
  [ "$tsv" = 1 ] && printf 'error\t%s\t%s\n' "$code" "$*" >&3
  exit 1
}
# One file action: the human line (action padded to 10 columns, path, tail), or "file<TAB>action<TAB>path[<TAB>extra]".
act() { # <action> <path> [<human tail>] [<tsv extra column>]
  if [ "$tsv" = 1 ]; then
    if [ -n "${4:-}" ]; then printf 'file\t%s\t%s\t%s\n' "$1" "$2" "$4"; else printf 'file\t%s\t%s\n' "$1" "$2"; fi
  else
    printf '%-10s%s%s\n' "$1" "$2" "${3:-}"
  fi
}
# A warning: "atlas: <text>" for a person, "warning<TAB><code><TAB><text>" under --tsv.
warn() { # <code> <text>
  if [ "$tsv" = 1 ]; then printf 'warning\t%s\t%s\n' "$1" "$2"; else echo "atlas: $2"; fi
}
# A checksum as "<crc>-<size>", into REPLY. sum_lf drops carriage returns first: a file whose line endings
# were rewritten is not a local edit.
sum() { local a b; cksum < "$1" > "$tmp/ck"; read -r a b _ < "$tmp/ck"; REPLY="$a-$b"; }
sum_lf() { local a b; tr -d '\r' < "$1" | cksum > "$tmp/ck"; read -r a b _ < "$tmp/ck"; REPLY="$a-$b"; }
# Trims REPLY at both ends, as sed 's/^[[:space:]]*//; s/[[:space:]]*$//' does.
trim_reply() { REPLY=${REPLY#"${REPLY%%[![:space:]]*}"}; REPLY=${REPLY%"${REPLY##*[![:space:]]}"}; }
# Every "<key>: value" line of a file, as grep "^key:" | cut -d: -f2- | trim gives them: one per line, into REPLY.
file_key() { # <file> <key>
  local line out="" n=0
  if [ -f "$1" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
      [[ "$line" == "$2:"* ]] || continue
      REPLY=${line#*:}; trim_reply
      if [ $n = 0 ]; then out=$REPLY; else out="$out"$'\n'"$REPLY"; fi
      n=$((n + 1))
    done < "$1"
  fi
  while [[ "$out" == *$'\n' ]]; do out=${out%$'\n'}; done
  REPLY=$out
}
# Whether this is a git work tree, asked once.
git_here=
in_git() {
  if [ -z "$git_here" ]; then
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then git_here=yes; else git_here=no; fi
  fi
  [ "$git_here" = yes ]
}
# Whether git tracks a path under .atlas/: the index is listed once, on the first question.
declare -A tracked_set=()
tracked_read=0
tracked() {
  in_git || return 1
  if [ "$tracked_read" = 0 ]; then
    tracked_read=1
    local f
    git ls-files -z -- .atlas > "$tmp/tracked" 2>/dev/null
    while IFS= read -r -d '' f; do tracked_set[$f]=1; done < "$tmp/tracked"
  fi
  [ -n "${tracked_set[$1]+x}" ]
}
# The scratch folder, made by the commands that write (one mkdir rather than a mktemp in a subshell).
tmp=
make_tmp() {
  local n=0
  # A name nobody holds, then mkdir; some file systems make the folder but refuse the mode, which is fine here.
  while :; do
    tmp="${TMPDIR:-/tmp}/atlas.$$.$RANDOM.$n"
    if [ ! -e "$tmp" ]; then mkdir -m 700 "$tmp" 2>/dev/null; [ -d "$tmp" ] && return 0; fi
    n=$((n + 1)); [ $n -lt 50 ] || { tmp=; echo "atlas: cannot make a scratch folder" >&2; exit 1; }
  done
}
trap '[ -z "$tmp" ] || rm -rf "$tmp"' EXIT

# -- Packs --

# Each pack.txt is read once: PF["p:<pack> <key>"] (project packs) or PF["u:<pack> <key>"] (user packs) holds
# the first "<key>: value" line's value, trimmed, as grep "^key:" | head -n 1 | cut -d: -f2- | trim gives it.
declare -A PF=() PF_read=()
read_fields() { # <prefix> <file>
  local line key
  PF_read[$1]=1
  [ -f "$2" ] || return 0
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in *:*) ;; *) continue ;; esac
    key=${line%%:*}
    [ -n "${PF["$1 $key"]+x}" ] && continue
    REPLY=${line#*:}; trim_reply
    PF["$1 $key"]=$REPLY
  done < "$2"
}
pack_dir_of() { if [ "$1" = core ]; then PD=$tk/core; else PD=$tk/packs/$1; fi; }
pack_field() { # <pack> <key>: REPLY
  local PD
  if [ -z "${PF_read["p:$1"]+x}" ]; then pack_dir_of "$1"; read_fields "p:$1" "$PD/pack.txt"; fi
  REPLY=${PF["p:$1 $2"]-}
}
upack_field() { # <user pack> <key>: REPLY
  [ -n "${PF_read["u:$1"]+x}" ] || read_fields "u:$1" "$tk/user-packs/$1/pack.txt"
  REPLY=${PF["u:$1 $2"]-}
}
# The project packs Atlas carries, core first, one per line, into ALL_PACKS (read once).
ALL_PACKS=
all_packs() {
  [ -n "$ALL_PACKS" ] && return 0
  local d n
  ALL_PACKS=core
  for d in "$tk"/packs/*/; do
    [ -f "$d/pack.txt" ] || continue
    n=${d%/}; ALL_PACKS="$ALL_PACKS"$'\n'"${n##*/}"
  done
}
has() { case " $1 " in *" $2 "*) return 0 ;; esac; return 1; }

# Adds every pack a selected pack needs, until nothing changes. "user" is the user core, checked apart. Into RESOLVED.
resolve_packs() {
  local sel="core $1" changed=1 p n PD out=""
  for p in $sel; do pack_dir_of "$p"; [ -f "$PD/pack.txt" ] || die unknown-pack "no pack named '$p' (run: atlas.sh packs)"; done
  while [ $changed = 1 ]; do
    changed=0
    for p in $sel; do
      pack_field "$p" needs
      for n in $REPLY; do
        [ "$n" = user ] && continue
        has "$sel" "$n" || { sel="$sel $n"; changed=1; }
      done
    done
  done
  # Atlas order, so the manifest and the messages read the same every time.
  all_packs
  for p in $ALL_PACKS; do has "$sel" "$p" && out="$out $p"; done
  RESOLVED=${out# }
}

# User level: the user core (user/, always) and user packs (user-packs/<name>/).
all_user_packs() { # into ALL_USER_PACKS, one per line
  local d n
  ALL_USER_PACKS=
  for d in "$tk"/user-packs/*/; do
    [ -f "$d/pack.txt" ] || continue
    n=${d%/}; n=${n##*/}
    if [ -z "$ALL_USER_PACKS" ]; then ALL_USER_PACKS=$n; else ALL_USER_PACKS="$ALL_USER_PACKS"$'\n'"$n"; fi
  done
}
user_packs() { # the user manifest's packs, read from the 2.x name until a user run moves it
  local f=$user_dir/atlas.txt p out=""
  [ -f "$f" ] || f=$user_dir/toolkit.txt
  file_key "$f" packs
  for p in $REPLY; do [ "$p" = kickoff ] || out="$out $p"; done
  REPLY=${out# }
}

# A project's packs may need things at user level. The kit carries all of them, so a missing piece is
# installed there rather than refused: the user core, and every user pack a project pack names.
check_user_needs() { # <packs> <dry>
  local p n need="" have
  user_packs; have=$REPLY
  for p in $1; do
    pack_field "$p" needs-user
    for n in $REPLY; do
      [ -f "$tk/user-packs/$n/pack.txt" ] || die user-pack-missing "the $p pack needs '$n' at user level, which Atlas does not carry"
      has "$have" "$n" || has "$need" "$n" || need="$need $n"
    done
  done
  need=${need# }
  local what=$need pieces=$need line
  [ -f "$user_dir/atlas.txt" ] || { what="the user core${need:+ and $need}"; pieces="user-core${need:+ $need}"; }
  [ -z "$what" ] && return 0
  # The user run happens in a subshell of this script, as a second run of it did before: its own scratch
  # folder, its own fd 3, and its output prefixed line by line.
  if [ "$tsv" = 1 ]; then
    # The user-level run's own records follow, each behind a "user<TAB>" column.
    printf 'user-needs\t%s\n' "$pieces"
    [ "$2" = 1 ] || user_subrun ${need:+--add "$need"} --tsv | while IFS= read -r line || [ -n "$line" ]; do printf 'user\t%s\n' "$line"; done
  elif [ "$2" = 1 ]; then
    echo "user      would install at user level: $what"
  else
    echo "atlas: installing at user level first: $what"
    user_subrun ${need:+--add "$need"} | while IFS= read -r line || [ -n "$line" ]; do printf '  %s\n' "$line"; done
  fi
}
user_subrun() { # <user arguments>: what "bash atlas.sh user ..." printed, without starting bash again
  (
    exec 3>&1
    tsv=0 n_add=0 n_upd=0 n_keep=0 n_conf=0 n_rm=0 n_left=0 keeps_glob= keeps_head= working=private gitrule=read-only
    tmp="$tmp/user"; mkdir "$tmp"
    trap 'rm -rf "$tmp"' EXIT
    args=()
    for a in "$@"; do if [ "$a" = --tsv ]; then tsv=1; else args+=("$a"); fi; done
    cmd_user ${args[@]+"${args[@]}"}
  )
}

# -- Rendering: Atlas file as it lands in this project --

# Without the Panel pack, the files its "keeps" line names lose everything from that heading down.
keeps_glob= keeps_head=
load_keeps() {
  local line
  pack_field panel keeps; line=$REPLY
  keeps_glob=${line%% *}
  keeps_head=${line#* }
}
# The cut, in bash (as the awk it replaces did): lines up to the heading, blank lines kept only when more
# text follows them.
render() { # <src> <relpath> <packs> <out>
  local in=$1
  if [ -n "${VARIES[$1]+x}" ]; then
    if cuts "$2" "$3"; then pick_variant "$1" > "$4.v"; in="$4.v"; else pick_variant "$1" > "$4"; return 0; fi
  fi
  if cuts "$2" "$3"; then
    local line blank=""
    {
      while IFS= read -r line || [ -n "$line" ]; do
        [ "$line" = "$keeps_head" ] && break
        if [[ "$line" =~ ^[[:space:]]*$ ]]; then blank+="$line"$'\n'; continue; fi
        printf '%s%s\n' "$blank" "$line"; blank=""
      done < "$in"
    } > "$4"
  else
    cp "$1" "$4"
  fi
}
# Whether render changes the file at all; when it does not, sync reads Atlas file in place.
cuts() { [ -n "$keeps_glob" ] && ! has "$2" panel && [[ "$1" == $keeps_glob ]]; }

# Files whose text depends on a project choice hold each text between marker lines, one block at a time:
# "<!-- working: private -->" (or "# working: private" in a script), "<!-- working: shared -->", or for git
# "<!-- git: read-only -->", "<!-- git: branch free -->" (a block may name several values), and each run of
# blocks closes with "<!-- working: end -->" or "<!-- git: end -->". A project gets the lines of its own
# choices and none of the markers. VARIES holds the source paths that carry markers; find_varies fills it
# with one grep.
declare -A VARIES=()
mark_html='^<!-- (working|git): ([a-z -]+) -->$' mark_hash='^# (working|git): ([a-z -]+)$'
find_varies() { # <source paths...>
  local f
  [ $# -gt 0 ] || return 0
  grep -lxE -e '<!-- (working|git): [a-z -]+ -->' -e '# (working|git): [a-z -]+' -- "$@" > "$tmp/varies" 2>/dev/null
  while IFS= read -r f; do VARIES[$f]=1; done < "$tmp/varies"
}
pick_variant() { # <file>: its lines for this project's choices, markers dropped
  local line key="" vals="" body show=1
  while IFS= read -r line || [ -n "$line" ]; do
    body=""
    if [[ "$line" =~ $mark_html ]] || [[ "$line" =~ $mark_hash ]]; then
      key=${BASH_REMATCH[1]} vals=" ${BASH_REMATCH[2]} " body=1
    fi
    if [ -n "$body" ]; then
      if [ "$vals" = " end " ]; then show=1
      elif [ "$key" = working ]; then has "$vals" "$working" && show=1 || show=0
      else has "$vals" "$gitrule" && show=1 || show=0; fi
      continue
    fi
    [ "$show" = 1 ] && printf '%s\n' "$line"
  done < "$1"
}

# Files in .atlas/ that the project fills in. Copied once when missing, never refreshed, never recorded.
is_template() {
  case "$1" in
    .atlas/README.md|.atlas/standards/*|.atlas/breakroom/README.md) return 1 ;;
    .atlas/*) return 0 ;;
  esac
  return 1
}

# -- Copies and removals, batched --

# A copy is queued as source, path under its base, and base folder. flush_copies makes every missing folder
# with one mkdir, then copies with one "cp --parents" per pair of source root and destination root.
cq_src=() cq_rel=() cq_base=()
queue_copy() { cq_src+=("$1"); cq_rel+=("$2"); cq_base+=("$3"); }
abs_path() { # <path>: REPLY, absolute (so it survives the cd below)
  case "$1" in
    /*|[A-Za-z]:/*) REPLY=$1 ;;
    .) REPLY=$PWD ;;
    *) REPLY="$PWD/$1" ;;
  esac
}
flush_copies() {
  local n=${#cq_src[@]} i src rel s key d
  [ "$n" -gt 0 ] || return 0
  local -A roots=() dirs=()
  local -a keys=() need=() files
  for ((i = 0; i < n; i++)); do
    src=${cq_src[$i]} rel=${cq_rel[$i]}
    abs_path "${cq_base[$i]}"
    d="$REPLY/$rel"; d=${d%/*}
    [ -n "${dirs[$d]+x}" ] || { dirs[$d]=1; [ -d "$d" ] || need+=("$d"); }
    # The longest tail of rel that the source path ends with: the source root is what comes before it.
    s=$rel
    while [[ "$src" != */"$s" ]] && [[ "$s" == */* ]]; do s=${s#*/}; done
    key="${src%/"$s"}"$'\t'"$REPLY/${rel%"$s"}"
    [ -n "${roots[$key]+x}" ] || { roots[$key]=""; keys+=("$key"); }
    roots[$key]+="$s"$'\n'
  done
  [ ${#need[@]} -eq 0 ] || mkdir -p -- "${need[@]}"
  local back=$PWD
  for key in "${keys[@]}"; do
    files=()
    while IFS= read -r s; do [ -n "$s" ] && files+=("$s"); done <<< "${roots[$key]}"
    d=${key#*$'\t'}; d=${d%/}
    CDPATH= cd "${key%%$'\t'*}" && cp --parents -- "${files[@]}" "$d/"
    CDPATH= cd "$back"
  done
  cq_src=() cq_rel=() cq_base=()
}

# -- Sync: the heart of install and update --

# Reads "<src>\t<relpath>" lines from $1 and brings <dest>/<relpath> up to date, using and rewriting the
# manifest $3. Personal files (lines with a third field "personal") are only copied when missing.
# Prints one line per action and keeps counts in the globals below.
n_add=0 n_upd=0 n_keep=0 n_conf=0 n_rm=0 n_left=0
sync() { # <list> <dest> <manifest> <incoming> <packs> <dry>
  local list=$1 dest=$2 man=$3 inc=$4 packs=$5 dry=$6 src rel kind out r t p pr tr new="$tmp/manifest.new"
  # The manifest, read once: path -> "project-sum toolkit-sum". Plus the set of paths still installed.
  local -A rec=() seen=()
  local _f a b c
  if [ -f "$man" ]; then
    while read -r _f a b c; do [ "$_f" = file: ] && rec[$c]="$a $b"; done < "$man"
  fi
  # Every checksum in one cksum run per side: a process per file is what makes this slow under Git Bash.
  local -A rr=() hs=() hd=() queued=()
  local -a srcs=() outs=() cut_rels=() cut_dirs=() all_srcs=()
  local -A tpl=()
  local total=0 incr=$inc lf
  # The incoming path as the records show it: relative to ~/.claude at user level.
  [ "$dest" = . ] || incr=${inc#"$dest"/}
  [ "$tsv" = 1 ] && printf 'phase\tchecksums\n'
  # Which project files carry both working texts: one grep over every source.
  if [ "$dest" = . ]; then
    while IFS=$'\t' read -r src rel kind; do all_srcs+=("$src"); done < "$list"
    find_varies "${all_srcs[@]}"
  fi
  while IFS=$'\t' read -r src rel kind; do
    total=$((total + 1))
    [ "$kind" = personal ] && continue
    if [ "$dest" = . ] && is_template "$rel"; then
      if [ -n "${VARIES[$src]+x}" ]; then tpl[$rel]=1; cut_rels+=("$rel"); cut_dirs+=("$tmp/r/${rel%/*}"); fi
      continue
    fi
    if cuts "$rel" "$packs" || [ -n "${VARIES[$src]+x}" ]; then
      # Rendered under the scratch folder at the same path, so the copy keeps the file name.
      cut_rels+=("$rel"); cut_dirs+=("$tmp/r/${rel%/*}")
      rr[$rel]=$tmp/r/$rel; srcs+=("$tmp/r/$rel")
    else
      rr[$rel]=$src; srcs+=("$src")
    fi
    [ -e "$dest/$rel" ] && outs+=("$dest/$rel")
  done < "$list"
  if [ ${#cut_rels[@]} -gt 0 ]; then
    mkdir -p -- "${cut_dirs[@]}"
    while IFS=$'\t' read -r src rel kind; do
      if [ -n "${tpl[$rel]+x}" ] || { [ -n "${rr[$rel]+x}" ] && [ "${rr[$rel]}" = "$tmp/r/$rel" ]; }; then
        render "$src" "$rel" "$packs" "$tmp/r/$rel"
      fi
    done < "$list"
  fi
  if [ ${#srcs[@]} -gt 0 ]; then cksum "${srcs[@]}" > "$tmp/hs"; while read -r a b c; do hs[$c]="$a-$b"; done < "$tmp/hs"; fi
  if [ ${#outs[@]} -gt 0 ]; then cksum "${outs[@]}" > "$tmp/hd"; while read -r a b c; do hd[$c]="$a-$b"; done < "$tmp/hd"; fi
  : > "$new"
  [ "$tsv" = 1 ] && printf 'total\t%s\nphase\tsync\n' "$total"
  while IFS=$'\t' read -r src rel kind; do
    out="$dest/$rel"
    # A path met twice: what is queued lands first, as it did when every copy ran at once.
    [ -n "${queued[$out]+x}" ] && { flush_copies; queued=(); }
    if [ "$kind" = personal ] || { [ "$dest" = . ] && is_template "$rel"; }; then
      if [ ! -e "$out" ]; then
        act add "$rel"; n_add=$((n_add + 1))
        [ -n "${tpl[$rel]+x}" ] && src=$tmp/r/$rel
        [ "$dry" = 1 ] || { queue_copy "$src" "$rel" "$dest"; queued[$out]=1; }
      fi
      continue
    fi
    seen[$rel]=1
    r=${rr[$rel]}; t=${hs[$r]}
    pr= tr=
    if [ -n "${rec[$rel]+x}" ]; then pr=${rec[$rel]% *}; tr=${rec[$rel]#* }; fi
    if [ ! -e "$out" ]; then
      act add "$rel"; n_add=$((n_add + 1))
      [ "$dry" = 1 ] || { queue_copy "$r" "$rel" "$dest"; queued[$out]=1; }
      echo "file: $t $t $rel" >> "$new"
      continue
    fi
    p=${hd[$out]}
    if [ "$p" != "$t" ] && [ "$p" != "$pr" ]; then
      # Only for a file that reads as changed: the same check with carriage returns dropped on its side.
      sum_lf "$out"; lf=$REPLY
      { [ "$lf" = "$t" ] || [ "$lf" = "$pr" ]; } && p=$lf
    fi
    if [ "$p" = "$t" ]; then
      echo "file: $t $t $rel" >> "$new"
    elif [ -n "$tr" ] && [ "$tr" = "$t" ]; then
      act kept "$rel" " (changed here; Atlas's version did not move)"; n_keep=$((n_keep + 1))
      echo "file: $pr $tr $rel" >> "$new"
    elif [ -n "$tr" ] && [ "$p" = "$pr" ]; then
      act update "$rel"; n_upd=$((n_upd + 1))
      [ "$dry" = 1 ] || { queue_copy "$r" "$rel" "$dest"; queued[$out]=1; }
      echo "file: $t $t $rel" >> "$new"
    elif [ -z "$tr" ] && [ "$dest" = . ] && [[ "$rel" == .atlas/* ]] && tracked "$rel"; then
      # A shared .atlas/ file a team committed before this clone installed: the team's version stands.
      act team "$rel" " (committed by the team; its version is kept)"; n_keep=$((n_keep + 1))
      echo "file: local $t $rel" >> "$new"
    else
      act merge "$rel" " -> $inc/$rel" "$incr/$rel"; n_conf=$((n_conf + 1))
      [ "$dry" = 1 ] || queue_copy "$r" "$rel" "$inc"
      [ -n "$tr" ] && echo "file: $pr $tr $rel" >> "$new"
    fi
  done < "$list"
  flush_copies

  # Recorded files Atlas no longer installs here: removed when untouched, left when changed.
  local -a gone=() rm_files=() rm_dirs=()
  local d
  local -A hg=() rmd=()
  for rel in "${!rec[@]}"; do
    [ -n "${seen[$rel]+x}" ] && continue
    [ -e "$dest/$rel" ] && gone+=("$dest/$rel")
  done
  if [ ${#gone[@]} -gt 0 ]; then cksum "${gone[@]}" > "$tmp/hg"; while read -r a b c; do hg[$c]="$a-$b"; done < "$tmp/hg"; fi
  for rel in "${!rec[@]}"; do
    [ -n "${seen[$rel]+x}" ] && continue
    [ -e "$dest/$rel" ] || continue
    pr=${rec[$rel]% *}
    SUM=${hg[$dest/$rel]}
    if [ "$SUM" != "$pr" ]; then sum_lf "$dest/$rel"; SUM=$REPLY; fi
    if [ "$SUM" = "$pr" ]; then
      act remove "$rel"; n_rm=$((n_rm + 1))
      if [ "$dry" != 1 ]; then
        rm_files+=("$dest/$rel")
        d="$dest/$rel"; d=${d%/*}
        [ -n "${rmd[$d]+x}" ] || { rmd[$d]=1; rm_dirs+=("$d"); }
      fi
    else
      act left "$rel" " (no longer installed, but changed here: delete it by hand if unused)"; n_left=$((n_left + 1))
    fi
  done
  if [ ${#rm_files[@]} -gt 0 ]; then
    rm -f -- "${rm_files[@]}"
    rmdir -p -- "${rm_dirs[@]}" 2>/dev/null
  fi
  return 0
}

write_manifest() { # <manifest> <packs> <header>
  [ -d "${1%/*}" ] || mkdir -p "${1%/*}"
  {
    echo "# $3"
    echo "# Written by atlas.sh: what it installed, with the file's checksum as installed and Atlas's."
    echo "version: $version"
    echo "source: $tk"
    [ -n "$2" ] && echo "packs: $2"
    [ "$working" = shared ] && echo "working: shared"
    [ "$1" = "$manifest" ] && echo "git: $gitrule"
    sort -k4 "$tmp/manifest.new"
  } > "$1"
}

summary() {
  if [ "$tsv" = 1 ]; then
    printf 'summary\tadded\t%s\tupdated\t%s\tkept\t%s\tmerge\t%s\tremoved\t%s\tleft\t%s\n' "$n_add" "$n_upd" "$n_keep" "$n_conf" "$n_rm" "$n_left"
    return
  fi
  echo "atlas: $n_add added, $n_upd updated, $n_keep kept with local changes, $n_conf to merge, $n_rm removed, $n_left left."
  if [ "$n_conf" != 0 ]; then
    if [ "$1" = "$user_dir/atlas-incoming" ]; then
      echo "atlas: merge each file under $1 into its counterpart, then run: atlas.sh user --resolve <path>... (paths relative to $user_dir)"
    else
      echo "atlas: merge each file under $1 into its counterpart, then run: atlas.sh resolve <path>..."
    fi
  fi
}

# -- Git: mode, exclude block, .gitignore --

mode_now() { # into MODE: none, solo or team
  if ! in_git; then MODE=none
  elif git check-ignore -q .atlas/overview/root-overview.md; then MODE=solo
  else MODE=team; fi
}

# The exclude block: Atlas's .claude/ pieces in both modes, and all of .atlas/ in solo mode.
write_exclude() { # <mode>
  in_git || return 0
  local ex lines line rel _f a b kept="" s=0
  git rev-parse --git-path info/exclude > "$tmp/gp"
  IFS= read -r ex < "$tmp/gp"
  [ -d "${ex%/*}" ] || mkdir -p "${ex%/*}"
  # The block: /.atlas/ in solo mode, the manifest, then each recorded .claude/ piece, sorted and unique.
  : > "$tmp/exl"
  if [ -f "$manifest" ]; then
    while read -r _f a b rel _; do
      [ "$_f" = file: ] || continue
      case "$rel" in
        .claude/skills/*) rel=${rel#.claude/skills/}; echo "/.claude/skills/${rel%%/*}/" ;;
        .claude/*) echo "/$rel" ;;
      esac
    done < "$manifest" > "$tmp/exl"
  fi
  lines=""
  [ "$1" = solo ] && lines="/.atlas/"$'\n'
  lines+="/$manifest"
  if [ -s "$tmp/exl" ]; then
    sort -u "$tmp/exl" > "$tmp/exs"
    while IFS= read -r line; do lines+=$'\n'"$line"; done < "$tmp/exs"
  fi
  # The rest of the exclude file, as it was.
  if [ -f "$ex" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
      if [ "$line" = "$mark_begin" ] || [ "$line" = "$old_begin" ]; then s=1; continue; fi
      if [ "$line" = "$mark_end" ] || [ "$line" = "$old_end" ]; then s=0; continue; fi
      [ "$s" = 1 ] || kept+="$line"$'\n'
    done < "$ex"
  fi
  printf '%s%s\n%s\n%s\n' "$kept" "$mark_begin" "$lines" "$mark_end" > "$ex"
}

# Team mode: the .gitignore block for .atlas/. Private working folders (the default): the working folders, written
# once; a team that later shares its roadmap removes that line, and Atlas does not put it back. Shared
# working folders: only the private paths. A switch between the two rewrites the block Atlas wrote and
# leaves every other line as it was.
write_gitignore() {
  local l line="" open=0 skip=0 complete=1 blocking=0
  local -a lines=() keep=()
  local -A have=() wl=() sl=()
  if [ -f .gitignore ]; then
    while IFS= read -r line; do lines+=("$line"); [ -n "$line" ] && have[$line]=1; done < .gitignore
    # read leaves a last line with no newline in $line: that is what the tail -c 1 test looked for.
    [ -n "$line" ] && { lines+=("$line"); have[$line]=1; open=1; }
  fi
  for l in $working_lines; do wl[$l]=1; done
  while IFS= read -r l; do [ -n "$l" ] && sl[$l]=1; done <<< "$shared_block"
  if [ "$working" = shared ]; then
    while IFS= read -r l; do [ -z "$l" ] || [ -n "${have[$l]+x}" ] || complete=0; done <<< "$shared_block"
    for l in .atlas/docs/ .atlas/mockups/ .atlas/roadmap/roadmap.md; do [ -n "${have[$l]+x}" ] && blocking=1; done
    [ "$complete" = 1 ] && [ "$blocking" = 0 ] && return 0
    # Out: the private block Atlas wrote, and any line that still ignores a folder now shared.
    for l in ${lines[@]+"${lines[@]}"}; do
      if [ "$l" = "# Personal working folders of .atlas/" ]; then skip=1; continue; fi
      if [ "$skip" = 1 ] && [ -n "${wl[$l]+x}" ]; then continue; fi
      skip=0
      case "$l" in .atlas/docs/|.atlas/mockups/|.atlas/roadmap/roadmap.md) continue ;; esac
      keep+=("$l")
    done
    while [ ${#keep[@]} -gt 0 ] && [ -z "${keep[-1]}" ]; do unset 'keep[-1]'; done
    { [ ${#keep[@]} -eq 0 ] || printf '%s\n' "${keep[@]}" ""; echo "$shared_block"; } > .gitignore
    act gitignore .gitignore ": only the private paths of .atlas/, the working folders shared (unstaged, for the owner's commit)" shared-working-folders
    return 0
  fi
  if [ -n "${have[$shared_header]+x}" ]; then
    # Back from shared working folders: the shared block goes, then the private block is written as usual.
    for l in ${lines[@]+"${lines[@]}"}; do
      if [ "$l" = "$shared_header" ]; then skip=1; continue; fi
      if [ "$skip" = 1 ] && { [ -z "$l" ] || [ -n "${sl[$l]+x}" ]; }; then continue; fi
      skip=0
      keep+=("$l")
    done
    # A blank line kept at the end only separated the block that went.
    while [ ${#keep[@]} -gt 0 ] && [ -z "${keep[-1]}" ]; do unset 'keep[-1]'; done
    if [ ${#keep[@]} -eq 0 ]; then : > .gitignore; else printf '%s\n' "${keep[@]}" > .gitignore; fi
    have=(); open=0
    for l in ${keep[@]+"${keep[@]}"}; do [ -n "$l" ] && have[$l]=1; done
  fi
  for l in $working_lines; do [ -n "${have[$l]+x}" ] && return 0; done
  { [ -s .gitignore ] && [ "$open" = 1 ] && echo
    echo "# Personal working folders of .atlas/"
    echo "$working_lines"; } >> .gitignore
  act gitignore .gitignore ": the .atlas/ working folders (unstaged, for the owner's commit)" added-working-folders
}

# -- Commands --

# -- 3.0: the move from the 2.x names (.ai/, toolkit.txt) to Atlas's --

# ~/.claude: the manifest and the incoming folder change names, and the kickoff pack is now part of /atlas.
migrate_user() { # <dry>
  local d=$user_dir p out=""
  [ -f "$d/toolkit.txt" ] && [ ! -f "$d/atlas.txt" ] || return 0
  if [ "$1" = 1 ]; then warn needs-migration "$d is on the 2.x names: a real run renames toolkit.txt to atlas.txt first; the dry run stops here."; return 3; fi
  mv "$d/toolkit.txt" "$d/atlas.txt"
  [ -d "$d/toolkit-incoming" ] && [ ! -e "$d/atlas-incoming" ] && mv "$d/toolkit-incoming" "$d/atlas-incoming"
  file_key "$d/atlas.txt" packs
  for p in $REPLY; do [ "$p" = kickoff ] || out="$out $p"; done
  awk -v p="packs:$out" '/^packs:/ { print p; next } { print }' "$d/atlas.txt" > "$tmp/um" && cp "$tmp/um" "$d/atlas.txt"
  act moved "$d/atlas.txt" " (was toolkit.txt; /install-ai, /update-ai, /migrate-ai and /kickoff are now /atlas)"
}

# A project: .ai/ becomes .atlas/, .ai.local/ becomes .atlas.local/, .claude/toolkit.txt becomes .claude/atlas.txt,
# with the two renamed pieces of the core. The manifest keeps its checksums under the new paths, so the update
# that follows refreshes untouched files as usual. The project's own files get the new paths in their text.
migrate_project() { # <dry>
  local f n=0 dry=$1 was=none gi=0
  local -a own=()
  [ -f .claude/toolkit.txt ] && [ ! -f "$manifest" ] || return 0
  [ -e .atlas ] && die bad-argument "both .ai/ and .atlas/ exist here: move or remove .atlas/ by hand, then try again"
  # The mode as it is today, read before the move: solo when .ai/ is excluded.
  if in_git; then if git check-ignore -q .ai/overview/root-overview.md 2>/dev/null; then was=solo; else was=team; fi; fi
  # The project's own files (never refreshed, so not in the manifest) that name the old paths, found before the move.
  if [ -d .ai ]; then
    awk '$1 == "file:" { print $4 }' .claude/toolkit.txt > "$tmp/managed"
    find .ai -type f -name '*.md' > "$tmp/own"
    while IFS= read -r f; do own+=("$f"); done < <(grep -vxF -f "$tmp/managed" "$tmp/own")
  fi
  for f in CLAUDE.md AGENTS.md GEMINI.md .claude/CLAUDE.md; do [ -f "$f" ] && own+=("$f"); done
  : > "$tmp/hit"
  [ ${#own[@]} -gt 0 ] && grep -lE '\.ai(\.local)?/|verify-ai|bootstrap-ai|/(install|update|migrate)-ai|toolkit\.(sh|txt)' "${own[@]}" > "$tmp/hit" 2>/dev/null
  [ -f .gitignore ] && grep -qE '(^|/)\.ai(\.local)?(/|$)|of \.ai/' .gitignore && gi=1
  if [ "$dry" = 1 ]; then
    act moved .atlas/ " (would be: .ai/ renamed, .claude/toolkit.txt becoming $manifest, verify-ai.sh and bootstrap-ai renamed; nothing changed)"
    while IFS= read -r f; do act renamed "${f/#.ai\//.atlas/}" ": its paths and commands would say .atlas/ and /atlas"; done < "$tmp/hit"
    [ "$gi" = 1 ] && act gitignore .gitignore ": its .ai/ lines would name .atlas/" renamed-ai-lines
    return 0
  fi
  [ -d .ai ] && mv .ai .atlas
  [ -d .ai.local ] && [ ! -e .atlas.local ] && mv .ai.local .atlas.local
  [ -d .atlas/docs/toolkit-incoming ] && mv .atlas/docs/toolkit-incoming .atlas/docs/atlas-incoming
  [ -f .claude/scripts/verify-ai.sh ] && mv .claude/scripts/verify-ai.sh .claude/scripts/verify-atlas.sh
  [ -d .claude/skills/bootstrap-ai ] && [ ! -e .claude/skills/atlas-bootstrap ] && mv .claude/skills/bootstrap-ai .claude/skills/atlas-bootstrap
  sed -E -e 's#^(file: [^ ]+ [^ ]+ )\.ai/#\1.atlas/#' \
    -e 's#^(file: [^ ]+ [^ ]+ )\.claude/scripts/verify-ai\.sh$#\1.claude/scripts/verify-atlas.sh#' \
    -e 's#^(file: [^ ]+ [^ ]+ )\.claude/skills/bootstrap-ai/#\1.claude/skills/atlas-bootstrap/#' \
    -e 's#^\# The agent toolkit#\# Atlas#' -e 's#toolkit\.sh#atlas.sh#g' .claude/toolkit.txt > "$manifest"
  rm -f .claude/toolkit.txt
  act moved .atlas/ " (was .ai/; .claude/toolkit.txt is now $manifest)"
  # The exclude block names .atlas/ and the new manifest at once, so a solo project's folder never shows.
  [ "$was" = none ] || write_exclude "$was"
  while IFS= read -r f; do
    f=${f/#.ai\//.atlas/}
    sed -E -e 's#(^|[^A-Za-z0-9_.-])\.ai\.local/#\1.atlas.local/#g' -e 's#(^|[^A-Za-z0-9_.-])\.ai/#\1.atlas/#g' \
      -e 's#verify-ai\.sh#verify-atlas.sh#g' -e 's#bootstrap-ai#atlas-bootstrap#g' \
      -e 's#/install-ai\b#/atlas install#g' -e 's#/update-ai\b#/atlas update#g' -e 's#/migrate-ai\b#/atlas migrate#g' \
      -e 's#toolkit\.sh#atlas.sh#g' -e 's#toolkit\.txt#atlas.txt#g' "$f" > "$tmp/rw" && cp "$tmp/rw" "$f"
    act renamed "$f" ": its paths and commands now say .atlas/ and /atlas"; n=$((n + 1))
  done < "$tmp/hit"
  if [ "$gi" = 1 ]; then
    sed -E -e 's#^(/?)\.ai\.local(/?)$#\1.atlas.local\2#' -e 's#^(/?)\.ai(/|$)#\1.atlas\2#' -e 's#of \.ai/#of .atlas/#' .gitignore > "$tmp/gi" && cp "$tmp/gi" .gitignore
    act gitignore .gitignore ": its .ai/ lines now name .atlas/ (unstaged, for the owner's commit)" renamed-ai-lines
  fi
  in_git && [ -n "$(git ls-files -- .ai | head -n 1)" ] && warn moved-tracked ".ai/ was committed: it shows as deleted and .atlas/ as new until the owner stages both (git add -A .ai .atlas), which records the move."
  return 0
}

cmd_move() {
  local dry=0
  while [ $# -gt 0 ]; do
    case "$1" in --dry-run) dry=1; shift ;; *) die bad-argument "move: unknown argument $1" ;; esac
  done
  if [ -f .claude/toolkit.txt ] && [ ! -f "$manifest" ]; then migrate_project "$dry"
  elif [ -f "$manifest" ]; then [ "$tsv" = 1 ] || echo "atlas: already on .atlas/; nothing to move"
  else die not-installed "no .claude/toolkit.txt here: nothing to move"; fi
}

cmd_packs() {
  local p n u g w tsv=0 inst usr
  [ "${1:-}" = --tsv ] && tsv=1
  all_packs; all_user_packs
  if [ "$tsv" = 1 ]; then
    # For tools such as Agent Atlas: level, name, installed (here, or at user level), needs, needs-user, description.
    file_key "$manifest" packs; inst=$REPLY
    user_packs; usr=$REPLY
    for p in $ALL_PACKS; do
      if has "$inst" "$p"; then g=yes; else g=no; fi
      pack_field "$p" needs; n=$REPLY
      pack_field "$p" needs-user; u=$REPLY
      pack_field "$p" description
      printf 'project\t%s\t%s\t%s\t%s\t%s\n' "$p" "$g" "$n" "$u" "$REPLY"
    done
    printf 'user\tuser-core\tyes\t\t\tThe Manager, handoff, the hooks, and the install skills. Always installed.\n'
    for p in $ALL_USER_PACKS; do
      if has "$usr" "$p"; then g=yes; else g=no; fi
      upack_field "$p" description
      printf 'user\t%s\t%s\t\t\t%s\n' "$p" "$g" "$REPLY"
    done
    return
  fi
  echo "Project packs:"
  for p in $ALL_PACKS; do
    pack_field "$p" needs; n=$REPLY
    pack_field "$p" needs-user; u=$REPLY
    pack_field "$p" gives; g=$REPLY
    pack_field "$p" when; w=$REPLY
    pack_field "$p" description
    printf '  %-10s %s\n' "$p" "$REPLY"
    [ -n "$g" ] && printf '  %-10s gives: %s\n' "" "$g"
    [ -n "$w" ] && printf '  %-10s take it when %s\n' "" "$w"
    printf '  %-10s needs: %s; at user level: %s\n' "" "${n:--}" "${u:--}"
  done
  echo "User packs (atlas.sh user --add; a project pack that needs one adds it):"
  for p in $ALL_USER_PACKS; do upack_field "$p" description; printf '  %-10s %s\n' "$p" "$REPLY"; done
}

# The list of files one find run gives, each with the root it was found under and the path it lands at.
# find prints its arguments' trees in order, so the roots are matched in order too.
found_list() { # <file of find output>; roots in LR_ROOT (prefix to strip), LR_TO (prefix to add), LR_MIN (1: deeper than the root's files only)
  local f i=0 last=$((${#LR_ROOT[@]} - 1)) rest rel
  while read -r f; do
    while [ $i -lt $last ] && [[ "$f" != "${LR_ROOT[$i]}"/* ]]; do i=$((i + 1)); done
    rest=${f#"${LR_ROOT[$i]}"/}
    [ "${LR_MIN[$i]}" = 1 ] && [[ "$rest" != */* ]] && continue
    rel="${LR_TO[$i]}$rest"
    case "$rel" in
      skills/manager/preferences.md|skills/manager/standards/*) [ "${LR_KIND[$i]}" = core ] && { printf '%s\t%s\tpersonal\n' "$f" "$rel"; continue; } ;;
    esac
    printf '%s\t%s\t\n' "$f" "$rel"
  done < "$1"
}

user_list() { # <user packs>
  local d p n PD rel
  local -a args=()
  LR_ROOT=() LR_TO=() LR_MIN=() LR_KIND=()
  # The user core: its skills and hooks folders.
  for d in skills hooks; do args+=("$tk/user/$d"); LR_ROOT+=("$tk/user/$d"); LR_TO+=("$d/"); LR_MIN+=(0); LR_KIND+=(core); done
  # A user pack mirrors ~/.claude/; files at its root (pack.txt and the like) are its metadata.
  for p in $1; do
    d=$tk/user-packs/$p; args+=("$d"); LR_ROOT+=("$d"); LR_TO+=(""); LR_MIN+=(1); LR_KIND+=(pack)
  done
  find "${args[@]}" -type f > "$tmp/found"
  found_list "$tmp/found"
}

# Records merged user-level files as current, like resolve does in a project. Paths are relative to ~/.claude.
user_resolve() {
  local rel src t line man="$user_dir/atlas.txt" inc="$user_dir/atlas-incoming"
  [ -f "$man" ] || die not-installed "no $man: run 'atlas.sh user' first"
  [ $# -gt 0 ] || die no-paths "user --resolve: name the merged paths, relative to $user_dir"
  user_packs
  user_list "$REPLY" > "$tmp/list"
  for rel in "$@"; do
    [ -f "$user_dir/$rel" ] || die no-file "no file $user_dir/$rel"
    src=$(awk -F'\t' -v p="$rel" '$2 == p { print $1; exit }' "$tmp/list")
    [ -n "$src" ] || die not-toolkit-file "$rel is not a file of the user core or the installed user packs"
    sum "$src"; t=$REPLY
    sum "$user_dir/$rel"
    if [ "$REPLY" = "$t" ]; then line="file: $t $t $rel"; else line="file: local $t $rel"; fi
    awk -v p="$rel" '!($1 == "file:" && $4 == p)' "$man" > "$tmp/m"
    { cat "$tmp/m"; echo "$line"; } > "$man"
    rm -f "$inc/$rel"; rmdir -p "$(dirname "$inc/$rel")" 2>/dev/null
    act resolved "$rel"
  done
}

cmd_user() {
  local dry=0 h unreg="" add="" remove="" packs p out="" settings=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --add) add=$2; shift 2 ;;
      --remove) remove=$2; shift 2 ;;
      --dry-run) dry=1; shift ;;
      --resolve) shift; user_resolve "$@"; return ;;
      *) die bad-argument "user: unknown argument $1" ;;
    esac
  done
  migrate_user "$dry" || return 0
  for p in $add $remove; do [ -f "$tk/user-packs/$p/pack.txt" ] || die unknown-pack "no user pack named '$p' (run: atlas.sh packs)"; done
  user_packs
  for p in $REPLY $add; do has "$remove" "$p" || has "$out" "$p" || out="$out $p"; done
  packs=${out# }
  user_list "$packs" > "$tmp/list"
  sync "$tmp/list" "$user_dir" "$user_dir/atlas.txt" "$user_dir/atlas-incoming" "" "$dry"
  [ "$dry" = 1 ] || write_manifest "$user_dir/atlas.txt" "$packs" "Atlas's user core in this folder."
  summary "$user_dir/atlas-incoming"
  for p in $remove; do
    warn user-pack-removed "removed the $p user pack; files it wrote while running stay. Projects whose packs need it get it back at their next update."
  done
  [ -f "$user_dir/settings.json" ] && { IFS= read -r -d '' settings < "$user_dir/settings.json"; } 2>/dev/null
  for h in require-agent-model git-policy require-playwright session-handoff; do
    [[ "$settings" == *"$h.sh"* ]] || unreg="$unreg $h.sh"
  done
  [[ "$settings" == *require-readonly-git.sh* ]] && warn hook-replaced "$user_dir/settings.json still registers require-readonly-git.sh, replaced by git-policy.sh: remove that entry."
  [ -z "$unreg" ] || warn hooks-unregistered "$user_dir/settings.json does not register:$unreg. Merge the hooks block of $tk/user/settings-snippet.json into it."
  [ "$tsv" = 1 ] && [ "$dry" = 0 ] && printf 'packs\t%s\n' "$packs"
  return 0
}

project_list() { # <packs>
  local p PD
  local -a args=()
  LR_ROOT=() LR_TO=() LR_MIN=() LR_KIND=()
  # Only what sits under .atlas/ and .claude/ lands in a project: a pack's root holds its metadata.
  for p in $1; do
    pack_dir_of "$p"
    args+=("$PD/.atlas" "$PD/.claude")
    LR_ROOT+=("$PD"); LR_TO+=(""); LR_MIN+=(0); LR_KIND+=(project)
  done
  [ ${#args[@]} -gt 0 ] || return 0
  find "${args[@]}" -type f > "$tmp/found" 2>/dev/null
  found_list "$tmp/found"
}

apply() { # <packs> <mode> <dry>
  load_keeps
  project_list "$1" > "$tmp/list"
  sync "$tmp/list" . "$manifest" "$incoming" "$1" "$3"
  [ "$3" = 1 ] && { summary "$incoming"; return; }
  write_manifest "$manifest" "$1" "The Atlas in this project."
  write_exclude "$2"
  [ "$2" = team ] && write_gitignore
  summary "$incoming"
  if [ "$tsv" = 1 ]; then printf 'mode\t%s\nworking\t%s\ngit\t%s\npacks\t%s\n' "$2" "$working" "$gitrule" "$1"
  elif [ "$working" = shared ]; then echo "atlas: mode $2, working folders shared, git $gitrule, packs: $1"
  else echo "atlas: mode $2, git $gitrule, packs: $1"; fi
}
# --working: private or shared, and shared only in team mode.
check_working() { # <value> <mode>
  case "$1" in private|shared) ;; *) die bad-argument "--working is private or shared" ;; esac
  [ "$1" = shared ] && [ "$2" != team ] && die working-needs-team "shared working folders need team mode (--mode team)"
  return 0
}
check_git() { # <value>
  case "$1" in read-only|branch|free) ;; *) die bad-git "--git is read-only, branch, or free" ;; esac
}
# The manifest's "git:" line into gitrule; read-only when there is none (projects installed before 2.8.0).
git_recorded() { file_key "$manifest" git; case "$REPLY" in branch|free) gitrule=$REPLY ;; *) gitrule=read-only ;; esac; }
# A team clone whose working folders are already committed, or whose .gitignore keeps out only the private paths.
shares_working() {
  git ls-files -- .atlas/docs .atlas/mockups .atlas/roadmap/roadmap.md > "$tmp/lsw"
  [ -s "$tmp/lsw" ] && return 0
  local line
  [ -f .gitignore ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do [ "$line" = "$shared_header" ] && return 0; done < .gitignore
  return 1
}

cmd_install() {
  local mode="" packs="" dry=0 migrating=0 want="" gitwant=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --mode) mode=$2; shift 2 ;;
      --git) gitwant=$2; shift 2 ;;
      --working) want=$2; shift 2 ;;
      --packs) packs=$2; shift 2 ;;
      --dry-run) dry=1; shift ;;
      --migrating) migrating=1; shift ;; # set by atlas migrate, which installs beside the old layout and folds it in
      *) die bad-argument "install: unknown argument $1" ;;
    esac
  done
  [ -f "$manifest" ] && die manifest-exists "Atlas is already installed here ($manifest): use update"
  [ -f .claude/toolkit.txt ] && die manifest-exists "this project has the 2.x toolkit (.claude/toolkit.txt): use update, which moves it to .atlas/"
  [ "$migrating" = 0 ] && [ -f .claude/META-PROMPT.md ] && die old-layout "this project is on the old layout (.claude/META-PROMPT.md): /atlas migrate moves it first"
  [ -f .ai/master-prompt.md ] && die pre-split-layout "this project is on the pre-split layout (.ai/master-prompt.md): /atlas update moves it first"
  # A clone of a team project carries .atlas/ already: join it, whatever was asked.
  if in_git && { git ls-files -- .atlas/overview > "$tmp/ls"; [ -s "$tmp/ls" ]; }; then
    [ "$mode" = solo ] && warn joining-team ".atlas/ is tracked here, so this is a team project: joining it in team mode."
    mode=team
    # The team's choice for the working folders comes with the clone, unless the owner names one.
    if [ -z "$want" ] && shares_working; then
      want=shared
      warn joining-shared "this team commits its working folders: joining with them shared."
    fi
  fi
  [ -n "$mode" ] || mode=solo
  case "$mode" in solo|team) ;; *) die bad-mode "--mode is solo or team" ;; esac
  [ "$mode" = team ] && ! in_git && die no-git "team mode needs a git repository"
  working=${want:-private}
  check_working "$working" "$mode"
  gitrule=${gitwant:-read-only}
  check_git "$gitrule"
  resolve_packs "$packs"; packs=$RESOLVED
  check_user_needs "$packs" "$dry"
  apply "$packs" "$mode" "$dry"
}

installed_packs() { file_key "$manifest" packs; }
# The manifest's "working:" line into working: shared, or private when there is none.
working_recorded() { file_key "$manifest" working; if [ "$REPLY" = shared ]; then working=shared; else working=private; fi; }

cmd_update() {
  local add="" remove="" dry=0 packs p out="" f PD want="" gitwant=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --add) add=$2; shift 2 ;;
      --git) gitwant=$2; shift 2 ;;
      --working) want=$2; shift 2 ;;
      --remove) remove=$2; shift 2 ;;
      --dry-run) dry=1; shift ;;
      *) die bad-argument "update: unknown argument $1" ;;
    esac
  done
  migrate_project "$dry"
  [ -f "$manifest" ] || [ "$dry" = 1 -a -f .claude/toolkit.txt ] || die not-installed "no $manifest here: install first (a project on the pre-split layout goes through /atlas update)"
  [ "$dry" = 1 ] && [ ! -f "$manifest" ] && { warn needs-migration "this project is on the 2.x names (.ai/, .claude/toolkit.txt): the lines above are the move a real update would make first, and nothing has changed. To see the refresh too, run 'atlas.sh move', then 'atlas.sh update --dry-run'."; return 0; }
  has "$remove" core && die core-required "the core cannot be removed"
  installed_packs
  resolve_packs "$REPLY $add"; packs=$RESOLVED
  for p in $packs; do has "$remove" "$p" || out="$out $p"; done
  resolve_packs "$out"; packs=$RESOLVED
  for p in $remove; do has "$packs" "$p" && die needed-by "cannot remove $p: another installed pack needs it"; done
  # The working folders stay as the manifest records them unless --working changes them.
  working_recorded
  working=${want:-$working}
  # So does the git choice unless --git changes it.
  git_recorded
  gitrule=${gitwant:-$gitrule}
  check_git "$gitrule"
  mode_now
  check_working "$working" "$MODE"
  check_user_needs "$packs" "$dry"
  apply "$packs" "$MODE" "$dry"
  # What a removed pack seeded in .atlas/ is the project's content now: it stays.
  for p in $remove; do
    pack_dir_of "$p"
    if [ ! -d "$PD" ]; then
      # Not a pack here: bash's own cd error goes to stderr, as it always did.
      (cd "$PD")
      continue
    fi
    find "$PD/.atlas" -type f > "$tmp/seeded" 2>/dev/null
    while read -r f; do
      f=${f#"$PD"/}
      if is_template "$f" && [ -e "$f" ]; then act left "$f" " (seeded by $p, now the project's: delete it by hand if unused)"; fi
    done < "$tmp/seeded"
  done
  # The loop's last test is not the run's result: a removed pack whose last .atlas/ file is a standard would end it on 1.
  return 0
}

cmd_resolve() {
  [ -f .claude/toolkit.txt ] && [ ! -f "$manifest" ] && die needs-move "this project is on the 2.x names (.ai/, .claude/toolkit.txt): run 'atlas.sh move --dry-run', then 'atlas.sh move', first"
  local rel src packs line p t PD
  [ -f "$manifest" ] || die not-installed "no $manifest here"
  installed_packs; packs=$REPLY
  load_keeps
  working_recorded
  git_recorded
  for rel in "$@"; do
    [ -f "$rel" ] || die no-file "no file $rel"
    src=""
    for p in $packs; do pack_dir_of "$p"; [ -f "$PD/$rel" ] && src="$PD/$rel"; done
    [ -n "$src" ] || die not-toolkit-file "$rel is not a file of the installed packs"
    find_varies "$src"
    render "$src" "$rel" "$packs" "$tmp/r"
    # A merged file holds local content: "local" never matches a checksum, so the next Atlas change to it
    # comes back as a merge instead of overwriting the merge.
    sum "$tmp/r"; t=$REPLY
    sum "$rel"
    if [ "$REPLY" = "$t" ]; then line="file: $t $t $rel"; else line="file: local $t $rel"; fi
    awk -v p="$rel" '!($1 == "file:" && $4 == p)' "$manifest" > "$tmp/m"
    { cat "$tmp/m"; echo "$line"; } > "$manifest"
    rm -f "$incoming/$rel"; rmdir -p "$(dirname "$incoming/$rel")" 2>/dev/null
    act resolved "$rel"
  done
  # A merged file the project had before is Atlas's now: it joins the exclusions.
  mode_now
  write_exclude "$MODE"
}

cmd_mode() {
  [ -f .claude/toolkit.txt ] && [ ! -f "$manifest" ] && die needs-move "this project is on the 2.x names (.ai/, .claude/toolkit.txt): run 'atlas.sh move --dry-run', then 'atlas.sh move', first"
  local to=${1:-} from f
  case "$to" in solo|team) ;; *) die bad-mode "mode: solo or team" ;; esac
  [ $# -le 1 ] || die bad-argument "mode takes one argument, solo or team (it has no --dry-run): ${*:2}"
  in_git || die no-git "not a git repository"
  [ -f "$manifest" ] || die not-installed "no $manifest here: install first"
  mode_now; from=$MODE
  working_recorded
  [ "$to" = solo ] && [ "$working" = shared ] && die working-needs-team "this project shares its working folders, which needs team mode: run 'atlas.sh update --working private' first"
  if [ "$from" = "$to" ]; then
    if [ "$tsv" = 1 ]; then printf 'mode\t%s\n' "$to"; else echo "atlas: already in $to mode"; fi
    return 0
  fi
  write_exclude "$to"
  if [ "$to" = team ]; then
    if grep -qxE '/?\.atlas/?' .gitignore 2>/dev/null; then
      grep -vxE '/?\.atlas/?' .gitignore > "$tmp/gi"; cp "$tmp/gi" .gitignore
      act gitignore .gitignore ": removed the line that ignored all of .atlas/" removed-ai-line
    fi
    write_gitignore
    if [ "$tsv" = 1 ]; then
      # Every file that becomes trackable, then each line worth a look before the first commit.
      git ls-files --others --exclude-standard -- .atlas | while read -r f; do printf 'trackable\t%s\n' "$f"; done
    else
      echo
      echo "These files become trackable. Read them before the first commit:"
      git ls-files --others --exclude-standard -- .atlas | sed 's/^/  /'
      echo
      echo "Lines to look at (Atlas's own words, personal paths, addresses):"
    fi
    git ls-files --others --exclude-standard -- .atlas | while read -r f; do
      case "$f" in .atlas/standards/*|.atlas/README.md) pat='C:/Users|/home/|~/\.claude|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}' ;;
        *) pat='\b(Manager|Overseer|breakroom|dispatching|toolkit)\b|C:/Users|/home/|~/\.claude|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}' ;; esac
      if [ "$tsv" = 1 ]; then
        grep -nE "$pat" "$f" 2>/dev/null | cut -d: -f1 | while read -r n; do printf 'flag\t%s\t%s\n' "$f" "$n"; done
      else
        grep -nE "$pat" "$f" 2>/dev/null | sed "s|^|  $f:|" | cut -c1-200
      fi
    done
  else
    [ "$tsv" = 1 ] || echo "atlas: .atlas/ is now ignored here."
    if [ -n "$(git ls-files -- .atlas | head -n 1)" ]; then
      if [ "$tsv" = 1 ]; then
        printf 'untrack\t%s\n' "git rm -r --cached .atlas"
      else
        echo "Files already committed stay tracked until the owner runs the line below, which removes .atlas/ from the"
        echo "repository for everyone at their next pull:"
        echo "  git rm -r --cached .atlas"
        echo "The .atlas/ lines in .gitignore can stay; teammates may still use them."
      fi
    fi
  fi
  if [ "$tsv" = 1 ]; then printf 'mode\t%s\n' "$to"; else echo "atlas: mode $to"; fi
}

cmd_status() {
  local iv state pv packs a b _
  file_key "$user_dir/atlas.txt" version; iv=$REPLY
  [ -n "$iv" ] || { file_key "$user_dir/toolkit.txt" version; iv=$REPLY; }
  if [ "${1:-}" = --tsv ]; then
    # For tools such as Agent Atlas: one "key<TAB>value" per line, then one "file<TAB>action<TAB>path" per
    # file an update would touch (add, update, kept, merge, remove, left, team).
    user_packs
    printf 'toolkit\t%s\ntoolkit-path\t%s\nuser-core\t%s\nuser-packs\t%s\n' "$version" "$tk" "${iv:-none}" "$REPLY"
    if [ -f "$manifest" ]; then state=toolkit
    elif [ -f .claude/toolkit.txt ]; then state=v2
    elif [ -f .ai/master-prompt.md ]; then state=pre-split
    elif [ -d .atlas ] || [ -d .ai ]; then state=unmanaged
    else state=none; fi
    printf 'project\t%s\n' "$state"
    [ "$state" = toolkit ] || return 0
    file_key "$manifest" version; pv=$REPLY
    installed_packs; packs=$REPLY
    mode_now
    working_recorded
    git_recorded
    printf 'project-version\t%s\nmode\t%s\nworking\t%s\ngit\t%s\npacks\t%s\n' "$pv" "$MODE" "$working" "$gitrule" "$packs"
    load_keeps
    project_list "$packs" > "$tmp/list"
    sync "$tmp/list" . "$manifest" "$incoming" "$packs" 1 > "$tmp/status"
    while read -r a b _; do printf 'file\t%s\t%s\n' "$a" "$b"; done < "$tmp/status"
    return 0
  fi
  echo "atlas $version at $tk"
  echo "user core: ${iv:-not installed} in $user_dir"
  if [ -f "$manifest" ]; then
    mode_now
    file_key "$manifest" version; pv=$REPLY
    installed_packs; packs=$REPLY
    working_recorded
    git_recorded
    all_packs
    if [ "$working" = shared ]; then echo "project: $pv, mode $MODE, working folders shared, git $gitrule, packs: $packs"
    else echo "project: $pv, mode $MODE, git $gitrule, packs: $packs"; fi
    echo "available: ${ALL_PACKS//$'\n'/ } "
    echo
    echo "An update would do:"
    load_keeps
    project_list "$packs" > "$tmp/list"
    sync "$tmp/list" . "$manifest" "$incoming" "$packs" 1
    summary "$incoming"
  elif [ -f .claude/toolkit.txt ]; then
    echo "project: on the 2.x names (.ai/, .claude/toolkit.txt): atlas.sh update moves it to .atlas/, then refreshes it"
  elif [ -f .ai/master-prompt.md ]; then
    echo "project: the pre-split layout (.ai/master-prompt.md): run /atlas update"
  elif [ -d .atlas ] || [ -d .ai ]; then
    echo "project: .atlas/ or .ai/ without $manifest: installed by hand or before atlas.sh; /atlas update adopts it"
  else
    echo "project: no Atlas here"
  fi
}

cmd=${1:-}; [ $# -gt 0 ] && shift
# --tsv anywhere in the arguments of a change command: taken out here, so each command parses as before.
case "$cmd" in
  user|install|update|resolve|mode|move)
    args=()
    for a in "$@"; do if [ "$a" = --tsv ]; then tsv=1; else args+=("$a"); fi; done
    set -- ${args[@]+"${args[@]}"} ;;
esac
[ -n "$version" ] || die no-version "no VERSION file in $tk"
# Every command but packs writes or compares in a scratch folder.
[ "$cmd" = packs ] || make_tmp
case "$cmd" in
  user) cmd_user "$@" ;;
  packs) cmd_packs "$@" ;;
  install) cmd_install "$@" ;;
  update) cmd_update "$@" ;;
  resolve) cmd_resolve "$@" ;;
  mode) cmd_mode "$@" ;;
  move) cmd_move "$@" ;;
  status) cmd_status "$@" ;;
  *) sed -n '12,51p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
