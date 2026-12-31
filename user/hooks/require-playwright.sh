#!/usr/bin/env bash
# PreToolUse hook on the shell tools: refuses a command that starts Microsoft Edge or Chrome directly, or that
# opens a page in the default browser (which may be Edge).
# Browser checks go through Playwright and its own Chromium. Edge carries the owner's Microsoft account: an
# agent that accepts its sign-in prompt and fails the password check can lock the owner out of their computer
# for a while. Registered in the owner's user settings; applies in every folder, with or without .atlas/.
#
# A command is split into its pieces (at ; & | and newlines). A piece that names Edge or a Chrome binary is
# refused, unless it only reads text: a search, a listing, or a file viewer naming the word is harmless. A piece
# that starts with an opener (start, explorer, Invoke-Item, Start-Process, xdg-open, open, ...) and names a web
# page (an .html or .svg file, an http, https or file URL) is refused too.
# Plain bash only, no other process: this runs before every shell command.

IFS= read -r -d '' input
shopt -s nocasematch

# The names that start a browser: Edge's executable, its install folder, its URI scheme, and Chrome binaries.
browser='msedge|microsoft-edge|microsoft[\/]+edge[\/]+application|chrome\.exe|google-chrome|chromium-browser|google[\/]+chrome[\/]+application'
# A page that an opener would hand to the default browser, and the openers themselves.
page='\.(html?|xhtml|mhtml?|svg)([^[:alnum:]]|$)|https?:|file:'
openers=' start explorer explorer.exe invoke-item ii start-process saps xdg-open open gio wslview rundll32 rundll32.exe '
[[ $input =~ $browser ]] || [[ $input =~ $page ]] || exit 0

re='"command"[[:space:]]*:[[:space:]]*"(([^"\]|\\.)*)"'
[[ $input =~ $re ]] || exit 0
cmd=${BASH_REMATCH[1]}

# The first words of a piece that only read text.
readers=' grep egrep fgrep rg ag findstr select-string sls cat type head tail less more bat sed awk wc ls dir find fd get-childitem gci get-content gc diff cmp git echo printf '

# One piece per line: JSON newlines and the shell's separators all split.
nl=$'\n'
cmd=${cmd//\\n/$nl}; cmd=${cmd//&&/$nl}; cmd=${cmd//||/$nl}
cmd=${cmd//;/$nl}; cmd=${cmd//|/$nl}; cmd=${cmd//&/$nl}

first_word() { # the first word of $1, past spaces, quotes, opening brackets, and a leading "$(" or backtick
  word=$1
  while [[ $word =~ ^[[:space:]\"\\\(\`\$\'] ]]; do word=${word:1}; done
  word=${word%%[[:space:]\"\\\)\']*}
  word=${word##*/}
  word=${word,,}
}

while IFS= read -r piece; do
  if ! [[ $piece =~ $browser ]]; then
    [[ $piece =~ $page ]] || continue
    first_word "$piece"
    # cmd hands a page over only through its own start.
    if [[ $word == cmd || $word == cmd.exe ]]; then [[ $piece =~ [[:space:]]start[[:space:]] ]] && word=start; fi
    case "$openers" in *" $word "*) ;; *) continue ;; esac
    echo "Refused: this opens a page in the default browser, which may be the installed Edge (its sign-in prompt can lock the owner out of their computer). Look at pages through Playwright and its own Chromium: .claude/skills/mockup/scripts/render.sh for mockups, the marketing capture scripts, or python -m playwright. A page meant for the owner is theirs to open: give them the path." >&2
    exit 2
  fi
  first_word "$piece"
  # echo and printf only print, unless the piece runs what they print ($( ) or backticks inside).
  case "$readers" in *" $word "*) [[ $piece == *'$('* || $piece == *'`'* ]] && [[ $word == echo || $word == printf ]] || continue ;; esac
  echo "Refused: this starts Microsoft Edge or a Chrome binary directly. Browser checks use Playwright with its own Chromium, never the installed Edge (its sign-in prompt can lock the owner out of their computer). For mockups run .claude/skills/mockup/scripts/render.sh; for screenshots and recordings the marketing capture scripts; for tests the project's Playwright setup or python -m playwright. If Playwright is missing, ask the owner to install it: python -m pip install playwright, then python -m playwright install chromium." >&2
  exit 2
done <<< "$cmd"

exit 0
