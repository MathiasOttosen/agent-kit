# Implementation Plan: AI-Agent Coworking Setup

**Status:** Design plan for execution by Claude Code / Codex / OpenCode. Not an implementation.
**Inputs:** `agent-coworking-requirements.md` (the spec), `agent-context.md` (canonical manifesto + tiers).
**Date:** 2026-07-04

---

## 0. Scope, Assumptions, and How to Execute This Plan

This plan satisfies the five deliverables named in Section 15 of the spec: config wiring (§1–2 below), ledger formats (§3), the mode mechanism (§4), the Godot MCP bridge recommendation (§5), and sequencing (§6).

**Greenfield vs. retrofit — resolved explicitly, as the spec demands:** this plan assumes **both**, structured as *retrofit-first*. The universal layer is built as a small standalone template repository (the "agent-kit"), then bound onto The Pattern as a retrofit (Phase 1–4). A future greenfield project instantiates the same kit, which collapses most phases into a copy step (§6.7). Nothing in this plan is The-Pattern-only except where marked `[per-project]`.

**Execution notes for the implementing tool:**
- Execute phase by phase, in order, on a feature branch per phase (`feat/agent-setup-phase-N`), per Section 13 of the spec.
- Every template in this document is meant to be created verbatim except where a `<placeholder>` marks something to fill in. Do not restyle, summarize, or "improve" template text — consistency across tools is the point.
- Phase 1's debt backfill (§6.3) is the one step that requires interactive adjudication with Mathias. Do not resolve inventory items unilaterally.
- Where this plan says "confirm at install time" (only in §5, tool names), that is a lookup, not a judgment call.

---

## 1. Layer Topology: Universal Kit + Per-Project Binding

The spec's Section 14 requires an explicit split between a portable "how I work with agents" layer and a per-project binding. The concrete shape:

```
agent-kit/                          ← standalone git repo (the universal layer)
├── docs/
│   ├── agent-context.md            ← canonical: manifesto + tiers (already exists; moves here)
│   └── agent-operations.md         ← canonical: operational rules distilled from the spec (§1.2)
├── templates/
│   ├── AGENTS.md                   ← thin native config template (§2.2)
│   ├── CLAUDE.md                   ← thin native config template (§2.3)
│   ├── opencode.json               ← OpenCode config template (§2.4)
│   ├── ledgers/
│   │   ├── PLACEHOLDER_DEBT.md     ← empty ledger with header + format spec (§3)
│   │   ├── OPEN_EXPERIMENTS.md
│   │   └── INPUT_WORKAROUNDS.md
│   ├── claude-commands/mode/       ← five slash-command files (§4.3)
│   ├── opencode-agents/            ← five mode agent files (§4.4)
│   └── codex-prompts/              ← five mode prompt files (§4.5)
├── tools/
│   ├── check-drift.sh              ← drift lint (§2.6)
│   └── kit-sync.sh                 ← copies kit-managed files into a project + records manifest (§2.7)
└── README.md                       ← what the kit is, how to instantiate it into a project
```

Per project (The Pattern now; any project later):

```
<project>/
├── AGENTS.md                       ← from template; read natively by Codex + OpenCode
├── CLAUDE.md                       ← from template; @-imports for Claude Code
├── opencode.json                   ← from template
├── docs/agent/
│   ├── agent-context.md            ← kit-managed copy (never hand-edited in-project)
│   ├── agent-operations.md         ← kit-managed copy (never hand-edited in-project)
│   ├── project-architecture.md     ← [per-project] the third canonical component (Phase 4)
│   ├── .kit-manifest               ← sha256 of kit-managed files at last sync (§2.7)
│   └── ledgers/
│       ├── PLACEHOLDER_DEBT.md
│       ├── OPEN_EXPERIMENTS.md
│       └── INPUT_WORKAROUNDS.md
├── .claude/commands/mode/          ← kit-managed
├── .opencode/agent/                ← kit-managed
└── tools/agent/check-drift.sh      ← kit-managed
```

Codex mode prompts live in `~/.codex/prompts/` (Codex reads custom prompts from the home directory, not the repo), installed once per machine by `kit-sync.sh`.

