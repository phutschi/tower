#!/usr/bin/env bash
# The demo's layout, built from inside the first pane of the isolated herdr
# (demo/record.sh): the orchestrator over lanes A, B and C on the left, the
# tower console on the right, the steps strip under both. Refuses to touch a
# herdr that is not the demo's own.
set -euo pipefail
: "${DEMO_DIR:?run demo/record.sh}" "${DEMO_ROOT:?run demo/record.sh}"
case "${HERDR_SOCKET_PATH:-}" in
  "$DEMO_DIR"/*) ;;
  *) echo "demo: not the demo's herdr; stopping" >&2; exit 1 ;;
esac
workspaces=$(herdr workspace list | python3 -c 'import json,sys; print(len(json.load(sys.stdin)["result"]["workspaces"]))')
[ "$workspaces" = 1 ] || { echo "demo: this herdr has other workspaces; stopping" >&2; exit 1; }

D="$DEMO_ROOT/demo"
# The clock the lanes, the orchestrator, the steps strip and the feed share.
export DEMO_T0; DEMO_T0=$(python3 -c 'import time; print(time.time())')
pane_id() { python3 -c 'import json,sys; print(json.load(sys.stdin)["result"]["pane"]["pane_id"])'; }
split() { herdr pane split "$@" --no-focus | pane_id; }
herdr workspace rename "$HERDR_WORKSPACE_ID" acme >/dev/null
steps=$(split --current --direction down --ratio 0.93)
console=$(split --current --direction right --ratio 0.36)
lane_a=$(split --current --direction down --ratio 0.37)
lane_b=$(split --pane "$lane_a" --direction down --ratio 0.34)
lane_c=$(split --pane "$lane_b" --direction down --ratio 0.5)
herdr pane rename "$HERDR_PANE_ID" orchestrator >/dev/null
herdr pane rename "$lane_a" lane A · Claude Code >/dev/null
herdr pane rename "$lane_b" lane B · Codex >/dev/null
herdr pane rename "$lane_c" lane C · Cursor >/dev/null
herdr pane rename "$console" tower >/dev/null
herdr pane rename "$steps" what happens >/dev/null
herdr pane run "$steps" "clear; DEMO_T0=$DEMO_T0 '$D/steps.sh'" >/dev/null
herdr pane run "$console" "clear; node '$DEMO_ROOT/dist/cli.js' --stale 30" >/dev/null
herdr pane run "$lane_a" "clear; DEMO_T0=$DEMO_T0 '$D/lane.sh' A" >/dev/null
herdr pane run "$lane_b" "clear; DEMO_T0=$DEMO_T0 '$D/lane.sh' B" >/dev/null
herdr pane run "$lane_c" "clear; DEMO_T0=$DEMO_T0 '$D/lane.sh' C" >/dev/null
"$D/feed.sh" >/dev/null 2>&1 &
clear
exec "$D/orchestrator.sh"
