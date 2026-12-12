# OmO standalone

[OmO](https://omo.dev) (`omo`, package `omo-ai` from llm-agents) is a
terminal coding agent: the OMO plugin running on the senpi engine, a fork
of pi. It is on trial next to herdr, in the `full` profile only. herdr
stays for `claude` and `codex`: omo shows one session per TUI. In herdr,
an omo pane shows as `pi` with its real state (working, done, blocked),
reported by omo itself (see "Session graph" for how).

An overview of the whole AI workflow, and of every file behind it, is in
[modules/homes/ai/README.md](../modules/homes/ai/README.md).

What Nix provides, and what stays imperative:

| | Nix (repo) | By hand, once per machine |
|---|---|---|
| omo | binary (`homes/ai/omo.nix`) | sign-ins, default model |
| omo-graph | script (`homes/ai/omo-graph.nix`) | nothing |
| config | nothing | `~/.omo/omo.jsonc` if ever needed |

## Sign in

Claude needs no sign-in of its own: the launcher sets
`SENPI_CLAUDE_SDK_OAUTH_ENABLED`, so omo uses the machine's Claude Code login,
the same account and the same quota. An account stored by `/login` wins over
it; `/logout` goes back to Claude Code's.

There is no login subcommand. Sign-ins are slash commands inside `omo`:

1. For a separate Claude account only: `/login anthropic-subscription`, in the
   browser, or "Copy code login (headless)" over SSH.
   This provider drives the real Claude Code (the llm-agents `claude`, set
   by the package wrapper), so that Claude Code must be recent enough for
   the chosen model.
   Do **not** use `/login anthropic`: upstream says that route draws from
   extra usage and is billed per token, not against the plan.
2. `/login chatgpt-subscription`, browser login or device code for a
   headless machine. omo keeps its own token; it does not read
   `~/.codex/auth.json`.
3. `/model` to pick a model; Ctrl+S in the picker makes it the default.

Check:

```bash
omo auth check --provider anthropic-subscription
omo auth check --provider chatgpt-subscription
omo doctor
```

Tokens live in `~/.omo/agent/auth.json` (mode 0600), never in the repo.
`/logout` removes one.

## State and config

Everything is under `~/.omo`, not XDG: `agent/` holds `auth.json`,
`settings.json`, sessions and logs; `memory/` holds agent memory.
home-manager sets the ReUI and Runpod servers in `agent/mcp.json`
(`homes/ai/reui.nix` and `homes/ai/runpod.nix`) and keeps the rest of that file. rea stays out of
omo (`homes/ai/rea.nix`): omo re-listed its 255 tools every few seconds.
`settings.json` is rewritten by omo itself
(`/model`, `/settings`), and the migrations that run at startup rewrite
`~/.omo/omo.jsonc` and refuse a symlink, so neither is linked from the
repo. omo runs with no `omo.jsonc` at all.

omo reads `~/.claude/rules/` and, when there is no
`~/.config/opencode/AGENTS.md`, `~/.claude/CLAUDE.md` as global rules, so
the Claude Code instructions apply in its sessions too. On first launch it
runs an onboarding chat, and it asks before trusting a folder with
project-local settings or skills.

The package wrapper sets `OMO_SEND_ANONYMOUS_TELEMETRY=0`, which turns off
OmO's PostHog usage telemetry.

## Desktop control on NixOS

The desktop profile includes `desktop-agent-runtime`, which enables
`programs.nix-ld` and supplies the GCC runtime. OmO downloads and verifies
its own desktop engine; the generic Linux executable needs this loader.
Without it, the engine exits with code 127 before its protocol handshake.
The configuration takes effect after a system switch.

The loader does not grant capture or input permissions. In the graphical
session, check `/computer status` and approve any desktop portal prompt.
Over SSH, the engine must reach the same user's graphical session bus and
Wayland socket. Do not copy browser cookies or disable the emergency stop
to work around missing permissions.

Playwright and desktop control are separate routes. An automation browser
does not automatically have the login state of the existing Zen window.

## Coordinator of herdr-projects

OmO is the default coordinator of herdr-projects projects: a `pi` on
`PATH` (`homes/ai/omo-pi.nix`) execs omo, since herdr starts the `pi` agent
kind by running `pi`. The coordinator's standing rule (resolve finished
threads, bring them back on request) is global, in
`~/.claude/rules/herdr-projects-coordinator.md`. See docs/herdr.md.

## Session graph

With the `anthropic-subscription` provider, omo runs real Claude Code
processes: its main Claude and short-lived helpers (a Haiku scout, say).
`homes/ai/omo.nix` runs them as `omo-claude` (the same claude-code, under
another name). As `claude`, herdr would spot them in the pane, contradict
omo's own `pi` report and show an idle `claude` instead.

omo's report carries no session herdr keeps (herdr only keeps one from its
own integrations, and omo reports as `custom:senpi`), and its Claude
children start with `--setting-sources=`, so none of the user settings
apply, herdr's session hook included. zoetrope's `prefix+shift+z` has
nothing to open in an omo pane, and herdr-projects cannot resume an omo
coordinator.

The transcripts are ordinary Claude Code sessions in `~/.claude/projects/`,
and the session id is on each child's command line (`--session-id`, or
`--resume` for a resumed one; a fork takes the newest transcript of its
folder). `omo-graph` looks
there and in herdr's own record of every claude and codex pane, so one
pane shows every live session: herdr-projects threads, plain `claude` or
`codex` panes, and omo's children.

```bash
omo-graph      # the list, most recent first; a number opens that graph,
               # q in the graph comes back to the list, a = auto-follow
omo-graph -a   # follow the newest session, switch when a new one starts
omo-graph -l   # print the list and exit
```

Each graph follows its session live. omo's own turns (its pi-format
sessions in `~/.omo/agent/sessions/`) and a ChatGPT-provider run have no
graph: zoetrope reads only Claude Code and Codex transcripts.

## Updates

llm-agents packages omo-ai from its npm `beta` tag, so any `lock.yml` run
that moves `llm-agents` can bring a new beta, and a new `claude-code`,
which the wrapper uses.

Remove: drop `home-omo` from `profiles/ai-headless.nix`, then delete `~/.omo`.
