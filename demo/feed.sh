#!/usr/bin/env bash
# The demo run's record over time: what the lanes, the Reviewers and the
# orchestrator would report to tower in a real run, appended to TOWER_RUN.
set -u
. "$DEMO_ROOT/demo/clock.sh"
cd "$DEMO_DIR/acme" || exit 1
t() { node "$DEMO_ROOT/dist/cli.js" "$@" >/dev/null; }
# A task that lands gets a commit of its own, so the transcript shows one.
land() {
  git -c user.name=rex -c user.email=someone@example.com commit -q --allow-empty -m "$2"
  t task "$1" done committed "$2" --model "$3"
}
A=opus B=gpt-6-astra C=grok-4.7
at 5.6;  t task 1 in_progress implementing --model $A
at 5.9;  t task 4 in_progress implementing --model $B
at 6.2;  t task 7 in_progress implementing --model $C
at 7.6;  t task 1 reviewing spec-review --model sonnet
at 8.2;  t task 4 reviewing quality-review --model $B
at 8.4;  t task 1 reviewing quality-review --model $A
at 8.6;  t task 7 reviewing quality-review --model $C
at 8.9;  land 4 "feat: the widget API" $B
at 9.0;  land 1 "feat: the widget model" $A
at 9.3;  t task 5 in_progress implementing --model $B
at 9.4;  t task 2 in_progress implementing --model $A
at 9.6;  land 7 "feat: import from CSV" $C
at 10.0; t task 8 in_progress implementing --model $C
at 10.4; t block 5 "no test database"
at 11.6; t task 2 reviewing spec-review --model sonnet
at 12.4; t task 8 reviewing quality-review --model $C
at 12.6; t task 2 reviewing quality-review --model $A
at 12.9; t note "rex: the test database is up"
at 13.2; t task 5 in_progress fixing --model $B
         land 2 "feat: the widget list" $A
at 13.4; land 8 "feat: export to CSV" $C
at 13.6; t task 3 in_progress implementing --model $A
at 13.8; t note --lane C "ready to merge"
at 14.2; t note "merged lane C"
at 14.6; t assign C 7,8,6
at 15.0; t task 6 in_progress implementing --model $C
at 15.4; land 5 "feat: widget search" $B
at 16.0; t note --lane B "ready to merge"
         t task 3 reviewing spec-review --model sonnet
at 16.4; t note "merged lane B"
at 17.0; t task 3 reviewing quality-review --model $A
at 17.4; t task 6 reviewing quality-review --model $C
at 17.6; land 3 "feat: rename a widget" $A
         t note --lane A "ready to merge"
at 18.0; t note "merged lane A"
at 18.4; land 6 "feat: the audit log" $C
at 18.8; t note --lane C "ready to merge"
at 19.2; t note "merged lane C"
at 19.9; t add "Preflight: spec" --id R1-1 --lane R1
         t task R1-1 reviewing --model fable
         t add "Preflight: security" --id R2-1 --lane R2
         t task R2-1 reviewing --model fable
at 22.8; t task R1-1 done --model fable
at 23.2; t task R2-1 done --model fable
at 23.4; t note "preflight: 1 finding, search has no index"
at 25.4; t add "Fix: the search index" --id 9 --lane A
         t task 9 in_progress fixing --model $A
at 26.9; land 9 "fix: the search index" $A
at 27.2; t note "preflight green; pushed"
at 27.8; t close "draft PR opened"
