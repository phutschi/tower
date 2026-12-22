## [0.6.0] — 2026-12-22

### Added

- `/tower:orchestrate` runs in Orca as well as herdr. Started from an Orca chat, it opens terminals through Orca's CLI (`ORCA_CLI_COMMAND`; install.sh looks for it there, else as `orca-ide`, else `orca`): lane A in your checkout, lanes B to D as child worktrees of the orchestrator's workspace, a `tower` tab with the console over a shell, the dev pane and each Reviewer in a tab of their own. herdr wins when both are present, and outside both it still points to `/tower:run`. The orchestrator sends every brief with the new `send-brief.sh`, which runs nothing from the pane map (a lane can write it). herdr runs are unchanged.
- Session roles for a Claude launcher: with `CLAUDE_ROUTER_ROLE` set or a `claude` that takes `--role`, `/tower:orchestrate` runs only in an orchestrator session, and every claude session it starts gets `--role` and `--topic`. Without the launcher a run is unchanged.
- `TRIAGE=auto` (default `ask`): preflight triages every finding itself, runs its rounds, pushes, opens the PR and files follow-ups with no reply; only a choice, a missing fact or a fix against a contract doc or an ADR escalates.
- `GUIDED_REVIEW=on` (default `off`): once a run's PR is open, the orchestrator sends one guided review of the branch to the Plannotator Inbox; a comment there becomes a fix for the lane that wrote the line.
- `NOTIFY`: a one-line command, run once at preflight's end with the PR link and the number of open decisions.
- A Reviewer marks a choice with a finding's `decision` options; triage writes `decided_by`, and the PR's findings tables show it.

### Changed

- An orchestrate run opens no checks pane: each lane runs the check gate itself, and an empty shell pane for the human takes its place. A `pane checks` line in `.orchestrate` is ignored, and `TEST_PKG` and `TEST_FILTER` are no longer read.
- An orchestrate run opens a second tab, `lanes`: lane A starts there, and lanes B–D join its grid in the order they are added.
- Reviewers R1 and R2 run in the lanes tab's right column, when anything reviews, not in a `reviews` tab of their own; a run opened before this change keeps its reviews tab.
- With session roles, a lane whose tasks name a role other than `code` or `review` goes to a third tab, `research`.
- The kit's default Claude models: lanes and Reviewers run on claude-opus-5-6 (was claude-opus-5-5); preflight and claude reviewing a claude lane run on claude-fable-5-2 (was claude-fable-5-1).

### Fixed

- On Orca, a codex Reviewer whose checkout is a worktree may write the common git dir's `worktrees` and `modules`, so preflight's `look.sh` can add and remove its temp worktree.
- With session roles, the launcher is asked before a claude Reviewer starts whether the `review` role allows its model. When the role refuses the kit's default, claude reviews on `REVIEWER_MODEL_CLAUDE`, with a tower note; any other refusal stops add-reviewer before anything is written. A start that fails shows what its terminal says last.
- On Orca, every terminal opens with `--focus`: without it, Orca could fall back to a background terminal that took input and ran nothing. Run from an Orca terminal, the view then goes back to it.
