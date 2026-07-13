# agent-kit

The universal "how I work with agents" layer for Kognido Studio projects —
the portable half of the split required by the Agent Coworking Requirements
spec (§14). It carries everything that is true of *any* project: the AI-usage
tier taxonomy, operational rules (decision rule, modes, policy consultation,
ledgers, safety), ledger formats, mode tooling for Claude Code / OpenCode /
Codex, and drift tooling.

Per-project bindings (the engine MCP bridge, engine conventions,
`project-architecture.md`) live in each project, not here.

## Contents

```
docs/
  agent-context.md        canonical: AI-usage tiers + mode discipline
  agent-operations.md     canonical: operational rules (distilled from the spec)
  inception-checklist.md  canonical: project inception checklist (manifesto, tiers, disclosure, ensembles)
templates/
  AGENTS.md               thin native config for Codex + OpenCode (fill <placeholders>)
  CLAUDE.md               thin native config for Claude Code
  design-context.md       thin per-project design-philosophy + AI-policy template (fill <placeholders>)
  design-contexts/        preset library — copyable design-context.md starting points (The Pattern's is the first)
  opencode.json           OpenCode instructions wiring
  ledgers/                three empty ledgers, each with its format spec in its header
  mode-contracts/         the five mode contracts — the single source for mode text
  claude-commands/mode/   generated: Claude Code /mode:* slash commands
  opencode-agents/        generated: OpenCode mode agents (deliberation cannot edit)
  codex-prompts/          generated: Codex /mode-* custom prompts (installed to ~/.codex/prompts)
tools/
  kit-sync.sh             instantiate/update the kit in a project
  check-drift.sh          drift lint (copied into projects as tools/agent/check-drift.sh)
```

`agent-coworking-requirements.md` (the spec) and
`agent-coworking-implementation-plan.md` (the design this kit implements)
are kept at the repo root for reference; they are not loaded into agent
context routinely — `docs/agent-operations.md` is their operational
compression.

## Instantiating into a project

```sh
tools/kit-sync.sh /path/to/project          # copy/refresh kit-managed files
tools/kit-sync.sh --dry-run /path/to/project
```

`kit-sync.sh` copies the kit-managed files, regenerates the three mode-file
sets from `templates/mode-contracts/`, writes `docs/agent/.kit-manifest`
(sha256 per kit-managed file), installs the Codex prompts to
`~/.codex/prompts/`, and installs an optional pre-commit drift hook. It is
idempotent. Fillable files (`AGENTS.md`, `CLAUDE.md`, `opencode.json`,
`docs/agent/design-context.md`) and ledgers are created only if absent — sync
never clobbers filled placeholders or accumulated ledger entries. (Exception: `CLAUDE.md`'s `SUPERPOWERS
PRECEDENCE` marker block is kept in sync like the mode contracts, without
touching the rest of the file.)

After first sync in a new project: fill the `<PROJECT-SPECIFIC>` placeholders
in `AGENTS.md` and `docs/agent/design-context.md`, and grow
`docs/agent/project-architecture.md` from the first Deliberation sessions.
For `design-context.md` specifically, use `docs/agent/inception-checklist.md`
(scaffolded by the same sync) and the `templates/design-contexts/` preset
library rather than starting from a blank page.

## Editing a principle

Edit the one canonical file **in the kit** (`docs/`, `templates/mode-contracts/`,
or a template), then run `kit-sync.sh` per project. Never hand-edit a
kit-managed copy inside a project — `check-drift.sh` will flag it.
