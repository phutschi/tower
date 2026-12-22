# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed

- The kit's default Claude models: lanes and Reviewers run on claude-opus-5-6
  (was claude-opus-5-5); preflight and claude reviewing a claude lane run on
  claude-fable-5-2 (was claude-fable-5-1).

### Fixed

- `/tower:orchestrate` on Orca: a codex Reviewer whose checkout is a worktree
  (lane A's, when the orchestrator's workspace is one) may write the common
  git dir's `worktrees` and `modules`, so preflight's `look.sh` can add and
  remove its temp worktree. Its hooks and config stay out of reach.
- `/tower:orchestrate` with session roles: before a claude Reviewer starts,
  the launcher is asked, starting no session, whether the `review` role
  allows its model. When the role refuses the kit's default, claude reviews on
  `REVIEWER_MODEL_CLAUDE`, with a tower note; any other refusal stops
  add-reviewer before anything is written, naming the models the role allows.
  A start that fails now shows what its terminal says last (a launch that
  exited with an error), not only "does not accept input".

- `/tower:orchestrate` on Orca opens every terminal with `--focus`, so Orca's
  window adopts it: without it, Orca could fall back to a background terminal
  that took input and ran nothing. Run from an Orca terminal, the view then
  goes back to it. A start that fails in a terminal Orca has no rendered
  screen of says it may be a background one.

## [0.6.0] — 2026-11-23

### Added

- `/tower:orchestrate` runs in Orca as well as herdr. Started from an Orca
  chat, it opens terminals through Orca's CLI (`ORCA_CLI_COMMAND`; install.sh
  looks for it there, else as `orca-ide`, else `orca`): lane A in your
  checkout, lanes B to D as child worktrees of the orchestrator's workspace, a
  `tower` tab with the console over a shell, the dev pane and each Reviewer in
  a tab of their own. herdr wins when both are present, and outside both it
  still points to `/tower:run`. The pane map's `read a pane:` line names the
  runner's command, and the orchestrator sends every brief with the new
  `send-brief.sh`, which runs nothing from the pane map (a lane can write
  it). A run can live on a paired Orca server, started there by hand. herdr
  runs are unchanged.
- Session roles for a Claude launcher: when `CLAUDE_ROUTER_ROLE` is set or
  `claude` takes `--role`, `/tower:orchestrate` runs only in an orchestrator
  session (`claude --role orchestrator`), and every claude session it starts
  gets `--role` and `--topic`: a lane the role its plan tasks name
  (`Role: <role>`, else `code`; a lane whose tasks name different roles is
  refused), a Reviewer or preflight slot `review`. Without the launcher a run
  is unchanged, with one `roles: off` tower note. Codex and cursor sessions
  are unchanged.
- `TRIAGE=auto` (default `ask`): preflight, alone or in an orchestrate run,
  triages every finding itself, runs its rounds, pushes, opens the PR and
  files follow-ups (de-duplicated, labelled `preflight`) with no reply. Only
  a choice, a missing fact or a fix against a contract doc or an ADR
  escalates; the PR lists them under "Open decisions", and a fix still open
  after round 3 under "Unresolved" (ADR 0015).
- `GUIDED_REVIEW=on` (default `off`): once an orchestrate run's PR is open,
  the orchestrator sends one guided review of the branch through its
  session's `submit_guide` tool (the Plannotator Inbox), with the PR on the
  thread. A comment there becomes a fix for the lane that wrote the line; a
  session without the tool skips it with a tower note.
- `NOTIFY`, a one-line command only the environment or the user contract
  sets: preflight runs it once at its end with the PR link and the number of
  open decisions.
- A Reviewer marks a choice with a finding's `decision` options; triage
  writes `decided_by`, and the PR's findings tables show it.

### Changed

- An orchestrate run opens no checks pane: each lane runs the check gate
  itself. Its place goes to an empty shell pane for the human (the pane
  map's `shell:` line). The console takes the top right of the orchestrator's
  tab, over dev and the shell (dev only when the run has one). A
  `pane checks` line in `.orchestrate` is ignored with one `info:` line;
  `TEST_PKG` and `TEST_FILTER`, which steered the default checks pane, are
  no longer read.
- An orchestrate run opens a second tab, `lanes`, in the orchestrator's
  workspace: lane A starts there, and lanes B–D join its grid in the order
  they are added. The orchestrator's tab keeps the orchestrator, the console,
  dev and the shell. When anything reviews, the lanes tab keeps a
  full-height column on the right for R1 and R2. The pane map gains a
  `lanes tab:` line, and each lane's line names its tab.
- Reviewers R1 and R2 run in the lanes tab's right column, not in a
  `reviews` tab of their own. A run whose lanes tab is not open yet gets it
  from the first review, the column alone; a code lane added after that goes
  under R2. One case gets a reviews tab: a lanes tab opened with
  `LANE_REVIEW` and `PREFLIGHT` both off has no column, so a review started
  in that run all the same opens one. A run opened before this change keeps
  its reviews tab.
- With session roles, a lane whose tasks name a role other than `code` or
  `review` (data, research, any later one) goes to a third tab,
  `research`, of any executor kind; lane A too. The tab opens with its
  first such lane, and its lanes fill a grid of their own. A run with only
  code or review lanes, or without roles, has no research tab.

## [0.5.0] — 2026-10-07

### Added

- A Cursor plugin manifest and marketplace (`.cursor-plugin/`) ship beside
  the claude one: in Cursor, add the marketplace from GitHub and enable
  **tower**.

### Changed

- Lane review is off by default (`LANE_REVIEW=off`). The orchestrator merges
  a lane as soon as it reports ready; the per-task reviews and preflight
  cover what the lane review did. `LANE_REVIEW=on` brings it back.
- The orchestrator keeps lanes busy: a merged lane takes over tasks nobody
  started from the busiest lane (`tower assign`, a more-work prompt).
- A lane at a merge point no longer polls every 3 minutes: it does its other
  tasks, notes what it waits for and stops, and the orchestrator prompts it
  once the task it needs is done.
- A lane's two per-task review subagents run in parallel.
- Preflight's Reviewers run on claude-fable-5-1 (`PREFLIGHT_MODEL_CLAUDE`,
  `add-reviewer.sh` `REVIEW_STAGE=preflight`). Below `REVIEWER_CREDITS_MIN`
  % claude credits, codex or cursor review on their Reviewer models, and
  with neither, claude on claude-opus-5-5.