**Why copies instead of a submodule or symlinks:** the spec's one-source-of-truth requirement is about *guidance not forking*, not about physical file identity. Copies keep every project self-contained (clonable on a new machine or during low-connectivity travel with zero external state), and the `.kit-manifest` checksum turns "did a copy drift from the kit" into a mechanical check rather than a judgment call. Updating a principle still means editing one file — in the kit — then running `kit-sync.sh` per project, which is one command, not a re-edit.

### 1.2 `agent-operations.md` — the second canonical document

`agent-context.md` deliberately covers only philosophy and tiers; the spec itself says the pause/flag response mapping and other *agent behavior* live outside it. That behavior still needs one canonical home so the native configs can stay thin. `agent-operations.md` is that home. It is a distillation, not a copy, of the requirements spec — roughly 2–3 pages containing, verbatim where the spec resolved a judgment call:

1. **The Core Directive** (spec §1) — one paragraph: active collaborator, minimized idea-to-feedback time.
2. **The Shared Decision Rule** (spec §2) — quoted exactly: *"If this turns out to be wrong, is correcting it a small edit or a real cost?"* plus the small-edit/real-cost responses and the definition of real cost.
3. **Tier response mapping** (spec §4): Tier 0/1 proceed; Tier 2 general flag-and-proceed; Tier 2 high-end and Tier 3/4 pause-and-present-tradeoff. With the explicit note that `agent-context.md` Part 2 is authoritative for what the tiers *are*, and the fallback heuristic (spec §6).
4. **Ledger protocol** (spec §5/7/8): the three ledgers, the entry-at-creation-time rule, the cross-referencing rule, and a pointer to the format spec embedded in each ledger file's header.
5. **Mode protocol** (spec §9): the five modes with their one-paragraph contracts, and the state-and-proceed vs. ask-when-ambiguous inference rule (§4.1 below).
6. **Architectural stewardship** (spec §7): the fit question, the non-trivial-complexity definition (verbatim — it was resolved explicitly for a reason), friction-is-a-signal, pruning.
7. **Input workaround rule** (spec §8): the "would this code exist if the input were correct?" test, verbatim.
8. **Mess prioritization** (spec §10): surface-and-propose, basis-must-be-stated.
9. **Safety** (spec §13): feature branches, snapshot-before-destructive, self-review pause on force-push/delete/schema-break.
10. **Tool-role defaults** (spec §12) and the one-line "using X because Y" session note.
11. **Drift rule** (spec §3): if loaded instructions contradict `agent-context.md` or another tool's stated conventions, flag it; never silently pick a version.

The implementing tool should draft this file directly from the spec sections cited, preserving the spec's explicit resolutions word-for-word wherever a judgment call was pre-resolved. The full requirements spec itself is *not* loaded into agent context routinely — it is the requirements source, kept in the kit repo for reference; `agent-operations.md` is its operational compression.

---

## 2. Native Config Wiring (spec §3)

### 2.1 The load-guarantee problem, stated honestly

The three tools have unequal mechanisms, so the wiring must not pretend they're symmetric:

| Tool | Native file | Can it *guarantee* loading an external file? |
|---|---|---|
| Claude Code | `CLAUDE.md` | **Yes** — `@path` imports are expanded into context at session start |
| OpenCode | `AGENTS.md` + `opencode.json` | **Yes** — `opencode.json` supports an `instructions` array of files loaded into context |
| Codex CLI | `AGENTS.md` | **No import mechanism** — AGENTS.md is a flat file; external reads are directive-driven (the agent must obey a "read this file" instruction) |

The design therefore uses guaranteed loading where it exists and a hardened directive where it doesn't, with a verification step (§6, Phase 1 acceptance) that empirically tests whether Codex actually loaded the canonical content.

### 2.2 `AGENTS.md` (repo root) — template

Read natively by Codex and OpenCode. Kept under ~35 lines total so the read directive isn't buried. Contains **zero** duplicated guidance — pointers plus tool-agnostic repo mechanics only:

