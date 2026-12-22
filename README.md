# tower

tower lets several AI coding agents build one feature together. One agent
leads, up to four write the code, fresh ones check it, and you watch all of it
on one board.

![a tower run: the orchestrator, three lanes and the board, with a strip that says what happens](demo.gif)

The recording is a scripted run of about 30 seconds. Three agents build eight
tasks, one is stuck and asks, two more check the result, and a pull request
opens. The strip at the bottom says what happens.

## In plain words

AI coding agents such as Claude Code, Codex and Cursor write working software
from a written description. One agent on a large feature is slow. Several at
once are fast, but then somebody has to coordinate them: split the work, keep
the agents from overwriting each other, check what they wrote, put the parts
together, and know at every moment what is done and what is stuck.

tower does that coordination:

- **You say what to build.** A written plan is the only thing you hand over.
- **Agents build it at the same time.** Up to four, each with its own tasks
  and its own copy of the code.
- **The work is checked twice.** Every task is reviewed before it counts as
  done. At the end, agents that wrote none of the code check the whole result.
- **A stuck agent asks you.** It stops and says what it needs, and the board
  shows it in red.
- **You keep the decisions.** The run ends in a pull request: the finished
  change, laid out for a person to read and approve. Nothing is published
  before you say yes.

The name is an airport's control tower. It does not fly the planes. It knows
where each one is, and it tells you which one needs you.

## Who does what

| Who              | What they do                                                                                                               |
| ---------------- | -------------------------------------------------------------------------------------------------------------------------- |
| You              | Say what to build, answer a stuck agent, decide what to fix after the last check, read the pull request.                   |
| The orchestrator | The agent that leads. It hands out the tasks, merges finished work and opens the pull request. It never writes code.       |
| The lanes        | Up to four agents (A to D) that write the code: Claude Code, Codex or Cursor. Each works through its own tasks, in order.  |
| The Reviewers    | Fresh agents that wrote none of the code. They check the whole result and report what they find. They change nothing.      |
| tower            | The board and the record. The agents report to it, and it shows every task, who has it and how far it is. It only watches. |

## Reading the board

The board speaks air traffic control, because a task's life is a flight: it
departs, is reviewed on approach, and lands. `tower --plain` shows plain words
instead.

| The board says             | It means                        |
| -------------------------- | ------------------------------- |
| runway                     | a lane: one agent and its tasks |
| on the ground              | not started                     |
| airborne                   | an agent is working on it       |
| on approach, on final      | in review                       |
| go around                  | sent back to be fixed           |
| landed                     | done and committed              |
| holding short, squawk 7700 | stuck: the agent needs a person |
| field closed               | the run is over                 |

The rest of this page is for people who run tower.

## How a run goes

The plan is split into lanes: groups of tasks, each worked in order by one
agent, the lane's executor. The orchestrator is another agent; it never
implements.

1. Write a spec: what to build, as an issue or a file.
2. `/tower:spec-to-plan <spec>` slices it into tasks, groups them into lanes
   with their merge points, and writes `plan.md`. It writes no code.