- Preflight's fixes go back, in parallel, to the lanes that wrote the code,
  not all to lane A.

## [0.4.0] — 2026-10-01

### Added

- The orchestrate kit runs lanes and Reviewers in Cursor's CLI
  (`cursor-agent`, `EXECUTOR_KIND=cursor`, `REVIEWER_KIND=cursor`). The
  default model is `grok-4.7-high-fast`. A cursor agent starts trusted,
  without approvals or self-update, and may write the run dir and the common
  git dir. A run can mix claude, codex and cursor lanes. The Reviewer is the
  first installed of an ordered list: codex for a claude lane, claude for a
  codex lane, claude then codex for a cursor lane.
- Model defaults are data: `skills/orchestrate/model-defaults`, keyed per kind
  (`EXECUTOR_MODEL_<KIND>`, `REVIEWER_MODEL_<KIND>`, ...). A user contract,
  `~/.config/tower/orchestrate`, sets one person's run defaults for every repo;
  the repo contract and the call's environment win over it (ADR 0012).
- An opt-in credit guard (`REVIEWER_BY_CREDITS=on`, threshold
  `REVIEWER_CREDITS_MIN`, default 20%) skips a Reviewer kind nearly out of
  quota, read through undocumented endpoints and failing open, and notes each
  skip in the record (ADR 0013). It never leaves a lane unreviewed: with every
  candidate skipped, the lane's own kind reviews, or, with that not installed,
  the first candidate skipped.
- `tower ids <ids>` prints the ids a spec expands to, one per line, as
  `tower assign` would record them, and refuses an id the run lacks. It
  records nothing. Additive: a minor version.
- The console honours `NO_COLOR`: a non-empty value draws no colour; bold
  stays.

### Changed

- An airborne row's title keeps at least 20 columns on an 80-column board;
  the tail (elapsed, phase, note) is cut instead.
- The README is rewritten for a newcomer and leads with the orchestrator; the
  CLI reference moves to `docs/cli.md`.
- preflight's `look.sh` refuses a repo contract (`.orchestrate`) that is
  untracked, differs from HEAD or is a symlink, as a setup error naming the
  file: it is bash look runs, and a Reviewer sees only what is committed.