```markdown
# Agent Instructions — <PROJECT NAME>

## Required reading — do this before any other work
1. Read `docs/agent/agent-operations.md` in full (operating rules: decision rule,
   modes, tiers response mapping, ledgers, safety).
2. Read `docs/agent/agent-context.md` in full (design manifesto and AI-usage
   tiers — this file is AUTHORITATIVE over any summary of it anywhere else).
3. Read `docs/agent/project-architecture.md` (project-specific architecture).

If anything you were loaded with contradicts those files, flag the contradiction
explicitly before proceeding. Do not silently prefer either version.

## Session opening protocol
- Declare your operating mode (see agent-operations.md §Modes) as a one-line
  statement before doing work. If the mode is ambiguous, ask.
- State tool-role rationale in one line: "using <tool> because <reason>".

## Repo mechanics
- Work on feature branches / worktrees, never directly on main.
- Branch naming: `exp/EXP-###-slug` for experiments (### = open-experiments
  ledger ID), `feat/…`, `fix/…`, `chore/…` otherwise.
- Ledgers live in `docs/agent/ledgers/`. Entry formats are specified in each
  ledger file's header.
- <PROJECT-SPECIFIC: build command, test command, engine version>
```

### 2.3 `CLAUDE.md` (repo root) — template

```markdown
@AGENTS.md
@docs/agent/agent-operations.md
@docs/agent/agent-context.md
@docs/agent/project-architecture.md

# Claude Code specifics
- Mode slash commands: /mode:deliberation, /mode:experimentation,
  /mode:solidification, /mode:maintenance, /mode:implementation.
- Deliberation mode: also enter Plan Mode (shift+tab) for hard enforcement.
- Godot MCP bridge: use only the allowlisted tool set (see .claude/settings.json);
  do not request additional bridge tools without flagging why.
```

Claude Code expands all four imports at session start, so Claude gets the canonical content inlined with no reliance on directive-following. The `@AGENTS.md` import is redundant with the other three for guidance but carries the repo-mechanics section, and keeps the two files from drifting on mechanics.

### 2.4 `opencode.json` (repo root) — template

```json
{
  "$schema": "https://opencode.ai/config.json",
  "instructions": [
    "docs/agent/agent-operations.md",
    "docs/agent/agent-context.md",
    "docs/agent/project-architecture.md"
  ]
}
```

OpenCode also reads root `AGENTS.md` natively, giving it the repo mechanics. Mode agents go in `.opencode/agent/` (§4.4). Note: OpenCode falls back to reading `CLAUDE.md` when no `AGENTS.md` exists; since both exist here, `AGENTS.md` wins and no double-loading occurs — but the implementer should verify OpenCode does not *also* expand Claude-style `@` imports from any fallback path (behavior has shifted across versions; if it does, no harm — content is identical — but note it in the Phase 1 report).

### 2.5 Codex CLI wiring

Codex reads root `AGENTS.md` natively (project-level, layered over any `~/.codex/AGENTS.md`). Its canonical-content load is directive-driven via §2.2's "Required reading" block. Two hardening measures:

1. Keep `~/.codex/AGENTS.md` (global) **empty or absent** for this workflow, so nothing global contradicts the project file.
2. **Acceptance test (Phase 1):** start a fresh Codex session in the repo and ask it to quote one distinctive line each from `agent-context.md` and `agent-operations.md`. If it cannot, the directive isn't being followed and the fix is to check current Codex config options for an instructions-file mechanism (the config surface changes frequently; do the lookup at implementation time rather than trusting this document) — or, worst case, inline `agent-operations.md`'s decision rule and mode protocol into `AGENTS.md` as a *marked, kit-managed* block that `kit-sync.sh` regenerates, so it can never silently drift by hand-editing.

### 2.6 Drift detection — `tools/agent/check-drift.sh`

The spec makes drift detection a requirement. Two complementary mechanisms; this script is the mechanical one (the behavioral flag-on-contradiction rule in `agent-operations.md` item 11 is the other):

The script checks, and exits non-zero with a specific message on failure:

1. **Pointer integrity:** `CLAUDE.md` contains all four `@` imports; `AGENTS.md` contains the three required-reading paths; `opencode.json` `instructions` lists the three canonical files.
2. **Thinness budget:** `AGENTS.md` ≤ 45 lines, `CLAUDE.md` ≤ 25 lines. Exceeding the budget is the smell that guidance is being duplicated into a native config instead of edited in the canonical files. (Budget is a tripwire, not a law — the failure message says "move content to the canonical docs or consciously raise the budget in this script with a comment saying why".)
3. **Kit-copy integrity:** sha256 of `docs/agent/agent-context.md`, `docs/agent/agent-operations.md`, and each kit-managed file matches `docs/agent/.kit-manifest`. Mismatch message distinguishes "project copy was hand-edited (revert or upstream the edit to the kit)" from "kit updated, run kit-sync".
4. **Ledger/branch coherence** (supports spec §10): every `exp/EXP-###-*` branch or worktree has a matching **open** entry in `OPEN_EXPERIMENTS.md`, and every open entry with a `Location:` branch has that branch existing. Mismatches are listed with the specific basis ("branch exp/EXP-014-… exists but EXP-014 is marked resolved"), which is exactly the checkable-basis form spec §10 demands.

