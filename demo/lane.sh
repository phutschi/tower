#!/usr/bin/env bash
# A lane's pane in the demo: canned output in the rhythm of a coding agent.
# The three lanes are of three kinds, as a mixed run can be.
set -u
. "$DEMO_ROOT/demo/clock.sh"
task() { say "${BOLD}${1}⏺ $2${R}"; }
case "$1" in
  A)
    c=$CYAN
    say "${DIM}opus · tasks 1-3 · your checkout${R}"
    at 5.6;  task "$c" "1 The widget model"
    at 6.4;  say "  writing core/widget.ts"
    at 7.6;  say "  $OK tests · 8 passed"
    at 8.4;  say "  $OK spec review  $OK quality review"
    at 9.0;  say "  $OK committed"
    at 9.4;  task "$c" "2 The widget list"
    at 10.2; say "  writing web/list.tsx"
    at 11.6; say "  $OK tests · 14 passed"
    at 12.6; say "  $OK spec review  $OK quality review"
    at 13.2; say "  $OK committed"
    at 13.6; task "$c" "3 Rename a widget"
    at 14.6; say "  writing web/rename.tsx"
    at 16.0; say "  $OK tests · 17 passed"
    at 17.0; say "  $OK spec review  $OK quality review"
    at 17.6; say "  $OK committed" "  ${GREEN}ready to merge${R}"
    at 25.6; task "$c" "9 Fix: the search index"
    at 26.4; say "  $OK tests · 52 passed"
    at 26.9; say "  $OK committed"
    ;;
  B)
    c=$YELLOW
    say "${DIM}gpt-6-astra · tasks 4-6 · a worktree${R}"
    at 5.9;  task "$c" "4 The widget API"
    at 6.8;  say "  writing api/widgets.ts"
    at 8.2;  say "  $OK tests · 6 passed"
    at 8.9;  say "  $OK reviewed  $OK committed"
    at 9.3;  task "$c" "5 Widget search"
    at 10.0; say "  $NO tests · no test database"
    at 10.4; say "  ${BOLD}${RED}⚠ blocked: no test database${R}"
    at 13.2; task "$c" "5 Widget search, again"
    at 14.4; say "  $OK tests · 11 passed"
    at 15.4; say "  $OK reviewed  $OK committed"
    at 16.0; say "  ${DIM}task 6 went to lane C${R}" "  ${GREEN}ready to merge${R}"
    ;;
  C)
    c=$MAGENTA
    say "${DIM}grok-4.7 · tasks 7-8 · a worktree${R}"
    at 6.2;  task "$c" "7 Import from CSV"
    at 7.0;  say "  writing jobs/import.ts"
    at 8.6;  say "  $OK tests · 5 passed"
    at 9.6;  say "  $OK reviewed  $OK committed"
    at 10.0; task "$c" "8 Export to CSV"
    at 10.9; say "  writing jobs/export.ts"
    at 12.4; say "  $OK tests · 9 passed"
    at 13.4; say "  $OK reviewed  $OK committed"
    at 13.8; say "  ${GREEN}ready to merge${R}"
    at 15.0; task "$c" "6 The audit log"
    at 15.8; say "  writing api/audit.ts"
    at 17.4; say "  $OK tests · 12 passed"
    at 18.4; say "  $OK reviewed  $OK committed"
    at 18.8; say "  ${GREEN}ready to merge${R}"
    ;;
esac
sleep 600 # keep the pane's output on screen
