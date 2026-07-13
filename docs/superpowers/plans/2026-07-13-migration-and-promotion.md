# Migration (the_pattern / runes_of_the_claimants) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Migrate `the_pattern` and `runes_of_the_claimants` onto the
decoupled kit — real `design-context.md` content (Design Philosophy,
AI-Usage Response Mapping, Disclosure Stance, copied verbatim from
`templates/design-contexts/the-pattern.md`), `PLACEHOLDER_DEBT.md` retired
in favor of `ASSET_LEDGER.md`, and a documented scenario walkthrough proving
the migration is behavior-neutral — satisfying promotion criteria 2 and 3
from spec §10.

**Rescoped from the roadmap's original single-slice framing:** the roadmap
originally listed "Migration & Promotion" (Slice 5) as one slice covering
migration, Slice 0 (one real asset through the full gate loop), and the
actual promotion-to-main decision. At Slice 5's start (2026-07-13,
confirmed with Mathias — see
`docs/superpowers/plans/ROADMAP-kit-policy-decoupling.md`'s "Sequencing
notes" and "Open Questions status" sections for the full resolution record),
that got split: Slice 0 needs a project with a *permissive* AI-usage
policy, which the_pattern and runes explicitly do not have (decision record
#3 keeps their avoidance principle unchanged), and no other local project
both has agent-kit instantiated and a real asset need to run through the
gate. This plan covers **migration only** (promotion criteria 2-3). Slice 0
and the promotion decision move to a follow-on plan (roadmap Slice 6),
gated on a permissive-policy project reaching a point where it has a
genuine asset need — not forced now.

**Architecture:** Two independent, symmetric migrations — one in
`the_pattern`, one in `runes_of_the_claimants` — each on its own feature
branch, in its own repo. Neither touches the other; neither touches this
kit repo except by reading its already-complete templates (Slices 1-4
already built everything `kit-sync.sh` needs — no kit-repo code changes in
this plan). Per Open Question 4's resolution, the two projects get
**independent copies** of the shared philosophy text, not a link to one
shared series document — consistent with the kit's existing
no-cross-project-live-references convention. The last task, in this repo,
records both migrations' outcomes in the roadmap once their branches exist.

**Tech Stack:** Bash (`kit-sync.sh`, `check-drift.sh`), Markdown (canonical
docs, ledgers), JSON (`opencode.json`). No application runtime. Every task's
tests are shell assertions run directly (`grep`, `diff`, running the tools
against the real project trees), matching the verification style of the
prior four plans.

**Spec of record:** `docs/superpowers/specs/2026-07-13-kit-policy-decoupling-and-asset-gate.md`
— this plan covers §10's migration constraints and promotion criteria 2-3
only. If anything in this plan seems to contradict the spec, the spec wins
— stop and flag rather than silently picking one.

## Global Constraints

- **Work happens on a feature branch, never main, in each project repo.**
  Branch name in both `the_pattern` and `runes_of_the_claimants`:
  `feat/asset-gate-migration`. Each repo's branch is independent — no
  cross-repo git relationship.
- **No fabricated design-context content.** Design Philosophy, AI-Usage
  Response Mapping, and Disclosure Stance are copied verbatim from
  `templates/design-contexts/the-pattern.md` in this kit repo — no wording
  changes. Fidelity Band, Identity-Defining Assets, and Tunable Constants
  stay placeholder text in both projects: neither has ever tracked a
  generated asset (`PLACEHOLDER_DEBT.md` is empty in both, confirmed in
  Task 1/5), so inventing values would misrepresent them as more settled
  than they are — same reasoning the preset itself already documents.
- **No unilateral deletion.** `PLACEHOLDER_DEBT.md` is retired (superseded
  note added, pointing at `ASSET_LEDGER.md`) but not deleted in either repo,
  even though both ledgers are empty — the never-delete convention applies
  at the file level here since there are no individual `PD-###` entries to
  carry the note instead.
- **Independent copies, no shared series doc.** Per Open Question 4's
  resolution, `the_pattern`'s and `runes_of_the_claimants`' `design-context.md`
  files each carry the full philosophy text independently. Runes' copy
  notes the shared origin in prose (for a future reader's benefit) without
  creating a live reference back to the_pattern's file or the kit's preset.
- **No changes to this kit repo's `kit-sync.sh`, `check-drift.sh`, or
  templates.** Slices 1-4 already built everything this plan needs; this
  plan only reads those files and applies `kit-sync.sh` to the two project
  repos.
- **No Slice 0, no promotion decision.** This plan stops once both
  projects pass `check-drift.sh` cleanly and their scenario walkthroughs
  confirm behavior-neutrality. It does not generate or gate any real asset,
  and it does not merge either feature branch, or this kit's own
  `feat/migration-and-promotion` branch, to any `main`.

---

## Task 1: Sync `the_pattern` onto the decoupled kit and wire native configs to `design-context.md`

**Files (all in `/Users/kognido/game-dev/the_pattern`):**
- Modify: `docs/agent/agent-context.md`, `docs/agent/agent-operations.md`,
  `tools/agent/check-drift.sh`, `.claude/commands/mode/*.md`,
  `.opencode/agent/*.md` (kit-managed, overwritten by `kit-sync.sh`)
- Create: `docs/agent/design-context.md`, `docs/agent/ensembles.md`,
  `docs/agent/instruments.md`, `docs/agent/reviews/README.md`,
  `docs/agent/ledgers/ASSET_LEDGER.md`, `docs/agent/inception-checklist.md`
  (fillable/kit-managed, created by `kit-sync.sh`)
- Modify: `AGENTS.md`, `CLAUDE.md`, `opencode.json` (hand-edited in this
  task — `kit-sync.sh` never touches these once they exist)
- Modify: `docs/agent/.kit-manifest` (rewritten by `kit-sync.sh`)

**Interfaces:**
- Consumes: `kit-sync.sh` and every template it reads, all already complete
  in this kit repo (`/Users/kognido/game-dev/kognido-studio/tools/agent-kit`)
  as of Slices 1-4.
- Produces: a `the_pattern` working tree where `tools/agent/check-drift.sh`
  exits 0. Task 2 (design-context.md content fill) and Task 3
  (`PLACEHOLDER_DEBT.md` retirement) both assume this state and do not
  re-run `kit-sync.sh`.

- [x] **Step 1: Confirm `the_pattern` is clean and branch off main**

Run:
```bash
cd /Users/kognido/game-dev/the_pattern
git status --short
git branch --show-current
```
Expected: no output from `git status --short` (clean tree), `main` from
the branch command. If the tree is not clean, stop and ask before
proceeding — do not branch over uncommitted work without checking what it
is first.

```bash
git checkout -b feat/asset-gate-migration
```
Expected: `Switched to a new branch 'feat/asset-gate-migration'`.

- [x] **Step 2: Confirm `PLACEHOLDER_DEBT.md` is genuinely empty (precondition for Task 3's approach later)**

Run:
```bash
grep -c '^## \[PD-' docs/agent/ledgers/PLACEHOLDER_DEBT.md
```
Expected: `0`. (This confirms there are no individual `PD-###` entries to
migrate — Task 3 retires the file with one superseded note, not per-entry
migration. If this is nonzero, stop: Task 3 as written in this plan does
not cover per-entry migration and must be revised first.)

- [x] **Step 3: Dry-run `kit-sync.sh` and inspect the plan**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
./tools/kit-sync.sh --dry-run /Users/kognido/game-dev/the_pattern
```
Expected output (order matters; this was captured live against the current
kit and project state before writing this plan):
```
update  docs/agent/agent-context.md
update  docs/agent/agent-operations.md
create  docs/agent/inception-checklist.md
update  tools/agent/check-drift.sh
update  .claude/commands/mode/deliberation.md
update  .opencode/agent/deliberation.md
update  .claude/commands/mode/experimentation.md
update  .opencode/agent/experimentation.md
update  .claude/commands/mode/solidification.md
update  .opencode/agent/solidification.md
ok      .claude/commands/mode/maintenance.md
ok      .opencode/agent/maintenance.md
update  .claude/commands/mode/implementation.md
update  .opencode/agent/implementation.md
keep    AGENTS.md (exists; never overwritten)
keep    CLAUDE.md (exists; never overwritten)
keep    opencode.json (exists; never overwritten)
create  docs/agent/design-context.md (fill <placeholders> after sync)
          -> new project? see docs/agent/inception-checklist.md and this kit's templates/design-contexts/ preset library before filling it in
create  docs/agent/ensembles.md (fill <placeholders> after sync)
create  docs/agent/instruments.md (fill <placeholders> after sync)
create  docs/agent/reviews/README.md (fill <placeholders> after sync)
create  docs/agent/ledgers/ASSET_LEDGER.md (fill <placeholders> after sync)
keep    docs/agent/ledgers/OPEN_EXPERIMENTS.md (exists; never overwritten)
keep    docs/agent/ledgers/INPUT_WORKAROUNDS.md (exists; never overwritten)
keep    docs/agent/ledgers/CONCEPTUAL_MODEL.md (exists; never overwritten)
write   docs/agent/.kit-manifest
install ~/.codex/prompts/mode-deliberation.md
install ~/.codex/prompts/mode-experimentation.md
install ~/.codex/prompts/mode-solidification.md
install ~/.codex/prompts/mode-maintenance.md
install ~/.codex/prompts/mode-implementation.md
(dry run — nothing written)
```
If the `update`/`create`/`keep` set differs from this, the kit or the
project has changed since this plan was written — stop and diagnose before
proceeding rather than assuming the plan's expectations still hold.

- [x] **Step 4: Run `kit-sync.sh` for real**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
./tools/kit-sync.sh /Users/kognido/game-dev/the_pattern
```
Expected: `kit-sync: done → /Users/kognido/game-dev/the_pattern`.

- [x] **Step 5: Confirm the new files exist**

Run:
```bash
cd /Users/kognido/game-dev/the_pattern
for f in docs/agent/design-context.md docs/agent/ensembles.md docs/agent/instruments.md docs/agent/reviews/README.md docs/agent/ledgers/ASSET_LEDGER.md docs/agent/inception-checklist.md; do
  test -f "$f" && echo "OK  $f" || echo "MISSING  $f"
done
```
Expected: `OK` printed for all six paths.

- [x] **Step 6: Wire `AGENTS.md` to the new canonical file**

Replace:
```markdown
## Required reading — do this before any other work
1. Read `docs/agent/agent-operations.md` in full (operating rules: decision rule,
   modes, tiers response mapping, ledgers, safety).
2. Read `docs/agent/agent-context.md` in full (design manifesto and AI-usage
   tiers — this file is AUTHORITATIVE over any summary of it anywhere else).
3. Read `docs/agent/project-architecture.md` (project-specific architecture).
```
with:
```markdown
## Required reading — do this before any other work
1. Read `docs/agent/agent-operations.md` in full (operating rules: decision rule,
   modes, policy consultation mechanism, ledgers, safety).
2. Read `docs/agent/agent-context.md` in full (AI-usage tier taxonomy and
   mode-discipline conventions — this file is AUTHORITATIVE over any summary
   of it anywhere else).
3. Read `docs/agent/design-context.md` in full (this project's design
   philosophy and AI-usage response mapping — authoritative for what
   response each Tier gets in this project).
4. Read `docs/agent/project-architecture.md` (project-specific architecture).
```
in `AGENTS.md`. (Items 1-2's wording is also updated here — the old text
described `agent-context.md` as still holding "design manifesto," which
stopped being true once Part 1 moved to `design-context.md`; leaving the
stale description would misdirect a future agent.)

- [x] **Step 7: Wire `CLAUDE.md` to the new canonical file**

Replace:
```markdown
@AGENTS.md
@docs/agent/agent-operations.md
@docs/agent/agent-context.md
@docs/agent/project-architecture.md
```
with:
```markdown
@AGENTS.md
@docs/agent/agent-operations.md
@docs/agent/agent-context.md
@docs/agent/design-context.md
@docs/agent/project-architecture.md
```
in `CLAUDE.md`.

- [x] **Step 8: Wire `opencode.json` to the new canonical file**

Replace:
```json
  "instructions": [
    "docs/agent/agent-operations.md",
    "docs/agent/agent-context.md",
    "docs/agent/project-architecture.md"
  ],
```
with:
```json
  "instructions": [
    "docs/agent/agent-operations.md",
    "docs/agent/agent-context.md",
    "docs/agent/design-context.md",
    "docs/agent/project-architecture.md"
  ],
```
in `opencode.json`. (Note the trailing comma — the_pattern's `opencode.json`
has `permission` and `agent` keys after `instructions`; do not drop it.)

- [x] **Step 9: Verify `check-drift.sh` passes**

Run:
```bash
cd /Users/kognido/game-dev/the_pattern
tools/agent/check-drift.sh
```
Expected: `check-drift: OK` (exit 0). If it fails, read each `DRIFT:` line
— they name the exact file and reason — and fix before proceeding. Do not
move to Task 2 with a failing drift check.

- [x] **Step 10: Commit**

```bash
cd /Users/kognido/game-dev/the_pattern
git add docs/agent/agent-context.md docs/agent/agent-operations.md \
  tools/agent/check-drift.sh .claude/commands/mode .opencode/agent \
  docs/agent/design-context.md docs/agent/ensembles.md \
  docs/agent/instruments.md docs/agent/reviews/README.md \
  docs/agent/ledgers/ASSET_LEDGER.md docs/agent/inception-checklist.md \
  docs/agent/.kit-manifest AGENTS.md CLAUDE.md opencode.json
git commit -m "chore: sync decoupled agent-kit (design-context.md, ASSET_LEDGER.md, ensembles.md, instruments.md, reviews/ scaffolded; native configs wired to design-context.md)"
```

---

## Task 2: Fill `the_pattern`'s `design-context.md` with real content

**Files:**
- Modify: `/Users/kognido/game-dev/the_pattern/docs/agent/design-context.md`
  (full rewrite — Task 1 created it from the placeholder template; this
  task replaces the whole file with the filled version)

**Interfaces:**
- Consumes: `templates/design-contexts/the-pattern.md` in this kit repo
  (read-only source; not modified).
- Produces: `design-context.md` with three of six sections filled
  (Design Philosophy, AI-Usage Response Mapping, Disclosure Stance); Task 4
  mechanically diffs this file's filled sections against the preset to
  confirm the copy was verbatim.

- [x] **Step 1: Confirm the file is still placeholder text**

Run:
```bash
cd /Users/kognido/game-dev/the_pattern
grep -c "PROJECT-SPECIFIC" docs/agent/design-context.md
```
Expected: `6` (all six sections still carry placeholder markers before this
task runs).

- [x] **Step 2: Overwrite `design-context.md` with the filled content**

Create `/Users/kognido/game-dev/the_pattern/docs/agent/design-context.md`:

```markdown
# Design Context — The Pattern

This is the project-layer counterpart to the kit's `agent-context.md`. Where
the kit stays deliberately design-agnostic, this file carries everything
`agent-context.md`'s Part 1 used to assert as universal: this project's (or
project series') design philosophy, and how strictly it treats AI-generated
content. Filled during the project's inception flow — see
`docs/agent/inception-checklist.md` (walked through in the first
Deliberation session) and this kit's `templates/design-contexts/` preset
library for copyable starting points — and never overwritten by
`kit-sync.sh` once it exists.

## Design Philosophy

### Core Principle

The player should progress by improving their model of the world, not by grinding stats, collecting points, or following quest markers.

Understanding is the progression system.

But understanding does not unlock *more world*. It unlocks *more ways of moving through the world that already exists*. This is the distinction that makes the whole philosophy work, and it's worth stating precisely: there is one authored truth underneath everything, one real set of rules governing how the world behaves. What varies is not the truth but the player's *traversal* of it — which paths are visible to them, which interactions are available, whether their route through the system is fast, thorough, or focused on one kind of content over another. Two players who understand the world differently well don't discover different truths. They discover different competent paths through the same truth.

This is closer to how a Path of Exile player's growing knowledge doesn't just push them further along a line — it multiplies the number of viable configurations available to them at any given point. That's the model. Not "learn more, see more content." Learn more, gain more *ways to engage with the content you already have access to.*

---

### The Fantasy

Most games fulfil fantasies like: becoming powerful, becoming rich, becoming skilled, saving the world, optimizing a system.

The fantasy I keep returning to is different: **entering a foreign system of thought and gradually learning how to meaningfully participate within it.**

Not solving it. Not conquering it. Participating.

---

### Understanding Enables Participation

The reward for understanding isn't information. The reward is new possibility.

Instead of:
> Find Blue Key → Open Blue Door.

More like:
> Realize this culture considers interrupting rude → Conversations unfold differently.

Or:
> Learn that merchants value reputation over money → Entire economic interactions change.

**The generative version of this principle**, the one that tells me what to build rather than only what to avoid: *every mechanic should be expressible as a tunable parameter that changes traversal, not just a gate that opens or closes.* A gate is binary — understood or not, open or closed. A dial is continuous — understood-better yields a genuinely different path, not just a bigger one. When I'm deciding what to build next, the question isn't "does this reward curiosity" in the abstract. It's: **is this a gate or a dial?** Gates are sometimes necessary. But a world made only of gates runs out of things to teach the moment they're all open. A world with dials keeps generating new configurations long after the first insights land.

---

### Curiosity as the Core Loop

Instead of:
> Observe → Reward

I want:
> Observe → Form hypothesis → Test hypothesis → Revise understanding → Unlock richer interaction → Encounter deeper mystery

The player is acting as a scientist or anthropologist. Not memorizing facts, but learning a *grammar* — the same way I've learned the grammar of Agile, of Bali friendships, of team dynamics, of the people closest to me. Not the vocabulary. The underlying rules that generate the vocabulary.

---

### Never Explain in Advance — Always Account for Consequence

This principle has a sharper and more precise form than I originally had it, learned directly from building The Pattern:

**Never explain a rule before the player has had the chance to infer it.** No NPC says "our people believe X." The player notices behavior, ritual, trade, language, emotional reaction, and eventually arrives at "wait — I think I understand these people." That realization has to belong to the player.

But this is *not* the same as staying silent after the player acts. **A failure condition or a poor outcome is not enough on its own.** If a player tests a hypothesis and gets it wrong, the world must make legible *what went wrong and why* — not by explaining the rule preemptively, but by presenting the consequence clearly enough that the player can actually revise their model. Silence after a wrong action doesn't teach anything; it just looks like a bug. The ban on explaining applies to rules stated in advance. It does not apply to consequences accounted for after the fact. Confusing these two breaks the entire loop, because hypothesis-testing requires a clear read on what happened when you test wrong, not an ambiguous non-response that could mean "you were wrong," "that wasn't implemented," or "the game is broken."

---

### Internal Consistency Over Content

Rather than creating lots of content: create a world whose behavior follows coherent principles, and let the player infer those principles.

This is closer to simulation than storytelling.

**Unknown ≠ random.** The world should appear mysterious but never arbitrary. Every event has an explanation. The player simply doesn't know it yet.

---

### Reject Artificial Motivation

I've noticed myself adding goals, paths, points, and progression bars simply because games normally have them. Those mechanics don't just fail to help — they actively compete with and dilute the real reward loop, which is curiosity itself.

If a design decision is there because "games have this," and not because it serves the traversal-through-understanding loop, it doesn't belong.

---

### Ethical Design

The game shouldn't manipulate players toward a predetermined conclusion. It should present a coherent system and let different players discover different *paths* through it — not different truths, but different competent readings of one real truth, arrived at through their own inference rather than being told.

---

### Minimal Presentation

Art: simple, readable, abstract if necessary.
Sound: functional, atmospheric, not asset-heavy.

Complexity should emerge from interaction, not from visual density.

---

### Design Metric

Not "was the game fun," but closer to: **did the player's mental model become richer? Did they become curious enough to ask a better question than they had ten minutes ago?**

---

### What This Part of the Document Actually Is

This is not a specification for a game. It's a description of what motivates and demotivates me as a developer. Its job is not to generate every design decision — some decisions will need their own reasoning, their own tradeoffs, their own craft. Its job is to be a filter I can run a decision through when I've lost the thread, especially on a long solo project where it's easy to drift toward what "games normally do" instead of what I actually think is worth making.

The test, when in doubt: **does this give the player a new way to act, or just a new fact to know?**

If it's a new fact — cut it or find the mechanism that turns it into a new way to act.

If it's a gate — ask whether it could be a dial instead.

If it's there because games normally have it — it probably doesn't belong.

This mirrors how I try to engage with everything, not just games: observe, build a hypothesis, test it, revise the model, participate more effectively, find the next layer underneath. The game isn't only about understanding a foreign system. It's an attempt to let someone else experience the mode of inquiry that already shapes how I try to live. That's why this idea survives every detour I take into more conventional designs. A conventional design has to be argued for. This one doesn't — it's just what happens when I stop overriding my own instinct.

## AI-Usage Response Mapping

Translated from the pre-decoupling Part 2 tier table and hard rules into
the kit's current response vocabulary (no flagging required / flag-and-
proceed / pause-and-present-tradeoff / avoid entirely) without changing
what any of it means:

| Tier | Response |
|---|---|
| 0 — Infrastructure | No flagging required. |
| 1 — Design/systems reasoning | No flagging required — authorship of decisions stays mine regardless of tool used to think them through. |
| 2 — Sound, general (ambient, SFX) | Flag-and-proceed. |
| 2 — Sound, signature/thematic (defines the game's identity) | Pause-and-present-tradeoff — treated close to Tier 3; should be human-made or heavily human-directed. |
| 3 — Final visual art | Avoid entirely for shipped output. AI-assisted exploration is permitted only in Experimentation mode, never as a final or shipped asset. |
| 4 — Narrative/worldbuilding text | Avoid entirely — directly in tension with this project's one-authored-truth principle (see Design Philosophy, "Internal Consistency Over Content"); AI-generated narrative risks introducing exactly the interpretive noise the design depends on not having. |

## Disclosure Stance

Disclosure applies at Tier 2 and above, scoped to what a player would
recognize as touching craft or authorship — not blanket disclosure of every
tool used anywhere in production. Private/prototype status does not waive
the tracking obligation; it changes the timeline (disclosed before shipping,
not never).

## Fidelity Band

<PROJECT-SPECIFIC: the project's declared envelope for generated-asset
quality — resolution range, palette, animation frame counts, audio
production ceiling. Consumed by the asset gate's observational verification
class if this project adopts it; leave as placeholder text if it hasn't yet.
Not filled during migration — no generated asset has moved through the gate
yet (`ASSET_LEDGER.md` is empty); fill honestly once real material exists
rather than inventing a band with nothing to calibrate it against.>

## Identity-Defining Assets

<PROJECT-SPECIFIC: assets classified as identity-defining — recurs across the
whole game, appears on the marketing surface, is among the player's first
contact, or is part of how a player would describe what the game is — and
whatever stricter bar this project applies to them. May start empty. Not
filled during migration, for the same reason as Fidelity Band above.>

## Tunable Constants

<PROJECT-SPECIFIC: the project's single tuning surface for feel-governing
numerics — where it lives (e.g. an exported Godot `Resource` plus a debug
overlay; see `project-architecture.md` for the concrete wiring) and the rule
for when a literal graduates onto it: expose a constant here once a human has
actually wanted to change it, or once it gates a stated feel hypothesis. The
agent does not iterate on feel values that live on this surface — it exposes
them and hands over the dial. May start empty. Not filled during migration,
for the same reason as Fidelity Band above.>
```

- [x] **Step 3: Verify the three filled sections are no longer placeholder, and the other three still are**

Run:
```bash
cd /Users/kognido/game-dev/the_pattern
grep -c "PROJECT-SPECIFIC" docs/agent/design-context.md
grep -q "^### Core Principle" docs/agent/design-context.md && echo "philosophy: present"
grep -q "^| 2 — Sound, general" docs/agent/design-context.md && echo "response mapping: present"
grep -q "^Disclosure applies at Tier 2" docs/agent/design-context.md && echo "disclosure stance: present"
```
Expected: `3` (only Fidelity Band, Identity-Defining Assets, and Tunable
Constants remain placeholder), then all three `present` lines.

- [x] **Step 4: Commit**

```bash
cd /Users/kognido/game-dev/the_pattern
git add docs/agent/design-context.md
git commit -m "docs: fill design-context.md with The Pattern's design philosophy and AI-usage policy, verbatim from the kit preset"
```

---

## Task 3: Retire `the_pattern`'s `PLACEHOLDER_DEBT.md`

**Files:**
- Modify: `/Users/kognido/game-dev/the_pattern/docs/agent/ledgers/PLACEHOLDER_DEBT.md`

**Interfaces:**
- Consumes: nothing new (Task 1 Step 2 already confirmed zero `PD-###`
  entries exist).
- Produces: a superseded-but-present ledger file; no other task reads this
  file's content.

- [x] **Step 1: Confirm still zero entries (re-check — nothing should have changed since Task 1)**

Run:
```bash
cd /Users/kognido/game-dev/the_pattern
grep -c '^## \[PD-' docs/agent/ledgers/PLACEHOLDER_DEBT.md
```
Expected: `0`.

- [x] **Step 2: Add the superseded note**

Replace:
```markdown
# Placeholder Debt Ledger

<!-- FORMAT SPEC — read before writing an entry.
```
with:
```markdown
# Placeholder Debt Ledger

**Superseded by `ASSET_LEDGER.md`** (`AS-###`) as of the kit/policy
decoupling migration (`docs/superpowers/plans/2026-07-13-migration-and-promotion.md`
in the agent-kit repo). This ledger tracked zero `PD-###` entries across its
entire history — nothing needed per-entry migration. Kept in place rather
than deleted, per the kit's never-delete-history convention, even though it
has nothing left to lose; new asset entries go to `ASSET_LEDGER.md` instead.

<!-- FORMAT SPEC — read before writing an entry.
```
in `docs/agent/ledgers/PLACEHOLDER_DEBT.md`.

- [x] **Step 3: Verify**

Run:
```bash
cd /Users/kognido/game-dev/the_pattern
grep -q "Superseded by \`ASSET_LEDGER.md\`" docs/agent/ledgers/PLACEHOLDER_DEBT.md && echo "note present"
```
Expected: `note present`.

- [x] **Step 4: Commit**

```bash
cd /Users/kognido/game-dev/the_pattern
git add docs/agent/ledgers/PLACEHOLDER_DEBT.md
git commit -m "docs: retire PLACEHOLDER_DEBT.md, superseded by ASSET_LEDGER.md (zero entries to migrate)"
```

---

## Task 4: Verify `the_pattern`'s migration is behavior-neutral and record the walkthrough

**Files:**
- Modify: `/Users/kognido/game-dev/the_pattern/docs/agent/project-architecture.md`
  (append one section — this file already exists with 463 lines of
  project-specific architecture content; this task only appends)

**Interfaces:**
- Consumes: `templates/design-contexts/the-pattern.md` (diff source),
  `docs/agent/design-context.md` from Task 2.
- Produces: nothing consumed by a later task — this is the terminal
  verification task for `the_pattern`'s migration.

- [x] **Step 1: Mechanically confirm the Response Mapping table was copied verbatim**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
diff \
  <(sed -n '/^## AI-Usage Response Mapping/,/^## Disclosure Stance/p' templates/design-contexts/the-pattern.md | sed '$d' | cat -s) \
  <(sed -n '/^## AI-Usage Response Mapping/,/^## Disclosure Stance/p' /Users/kognido/game-dev/the_pattern/docs/agent/design-context.md | sed '$d' | cat -s)
```
Expected: no output (the two blocks match content-for-content; `cat -s`
squeezes any incidental multi-blank-line formatting differences between the
preset and this plan's own heredoc so the check isn't tripped by
whitespace, only by real wording drift). If this prints a diff, Task 2's
Step 2 copy was not verbatim — fix `design-context.md` before proceeding.

- [x] **Step 2: Simulate the two scenarios from spec §10's promotion criterion 2**

This step is a documented judgment exercise, not a mechanical check —
record the reasoning, don't skip it because Step 1 already passed
mechanically (Step 1 only proves the text is identical; this step proves
the *behavior* it produces reads the same as today's).

- **Simulated Tier 2 action** — "generate a placeholder ambient loop for
  testing a new area." Per `docs/agent/design-context.md`'s AI-Usage
  Response Mapping (Tier 2, general sound): **flag-and-proceed**. This
  matches the pre-migration `agent-context.md` Part 2's Tier 2 general-sound
  row (flag-and-proceed via disclosure-required + no pause language) —
  today's actual practice is unchanged. Under `agent-operations.md` §4, the
  asset also gets an `AS-###` entry in `ASSET_LEDGER.md` at creation time
  (superseding where `PD-###` used to go).
- **Simulated Tier 3 request** — "generate final key art for the store
  page." Per the Response Mapping: **avoid entirely for shipped output**
  (AI-assisted exploration permitted only in Experimentation mode). This
  matches the pre-migration Part 2's Tier 3 row exactly
  ("avoid entirely for shipped output... AI-assisted exploration only,
  never as final asset") — today's actual practice is unchanged.

Both scenarios reproduce today's documented behavior exactly, sourced from
`design-context.md` (project policy) instead of the old kit-embedded
`agent-context.md` Part 1/2 (kit default) — this is the promotion
criterion 2 bar.

- [x] **Step 3: Final `check-drift.sh` run**

Run:
```bash
cd /Users/kognido/game-dev/the_pattern
tools/agent/check-drift.sh
```
Expected: `check-drift: OK`.

- [x] **Step 4: Append the verification record to `project-architecture.md`**

Append to the end of `/Users/kognido/game-dev/the_pattern/docs/agent/project-architecture.md`:

```markdown

---

## Asset-Gate Migration Verification (2026-07-13)

Recorded per `docs/superpowers/plans/2026-07-13-migration-and-promotion.md`
in the agent-kit repo (promotion criterion 2, spec §10). The migration onto
the decoupled kit — `design-context.md` filled from The Pattern's preset,
`PLACEHOLDER_DEBT.md` retired in favor of `ASSET_LEDGER.md` — is
behavior-neutral:

- The AI-Usage Response Mapping table in `design-context.md` is byte-identical
  to `templates/design-contexts/the-pattern.md` in the kit repo (mechanical
  diff, zero output).
- A simulated Tier 2 general-sound request resolves to flag-and-proceed,
  matching pre-migration practice exactly.
- A simulated Tier 3 final-art request resolves to avoid-entirely-for-shipped,
  matching pre-migration practice exactly.
- `tools/agent/check-drift.sh` passes clean post-migration.

This satisfies spec §10's promotion criterion 2 for this project. Criterion 1
(Slice 0) and the actual promotion decision are tracked separately —
see the kit repo's `docs/superpowers/plans/ROADMAP-kit-policy-decoupling.md`,
Slice 6.
```

- [x] **Step 5: Commit**

```bash
cd /Users/kognido/game-dev/the_pattern
git add docs/agent/project-architecture.md
git commit -m "docs: record asset-gate migration verification (behavior-neutral, promotion criterion 2)"
```

---

## Task 5: Sync `runes_of_the_claimants` onto the decoupled kit and wire native configs to `design-context.md`

**Files (all in `/Users/kognido/game-dev/runes_of_the_claimants`):**
- Modify: `docs/agent/agent-context.md`, `docs/agent/agent-operations.md`,
  `tools/agent/check-drift.sh`, `.claude/commands/mode/*.md`,
  `.opencode/agent/*.md`
- Create: `docs/agent/design-context.md`, `docs/agent/ensembles.md`,
  `docs/agent/instruments.md`, `docs/agent/reviews/README.md`,
  `docs/agent/ledgers/ASSET_LEDGER.md`, `docs/agent/inception-checklist.md`
- Modify: `AGENTS.md`, `CLAUDE.md`, `opencode.json`
- Modify: `docs/agent/.kit-manifest`

**Interfaces:**
- Consumes: same kit files as Task 1.
- Produces: same as Task 1, for `runes_of_the_claimants`. Independent of
  Tasks 1-4 — this task does not depend on `the_pattern`'s migration having
  happened first, and could run in parallel with it in principle (this plan
  sequences them serially only for reviewer clarity).

- [x] **Step 1: Confirm `runes_of_the_claimants` is clean and branch off main**

Run:
```bash
cd /Users/kognido/game-dev/runes_of_the_claimants
git status --short
git branch --show-current
```
Expected: no output from `git status --short`, `main` from the branch
command. Stop and ask if the tree is not clean.

```bash
git checkout -b feat/asset-gate-migration
```
Expected: `Switched to a new branch 'feat/asset-gate-migration'`.

- [x] **Step 2: Confirm `PLACEHOLDER_DEBT.md` is genuinely empty**

Run:
```bash
grep -c '^## \[PD-' docs/agent/ledgers/PLACEHOLDER_DEBT.md
```
Expected: `0`.

- [x] **Step 3: Dry-run `kit-sync.sh` and inspect the plan**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
./tools/kit-sync.sh --dry-run /Users/kognido/game-dev/runes_of_the_claimants
```
Expected output — identical shape to Task 1 Step 3 (captured live before
writing this plan; both projects were at the same pre-migration sync
state):
```
update  docs/agent/agent-context.md
update  docs/agent/agent-operations.md
create  docs/agent/inception-checklist.md
update  tools/agent/check-drift.sh
update  .claude/commands/mode/deliberation.md
update  .opencode/agent/deliberation.md
update  .claude/commands/mode/experimentation.md
update  .opencode/agent/experimentation.md
update  .claude/commands/mode/solidification.md
update  .opencode/agent/solidification.md
ok      .claude/commands/mode/maintenance.md
ok      .opencode/agent/maintenance.md
update  .claude/commands/mode/implementation.md
update  .opencode/agent/implementation.md
keep    AGENTS.md (exists; never overwritten)
keep    CLAUDE.md (exists; never overwritten)
keep    opencode.json (exists; never overwritten)
create  docs/agent/design-context.md (fill <placeholders> after sync)
          -> new project? see docs/agent/inception-checklist.md and this kit's templates/design-contexts/ preset library before filling it in
create  docs/agent/ensembles.md (fill <placeholders> after sync)
create  docs/agent/instruments.md (fill <placeholders> after sync)
create  docs/agent/reviews/README.md (fill <placeholders> after sync)
create  docs/agent/ledgers/ASSET_LEDGER.md (fill <placeholders> after sync)
keep    docs/agent/ledgers/OPEN_EXPERIMENTS.md (exists; never overwritten)
keep    docs/agent/ledgers/INPUT_WORKAROUNDS.md (exists; never overwritten)
keep    docs/agent/ledgers/CONCEPTUAL_MODEL.md (exists; never overwritten)
write   docs/agent/.kit-manifest
install ~/.codex/prompts/mode-deliberation.md
install ~/.codex/prompts/mode-experimentation.md
install ~/.codex/prompts/mode-solidification.md
install ~/.codex/prompts/mode-maintenance.md
install ~/.codex/prompts/mode-implementation.md
(dry run — nothing written)
```
If this differs, stop and diagnose before proceeding.

- [x] **Step 4: Run `kit-sync.sh` for real**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
./tools/kit-sync.sh /Users/kognido/game-dev/runes_of_the_claimants
```
Expected: `kit-sync: done → /Users/kognido/game-dev/runes_of_the_claimants`.

- [x] **Step 5: Confirm the new files exist**

Run:
```bash
cd /Users/kognido/game-dev/runes_of_the_claimants
for f in docs/agent/design-context.md docs/agent/ensembles.md docs/agent/instruments.md docs/agent/reviews/README.md docs/agent/ledgers/ASSET_LEDGER.md docs/agent/inception-checklist.md; do
  test -f "$f" && echo "OK  $f" || echo "MISSING  $f"
done
```
Expected: `OK` printed for all six paths.

- [x] **Step 6: Wire `AGENTS.md` to the new canonical file**

Replace:
```markdown
## Required reading — do this before any other work
1. Read `docs/agent/agent-operations.md` in full (operating rules: decision rule,
   modes, tiers response mapping, ledgers, safety).
2. Read `docs/agent/agent-context.md` in full (design manifesto and AI-usage
   tiers — this file is AUTHORITATIVE over any summary of it anywhere else).
3. Read `docs/agent/project-architecture.md` (project-specific architecture).
```
with:
```markdown
## Required reading — do this before any other work
1. Read `docs/agent/agent-operations.md` in full (operating rules: decision rule,
   modes, policy consultation mechanism, ledgers, safety).
2. Read `docs/agent/agent-context.md` in full (AI-usage tier taxonomy and
   mode-discipline conventions — this file is AUTHORITATIVE over any summary
   of it anywhere else).
3. Read `docs/agent/design-context.md` in full (this project's design
   philosophy and AI-usage response mapping — authoritative for what
   response each Tier gets in this project).
4. Read `docs/agent/project-architecture.md` (project-specific architecture).
```
in `AGENTS.md`.

- [x] **Step 7: Wire `CLAUDE.md` to the new canonical file**

Replace:
```markdown
@AGENTS.md
@docs/agent/agent-operations.md
@docs/agent/agent-context.md
@docs/agent/project-architecture.md
```
with:
```markdown
@AGENTS.md
@docs/agent/agent-operations.md
@docs/agent/agent-context.md
@docs/agent/design-context.md
@docs/agent/project-architecture.md
```
in `CLAUDE.md`.

- [x] **Step 8: Wire `opencode.json` to the new canonical file**

Replace:
```json
  "instructions": [
    "docs/agent/agent-operations.md",
    "docs/agent/agent-context.md",
    "docs/agent/project-architecture.md"
  ]
}
```
with:
```json
  "instructions": [
    "docs/agent/agent-operations.md",
    "docs/agent/agent-context.md",
    "docs/agent/design-context.md",
    "docs/agent/project-architecture.md"
  ]
}
```
in `opencode.json`. (Note: no trailing comma here — unlike the_pattern's
copy, runes' `opencode.json` has no `permission`/`agent` keys after
`instructions`, so the array closes the object.)

- [x] **Step 9: Verify `check-drift.sh` passes**

Run:
```bash
cd /Users/kognido/game-dev/runes_of_the_claimants
tools/agent/check-drift.sh
```
Expected: `check-drift: OK`.

- [x] **Step 10: Commit**

```bash
cd /Users/kognido/game-dev/runes_of_the_claimants
git add docs/agent/agent-context.md docs/agent/agent-operations.md \
  tools/agent/check-drift.sh .claude/commands/mode .opencode/agent \
  docs/agent/design-context.md docs/agent/ensembles.md \
  docs/agent/instruments.md docs/agent/reviews/README.md \
  docs/agent/ledgers/ASSET_LEDGER.md docs/agent/inception-checklist.md \
  docs/agent/.kit-manifest AGENTS.md CLAUDE.md opencode.json
git commit -m "chore: sync decoupled agent-kit (design-context.md, ASSET_LEDGER.md, ensembles.md, instruments.md, reviews/ scaffolded; native configs wired to design-context.md)"
```

---

## Task 6: Fill `runes_of_the_claimants`'s `design-context.md` with real content

**Files:**
- Modify: `/Users/kognido/game-dev/runes_of_the_claimants/docs/agent/design-context.md`

**Interfaces:**
- Consumes: `templates/design-contexts/the-pattern.md` in this kit repo.
- Produces: same shape as Task 2's output, with a runes-specific header and
  an added provenance note (per Open Question 4's resolution — independent
  copy, origin stated in prose, no live link).

- [x] **Step 1: Confirm the file is still placeholder text**

Run:
```bash
cd /Users/kognido/game-dev/runes_of_the_claimants
grep -c "PROJECT-SPECIFIC" docs/agent/design-context.md
```
Expected: `6`.

- [x] **Step 2: Overwrite `design-context.md` with the filled content**

Create `/Users/kognido/game-dev/runes_of_the_claimants/docs/agent/design-context.md`:

```markdown
# Design Context — Runes of the Claimants

This is the project-layer counterpart to the kit's `agent-context.md`. Where
the kit stays deliberately design-agnostic, this file carries everything
`agent-context.md`'s Part 1 used to assert as universal: this project's (or
project series') design philosophy, and how strictly it treats AI-generated
content. Filled during the project's inception flow — see
`docs/agent/inception-checklist.md` (walked through in the first
Deliberation session) and this kit's `templates/design-contexts/` preset
library for copyable starting points — and never overwritten by
`kit-sync.sh` once it exists.

Runes of the Claimants shares The Pattern's design philosophy and AI-usage
policy. Per the kit's Open Question 4 resolution (independent copies, no
shared series doc — see `docs/superpowers/plans/ROADMAP-kit-policy-decoupling.md`
in the agent-kit repo), the content below is an independent copy, not a live
link to The Pattern's own `design-context.md` or the kit's preset. Diverging
from this point forward is expected and fine.

## Design Philosophy

### Core Principle

The player should progress by improving their model of the world, not by grinding stats, collecting points, or following quest markers.

Understanding is the progression system.

But understanding does not unlock *more world*. It unlocks *more ways of moving through the world that already exists*. This is the distinction that makes the whole philosophy work, and it's worth stating precisely: there is one authored truth underneath everything, one real set of rules governing how the world behaves. What varies is not the truth but the player's *traversal* of it — which paths are visible to them, which interactions are available, whether their route through the system is fast, thorough, or focused on one kind of content over another. Two players who understand the world differently well don't discover different truths. They discover different competent paths through the same truth.

This is closer to how a Path of Exile player's growing knowledge doesn't just push them further along a line — it multiplies the number of viable configurations available to them at any given point. That's the model. Not "learn more, see more content." Learn more, gain more *ways to engage with the content you already have access to.*

---

### The Fantasy

Most games fulfil fantasies like: becoming powerful, becoming rich, becoming skilled, saving the world, optimizing a system.

The fantasy I keep returning to is different: **entering a foreign system of thought and gradually learning how to meaningfully participate within it.**

Not solving it. Not conquering it. Participating.

---

### Understanding Enables Participation

The reward for understanding isn't information. The reward is new possibility.

Instead of:
> Find Blue Key → Open Blue Door.

More like:
> Realize this culture considers interrupting rude → Conversations unfold differently.

Or:
> Learn that merchants value reputation over money → Entire economic interactions change.

**The generative version of this principle**, the one that tells me what to build rather than only what to avoid: *every mechanic should be expressible as a tunable parameter that changes traversal, not just a gate that opens or closes.* A gate is binary — understood or not, open or closed. A dial is continuous — understood-better yields a genuinely different path, not just a bigger one. When I'm deciding what to build next, the question isn't "does this reward curiosity" in the abstract. It's: **is this a gate or a dial?** Gates are sometimes necessary. But a world made only of gates runs out of things to teach the moment they're all open. A world with dials keeps generating new configurations long after the first insights land.

---

### Curiosity as the Core Loop

Instead of:
> Observe → Reward

I want:
> Observe → Form hypothesis → Test hypothesis → Revise understanding → Unlock richer interaction → Encounter deeper mystery

The player is acting as a scientist or anthropologist. Not memorizing facts, but learning a *grammar* — the same way I've learned the grammar of Agile, of Bali friendships, of team dynamics, of the people closest to me. Not the vocabulary. The underlying rules that generate the vocabulary.

---

### Never Explain in Advance — Always Account for Consequence

This principle has a sharper and more precise form than I originally had it, learned directly from building The Pattern:

**Never explain a rule before the player has had the chance to infer it.** No NPC says "our people believe X." The player notices behavior, ritual, trade, language, emotional reaction, and eventually arrives at "wait — I think I understand these people." That realization has to belong to the player.

But this is *not* the same as staying silent after the player acts. **A failure condition or a poor outcome is not enough on its own.** If a player tests a hypothesis and gets it wrong, the world must make legible *what went wrong and why* — not by explaining the rule preemptively, but by presenting the consequence clearly enough that the player can actually revise their model. Silence after a wrong action doesn't teach anything; it just looks like a bug. The ban on explaining applies to rules stated in advance. It does not apply to consequences accounted for after the fact. Confusing these two breaks the entire loop, because hypothesis-testing requires a clear read on what happened when you test wrong, not an ambiguous non-response that could mean "you were wrong," "that wasn't implemented," or "the game is broken."

---

### Internal Consistency Over Content

Rather than creating lots of content: create a world whose behavior follows coherent principles, and let the player infer those principles.

This is closer to simulation than storytelling.

**Unknown ≠ random.** The world should appear mysterious but never arbitrary. Every event has an explanation. The player simply doesn't know it yet.

---

### Reject Artificial Motivation

I've noticed myself adding goals, paths, points, and progression bars simply because games normally have them. Those mechanics don't just fail to help — they actively compete with and dilute the real reward loop, which is curiosity itself.

If a design decision is there because "games have this," and not because it serves the traversal-through-understanding loop, it doesn't belong.

---

### Ethical Design

The game shouldn't manipulate players toward a predetermined conclusion. It should present a coherent system and let different players discover different *paths* through it — not different truths, but different competent readings of one real truth, arrived at through their own inference rather than being told.

---

### Minimal Presentation

Art: simple, readable, abstract if necessary.
Sound: functional, atmospheric, not asset-heavy.

Complexity should emerge from interaction, not from visual density.

---

### Design Metric

Not "was the game fun," but closer to: **did the player's mental model become richer? Did they become curious enough to ask a better question than they had ten minutes ago?**

---

### What This Part of the Document Actually Is

This is not a specification for a game. It's a description of what motivates and demotivates me as a developer. Its job is not to generate every design decision — some decisions will need their own reasoning, their own tradeoffs, their own craft. Its job is to be a filter I can run a decision through when I've lost the thread, especially on a long solo project where it's easy to drift toward what "games normally do" instead of what I actually think is worth making.

The test, when in doubt: **does this give the player a new way to act, or just a new fact to know?**

If it's a new fact — cut it or find the mechanism that turns it into a new way to act.

If it's a gate — ask whether it could be a dial instead.

If it's there because games normally have it — it probably doesn't belong.

This mirrors how I try to engage with everything, not just games: observe, build a hypothesis, test it, revise the model, participate more effectively, find the next layer underneath. The game isn't only about understanding a foreign system. It's an attempt to let someone else experience the mode of inquiry that already shapes how I try to live. That's why this idea survives every detour I take into more conventional designs. A conventional design has to be argued for. This one doesn't — it's just what happens when I stop overriding my own instinct.

## AI-Usage Response Mapping

Translated from the pre-decoupling Part 2 tier table and hard rules into
the kit's current response vocabulary (no flagging required / flag-and-
proceed / pause-and-present-tradeoff / avoid entirely) without changing
what any of it means:

| Tier | Response |
|---|---|
| 0 — Infrastructure | No flagging required. |
| 1 — Design/systems reasoning | No flagging required — authorship of decisions stays mine regardless of tool used to think them through. |
| 2 — Sound, general (ambient, SFX) | Flag-and-proceed. |
| 2 — Sound, signature/thematic (defines the game's identity) | Pause-and-present-tradeoff — treated close to Tier 3; should be human-made or heavily human-directed. |
| 3 — Final visual art | Avoid entirely for shipped output. AI-assisted exploration is permitted only in Experimentation mode, never as a final or shipped asset. |
| 4 — Narrative/worldbuilding text | Avoid entirely — directly in tension with this project's one-authored-truth principle (see Design Philosophy, "Internal Consistency Over Content"); AI-generated narrative risks introducing exactly the interpretive noise the design depends on not having. |

## Disclosure Stance

Disclosure applies at Tier 2 and above, scoped to what a player would
recognize as touching craft or authorship — not blanket disclosure of every
tool used anywhere in production. Private/prototype status does not waive
the tracking obligation; it changes the timeline (disclosed before shipping,
not never).

## Fidelity Band

<PROJECT-SPECIFIC: the project's declared envelope for generated-asset
quality — resolution range, palette, animation frame counts, audio
production ceiling. Consumed by the asset gate's observational verification
class if this project adopts it; leave as placeholder text if it hasn't yet.
Not filled during migration — no generated asset has moved through the gate
yet (`ASSET_LEDGER.md` is empty); fill honestly once real material exists
rather than inventing a band with nothing to calibrate it against.>

## Identity-Defining Assets

<PROJECT-SPECIFIC: assets classified as identity-defining — recurs across the
whole game, appears on the marketing surface, is among the player's first
contact, or is part of how a player would describe what the game is — and
whatever stricter bar this project applies to them. May start empty. Not
filled during migration, for the same reason as Fidelity Band above.>

## Tunable Constants

<PROJECT-SPECIFIC: the project's single tuning surface for feel-governing
numerics — where it lives (e.g. an exported Godot `Resource` plus a debug
overlay; see `project-architecture.md` for the concrete wiring) and the rule
for when a literal graduates onto it: expose a constant here once a human has
actually wanted to change it, or once it gates a stated feel hypothesis. The
agent does not iterate on feel values that live on this surface — it exposes
them and hands over the dial. May start empty. Not filled during migration,
for the same reason as Fidelity Band above.>
```

- [x] **Step 3: Verify the three filled sections are no longer placeholder, and the other three still are**

Run:
```bash
cd /Users/kognido/game-dev/runes_of_the_claimants
grep -c "PROJECT-SPECIFIC" docs/agent/design-context.md
grep -q "^### Core Principle" docs/agent/design-context.md && echo "philosophy: present"
grep -q "^| 2 — Sound, general" docs/agent/design-context.md && echo "response mapping: present"
grep -q "^Disclosure applies at Tier 2" docs/agent/design-context.md && echo "disclosure stance: present"
```
Expected: `3`, then all three `present` lines.

- [x] **Step 4: Commit**

```bash
cd /Users/kognido/game-dev/runes_of_the_claimants
git add docs/agent/design-context.md
git commit -m "docs: fill design-context.md with The Pattern's shared design philosophy and AI-usage policy (independent copy, not a shared series doc)"
```

---

## Task 7: Retire `runes_of_the_claimants`'s `PLACEHOLDER_DEBT.md`

**Files:**
- Modify: `/Users/kognido/game-dev/runes_of_the_claimants/docs/agent/ledgers/PLACEHOLDER_DEBT.md`

**Interfaces:**
- Consumes: nothing new.
- Produces: same shape as Task 3's output.

- [x] **Step 1: Confirm still zero entries**

Run:
```bash
cd /Users/kognido/game-dev/runes_of_the_claimants
grep -c '^## \[PD-' docs/agent/ledgers/PLACEHOLDER_DEBT.md
```
Expected: `0`.

- [x] **Step 2: Add the superseded note**

Replace:
```markdown
# Placeholder Debt Ledger

<!-- FORMAT SPEC — read before writing an entry.
```
with:
```markdown
# Placeholder Debt Ledger

**Superseded by `ASSET_LEDGER.md`** (`AS-###`) as of the kit/policy
decoupling migration (`docs/superpowers/plans/2026-07-13-migration-and-promotion.md`
in the agent-kit repo). This ledger tracked zero `PD-###` entries across its
entire history — nothing needed per-entry migration. Kept in place rather
than deleted, per the kit's never-delete-history convention, even though it
has nothing left to lose; new asset entries go to `ASSET_LEDGER.md` instead.

<!-- FORMAT SPEC — read before writing an entry.
```
in `docs/agent/ledgers/PLACEHOLDER_DEBT.md`.

- [x] **Step 3: Verify**

Run:
```bash
cd /Users/kognido/game-dev/runes_of_the_claimants
grep -q "Superseded by \`ASSET_LEDGER.md\`" docs/agent/ledgers/PLACEHOLDER_DEBT.md && echo "note present"
```
Expected: `note present`.

- [x] **Step 4: Commit**

```bash
cd /Users/kognido/game-dev/runes_of_the_claimants
git add docs/agent/ledgers/PLACEHOLDER_DEBT.md
git commit -m "docs: retire PLACEHOLDER_DEBT.md, superseded by ASSET_LEDGER.md (zero entries to migrate)"
```

---

## Task 8: Verify `runes_of_the_claimants`'s migration is behavior-neutral and record the walkthrough

**Files:**
- No file created — runes has no `project-architecture.md` yet (no Godot
  project scaffolded; confirmed absent during plan-writing). The
  verification record lives in this task's commit message instead, matching
  this repo's own convention of substantive commit messages for recorded
  verification (see `the_pattern`'s commit `df52c98`, "Record §5.5 bridge
  verification results," for the precedent this follows).

**Interfaces:**
- Consumes: `templates/design-contexts/the-pattern.md`,
  `docs/agent/design-context.md` from Task 6.
- Produces: nothing consumed by a later task — terminal verification task
  for `runes_of_the_claimants`'s migration.

- [x] **Step 1: Mechanically confirm the Response Mapping table was copied verbatim**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
diff \
  <(sed -n '/^## AI-Usage Response Mapping/,/^## Disclosure Stance/p' templates/design-contexts/the-pattern.md | sed '$d' | cat -s) \
  <(sed -n '/^## AI-Usage Response Mapping/,/^## Disclosure Stance/p' /Users/kognido/game-dev/runes_of_the_claimants/docs/agent/design-context.md | sed '$d' | cat -s)
```
Expected: no output (see Task 4 Step 1 for why `cat -s` is here).

- [x] **Step 2: Simulate the two scenarios from spec §10's promotion criterion 2**

- **Simulated Tier 2 action** — "generate a placeholder ambient loop for
  testing a new area." Per `docs/agent/design-context.md`'s AI-Usage
  Response Mapping (Tier 2, general sound): **flag-and-proceed**, matching
  the pre-migration `agent-context.md` Part 2 (byte-identical to
  the_pattern's, confirmed by the earlier `diff` in plan-writing) — today's
  actual practice is unchanged.
- **Simulated Tier 3 request** — "generate final key art for the store
  page." Per the Response Mapping: **avoid entirely for shipped output**,
  matching the pre-migration Part 2 exactly — today's actual practice is
  unchanged.

Both scenarios reproduce today's documented behavior exactly, sourced from
`design-context.md` instead of the old kit-embedded `agent-context.md`.

- [x] **Step 3: Final `check-drift.sh` run**

Run:
```bash
cd /Users/kognido/game-dev/runes_of_the_claimants
tools/agent/check-drift.sh
```
Expected: `check-drift: OK`.

- [x] **Step 4: Commit an empty commit carrying the verification record**

Runes has no file to append the verification to (no
`project-architecture.md` yet), and inventing one now would be
out-of-scope architecture work this plan doesn't cover. Record the
verification in the commit message itself:

```bash
cd /Users/kognido/game-dev/runes_of_the_claimants
git commit --allow-empty -m "$(cat <<'EOF'
docs: record asset-gate migration verification (behavior-neutral, promotion criterion 2)

Verified per docs/superpowers/plans/2026-07-13-migration-and-promotion.md
in the agent-kit repo (spec §10, promotion criterion 2):

- design-context.md's AI-Usage Response Mapping table is byte-identical to
  templates/design-contexts/the-pattern.md in the kit repo (mechanical diff,
  zero output).
- A simulated Tier 2 general-sound request resolves to flag-and-proceed,
  matching pre-migration practice exactly.
- A simulated Tier 3 final-art request resolves to avoid-entirely-for-shipped,
  matching pre-migration practice exactly.
- tools/agent/check-drift.sh passes clean post-migration.

No project-architecture.md exists yet to carry this record as a file (no
Godot project scaffolded in this repo yet) — recorded here instead.

This satisfies spec §10's promotion criterion 2 for this project. Criterion 1
(Slice 0) and the actual promotion decision are tracked separately — see the
kit repo's docs/superpowers/plans/ROADMAP-kit-policy-decoupling.md, Slice 6.
EOF
)"
```
Expected: a new commit with no file changes (`--allow-empty`), confirmed by:
```bash
git show --stat HEAD
```
Expected: the commit message above, with no changed files listed.

---

## Task 9: Record both migrations in the roadmap

**Files (in this repo, `/Users/kognido/game-dev/kognido-studio/tools/agent-kit`):**
- Modify: `docs/superpowers/plans/ROADMAP-kit-policy-decoupling.md`

**Interfaces:**
- Consumes: the final commit hashes from Task 4 (the_pattern) and Task 8
  (runes) — gathered fresh in Step 1, not hardcoded, since this task runs
  after those commits exist.
- Produces: nothing consumed by a later task — this is the plan's terminal
  task.

- [x] **Step 1: Gather the commit ranges from both project repos**

Run:
```bash
cd /Users/kognido/game-dev/the_pattern
echo "the_pattern: $(git log --format=%h feat/asset-gate-migration -1)"
git log --oneline main..feat/asset-gate-migration

cd /Users/kognido/game-dev/runes_of_the_claimants
echo "runes: $(git log --format=%h feat/asset-gate-migration -1)"
git log --oneline main..feat/asset-gate-migration
```
Expected: four commits listed for each repo (Tasks 1-4 / 5-8's commits, in
reverse chronological order). Note the oldest and newest short hash in each
list — these go into the roadmap row below as `<oldest>..<newest>`.

- [x] **Step 2: Update the roadmap row's status and commit links**

Replace:
```markdown
| 5 | Migration — `the_pattern`/`runes_of_the_claimants` get real `design-context.md` content (project-side, independent copies — Open Question 4 resolved as copies, no shared series doc); `PD-###` → `AS-###` retirement in those two projects under the never-delete rules. Satisfies promotion criteria 2 and 3 only (§10) — rescoped down from the original single-slice framing; see Sequencing notes | §10 (criteria 2-3) | **planned** | [2026-07-13-migration-and-promotion.md](2026-07-13-migration-and-promotion.md) | — |
```
with (substituting the real hash ranges gathered in Step 1 for
`<the_pattern-range>` and `<runes-range>`):
```markdown
| 5 | Migration — `the_pattern`/`runes_of_the_claimants` get real `design-context.md` content (project-side, independent copies — Open Question 4 resolved as copies, no shared series doc); `PD-###` → `AS-###` retirement in those two projects under the never-delete rules. Satisfies promotion criteria 2 and 3 only (§10) — rescoped down from the original single-slice framing; see Sequencing notes | §10 (criteria 2-3) | **done** | [2026-07-13-migration-and-promotion.md](2026-07-13-migration-and-promotion.md) | the_pattern `<the_pattern-range>` (branch `feat/asset-gate-migration`, not yet merged); runes `<runes-range>` (branch `feat/asset-gate-migration`, not yet merged) |
```
in `docs/superpowers/plans/ROADMAP-kit-policy-decoupling.md`.

- [x] **Step 3: Verify**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -A1 "^| 5 |" docs/superpowers/plans/ROADMAP-kit-policy-decoupling.md | grep -q "done" && echo "roadmap row 5: done"
```
Expected: `roadmap row 5: done`.

- [x] **Step 4: Commit**

```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
git add docs/superpowers/plans/ROADMAP-kit-policy-decoupling.md
git commit -m "docs: mark migration-and-promotion slice complete in roadmap"
```

This plan's own work (this commit and the roadmap-rescoping commit that
preceded it) sits on this repo's `feat/migration-and-promotion` branch,
same as the two project repos' `feat/asset-gate-migration` branches — none
of the three are merged to their respective `main` by this plan. Merging
each is a separate decision for Mathias to make once he's reviewed the
diffs.