Run: manually in Maintenance mode, and as an optional pre-commit hook (installed by `kit-sync.sh`, skippable with `--no-verify` — it must never block an experiment mid-flight; it exists to be noticed, not to gate).

### 2.7 `kit-sync.sh`

Copies kit-managed files from the kit repo into a project, writes `.kit-manifest` (sha256 per file), installs Codex prompts to `~/.codex/prompts/`, installs the pre-commit hook if absent. Takes the project path as its argument. Idempotent. This is the entire "start a new project without rebuilding the universal layer" mechanism the spec's §14 asks for.

---

## 3. Ledger Formats (spec §5, §7, §8)

### 3.1 Shared grammar

One format across all three ledgers, so agents learn it once. Design constraints that drove it: agent-writable without tooling (plain markdown), greppable (stable field labels), diff-friendly (append-mostly), cross-referenceable (immutable IDs), and human-scannable months later.

- **IDs:** `PD-###` (placeholder debt), `EXP-###` (open experiments), `WK-###` (input workarounds). Zero-padded to 3, assigned sequentially, **never reused**, immutable even after resolution.
- **Entries:** one `## [ID] short title` heading + labeled bold fields. Multi-line field values are fine (that's why this isn't a table).
- **Status vocabulary** (exactly these, so state is machine-scannable):
  - `open`
  - `deferred — until <concrete trigger or date>, decided <date>` (deliberate deferral per spec §10 must be a stated choice; the trigger makes it checkable)
  - `resolved — <outcome>, <date>`
