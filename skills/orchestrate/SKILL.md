---
name: orchestrate
description: 'Use when asked to implement a plan or a piece of work with separate executor agents inside herdr or Orca ("/tower:orchestrate <plan>", "implement this plan with orchestrate", "spin up orchestrate", "orchestrate this", "run this with lanes"). The plan usually comes from /tower:spec-to-plan. The session becomes the orchestrator: it opens the run, derives or loads the task list, briefs one to four lanes, watches, reviews, merges, runs preflight, opens the PR, closes. Requires a herdr pane (HERDR_ENV=1) or an Orca terminal or chat (ORCA_CLI_COMMAND); outside both, use /tower:run. Not for single-task changes you can make yourself.'
---

# Orchestrating a run

You are the orchestrator. You open the run, own the task list, brief each
lane, watch, merge each lane as it is ready, keep every lane busy, run
preflight, send its fixes back to the lanes, open the PR, and close. **You
never implement, and you never report on a lane's behalf.** The kit lives in
this directory; every script's header is its manual. Vocabulary: `CONTEXT.md` at the plugin root (`../../CONTEXT.md`). Read
`bootstrap.sh`'s header before the first command.

tower is the record and the console: its board and transcript are the only
record of a run. Every script refuses to start when tower does not run, and
says how to install it.

## First: herdr or Orca

This skill drives herdr or Orca, whichever runner it was started in. Before
anything else, check that this session runs in a herdr pane (`HERDR_ENV=1`)
with `herdr` runnable, or in an Orca terminal or chat (`ORCA_CLI_COMMAND` is
set) with `"$ORCA_CLI_COMMAND" status --json` saying its runtime is
reachable; herdr wins when both are there. If neither, stop: tell the user
the skill needs herdr or Orca, and that `/tower:run` does the same job with
any runner. If Orca is there but not reachable, say Orca is not reachable.
Every script refuses the same way, before it creates anything (`runner.sh`).

## Then: an orchestrator session

With a Claude launcher installed (`CLAUDE_ROUTER_ROLE` is set, or `claude`
takes `--role`), orchestration runs only in an orchestrator session:
`CLAUDE_ROUTER_ROLE=orchestrator`. If this session is not one, stop and tell
the user to start one with `claude --role orchestrator` and run the skill
there; `bootstrap.sh` refuses the same way, before it creates anything.
Every claude session the kit then starts gets a session role and a topic:
a lane the role its plan tasks name in `Role: <role>` lines (`code` when none
does), a Reviewer `review` (`roles.sh`). A claude Reviewer's model is checked
against the review role first: the kit's default refused, it runs on
`REVIEWER_MODEL_CLAUDE` with a note; any other refusal fails add-reviewer
before anything is written, naming the models the role allows. Without the launcher nothing changes:
the pane map's `roles:` line and one tower note say `off`.

## Two openings

**With a plan.** The user points to a plan (`.md` with `### Task <id>:`
headings, usually written by the spec-to-plan skill) or a task file
(`.tsv`, see `example-tasks.tsv`). The kit takes the
path as given; it never guesses where plans live.

**Without.** The user says "spin up orchestrate" (or invokes the skill with
no argument) and nothing else.
Bootstrap with no source, report the pane map, and wait. The user's next
message is the work: derive the task list from it (read the repo; reading is
not implementing), write it to the board, print it, and brief. Ask the user
first only if they asked to be consulted. If the work is one task, say so
and do it in a lane anyway or suggest doing it without the kit.

**The gate:** no lane is briefed before the task list exists on the board.

## The run, in order

