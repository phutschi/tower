#!/usr/bin/env bash
# The strip under the demo's panes: one line that says, in plain words, what
# is happening. It is the recording's caption, not a pane of a real run.
set -u
. "$DEMO_ROOT/demo/clock.sh"
printf '\033[?25l' # no cursor in the strip
step() {
  local n=$1 dots="" i
  for i in 1 2 3 4 5 6; do
    if [ "$i" -le "$n" ]; then dots+="${CYAN}●${R} "; else dots+="${DIM}○${R} "; fi
  done
  printf '\r\033[2K %s  %b' "$dots" "${BOLD}$2${R}"
}
step 1 "You hand over a written plan."
at 5.5;  step 2 "Three coding agents build it at the same time, each on its own copy of the code."
at 10.4; step 3 "One agent is stuck. It stops and asks you."
at 13.2; step 4 "Every task is reviewed. Finished parts are merged, and a free agent takes open tasks."
at 19.8; step 5 "Two fresh agents check the whole result. You decide what to fix."
at 27.8; step 6 "A pull request waits for you to read. The board on the right has the whole record."
sleep 600 # keep the strip on screen