- **Lifecycle:** entries are created at the moment the debt/experiment/workaround comes into existence (spec §5: creation time, not discovery time). Only `Status`, `Linked`, and an appended `Resolution note` may be edited after creation; everything else is a historical record. Resolved entries are **moved to a `## Resolved` section** at the bottom of the same file, never deleted — the resolution history is itself project memory.
- **Cross-referencing** (spec §5's explicit rule): when one piece of work has entries in two ledgers, each entry's `Linked:` field carries the other's ID. Resolving one entry requires checking its `Linked:` field and stating, in the resolution note, whether the linked entry is also resolved or explicitly remains open.
- Each ledger file opens with a short header comment containing its own format spec and status vocabulary, so an agent that opens only the ledger still writes conformant entries.

### 3.2 `PLACEHOLDER_DEBT.md` — entry template

```markdown
## [PD-006] Placeholder ambient drone for void space
- **Status:** open
- **Created:** 2026-07-12 (Experimentation session)
- **Tier:** 2 — general (ambient), flag-and-proceed per operations doc
- **What it is:** AI-generated 40s ambient loop, `assets/audio/void_amb_ph.ogg`
- **Why created:** needed any audio bed to test whether tick-boundary silence reads
  as intentional; audio content itself is not the hypothesis
- **Replacement requires:** human-made or heavily human-directed ambient bed of
  comparable length; must preserve the silence window at tick boundaries
- **Linked:** EXP-014
```

Fields map 1:1 to spec §5's "what it is, why it was created, what replacing it requires", plus tier (which encodes the disclosure obligation and the response mapping that was applied) and the link.

### 3.3 `OPEN_EXPERIMENTS.md` — entry template

```markdown
## [EXP-014] Tick-boundary silence as legibility signal
- **Status:** open
- **Opened:** 2026-07-12 (Experimentation mode)
- **Hypothesis:** a full audio dropout at each tick boundary makes the observer
  blink legible without any visual tutorialization
- **Solidify means:** promote dropout into the audio bus architecture as a
  first-class tick-synced duck; refit existing ambient layers to respect it
- **Discard means:** delete `exp/EXP-014-tick-silence` branch; remove the bus
  hack in `audio/TickDuck.gd`; PD-006 becomes unlinked and needs its own decision
- **Location:** branch `exp/EXP-014-tick-silence`; touches `audio/`, `core/tick/`
- **Linked:** PD-006
```

The `Solidify means / Discard means` pair is spec §7's requirement made concrete — nothing sits in "is this permanent?" ambiguity because both exits are written down at open time. `Location` is what makes the drift script's branch/ledger coherence check (§2.6.4) possible.

### 3.4 `INPUT_WORKAROUNDS.md` — entry template

```markdown
## [WK-003] Scholar sprite sheet off-grid frames
- **Status:** open
- **Created:** 2026-07-20 (flag-and-proceed; workaround is 6 lines, isolated)
- **Input:** `assets/sprites/scholar_walk.png` (supplied)
- **Defect:** frames are 34×30px; animation pipeline requires fixed 32×32 grid
- **Workaround does:** per-frame crop+recentre in `SpriteImporter.gd`, applied
  only to this sheet via filename match
- **Source fix looks like:** re-export from Aseprite with canvas 32×32 per frame;
  workaround then deletes cleanly (single function, single call site)
- **Decision:** flagged and proceeded same turn per shared decision rule
  (small edit); pause not required
```

The `Decision` field records *which branch of the shared decision rule was applied*, which keeps the escalation behavior auditable across sessions — the consistency the spec's §2 says is itself a requirement.

---

## 4. Operating Mode Mechanism (spec §9)

### 4.1 The portable layer (primary)

The mode protocol is a **typed convention, defined once in `agent-operations.md`**, tool-independent, so it survives any tool being swapped out:

- A session (or a mid-session shift) may open with a literal line: `MODE: Deliberation` (or Experimentation / Solidification / Maintenance / Implementation).
- If no `MODE:` line is present, the agent applies the spec's inference rule verbatim: clear signal → one-line declaration ("Operating in Experimentation mode.") and proceed, absence of correction = confirmation; no clear signal or plausibly multiple modes with materially different behavior → ask which mode before proceeding.
- Mode contracts (one short paragraph each in `agent-operations.md`) restate the spec's definitions, including the two load-bearing rules: Deliberation writes **no** code even when implementation becomes obvious, and every experiment opened in Experimentation mode gets an `EXP-###` entry before code is written, not after.

The per-tool mechanisms below are conveniences and *enforcement* on top of this convention — they inject the same contract text, sourced from the same kit templates, never restated ad hoc.

### 4.2 Contract text — single source

The five mode-contract paragraphs are written once in the kit at `templates/mode-contracts/` (five small `.md` fragments). The Claude command files, OpenCode agent files, and Codex prompt files each embed the corresponding fragment; `kit-sync.sh` regenerates all three sets from the fragments, so editing a mode's contract remains a one-file edit.

### 4.3 Claude Code: slash commands

Five files at `.claude/commands/mode/<mode>.md` → invoked as `/mode:deliberation` etc. Each file: the mode contract fragment + "declare this mode in one line, then proceed under its contract for the rest of the session unless a new /mode command or MODE: line supersedes it." The deliberation command additionally instructs: "recommend the user enable Plan Mode now for hard enforcement; do not use file-editing tools regardless."

### 4.4 OpenCode: mode agents (the hard-enforcement case)

Five primary agents at `.opencode/agent/<mode>.md`. This is the one tool where a mode can be *mechanically* enforced rather than promised: the `deliberation` agent's config **denies edit/write and mutating bash permissions**, so "does not write code in this mode" is a property of the session, not a behavior hoped for. `experimentation` and `implementation` get full tools; `maintenance` gets full tools plus a prompt emphasis on the drift script and the §10 mess scan; `solidification` gets full tools plus the fit-question emphasis. Each agent's prompt = the contract fragment.

### 4.5 Codex CLI: custom prompts

Five files at `~/.codex/prompts/mode-<mode>.md` → invoked as `/mode-deliberation` etc., installed per-machine by `kit-sync.sh`. Same fragments. Codex has no permission-level enforcement here; the contract text plus the declaration convention is the mechanism, consistent with the spec's note that the mechanism is implementation as long as the declare/ask behavior holds.

---

## 5. Godot MCP Bridge Recommendation (spec §11)

### 5.1 Requirements restated as evaluation criteria

From spec §11: (a) run the project and read **real** errors/debugger state; (b) support **behavioral** verification — screenshots, playthrough traces, state inspection over time — not only value-level tests; (c) the **smallest tool surface that closes the loop**, verified against a real task before being trusted; (d) test frameworks agent-runnable headlessly (GUT, already covered by the existing `godot-testing` skill).

### 5.2 The 2026 landscape (researched July 2026, not from memory)

The space split into four tiers since 2025:

1. **File-level MCP servers** — parse `.tscn`/`.gd` as text: Coding-Solo's `godot-mcp` (also launches editor, runs projects, captures debug output via CLI — so it is slightly more than pure file-level), bradypp's variant, and others. Small, open, editor-agnostic; but no screenshots, no input simulation, no live scene state.
2. **Editor-bridge MCP servers** — a GDScript editor plugin + MCP server pair exposing the *live* editor and running game: **GDAI MCP** (free; runs the game, reads errors, takes automatic screenshots of editor and running game, simulates keyboard/input actions) and **godot-ai** by dlight (MIT, launched April 2026; Python FastMCP server + GDScript plugin; ~150 operations, with a paid "Pro" variant at 162 tools and a 76-tool Lite mode; supports routing multiple editors through one server).
3. **In-editor agents** — Ziva et al.: the agent lives inside Godot with its own model runtime.
4. **AI-native / hosted engines** — Summer Engine's hosted server bridging to its own engine build.

A caveat the implementer should carry: much of the public comparison content is vendor-authored (Summer Engine's roundups classify competitors as "file-level" in ways GDAI's own documentation contradicts; Ziva's comparison favors Ziva). The Phase 2 verification task exists partly to settle capability claims empirically — which the spec requires before trusting any bridge anyway.

### 5.3 Eliminations, with reasons

- **Ziva / in-editor agents:** the agent runtime lives inside the editor with its own model billing. Incompatible with the three-CLI orchestration model (Claude Code / Codex / OpenCode are the agents; the bridge must serve *them*), and a closed runtime conflicts with the multi-tool role assignment in spec §12.
- **Summer Engine hosted:** a hosted dependency and a different engine application. Fails the offline/low-connectivity constraint that motivates OpenCode's role (spec §12), adds a third-party availability dependency to the core loop, and moves work out of stock Godot.
- **dlight's godot-ai / Godot MCP Pro as-shipped:** 150+ tools (even Lite's 76) directly violates the spec's observed finding that large tool counts reduce agent focus. It remains the best *fork base* if a self-owned server is ever wanted (MIT, FastMCP — notably the same FastMCP approach previously planned in-house), but adopting it stock means adopting the maximal surface.
- **Pure file-level servers as the primary bridge:** they cannot do behavioral verification (no screenshots, no input, no live state), which is the specific repeated failure mode spec §11 was written against.

### 5.4 Recommendation

**Primary: GDAI MCP, with a client-side allowlist trimming it to a named core set of ~12–15 tools.**

Reasoning: it is the only free, actively maintained option that covers the full behavioral-verification requirement — run the game, read real errors, capture screenshots automatically, and drive input actions in the running game, which together enable exactly the "run the experience and observe it" loop the spec demands — while working identically as an MCP server for all three CLI clients. Its documented self-correction loop (read errors → edit → run → verify via screenshot) is the closed loop of spec §11 nearly verbatim. Its weakness relative to the spec is a moderately large default tool surface; that is fixed at the client rather than the server:

- **Claude Code:** allowlist the core set in `.claude/settings.json` permissions.
- **OpenCode:** per-agent `permission`/tools config, wildcard-denying the server then allowing the core set (mode agents can differ — `deliberation` denies the bridge entirely).
- **Codex:** MCP server config in `~/.codex/config.toml`; apply its current per-tool restriction mechanism (confirm exact syntax at install — this config surface moves fast).

**The core set** (functional names; map to GDAI's actual tool names at install and record the mapping in `project-architecture.md`): run project / stop project; read runtime errors + debug output; screenshot (editor and running game); simulate input action; read scene tree / node properties; read script; edit script; edit node property; save scene. Everything else stays off until a real task demonstrates a need, at which point adding a tool is a deliberate, logged decision — the same friction-is-a-signal posture as everywhere else in the spec.

**Secondary / fallback: Coding-Solo's `godot-mcp`.** Kept as the documented plan-B because it is headless-CLI-driven (no editor plugin to install or keep compatible), tiny (~14 tools), open source, and still closes a *partial* loop (run project + capture real debug output). It is the right bridge for low-connectivity or minimal-setup sessions and the fallback if GDAI's editor plugin ever breaks against a Godot upgrade mid-project. It does not satisfy behavioral verification on its own; sessions running on the fallback should say so and treat behavioral claims as inconclusive per spec §11's rounding rule.

**Editor plugin vs. file-level, answered directly** (the spec asks): a live editor plugin **is** required for this spec. File-level access satisfies code editing but not §11's behavioral-verification clause, and that clause is the load-bearing one — it exists because plausible-but-wrong code was the concrete repeated failure. The cost (a plugin in the project, one more moving part per Godot upgrade) is real and is why the fallback is specified rather than assumed.

**Testing (criterion d):** the bridge complements, not replaces, headless GUT runs (`godot --headless` via the existing `godot-testing` skill). Mechanical tests stay in GUT; the bridge is for the behavioral layer on top — consistent with the spec's "mechanical verification is not sufficient on its own."

### 5.5 Verification task (required before trusting the bridge — spec §11)

Phase 2 ends with this scripted task, run by Claude Code, results reported without rounding:

1. Launch/attach to The Pattern via the bridge; run the project; capture a screenshot of the room scene. **Pass:** screenshot is legible and current.
2. Introduce a deliberate runtime error (call a nonexistent method in a script on the main scene); run; read errors through the bridge. **Pass:** the actual error text and location come back through the bridge, not inferred.
3. Fix the error via the bridge's script editing; re-run; confirm clean via error read + screenshot.
4. Simulate one input action (any bound movement action) and capture a before/after screenshot pair. **Pass:** observable state change attributable to the input.
5. Run the GUT suite headlessly (outside the bridge) to confirm the two verification layers coexist.

Any step that fails or returns ambiguous output is reported as failed/inconclusive per the spec's rounding rule, and fixing it is prioritized as blocking Tier 0 infrastructure work — not routed around.

---

## 6. Sequencing Plan

### 6.1 Assumption, stated

Retrofit-first onto The Pattern (Phases 1–4 below), with the kit (Phase 0) making greenfield instantiation (§6.7) a copy step. Neither is silently assumed; both are covered.

### 6.2 Phase 0 — Build the agent-kit (universal layer)

Create the kit repo per §1's tree: move `agent-context.md` in unchanged; draft `agent-operations.md` per §1.2; write the templates (§2.2–2.4, §3's ledger headers, §4.2's contract fragments and the three generated sets); write `check-drift.sh` and `kit-sync.sh`.
**Tool:** OpenCode or Codex — routine, well-scoped Tier 0. Exception: drafting `agent-operations.md` is a fidelity-sensitive distillation; assign it to Claude Code, and note the assignment rationale per spec §12.
**Done when:** kit repo exists; `kit-sync.sh --dry-run` against a scratch directory produces the §1 per-project tree.

### 6.3 Phase 1 — Retrofit The Pattern: wiring, ledgers, debt backfill

Run `kit-sync.sh` into The Pattern; fill the `<placeholders>` in `AGENTS.md` (build/test commands, Godot version). Then the one interactive step: **the backfill inventory**, which is spec §10 applied to the retrofit itself. The agent inventories existing branches, worktrees, known placeholder assets (there are existing AI-touched placeholders in sound/art territory from the prototype phase), and unreconciled experimental structures; for each item it states the basis for calling it open/stale and proposes a ledger entry with a proposed status — Mathias adjudicates each. No unilateral deletion, no silent omission; a deliberately skipped item is recorded as `deferred` with its trigger.
**Tool:** Claude Code — judgment-heavy, sustained context.
**Done when:** drift script passes; the Codex quote-back acceptance test (§2.5) passes; all three ledgers exist with adjudicated backfill entries; a fresh session of each tool correctly declares a mode when given a clearly-signaled request.
**Why first:** ledgers must exist before any new Tier 2+ or experimental work occurs, because entry-at-creation-time is only satisfiable if there is somewhere to write the entry.

### 6.4 Phase 2 — Bridge install + verification

Install GDAI MCP (editor plugin into The Pattern, server into all three clients' MCP configs), apply the core-set allowlist per client, record the tool-name mapping in `project-architecture.md` (stub the file now if Phase 4 hasn't run), execute §5.5. If verification fails irrecoverably, fall back to Coding-Solo per §5.4 and log the capability gap as an open infrastructure item.
**Tool:** Claude Code — the verification requires behavioral judgment.
**Why second:** highest single-leverage item for the Core Directive (it *is* the feedback loop), but it depends on Phase 1's configs so bridge sessions already run under the full protocol.

### 6.5 Phase 3 — Mode tooling + hooks

Generate/install the slash commands, OpenCode agents, and Codex prompts from the fragments (mostly done by `kit-sync.sh` in Phase 1 — this phase verifies each tool's invocation end-to-end, including that OpenCode's deliberation agent genuinely cannot edit), and install the pre-commit drift hook.
**Tool:** OpenCode — routine Tier 0.

### 6.6 Phase 4 — `project-architecture.md` for The Pattern

The open gap named in `agent-context.md` itself. Produced through Deliberation-mode sessions (a live test of Phase 3's mechanism): current system inventory (tick system, sigil graph, dual-trace dialogue, verb menu, movement, entity personality), the conventions agents must respect (GDScript style, scene structure, the CLAUDE.md-router-era conventions worth keeping, the no-function-names-in-prompts preference), and how features attach to the architecture — the spec §7 container question, answered in writing. Deliberation with Claude produces the content; a short Implementation session writes the file.
**Can run in parallel with Phases 2–3;** it blocks nothing but improves every session that loads it.

### 6.7 Greenfield instantiation (future projects)

`kit-sync.sh <new-project>` → fill `AGENTS.md` placeholders → ledgers start empty (no backfill) → install the engine bridge for whatever engine the project uses (the bridge slot is the per-project binding; §5's recommendation is Godot-specific by design) → grow `project-architecture.md` from the first Deliberation sessions. Everything universal arrives by copy; nothing is rebuilt.

---

## 7. Cross-Cutting Acceptance Checklist

- [ ] Editing a principle = one edit in the kit + `kit-sync.sh` per project; drift script confirms propagation.
- [ ] Each of the three tools, in a fresh session, can quote canonical content and declares/asks mode per spec §9.
- [ ] A simulated Tier 2 action produces flag-and-proceed + a `PD-###` entry in the same turn; a simulated Tier 3 request produces a pause-and-tradeoff.
- [ ] An experiment branch without a ledger entry is caught by the drift script with a stated basis.
- [ ] §5.5 verification task passes (or its failure is logged as blocking Tier 0 work).
- [ ] OpenCode deliberation agent mechanically cannot edit files.
- [ ] `.kit-manifest` mismatch produces the correct hand-edit vs. kit-update diagnosis.