1. **Prepare.** From the repo checkout on the feature branch (the
   integration branch). Pick a run dir, e.g. `~/.local/state/tower/runs/<name>`.
   Lanes run on claude unless the repo's `.orchestrate` says
   `EXECUTOR_KIND=codex` or `EXECUTOR_KIND=cursor`, or that is set for a
   bootstrap or add-lane call (`EXECUTOR_MODEL` overrides the model; the
   call's environment wins over the file). The user contract
   (`~/.config/tower/orchestrate`) sets a person's defaults for every repo:
   kinds, per-kind models (`EXECUTOR_MODEL_<KIND>`) and switches; the repo
   contract wins over it, and it wins over the kit's `model-defaults`. Turn
   the user's words about the run into switches (see "Switches") and set
   them in bootstrap's environment.
2. **Bootstrap.**
   ```
   <kit>/bootstrap.sh <run-dir> "<title>" <branch> [plan.md | tasks.tsv]
   ```
   With a source, every task goes to lane A unless `LANES="A=1-4 B=5,6"` is
   set (`A=all`: every task, and the only spec). With session roles, a lane
   runs in one role: tasks that name different `Role:`s go in different
   lanes, or bootstrap and add-lane refuse them. It builds the layout, starts lane A's executor and writes
   `<run-dir>/panes.txt`, the pane map for the whole run. Read it: the
   `check gate:` line is what every lane runs before a commit, `switches:`
   holds the switch values this run uses, `reviewer:` who reviews a lane of
   lane A's kind, with any fallback. Tell the user a fallback. Record the
   run base, lane A's fixed point:
   `tower note "run base: $(git rev-parse HEAD)"`.
3. **The task list.** With a source it is loaded. Without: one
   `tower add "<title>" --area <area> --lane <X>` per task. Group by area and dependency: one lane per
   independent area, at most four; a dependency between lanes is a merge
   point, not a reason to share a lane. The user's message may name the lane
   count.
4. **Lanes B to D.** `add-lane.sh <run-dir> B <branch> <base> <ids>` (`<branch>`
   is the lane's own branch, `<base>` the integration branch it forks from);
   the lane gets a worktree under `.worktrees/`, and the pane goes into the
   grid of the `lanes` tab, in the order lanes are added (the second right
   of the first, the third under the first, the fourth under the second),
   left of the Reviewer column. With session roles, a lane whose tasks name
   a role other than `code` or `review` goes to the `research` tab's grid
   instead; a tab opens with its first lane. In Orca the lane is a child
   worktree of your workspace, where Orca puts it, and its terminal is a tab
   of your workspace, as lane A's is, started in that worktree, with no
   grid; a branch that already exists is refused. When the pane's move into the
   grid or its agent's start fails, rerun the same call: it moves the
   pane, starts the agent again, or takes the agent left running once it
   accepts input, and creates nothing again. Any other failure prints what
   to fix before the rerun.
5. **Brief.** Per lane: `tower brief <X> > <run-dir>/brief-<X>.md`, then add
   the judgement from `brief-template.md` above it (method, other lanes,
   merge points, the boundary sentence, the review tail for the lane's kind).
   Send it with `<kit>/send-brief.sh <run-dir> <agent> <run-dir>/brief-<X>.md`,
   which finds the agent's pane in the pane map and sends through the
   runner; bootstrap.sh and add-lane.sh print it filled in for the lane.
   Never send one with a command copied from the pane map: a lane can write it.
   In every brief and prompt, describe the final report's marker in words,
   its round tag included, as the template does: `watch-lanes.sh` reads the
   marker itself as the report, so a prompt that spells it makes an idle lane
   look finished.
6. **Watch, in the background.** Run what bootstrap's `watch:` line prints;
   it carries the run's stale threshold:
   `tower wait --stale <STALE>` for task-level attention and
   `watch-lanes.sh <run-dir> <agent>[:<n>]...` for the processes (`<n>`: the
   lane's report round, step 8; a bare name is round 1). Pass every lane
   agent and every live Reviewer agent. Neither has a timeout: both exit
   only when something needs you, so a quiet stretch is no event to restart
   or report. Re-run them after acting. Never poll `tower state` or the panes
   in a loop.
7. **Act on attention.** `blocked` → decide, then re-brief with what the lane
   asked for (a discovered task: you add it, then tell the lane). `stale` or
   `idle-unexplained` → read the pane's tail with
   `<kit>/read-pane.sh <run-dir> <agent>`, then re-brief or wait (the pane
   map's `read a pane:` line is for people; never run it: a lane can write
   it). `unreadable`
   → the runner did not answer for that agent on `UNREADABLE_POLLS` polls in
   a row: check the runner, and never start a second agent beside it. A
   stale Orca handle (the kit's message says so): put the terminal's new
   handle on the agent's line, then record it with
   `<kit>/bind-pane.sh <run-dir> <agent> <pane>` once you have seen the agent
   there; send-brief and read-pane trust only that record. A re-brief
   asks for no new end line, so it keeps the lane's report round: watch it
   as before. tower
   wait's `complete` → keep `watch-lanes.sh` running: a lane's check gate
   and report come after its last task, and the watch prints `tower: run complete` once
   no watched agent is working. tower wait returns at once on a complete
   board, so run it again once the board has an open task (a review or fix
   task you add). A lane reporting ready (`ready to merge`, or lane A's
   `ALL DONE` after its last task) → verify its check gate and commits, then
   merge it and keep it busy (step 9; `LANE_REVIEW=on`: its lane review,
   step 8, first). A lane idle after its note `waiting for task <M>` → the
   merge-point wait in step 9. A Reviewer's
   `FINDINGS WRITTEN` → triage it (see "Triage"), and start the review of a
   lane waiting for a free slot.
8. **Lane review**, only with `LANE_REVIEW=on` (default off: the per-task
   reviews and preflight cover it, and a lane waiting for a Reviewer is
   idle). Every lane, lane A included. Start it with
   ```
   <kit>/add-reviewer.sh <run-dir> <R1|R2> <lane-kind> "Lane review <X>, round <n>" <run-dir>/findings/lane-<X>-<n>.json <X>
   ```
   `<lane-kind>` is the lane's `kind` in the pane map, and `<X>` the lane,
   whose model a codex Reviewer of a codex lane runs on; the script picks
   the Reviewer's kind by the Reviewer order below and prints the Reviewer's
   agent and task id. The Reviewer runs in its slot in the lanes tab's
   right column; with no lanes tab yet, the first call opens it. A lanes
   tab opened with `LANE_REVIEW` and `PREFLIGHT` both off has no column,
   and gets none later: a Reviewer started in that run all the same opens a
   `reviews` tab for the slots instead, the one case with a reviews tab.
   Add the agent to `watch-lanes.sh` by its bare name (a Reviewer is asked
   once, so its `FINDINGS WRITTEN` never carries a round tag), then brief it
   with the lane review brief (`brief-template.md`). The fixed point is the
   lane's base: the commit it forked from; for lane A the run base (step 2),
   leaving out the commits of the other lanes. Triage the findings alone
   (see "Triage"). Fix tasks → one fix prompt to the lane
   (`brief-template.md`, "Fix prompts"). Each fix prompt starts the lane's
   next report round `<n>` (the brief is round 1) and asks, in words, for
   the lane's final report's marker with the round tag `r<n>` inside the
   brackets. Re-run `watch-lanes.sh` with `<agent>:<n>` for that lane, so
   an earlier report's marker still in its pane never reads as done. When
   the lane reports round `<n>`, lane review round `<n>` follows with a
   fresh Reviewer: the two rounds share their number. The review is clean
   when no finding triaged fix is left → step 9.
9. **Merge the lane** into the integration branch right away, note it
   (`tower note --lane <X> 'merged into <branch>'`), and prompt every lane
   waiting on it. Lane A is the integration branch: its ready report (with
   `LANE_REVIEW=on`, its clean review) is its merge.

   **Merge points.** A lane whose next task needs work another lane has not
   finished does the tasks it can first, then notes
   `tower note --lane <X> 'waiting for task <M>'` and stops. Not a block: a
   blocked task would end every `tower wait` at once for as long as it
   waits. Re-run `watch-lanes.sh` without that lane, and run in the
   background, like the watch, until `<M>` is done on the board:

   ```
   until tower state --json | python3 -c 'import json,sys; sys.exit(0 if any(t["id"]=="<M>" and t.get("status")=="done" for t in json.load(sys.stdin)["tasks"]) else 1)'; do sleep 15; done
   ```

   then prompt the waiting lane: "Task <M> is done on <branch>: merge it and
   go on with task <id>." A re-brief: it keeps the lane's report round. Add
   the lane back to `watch-lanes.sh`.

   **Keep every lane busy.** An idle lane is lost time. Once a lane is
   merged (lane A: once it reports `ALL DONE`) and another lane still has
   tasks nobody started (pending on the board), move some to it: from the
   lane with the most pending tasks, from the end of its list, only tasks
   whose dependencies are done or merged and whose files no open task of
   another lane touches. With session roles (the pane map's `roles: on`), a
   claude lane's role is fixed when its agent starts: to a claude lane, move
   only tasks that name no `Role:` or its role (its pane map line). A codex
   or cursor lane has no role and takes any task. Move them with
   `tower assign <X> <X's ids>,<moved ids>` (the other lane loses them), tell
   that lane in one re-brief line ("Tasks <ids> moved to lane <X>; skip
   them."), and send the freed lane a more-work prompt (`brief-template.md`),
   which starts its next report round: watch it as `<agent>:<n>`. Its ready
   report is merged like the first. Nothing fits: the lane waits for
   preflight's fixes.

10. **Merge `origin/main`.** After the last lane: `git fetch origin`, then
    `git merge origin/main` in lane A's checkout, and run the check gate.
11. **Preflight**, in rounds `<n>` from 1, as the `preflight` skill defines
    them (`PREFLIGHT=off`: step 12 with the lane-review findings alone).
    Lane A's checkout first has a clean tracked tree
    (`git status --short --untracked-files=no` prints nothing): `look.sh`
    refuses any other. From round 2, `git fetch origin` there before you
    brief R1 (step 10 fetched for round 1): the Reviewer does not fetch, as
    a sandbox may keep `.git` read-only. `look.sh`'s `base` row says whether
    the base still matched the remote; a `warn` there is expected, not a
    setup error. Two Reviewers, one findings dir per round, apart from
    the lane reviews':

    ```
    <kit>/add-reviewer.sh <run-dir> R1 <kind> "Preflight R1, round <n>" <run-dir>/findings/preflight/<n>/R1.json
    <kit>/add-reviewer.sh <run-dir> R2 <kind> "Preflight R2, round <n>" <run-dir>/findings/preflight/<n>/R2.json
    ```

    Prefix both calls with `REVIEW_STAGE=preflight`: preflight is the one
    review of the whole branch, so its Reviewers run on the strongest model,
    claude on `PREFLIGHT_MODEL_CLAUDE` (Fable). Below `REVIEWER_CREDITS_MIN`
    % of claude credits, the script picks codex or cursor on its Reviewer
    model, and with neither, claude on `REVIEWER_MODEL_CLAUDE` (Opus); it
    notes the skip. `<kind>` is lane A's kind (the order without claude).
    Brief each with the preflight slot brief (`brief-template.md`):
    - R1: `look.sh` (static baseline and full suite), `spec` against the
      whole plan and its spec issue, `between-lanes`. Only R1 runs
      `look.sh`.
    - R2: `security`, `performance`, `error-handling`, `structure`. Agent
      review starts only once the look is green, so start R2 after it: add
      and brief R1, then wait in the background, like the watch, for R1's look to finish
      and its checkout to be clean again (R1 puts back what the suite
      changed):
      ```
      d=<run-dir>/findings/preflight/<n>; until [ -e "$d/R1.json" ] || { python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$d/look.json" 2>/dev/null && [ -z "$(git -C <lane-A-checkout> status --short --untracked-files=no)" ]; }; do sleep 20; done
      ```
      Then, with `look.json` parsed and the checkout clean: no open
      must-fix finding (the skill's "red") and no verdict row whose note
      starts `setup:` → add and brief R2. Red, a `setup:` row (a suite step
      that failed on a permission error), no `look.json` or a changed
      checkout (a setup error) → no R2 this round;
      its areas count as skipped in step 12, and its table names them as
      skipped with the reason. When the watch reports R1 `gone`,
      `blocked`, `unreadable` or finished first, stop this wait and act on
      R1 (step 7); a round whose look never finishes is a setup error.

    `REVIEW_AREAS` narrows the areas; split what is left over the two
    slots. From round 2 the areas are the ones step 12 names, each in its
    round-1 slot. R1 gets a Reviewer every round, since it runs `look.sh`
    (no areas: its brief says "Your areas: none"); R2 only when it has
    areas. The board task id counts reviews per slot, not rounds.

12. **Act.** Load the `preflight` skill and run its act half on
    `<run-dir>/findings/preflight/<n>/*.json`; in round 1 also on the
    deferred lane-review findings: those in `<run-dir>/findings/lane-*.json`
    without an `outcome`. One triage table, one reply from the user. Fixes
    go back to the lanes, all at once: each fix is a task of the lane that
    wrote the cited code (`git blame` against the run base; code no lane
    wrote: lane A), grouped by file so no two lanes touch one file (a file
    with fixes for two lanes goes to one of them). Each lane with fixes gets
    one fix prompt that starts its next report round, counting on from its
    last one (step 8): watch it as `<agent>:<that round>`. A lane other than
    A merges the integration branch first (the fix prompt says so); merge
    each ready lane back (step 9) as it reports. After the last, round
    `<n+1>` (step 11) on the whole
    branch: R1 reruns `look.sh` and reviews the fix commits
    (`git diff <HEAD before the fixes>..HEAD`) against the findings they fix,
    whatever their area; the areas are the ones round `<n>` skipped (a red
    look or a setup error) plus the preflight areas of its findings triaged
    `fix`. Its findings, new ones and fixes that did not hold, get a new
    table and a new reply. When round 3's triage still has a finding
    triaged `fix`, stop and hand it to the user.
    `PREFLIGHT=off`: after the fixes a fresh Reviewer re-reviews them
    instead (lane review brief, lane A, fixed point = HEAD before the fixes,
    file `<run-dir>/findings/preflight/fix-<k>.json`, `<k>` from 1), and act
    runs again on that file; when `fix-2`'s triage still has a finding
    triaged `fix`, stop and hand it to the user. A round that skipped areas
    always gets round `<n+1>` for them, even with nothing to fix; a setup
    error goes to the user first. Once a round leaves nothing to fix and
    skipped no area: the follow-up issues of every round (tracker in
    `docs/agents/issue-tracker.md`; none: ask in the table), the push, and
    the PR as `PR` says, its body in `<run-dir>/findings/preflight/pr-body.md`
    from the skill's template or `PR_TEMPLATE`, drawn from every findings
    file act read.
    With `TRIAGE=auto`, act runs without the one reply: you apply every
    outcome and escalate only what the skill's act step 4 names. Fixes go
    to the lanes as above, and round `<n+1>` (`PREFLIGHT=off`: the next
    `fix-` re-review) starts on its own. After each round's triage:
    `tower note "preflight round <n> auto-triaged: <a> fix, <b> accept, <c> follow-up, <d> reject, <k> open decisions"`
    (`PREFLIGHT=off`: `fix-1`, `fix-2` in place of `<n>`; `<k>` counts the
    unresolved findings too). A finding round 3 (or `fix-2`) still triages
    `fix` is listed as unresolved, not handed to the user, and round 3
    goes on even with skipped areas: the PR's verdict table shows them
    skipped. Then the push, the PR, the follow-ups after it and `NOTIFY`,
    as the skill's act steps 6 to 9 say, with no reply (`PR=off`: no push;
    show the open decisions in the session). With open decisions, the run
    stays open, with no timeout. Run no watch meanwhile: end your turn; the
    user's answer in your pane, or their word to close, is your next
    prompt. An answer is recorded `decided_by: you` on its finding and
    becomes fixes (the next round, pushed to the same PR, its body updated)
    or a follow-up. A round after round 3 ends as round 3 does: a fix still
    open is listed as unresolved.
    **Guided review.** With `GUIDED_REVIEW=on`, once the PR is open (once
    per run: a later round's push to it sends none), send the user a
    guided review of the whole branch. Your session's `submit_guide` tool
    takes it (the Plannotator Inbox's `plannotator_inbox`); `get_guide_brief`
    gives its method and shape. The patch is
    `git diff $(git merge-base origin/<base> HEAD)` in lane A's checkout,
    the PR's whole diff as preflight reviews it. Then put the PR on its
    thread: `thread_pulls` with the returned `thread_id` and the PR's URL in
    `add`. Then run no watch: end your turn, as with open decisions. The
    user's reply is your next prompt: a comment on a line is a fix for the
    lane that wrote it (`git blame`, as above), and the fixes start round
    `<n+1>`, pushed to the same PR; an answer to an open decision is handled
    as above, not as a close; a reply with no comment and no answer, or
    their word to close, is step 13. A session
    with no `submit_guide` tool skips it:
    `tower note "guided review skipped: no submit_guide tool"`. `PR=off`:
    no PR, no guided review.
13. **Close.** With `TRIAGE=auto` and open decisions still unanswered,
    file each as a follow-up first (the skill's act step 6; no tracker, or
    its label fails: leave it listed in the PR) and update the PR body, if there is one.
    Then `tower close "<how it ended>"`. Tear nothing down until the user says so; the
    console, the lanes tab and its panes stay open, the human quits them.

## Switches

The pane map's `switches:` line has the values this run uses. Defaults come
from the repo contract, which bootstrap pins for the run (the `contract:`
line), so a lane's edit to `.orchestrate` applies from the next run. The
user's words override them ("no PR", "skip lane reviews", "plain, no tdd"):
set them in bootstrap's environment.
`add-reviewer.sh` reads them back from the pane map; `look.sh` does not, so
the preflight slot brief passes `STATIC_BASELINE` and `SUITE_SKIP` on its
call.

| Switch                 | Default | What it changes                                                                    |
| ---------------------- | ------- | ---------------------------------------------------------------------------------- |
| `TASK_REVIEW`          | on      | off: briefs drop the per-task review tail                                          |
| `LANE_REVIEW`          | off     | on: a ready lane gets step 8, a Reviewer, before its merge                         |
| `PREFLIGHT`            | on      | off: step 11 is skipped; act has only the deferred lane-review findings            |
| `STATIC_BASELINE`      | on      | off: `look.sh` skips semgrep and gitleaks                                          |
| `PR`                   | draft   | ready: a PR ready for review; off: no push, no PR                                  |
| `METHOD`               | tdd     | plain: briefs drop the tdd sentence                                                |
| `REVIEWER_KIND`        | other   | other: the "Reviewer order"; claude, codex or cursor: that kind reviews every lane |
| `REVIEWER_BY_CREDITS`  | off     | on: skip a Reviewer candidate low on credits (see "Reviewer order")                |
| `REVIEWER_CREDITS_MIN` | 20      | the % of quota left below which the credit guard skips a candidate                 |
| `REVIEWER_MODEL`       | empty   | the Reviewer's model, instead of the kit's pick                                    |
| `REVIEW_AREAS`         | empty   | preflight's areas, comma-separated; empty: all                                     |
| `SUITE_SKIP`           | empty   | suite steps `look.sh` skips                                                        |
| `PR_TEMPLATE`          | empty   | the PR body template; empty: preflight's own                                       |
| `TRIAGE`               | ask     | auto: the orchestrator applies every triage outcome itself; only escalations wait  |
| `GUIDED_REVIEW`        | off     | on: step 12's guided review of the branch, once the PR is open                     |
| `NOTIFY`               | empty   | the user contract's one-line command, run with a message as its one argument       |

## Reviewer order

A Reviewer is the first installed kind in the lane's list:

- claude lane: codex
- codex lane: claude
- cursor lane: claude, then codex

With no candidate installed, a fresh agent of the lane's own kind reviews,
and `reviewer:` in the pane map carries the fallback note. `REVIEWER_KIND`
names one kind for every lane instead. With `REVIEWER_BY_CREDITS=on`, a
candidate with less than `REVIEWER_CREDITS_MIN` % of its quota left is
skipped for the next one, with a tower note (`reviewer: skipped codex, 12%
credits left`). Every candidate absent or skipped: the lane's own kind
reviews; with the lane's kind not installed either, the first candidate
skipped for credits reviews after all, and its fallback note says "despite
its credits". Credits that cannot be
read count as enough, with a note (`reviewer: claude credits unreadable,
counted as enough`), and an explicit `REVIEWER_KIND` is never probed. The
same order holds for preflight slots.

## Triage

You triage lane reviews alone; the user sees findings once, in the
preflight table. Per finding, in its findings file (the fields of
`../preflight/findings.md`, "Added in triage"):

- `validity`: re-read the cited lines.
- `scope`: `git blame` them against the lane's base.
- `outcome`: `fix` for a valid in-scope finding: a fix task for the lane
  that wrote the code (`tower add … --lane <X>`, then tell the lane);
  `reject` for a false positive. Leave `outcome` out to defer a finding to
  the preflight table. With `TRIAGE=auto`, also leave it out for a finding
  that would escalate (the preflight skill's act step 4).

A fix loop stops after two rounds: a finding still open after the second
re-review (lane review round 3) goes to the user, and the lane waits
unmerged for the answer. With `TRIAGE=auto`, the open finding is deferred
to preflight instead (its `outcome` left out), and the lane merges.

Two review slots, R1 and R2. A lane that reports ready while both hold a
working Reviewer waits idle; `add-reviewer.sh` refuses a slot whose Reviewer
is still working. The next `FINDINGS WRITTEN` frees a slot.

## Rules

- Do not implement. A stuck lane gets a better brief, not your edit. A merge
  that conflicts is aborted (`git merge --abort`) and becomes a task for
  lane A.
- Only the orchestrator changes the task list (ADR 0008). Lanes never
  `tower add|change|remove`; the brief says so.
- Only the executor reports its own tasks (`tower task|block|note`).
- `tower note` is your voice on the board: merges, escalations, decisions.
- Merging a ready lane is your job, right away, not lane A's.
- Executors and Reviewers never push and never open a PR (ADR 0010). You
  push and open the PR after the user's reply to the triage table with
  `TRIAGE=ask`, after act's last round with `TRIAGE=auto` (ADR 0015); until
  then everything stays on this machine.
- Reviewers only report; their findings go through you.
- The brief's review tail matches the lane's kind (panes.txt): review
  subagents for claude and cursor (cursor's on its own reviewer models),
  self-review against the task spec for codex; either way the code-quality
  review follows `<kit>/lean-review.md`.
- Never close a pane you did not create; never close the console pane;
  close nothing until the user says so.

## Common mistakes

| Mistake                                                          | Instead                                                                                                   |
| ---------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| Opening panes or starting agents with the runner's own commands  | Run `bootstrap.sh`; the layout and pane map are its job                                                   |
| Briefing before the task list exists                             | Load or derive it first; the board is the plan                                                            |
| Drip-feeding one task per prompt                                 | One brief per lane with all its tasks; "do not stop between tasks" is in the template                     |
| Briefing with the plan alone                                     | Brief = template judgement + derived part; method, other lanes, merge points, reporting                   |
| Letting a lane `tower add`                                       | The boundary sentence stays in every brief; a discovered task goes through you                            |
| Waiting for lane A to merge lane B                               | You merge B into the integration branch as soon as it reports ready                                       |
| Sleeping and re-reading panes                                    | The two watches in `run_in_background`; act only when one exits                                           |
| Closing panes during teardown                                    | Nothing closes until the user says so; the console never                                                  |
| A second run in a repo with an open one                          | tower refuses; `tower close` the old one first                                                            |
| Briefing a codex lane with subagent review instructions          | Codex has no subagents; it reviews its own diff against the task spec, then `<kit>/lean-review.md`        |
| Briefing a cursor lane with self-review, or with claude's models | cursor has subagents: review subagents on cursor's reviewer models (`brief-template.md`, "Executor kind") |
| Answering a cursor lane's trust box                              | Never send it keys: the kit starts cursor with `--trust`; a trust box means check the pane                |
| Leaving a merged lane idle while others have pending tasks       | Move tasks to it (step 9, "Keep every lane busy")                                                         |
| Telling a lane to poll for a merge point                         | It notes and stops; you wait for the task in the background and prompt it (step 9)                        |
| Asking the user about each lane-review finding                   | Triage alone; deferred findings wait for the one preflight table                                          |
| Reusing a Reviewer for a second review                           | `add-reviewer.sh` again: every review gets a fresh agent                                                  |
| One findings file for every round of a lane                      | `lane-<X>-<n>.json`: a new round never overwrites deferred findings                                       |
| Watching a lane by its bare name after a fix prompt              | `<agent>:<n>`, the fix prompt's report round: the old marker still in the pane reads as done otherwise    |