- preflight's `look.sh` looks at HEAD in a temp worktree of its own (`git
  worktree add --detach`, removed on every exit) under
  `$XDG_STATE_HOME/tower/look`, which no lane may write and only a codex
  Reviewer is granted (after `look.sh --dir`, the same check look makes);
  look's verdict files live there too, never in TMPDIR, and its verdict
  code is `look.py` beside it rather than a here-doc: it reads the kit, the repo
  contract and package.json there, installs with `INSTALL_CMD` there, and runs
  the scanners and the suite there. Untracked files, index bits and dirty kit
  files in the checkout no longer reach the look. What the suite changes is
  now a `should-fix` suite finding in `look.json`, and the checkout is never
  touched.
- `add-lane.sh`'s rerun check reads task ids with `tower ids` instead of its
  own parser, so an id tower refuses is refused in tower's words.
- `add-lane.sh` resumes a lane whose pane move failed after the worktree was
  created: the pane is in the pane map as `unplaced lane <X>:`, and a rerun
  moves it instead of creating the worktree again. The install now runs
  before the move.
- `tower wait` no longer needs `--timeout`. Without it, it waits until
  attention, completion or close and exits 0 with the reasons; it exits 3
  only when a timeout was given and passed, and 2 when the run dir disappears
  during a wait without a timeout. Additive: a minor version.
- The orchestrate kit's watches wait without a time limit: `bootstrap.sh`
  prints `tower wait` without `--timeout`, and `watch-lanes.sh` stops after a
  time limit only when `ROUND_SECONDS` sets one (a whole number of seconds;
  anything else is refused).
- `watch-lanes.sh` no longer reads a failing herdr call as the agent gone:
  gone is herdr's `agent_not_found` only. Any other failure is `unreadable`,
  counted as working, and attention (`attention: <agent> unreadable`) only
  after `UNREADABLE_POLLS` polls in a row (default 12, three minutes at the
  default `POLL_SECONDS`).
- `/tower:spec-to-plan` saves plans to
  `$TOWER_PLANS_DIR/<repo>_<branch>/plan.md`, by default under
  `${XDG_STATE_HOME:-$HOME/.local/state}/tower/plans`, instead of one
  user's notes vault.
- The orchestrate kit reports an agent ready only once it accepts input
  (herdr's `interactive_ready`): after a start it waits `START_SETTLE_SECONDS`
  (default 3), then reads the agent about once a second, `READY_WAIT_SECONDS`
  times (default 30). One that exits right after its start is started once
  more; one that never accepts input fails the call and is left running in its
  pane. codex agents start with their startup update check off.
- `add-reviewer.sh` writes the slot's reviewer line before the start, ending in
  ` starting` until the Reviewer accepts input; a rerun after a failed start
  resumes that review under the same agent and task, waiting, as a start
  does, for a Reviewer that does not accept input yet. A codex Reviewer gets
  `<run-dir>/tmp` as `TMPDIR`, `BUN_TMPDIR`, `BUN_INSTALL_CACHE_DIR` and
  `npm_config_cache`. A review title with a tab, a newline or another
  control character is refused before anything is written.
- `add-lane.sh` writes the lane's line before its agent starts, ending in
  ` starting` until the agent accepts input. A rerun of a starting lane takes
  an agent left running once it accepts input, starts one herdr no longer
  finds again, and otherwise says to answer or end it.
- A codex lane in a worktree may write only `objects`, `refs`, `logs`,
  `packed-refs` and its own `worktrees/<lane>` in the common git dir, no longer
  its hooks or config. Lane A and Reviewers, in the main checkout, keep the
  whole common git dir (docs/orchestrate.md says what that exposes).

## [0.3.0] — 2026-09-07

### Added

- One `tower` plugin (`tower@phutschi-tower`) with four skills:
  `/tower:run`, `/tower:orchestrate`, `/tower:spec-to-plan` and
  `/tower:preflight`. The herdr-orchestrate kit moved into this repo with its
  history; `/tower:orchestrate` is its herdr runner.
- `./install.sh` installs tower when it is missing, from the release binary
  for macOS or Linux, verified against the release's `SHA256SUMS`, and
  migrates from the old `phutschi` plugin and marketplace.
- A git install that needs Node alone, no bun:
  `npm i -g github:phutschi/tower` builds and links a working `tower`.
- The release attaches `SHA256SUMS` for its binaries.
- ADR 0011: orchestrate requires tower.

### Changed

- The board is two sections under the theme's own labels — AIRBORNE and
  ON THE GROUND in airport — so a running flight is never hidden behind a
  pending one on a short pane. Everything landed collapses to one line.
- Every row in a section shares one column layout; a blocked row's note
  starts in the model column instead of shifting the lane and area columns.
- The runway strip wraps into evenly filled rows when the lanes overflow the
  width, with the unit labels aligned in columns.
- `tower theme check` requires the pending label in the preview, since every
  board now prints it.
- `/tower:orchestrate` requires herdr and tower: outside herdr it stops and
  points to `/tower:run`, and without a runnable tower it stops and says how
  to install it.
- tower needs Node 22.12 or later (`engines`).
- The npm package's files list ships the CLI only: no skills, scripts or
  compiled binaries.
- One CI workflow checks the CLI and the kit (shellcheck and its tests,
  against the tower from the same checkout) on Linux and macOS.

### Removed

- The orchestrate kit's no-tower fallback: the tasks, lanes and run files in
  the run dir, the git log console, and the "tower 0.2.0 or later" check.
  tower's board and transcript are a run's only record.

## [0.2.0] — 2026-09-07

### Added

- On-the-fly tasks: `tower add`, `tower change`, `tower remove`, and the
  three event kinds behind them. `tower init` with no plan creates an empty
  run. `state --json` gains `origin` per task and `nextId`. (ADR 0007)

## [0.1.0] — 2026-09-05

tower's first run was its own build.

### Added

- The console: a live Ink board of a run, with the airport vocabulary and
  `--plain`.
- The reporting CLI: `task`, `block`, `note`, refusing malformed reports with
  the correct form.
- `init` from a markdown plan, a TSV, or stdin; `assign`; `close`; `brief`.
- `state --json` and `wait --timeout`, the two commands for scripts.
- Themes as JSON with `theme rules|new|check|preview`.
- The orchestrator skill (`skills/run/SKILL.md`), experimental.

[Unreleased]: https://github.com/phutschi/tower/compare/v0.6.0...HEAD
[0.6.0]: https://github.com/phutschi/tower/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/phutschi/tower/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/phutschi/tower/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/phutschi/tower/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/phutschi/tower/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/phutschi/tower/releases/tag/v0.1.0
