#!/usr/bin/env bash
# The orchestrator's pane in the demo: what the person types, and what
# /tower:orchestrate says as the run goes. Canned.
set -u
. "$DEMO_ROOT/demo/clock.sh"
o() { say "${BOLD}${BLUE}⏺${R} $1" "${@:2}"; }
at 2.6;  type_in "/tower:orchestrate plan.md"
at 4.5;  o "Widgets · 8 tasks · 3 lanes"
at 4.9;  say "  A 1-3 · B 4-6 · C 7-8"
at 5.3;  say "  lanes briefed · watching the board"
at 10.8; say ""; o "${RED}lane B is blocked:${R}" "  it has no test database"
at 11.4; type_in "it is up now, go on"
at 13.0; o "told lane B · it goes on"
at 14.2; say ""; o "lane C done · ${GREEN}merged${R}"
at 14.6; say "  C takes task 6 from lane B"
at 16.4; o "lane B done · ${GREEN}merged${R}"
at 18.0; o "lane A done · ${GREEN}merged${R}"
at 19.2; o "lane C done · ${GREEN}merged${R}"
at 19.8; say ""; o "preflight: two fresh Reviewers" "  check the whole branch"
at 23.4; o "${YELLOW}1 finding:${R} search has no index"
at 23.8; say "  fix it in lane A, then open the PR?"
at 24.2; type_in "yes"
at 25.4; o "fix sent to lane A"
at 27.2; o "fixed · preflight green · pushed"
at 27.8; o "${BOLD}${GREEN}draft PR opened${R} · acme#42"
sleep 600 # keep the pane's output on screen