3. `/tower:orchestrate <plan.md>`, from a pane in [herdr](https://herdr.dev)
   (a terminal for running coding agents side by side) or a chat in Orca (a
   desktop app that runs coding agents in worktrees), opens the run. Each lane,
   up to four (A to D), gets an executor: Claude Code, Codex or Cursor
   (`cursor-agent`). One run can mix them. Lane A works in your checkout, lanes
   B to D each in a worktree. The executors implement and report each task to
   tower.
4. Every task is reviewed inside its lane, for the spec and for quality,
   before it is committed. The orchestrator merges a lane as soon as it
   reports ready, and moves tasks nobody started to a lane that is free.
5. Preflight checks the whole branch: semgrep and gitleaks on the diff, the
   repo's full test suite, then two Reviewers, fresh agents that wrote none of
   the code. You get their findings in one table. Your one reply approves the
   fixes, the push and the pull request, a draft by default.

With no plan, `/tower:orchestrate` alone opens the run, and you say what to
build. Either way, the record of the run is tower's board and transcript.

Each stage is a switch: a Reviewer for every lane before it merges, an
orchestrator that triages the findings alone, no pull request. See
[the run switches](docs/orchestrate.md#run-switches).

## What you see

The console shows the board, every task with its lane, status, phase and
model, and the run's transcript below it. You leave it open for hours. It is
read-only: it starts nothing and sends nothing, so closing it only makes you
blind; the run goes on. `NO_COLOR` is respected.

The recording above puts a run on one screen. A real run in herdr keeps the
orchestrator and the console in one tab and the lanes in a second;
[docs/orchestrate.md](docs/orchestrate.md#the-layout) draws both layouts.
`demo/record.sh` records it again.

## Without herdr or Orca

`/tower:run` is a lighter orchestrator for runs outside both. You start the
executor sessions yourself, in whatever tool you use; it briefs them, watches,
and closes the run. It does not review, merge or open a PR. The skills use the
open Agent Skills format. They are tested with Claude Code, and
`/tower:orchestrate` can also run Codex and Cursor lanes.
[docs/orchestrate.md](docs/orchestrate.md) covers the user contract (your run
defaults for every repo) and the opt-in credit guard.

Or use the CLI on its own: `tower init` from a plan, `tower brief` for each
executor, `tower` to watch. Executors report with `tower task`, `tower block`
and `tower note`. See [docs/cli.md](docs/cli.md).

## Install

tower has two parts: the CLI and the skills. Install the CLI one of three
ways, then the skills. You never need Bun to use tower.

**From git**, with Node ≥ 22.12 and nothing else. This installs the current
version, 0.6.0, the one this page describes:

```sh
npm install -g github:phutschi/tower
```

tower is not on the npm registry yet.

**A release binary** (macOS and Linux, arm64 or x64, no runtime needed). Each
release carries `tower-<os>-<arch>` and a `SHA256SUMS` to check it against.
The latest release is v0.5.0; 0.6.0 has no release yet, so for 0.6.0 install
from git. Set `bin` to yours (`tower-darwin-arm64`, `tower-darwin-x64`,
`tower-linux-x64` or `tower-linux-arm64`); the binary is installed only if its
checksum matches:

```sh
v=v0.5.0; bin=tower-darwin-arm64
curl -fLO https://github.com/phutschi/tower/releases/download/$v/$bin
curl -fLO https://github.com/phutschi/tower/releases/download/$v/SHA256SUMS
shasum -a 256 -c --ignore-missing SHA256SUMS &&
  mkdir -p ~/.local/bin && install -m 755 "$bin" ~/.local/bin/tower
```

On Linux, check with `sha256sum -c --ignore-missing SHA256SUMS` instead. Put
`~/.local/bin` on your `PATH` if it is not.

**From a clone** (`git clone https://github.com/phutschi/tower`),
`./install.sh` installs the plugin and links the skills for Codex. It needs
herdr or Orca, git, python3 and node, and stops if one is missing. When tower
is missing it fetches and checks the release binary of the clone's version.
That is 0.6.0, which has no release yet: install tower from git first.

**The skills** ship as a plugin for Claude Code and Cursor:

```text
/plugin marketplace add phutschi/tower
/plugin install tower@phutschi-tower
```

In Cursor: **Settings → Plugins → Add marketplace from GitHub** →
`phutschi/tower`, then enable **tower** (Cursor reads `.cursor-plugin/`; a
clone's `./install.sh` also links the kit into `~/.agents/skills` for Codex and
cursor lanes).

## Docs

- [docs/orchestrate.md](docs/orchestrate.md): a run in herdr or Orca, step by
  step, and the switches.
- [docs/cli.md](docs/cli.md): the commands, the screen, how the record works.
- [docs/agents.md](docs/agents.md): pointing your agents at tower.
- [docs/plan-format.md](docs/plan-format.md),
  [docs/protocol.md](docs/protocol.md), [docs/themes.md](docs/themes.md),
  [docs/recipes/](docs/recipes/), and the decisions in
  [docs/adr/](docs/adr/).
- [CONTEXT.md](CONTEXT.md): the words tower uses.

## Contributing

Start with [CONTRIBUTING.md](CONTRIBUTING.md); agents working on tower read
[AGENTS.md](AGENTS.md). You need Bun for the CLI, and shellcheck for the kit.
`bun run check`, `./test.sh` and shellcheck are what CI runs. Every change goes
through a pull request, never straight to `main`.

## License

MIT © Philipp Wruck
