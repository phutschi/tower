# Sourced by the demo's scripts: `at <second>` waits until that many seconds
# (fractions allowed) after DEMO_T0, set once by stage.sh, so the lanes, the
# orchestrator, the steps strip and the feed of tower events stay in step.
at() {
  : "${DEMO_T0:?set by demo/stage.sh}"
  python3 -c 'import sys, time; time.sleep(max(0.0, float(sys.argv[1]) + float(sys.argv[2]) - time.time()))' "$DEMO_T0" "$1"
}
say() { printf '%b\n' "$@"; }
# A person typing: the prompt, then the text a key at a time.
type_in() {
  local text=$1 i
  printf '%b' "$PROMPT"
  sleep 0.5
  for ((i = 0; i < ${#text}; i++)); do
    printf '%s' "${text:i:1}"
    sleep 0.04
  done
  sleep 0.3
  printf '\n'
}

# The 16 terminal colours only, so the recording's theme decides the shades.
R=$'\033[0m' BOLD=$'\033[1m' DIM=$'\033[2m'
RED=$'\033[31m' GREEN=$'\033[32m' YELLOW=$'\033[33m' BLUE=$'\033[34m' MAGENTA=$'\033[35m' CYAN=$'\033[36m'
PROMPT="${BOLD}${MAGENTA}❯${R} "
OK="${GREEN}✓${R}" NO="${RED}✗${R}"
