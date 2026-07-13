# Inception Flow + Preset Library Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the project-inception flow (§8) and the preset library
(`templates/design-contexts/`), with The Pattern's design philosophy and
AI-usage policy as the first preset — extracted verbatim from this kit's own
pre-decoupling history, not fabricated. Resolves the spec's Open Question 1
(inception flow shape) as the **hybrid**: `kit-sync.sh` scaffolds
`design-context.md` with placeholders and prints a pointer at scaffold time;
the first Deliberation session in a project whose `design-context.md` is
still placeholder text walks through a new `docs/agent/inception-checklist.md`,
using presets as optional starting points for the manifesto.

**Architecture:** The hybrid was chosen (confirmed with Mathias before
writing this plan) because it needs the smallest `kit-sync.sh` footprint:
`design-context.md` scaffolding already exists from Slice 1
(`docs/superpowers/plans/2026-07-13-kit-policy-decoupling-foundation.md`), so
the only new `kit-sync.sh` work is a one-line pointer note printed when that
file is freshly created. The checklist itself (`docs/inception-checklist.md`)
is a new kit-managed canonical doc — copied by `kit-sync.sh` like
`agent-operations.md`/`agent-context.md` — which means it is automatically
covered by `check-drift.sh`'s existing generic kit-copy-integrity check (the
`.kit-manifest` sha256 loop) with **zero new `check-drift.sh` code**, unlike
every prior slice. Presets stay kit-side only (`templates/design-contexts/`
in this repo) — they are never copied into a project's own file tree, since
`kit-sync.sh` is always invoked from a local kit checkout (the README already
assumes this ongoing proximity for "Editing a principle"), and copying a
preset's content into `design-context.md` is a one-time, human-and-agent
action during the inception Deliberation session, not a sync-time mechanism.

**Tech Stack:** Bash (`kit-sync.sh`), Markdown (canonical docs, templates,
mode contracts). No application runtime. Every task's tests are shell
assertions run directly (`grep`, `bash -n`, running the tools against a
scratch fixture), matching the verification style of the prior three plans.

**Spec of record:** `docs/superpowers/specs/2026-07-13-kit-policy-decoupling-and-asset-gate.md`
— this plan covers §8 (project inception flow) in full, including its
"Open Question (Gating) 1" (inception flow shape — resolved above as the
hybrid). If anything in this plan seems to contradict the spec, the spec
wins — stop and flag rather than silently picking one.

## Global Constraints

- **Work happens on a feature branch, never main.** Branch:
  `feat/inception-flow-and-preset-library`.
- **Kit-managed files are edited only in the kit repo, never in a project
  copy.** All edits in this plan happen in `agent-kit` itself.
- **The Pattern's and Runes of the Claimants' actual repos are untouched.**
  Per the roadmap's sequencing notes, nothing in Slices 2-4 touches those
  projects — all kit-repo work. The preset's content is extracted from this
  kit repo's own git history (commit `82bf8dd~1`'s `docs/agent-context.md`,
  the last version before the kit/policy decoupling removed Part 1), not
  from either project's live repo.
- **No cross-project policy references.** A preset is a copy at the moment
  it's selected; nothing in this plan wires a live link from a project's
  `design-context.md` back to `templates/design-contexts/`.
- **No fabricated preset content.** Every sentence in
  `templates/design-contexts/the-pattern.md`'s Design Philosophy section is
  the pre-decoupling manifesto text, reproduced verbatim (headers demoted one
  level to nest under this file's own `## Design Philosophy` heading; no
  wording changes). The AI-Usage Response Mapping and Disclosure Stance
  sections translate the old Part 2 tier table and hard rules into the
  current response vocabulary (no flagging required / flag-and-proceed /
  pause-and-present-tradeoff / avoid entirely) without changing what they
  mean. Fidelity Band, Identity-Defining Assets, and Tunable Constants stay
  the base template's own `<PROJECT-SPECIFIC>` placeholder text — the old
  document has no equivalent content for those (they postdate it, from
  Slices 2-3), and inventing specifics The Pattern never decided would
  misrepresent the preset as more settled than it is.
- **No new `check-drift.sh` code.** `docs/inception-checklist.md`'s
  existence and staleness are covered entirely by the existing kit-copy
  integrity check once it's added to `kit-sync.sh`'s `managed_src`/
  `managed_dst` arrays — confirmed in Task 9.

---

## Task 1: Create `templates/design-contexts/the-pattern.md` (the first preset)

**Files:**
- Create: `templates/design-contexts/the-pattern.md`

**Interfaces:**
- Consumes: nothing (source content is this kit repo's own git history,
  read directly during plan-writing via `git show 82bf8dd~1:docs/agent-context.md`).
- Produces: file at this path, `design-context.md`-shaped (same six section
  headings as `templates/design-context.md`), referenced by name from
  Task 2's README and Task 3's checklist; no other task parses its content
  mechanically.

- [ ] **Step 1: Confirm the file does not yet exist**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/design-contexts/the-pattern.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: file does not exist yet"
```
Expected: `EXPECTED-FAIL: file does not exist yet`.

- [ ] **Step 2: Confirm the extraction source is available and unchanged**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
git show 82bf8dd~1:docs/agent-context.md | grep -q "^## Core Principle" && echo "source confirmed"
git show 82bf8dd~1:docs/agent-context.md | grep -q "^# Part 2: AI-Usage Tiers" && echo "source confirmed"
```
Expected: `source confirmed` printed twice. (If this fails, the commit hash
has moved — do not proceed on an assumed source; re-locate the correct
pre-decoupling commit with `git log --oneline -- docs/agent-context.md` and
update every reference to `82bf8dd~1` in this plan before continuing.)

- [ ] **Step 3: Create the preset file**

Create `templates/design-contexts/the-pattern.md`:

```markdown
# Design Context Preset — The Pattern

This preset carries The Pattern's actual design philosophy and AI-usage
policy, extracted verbatim from this kit's own history — the content that
lived in `agent-context.md` Part 1 and Part 2 before the kit/policy
decoupling (commit `82bf8dd`; see
`docs/superpowers/specs/2026-07-13-kit-policy-decoupling-and-asset-gate.md`).
Runes of the Claimants shares this same philosophy.

**How to use this preset:** at project inception (see
`docs/agent/inception-checklist.md`), copy this file's section content over
`docs/agent/design-context.md`'s placeholders. This is a copy, not a link —
diverge freely afterward; nothing here stays synced to this file or to
The Pattern's own project once copied.

---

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
Not part of this preset — The Pattern's pre-decoupling policy predates the
asset gate and has no equivalent content to carry forward here.>

## Identity-Defining Assets

<PROJECT-SPECIFIC: assets classified as identity-defining — recurs across the
whole game, appears on the marketing surface, is among the player's first
contact, or is part of how a player would describe what the game is — and
whatever stricter bar this project applies to them. May start empty. Not
part of this preset for the same reason as Fidelity Band above.>

## Tunable Constants

<PROJECT-SPECIFIC: the project's single tuning surface for feel-governing
numerics — where it lives (e.g. an exported Godot `Resource` plus a debug
overlay; see `project-architecture.md` for the concrete wiring) and the rule
for when a literal graduates onto it: expose a constant here once a human has
actually wanted to change it, or once it gates a stated feel hypothesis. The
agent does not iterate on feel values that live on this surface — it exposes
them and hands over the dial. May start empty. Not part of this preset for
the same reason as Fidelity Band above.>
```

- [ ] **Step 4: Confirm the file now exists with the required structure**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/design-contexts/the-pattern.md && echo "file exists"
for h in "## Design Philosophy" "## AI-Usage Response Mapping" "## Disclosure Stance" "## Fidelity Band" "## Identity-Defining Assets" "## Tunable Constants"; do
  grep -qF "$h" templates/design-contexts/the-pattern.md || echo "MISSING: $h"
done
grep -q "^# Design Context Preset — The Pattern" templates/design-contexts/the-pattern.md || echo "MISSING: title heading"
grep -qF "Unknown ≠ random" templates/design-contexts/the-pattern.md || echo "MISSING: manifesto content"
```
Expected:
```
file exists
```
(no `MISSING:` lines).

- [ ] **Step 5: Commit**

```bash
git add templates/design-contexts/the-pattern.md
git commit -m "feat: add The Pattern design-context preset, extracted from pre-decoupling agent-context.md"
```

---

## Task 2: Create `templates/design-contexts/README.md` (preset library index)

**Files:**
- Create: `templates/design-contexts/README.md`

**Interfaces:**
- Consumes: Task 1's `the-pattern.md` filename.
- Produces: a landmark file listing available presets; referenced by name
  from Task 3's checklist, not parsed mechanically by any tool.

- [ ] **Step 1: Confirm the file does not yet exist**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/design-contexts/README.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: file does not exist yet"
```
Expected: `EXPECTED-FAIL: file does not exist yet`.

- [ ] **Step 2: Create the index**

Create `templates/design-contexts/README.md`:

```markdown
# Design Context Presets

Named, copyable `design-context.md` starting points — policy sets extracted
from real projects, offered so a new project doesn't have to start its
design philosophy and AI-usage policy from a blank page. Selecting a preset
copies its content into the new project's `docs/agent/design-context.md`;
it is never a live link back to this file or to the project it was
extracted from — divergence after copying is expected and fine (see
`docs/superpowers/specs/2026-07-13-kit-policy-decoupling-and-asset-gate.md`'s
Non-Goals).

Used from `docs/agent/inception-checklist.md`, step 1 ("Manifesto").

## Available presets

- `the-pattern.md` — The Pattern's curiosity-driven-traversal philosophy
  ("unknown ≠ random," minimal presentation) and its AI-avoidance-leaning
  response mapping (avoid entirely for final visual art and narrative text,
  flag-and-proceed for general sound, pause-and-present-tradeoff for
  signature/thematic music). Runes of the Claimants shares this same
  philosophy.
```

- [ ] **Step 3: Confirm the file landed**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "^# Design Context Presets" templates/design-contexts/README.md || echo "MISSING: title heading"
grep -qF "the-pattern.md" templates/design-contexts/README.md || echo "MISSING: preset listing"
```
Expected: no output (both checks pass silently).

- [ ] **Step 4: Commit**

```bash
git add templates/design-contexts/README.md
git commit -m "feat: add design-contexts preset library index"
```

---

## Task 3: Create `docs/inception-checklist.md` (kit source)

**Files:**
- Create: `docs/inception-checklist.md`

**Interfaces:**
- Consumes: Task 2's preset library path/name (`templates/design-contexts/`,
  its `README.md`).
- Produces: canonical checklist content at this kit-repo path — Task 4
  wires it into `kit-sync.sh` as a kit-managed copy landing at
  `docs/agent/inception-checklist.md` in a project.

- [ ] **Step 1: Confirm the file does not yet exist**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f docs/inception-checklist.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: file does not exist yet"
```
Expected: `EXPECTED-FAIL: file does not exist yet`.

- [ ] **Step 2: Create the checklist**

Create `docs/inception-checklist.md`:

```markdown
# Project Inception Checklist

Walked through once, in the first Deliberation session of a project whose
`docs/agent/design-context.md` is still placeholder text — see the
Deliberation mode contract's Inception clause and `agent-operations.md` §3's
mid-inception default (pause-and-present-tradeoff for Tier 2+ until this is
filled). Not a form: each step below is a conversation, not a field to fill
mechanically — a manifesto is not generated by answering a script's
prompts.

## 1. Manifesto

Three options, stated explicitly rather than defaulted into:
- **Write new** — talk through the project's design philosophy from
  scratch, in Deliberation mode, the same way any other design question
  gets explored.
- **Copy a preset** — if an existing preset in the kit's
  `templates/design-contexts/` fits (see that directory's `README.md` for
  what's available), copy its `## Design Philosophy` content into
  `design-context.md` verbatim, then diverge from it as understanding
  develops. Copying is not committing to keep it identical.
- **Point at a series-level doc** — if this project shares a philosophy
  with an existing series (e.g. a sequel), state that here and point at the
  shared document rather than duplicating it — see the roadmap's
  Sequencing note on series-level design context for the open question this
  still carries.

## 2. AI-Usage Response Mapping

For each Tier in `agent-context.md` Part 2 (0 through 4), state this
project's response: no flagging required, flag-and-proceed, pause-and-
present-tradeoff, or avoid entirely. A preset's response mapping is a
starting point, not a binding default — restate it deliberately even if it
matches the preset exactly, so the choice is this project's, not an
unexamined carry-over.

## 3. Disclosure Stance

What actually gets disclosed at ship, to whom, and when. This governs what
happens with the provenance record the kit tracks regardless of this stance
(`agent-operations.md` §4) — not whether provenance is tracked at all,
which is not optional.

## 4. Fidelity Band

The declared envelope for generated-asset quality — resolution range,
palette, animation frame counts, audio production ceiling. Consumed by the
asset gate's observational verification class once assets start flowing
through it (`ASSET_LEDGER.md`); fine to leave as placeholder text if the
project isn't generating assets yet.

## 5. Identity-Defining Assets

May start empty. Revisit whenever an asset is proposed that might trip one
of the four classification tests in `ASSET_LEDGER.md` (recurrence,
marketing surface, first contact, the description test).

## 6. Initial Ensemble Registry

`docs/agent/ensembles.md` may start with a single game-level `EN-1` (see
that file's format spec for the two-axis layer convention) — or empty, if
no asset composition exists yet to review as a whole. Not required to be
complete at inception; ensembles mature in place as the project grows.

## When this checklist is done

`design-context.md` no longer reads as placeholder text for at least the
Manifesto and AI-Usage Response Mapping sections — those two are what
`agent-operations.md` §3's mid-inception default keys off. Fidelity Band,
Identity-Defining Assets, and the ensemble registry may legitimately stay
sparse until the project has enough concrete material to fill them
honestly; forcing them to look complete before that point would be the
same "confident and closed" failure mode Deliberation mode's document
conventions warn against (`agent-context.md` Part 3).
```

- [ ] **Step 3: Confirm the file landed**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "^# Project Inception Checklist" docs/inception-checklist.md || echo "MISSING: title heading"
for s in "## 1. Manifesto" "## 2. AI-Usage Response Mapping" "## 3. Disclosure Stance" "## 4. Fidelity Band" "## 5. Identity-Defining Assets" "## 6. Initial Ensemble Registry"; do
  grep -qF "$s" docs/inception-checklist.md || echo "MISSING: $s"
done
```
Expected: no output (all checks pass silently).

- [ ] **Step 4: Commit**

```bash
git add docs/inception-checklist.md
git commit -m "feat: add project inception checklist"
```

---

## Task 4: Wire `docs/inception-checklist.md` into `kit-sync.sh`

**Files:**
- Modify: `tools/kit-sync.sh:9-12` (header comment, step 2 file list)
- Modify: `tools/kit-sync.sh:90-99` (`managed_src`/`managed_dst` arrays)
- Modify: `tools/kit-sync.sh:150-162` (fillable-file loop — add the
  scaffold-time pointer note for `docs/agent/design-context.md`)

**Interfaces:**
- Consumes: Task 3's `docs/inception-checklist.md`.
- Produces: a fixture project directory containing
  `docs/agent/inception-checklist.md` after sync (covered by the existing
  kit-copy-integrity check, per this plan's Global Constraints — exercised
  in Task 9), and a pointer note in `kit-sync.sh`'s console output whenever
  `docs/agent/design-context.md` is freshly created.

- [ ] **Step 1: Set up a scratch fixture and confirm the pointer note doesn't print yet**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-inception-fixture
mkdir -p /tmp/agent-kit-inception-fixture
tools/kit-sync.sh --dry-run /tmp/agent-kit-inception-fixture | grep -i "inception-checklist" && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: pointer note not present yet"
```
Expected: `EXPECTED-FAIL: pointer note not present yet`.

- [ ] **Step 2: Update the header comment's step-2 file list**

Replace:
```bash
#   2. Kit-managed files (always overwritten in the project):
#        docs/agent/agent-context.md, docs/agent/agent-operations.md,
#        .claude/commands/mode/*.md, .opencode/agent/*.md,
#        tools/agent/check-drift.sh
```
with:
```bash
#   2. Kit-managed files (always overwritten in the project):
#        docs/agent/agent-context.md, docs/agent/agent-operations.md,
#        docs/agent/inception-checklist.md, .claude/commands/mode/*.md,
#        .opencode/agent/*.md, tools/agent/check-drift.sh
```

- [ ] **Step 3: Add `inception-checklist.md` to the managed arrays**

Current:
```bash
managed_src=(
  "docs/agent-context.md"
  "docs/agent-operations.md"
  "tools/check-drift.sh"
)
managed_dst=(
  "docs/agent/agent-context.md"
  "docs/agent/agent-operations.md"
  "tools/agent/check-drift.sh"
)
```

Replace with:
```bash
managed_src=(
  "docs/agent-context.md"
  "docs/agent-operations.md"
  "docs/inception-checklist.md"
  "tools/check-drift.sh"
)
managed_dst=(
  "docs/agent/agent-context.md"
  "docs/agent/agent-operations.md"
  "docs/agent/inception-checklist.md"
  "tools/agent/check-drift.sh"
)
```

- [ ] **Step 4: Add the scaffold-time pointer note**

Current:
```bash
for i in "${!fillable_src[@]}"; do
  src="$kit/${fillable_src[$i]}"; dst="$project/${fillable_dst[$i]}"
  if [ -f "$dst" ]; then
    [ "$dry_run" -eq 1 ] && note "keep    ${fillable_dst[$i]} (exists; never overwritten)"
    continue
  fi
  if [ "$dry_run" -eq 1 ]; then
    note "create  ${fillable_dst[$i]} (fill <placeholders> after sync)"
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
  fi
done
```

Replace with:
```bash
for i in "${!fillable_src[@]}"; do
  src="$kit/${fillable_src[$i]}"; dst="$project/${fillable_dst[$i]}"
  if [ -f "$dst" ]; then
    [ "$dry_run" -eq 1 ] && note "keep    ${fillable_dst[$i]} (exists; never overwritten)"
    continue
  fi
  if [ "$dry_run" -eq 1 ]; then
    note "create  ${fillable_dst[$i]} (fill <placeholders> after sync)"
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
  fi
  if [ "${fillable_dst[$i]}" = "docs/agent/design-context.md" ]; then
    note "          -> new project? see docs/agent/inception-checklist.md and this kit's templates/design-contexts/ preset library before filling it in"
  fi
done
```

- [ ] **Step 5: Confirm the pointer note now prints on a fresh fixture**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-inception-fixture
mkdir -p /tmp/agent-kit-inception-fixture
tools/kit-sync.sh --dry-run /tmp/agent-kit-inception-fixture | grep -i "inception-checklist"
```
Expected (two lines, order may vary — one for the managed-copy dry-run note,
one for the pointer):
```
create  docs/agent/inception-checklist.md
          -> new project? see docs/agent/inception-checklist.md and this kit's templates/design-contexts/ preset library before filling it in
```

- [ ] **Step 6: Run a real sync and confirm both files land, with matching content**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh /tmp/agent-kit-inception-fixture
diff docs/inception-checklist.md /tmp/agent-kit-inception-fixture/docs/agent/inception-checklist.md && echo "MATCH: inception-checklist.md"
test -f /tmp/agent-kit-inception-fixture/docs/agent/design-context.md && echo "design-context.md scaffolded"
```
Expected:
```
kit-sync: done → /tmp/agent-kit-inception-fixture
MATCH: inception-checklist.md
design-context.md scaffolded
```

- [ ] **Step 7: Confirm the pointer note does not repeat on a second sync (file already exists)**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh --dry-run /tmp/agent-kit-inception-fixture | grep -i "inception-checklist" && echo "FAIL: pointer note printed again for an already-scaffolded project" || echo "correctly silent on already-scaffolded project"
```
Expected: `correctly silent on already-scaffolded project`.

- [ ] **Step 8: Clean up and commit**

```bash
rm -rf /tmp/agent-kit-inception-fixture
git add tools/kit-sync.sh
git commit -m "feat: wire inception-checklist.md into kit-sync.sh and print a scaffold-time pointer"
```

---

## Task 5: Point `templates/design-context.md`'s header at the checklist and preset library

**Files:**
- Modify: `templates/design-context.md:1-9` (header paragraph)

**Interfaces:**
- Consumes: Task 3's checklist path, Task 2's preset library path.
- Produces: updated header prose only; no other task parses this file's
  header text.

- [ ] **Step 1: Confirm the current header still points at the generic README**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -qF "see the kit's" templates/design-context.md && grep -qF "\`README.md\`" templates/design-context.md && echo "EXPECTED-FAIL: header still points at README.md" || echo "UNEXPECTED-PASS"
```
Expected: `EXPECTED-FAIL: header still points at README.md`.

- [ ] **Step 2: Replace the header paragraph**

Replace:
```markdown
# Design Context — <PROJECT NAME>

This is the project-layer counterpart to the kit's `agent-context.md`. Where
the kit stays deliberately design-agnostic, this file carries everything
`agent-context.md`'s Part 1 used to assert as universal: this project's (or
project series') design philosophy, and how strictly it treats AI-generated
content. Filled during the project's inception flow — see the kit's
`README.md` — and never overwritten by `kit-sync.sh` once it exists.
```
with:
```markdown
# Design Context — <PROJECT NAME>

This is the project-layer counterpart to the kit's `agent-context.md`. Where
the kit stays deliberately design-agnostic, this file carries everything
`agent-context.md`'s Part 1 used to assert as universal: this project's (or
project series') design philosophy, and how strictly it treats AI-generated
content. Filled during the project's inception flow — see
`docs/agent/inception-checklist.md` (walked through in the first
Deliberation session) and this kit's `templates/design-contexts/` preset
library for copyable starting points — and never overwritten by
`kit-sync.sh` once it exists.
```

- [ ] **Step 3: Confirm the edit landed**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -qF "docs/agent/inception-checklist.md" templates/design-context.md || echo "MISSING: checklist pointer"
grep -qF "templates/design-contexts/" templates/design-context.md || echo "MISSING: preset library pointer"
```
Expected: no output (both checks pass silently).

- [ ] **Step 4: Commit**

```bash
git add templates/design-context.md
git commit -m "docs: point design-context.md header at the inception checklist and preset library"
```

---

## Task 6: Add the Inception clause to the Deliberation mode contract

**Files:**
- Modify: `templates/mode-contracts/deliberation.md` (append one paragraph)
- Regenerate (via `tools/kit-sync.sh`, no hand edits):
  `templates/claude-commands/mode/deliberation.md`,
  `templates/opencode-agents/deliberation.md`,
  `templates/codex-prompts/mode-deliberation.md`

**Interfaces:**
- Consumes: Task 3's checklist path, Task 2's preset library path.
- Produces: nothing consumed by later tasks in this plan.

- [ ] **Step 1: Confirm the clause is not yet present**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "^\*\*Inception:\*\*" templates/mode-contracts/deliberation.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: clause not present yet"
```
Expected: `EXPECTED-FAIL: clause not present yet`.

- [ ] **Step 2: Append the clause**

After the existing `**Instrumentation opportunities:**` paragraph (the last
paragraph in the file), append:

```markdown

**Inception:** if `docs/agent/design-context.md` still reads as placeholder
text (its `<PROJECT-SPECIFIC: ...>` markers unfilled, at minimum in
Manifesto or the AI-Usage Response Mapping section) at the start of a
Deliberation session, that is this session's first order of business — walk
`docs/agent/inception-checklist.md` before any other Deliberation work,
using `templates/design-contexts/` presets as optional starting points.
This is the concrete mechanism `agent-operations.md` §3's mid-inception
pause-and-present-tradeoff default exists to backstop.
```

- [ ] **Step 3: Confirm the fragment edit landed**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "^\*\*Inception:\*\*" templates/mode-contracts/deliberation.md || echo "FAIL: clause missing"
grep -qF "docs/agent/inception-checklist.md" templates/mode-contracts/deliberation.md || echo "FAIL: checklist pointer missing"
```
Expected: no output (both checks pass silently).

- [ ] **Step 4: Run a real sync against a scratch project to trigger fragment regeneration**

`kit-sync.sh`'s step 1 splices each `templates/mode-contracts/*.md` fragment
into the three per-tool generated files **inside the kit repo itself**
whenever it runs without `--dry-run` — the same mechanism exercised by
every prior slice's mode-contract task.

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-inception-modecontract
mkdir -p /tmp/agent-kit-inception-modecontract
tools/kit-sync.sh /tmp/agent-kit-inception-modecontract
```
Expected: `kit-sync: done → /tmp/agent-kit-inception-modecontract`.

- [ ] **Step 5: Confirm all three per-tool generated files picked up the edit**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
for f in templates/claude-commands/mode/deliberation.md templates/opencode-agents/deliberation.md templates/codex-prompts/mode-deliberation.md; do
  grep -q "^\*\*Inception:\*\*" "$f" || echo "MISSING in $f"
done
rm -rf /tmp/agent-kit-inception-modecontract
```
Expected: no output (no `MISSING` lines).

- [ ] **Step 6: Commit**

```bash
git add templates/mode-contracts/deliberation.md \
  templates/claude-commands/mode/deliberation.md templates/opencode-agents/deliberation.md templates/codex-prompts/mode-deliberation.md
git commit -m "feat: wire the inception checklist and preset library into the Deliberation mode contract"
```

---

## Task 7: Document Project Inception in `docs/agent-operations.md`

**Files:**
- Modify: `docs/agent-operations.md:67-70` (§3's mid-inception sentence)
- Modify: `docs/agent-operations.md:301` (append `## 13. Project Inception`
  after the end of `## 12. Instrumentation`)

**Interfaces:**
- Consumes: Task 3's checklist path, Task 2's preset library path.
- Produces: canonical-doc prose only; no other task greps this file's
  content.

- [ ] **Step 1: Write the verification script and confirm it fails against current content**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "^## 13. Project Inception" docs/agent-operations.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: section 13 not present yet"
```
Expected: `EXPECTED-FAIL: section 13 not present yet`.

- [ ] **Step 2: Replace the mid-inception forward-reference with a concrete pointer**

Replace:
```markdown
A project whose `design-context.md` response mapping is still placeholder
text (mid-inception; see the kit's project inception flow) defaults to
pause-and-present-tradeoff for anything Tier 2 or above until it is filled —
an unfilled policy is not permission.
```
with:
```markdown
A project whose `design-context.md` response mapping is still placeholder
text (mid-inception; see `docs/agent/inception-checklist.md`, §13 below)
defaults to pause-and-present-tradeoff for anything Tier 2 or above until it
is filled — an unfilled policy is not permission.
```

- [ ] **Step 3: Append `## 13. Project Inception` at the end of the file**

After the final line of `## 12. Instrumentation` (`...see the Deliberation
mode contract.`), append:

```markdown

## 13. Project Inception

A project's `docs/agent/design-context.md` does not start from a blank
philosophy. `docs/agent/inception-checklist.md` — walked through in the
first Deliberation session where the file is still placeholder text (see
the Deliberation mode contract's Inception clause) — covers the manifesto,
the per-tier AI-usage response mapping, the disclosure stance, the initial
fidelity band, identity-defining classifications, and the initial ensemble
registry.

**Preset library:** `templates/design-contexts/` in the kit repo — named,
copyable `design-context.md` starting points extracted from real projects
(The Pattern's is the first). Selecting a preset copies its content; it is
never a live link back to the preset or the project it came from —
divergence after copying is expected and fine.
```

- [ ] **Step 4: Re-run the verification script and confirm all edits landed**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "^## 13. Project Inception" docs/agent-operations.md || echo "MISSING: section 13"
grep -qF "docs/agent/inception-checklist.md" docs/agent-operations.md || echo "MISSING: checklist pointer"
grep -qF "templates/design-contexts/" docs/agent-operations.md || echo "MISSING: preset library pointer"
grep -qF "see the kit's project inception flow" docs/agent-operations.md && echo "FAIL: old vague pointer still present"
```
Expected: no output (no `MISSING:`/`FAIL:` lines).

- [ ] **Step 5: Commit**

```bash
git add docs/agent-operations.md
git commit -m "docs: document project inception and the preset library in agent-operations.md"
```

---

## Task 8: Update the kit's `README.md`

**Files:**
- Modify: `README.md:13-32` (Contents tree)
- Modify: `README.md:57-59` (post-sync instructions paragraph)

**Interfaces:**
- Consumes: Task 1-3's new paths.
- Produces: prose only; no other task depends on this file.

- [ ] **Step 1: Confirm the new paths are not yet listed**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "inception-checklist.md" README.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: not listed yet"
```
Expected: `EXPECTED-FAIL: not listed yet`.

- [ ] **Step 2: Add the new files to the Contents tree**

Replace:
```
docs/
  agent-context.md        canonical: AI-usage tiers + mode discipline
  agent-operations.md     canonical: operational rules (distilled from the spec)
templates/
  AGENTS.md               thin native config for Codex + OpenCode (fill <placeholders>)
  CLAUDE.md               thin native config for Claude Code
  design-context.md       thin per-project design-philosophy + AI-policy template (fill <placeholders>)
  opencode.json           OpenCode instructions wiring
```
with:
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
```

(Note: this plan corrects only the alignment needed for the two new lines
it adds — pre-existing minor column drift elsewhere in this tree, and the
tree's silence on `ensembles.md`/`instruments.md`/`reviews/`/ledgers added
in Slices 2-3, are out of scope here; they predate this plan and are not
introduced by it.)

- [ ] **Step 3: Extend the post-sync instructions paragraph**

Replace:
```markdown
After first sync in a new project: fill the `<PROJECT-SPECIFIC>` placeholders
in `AGENTS.md` and `docs/agent/design-context.md`, and grow
`docs/agent/project-architecture.md` from the first Deliberation sessions.
```
with:
```markdown
After first sync in a new project: fill the `<PROJECT-SPECIFIC>` placeholders
in `AGENTS.md` and `docs/agent/design-context.md`, and grow
`docs/agent/project-architecture.md` from the first Deliberation sessions.
For `design-context.md` specifically, use `docs/agent/inception-checklist.md`
(scaffolded by the same sync) and the `templates/design-contexts/` preset
library rather than starting from a blank page.
```

- [ ] **Step 4: Confirm the edits landed**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -qF "inception-checklist.md" README.md || echo "MISSING: checklist reference"
grep -qF "design-contexts/" README.md || echo "MISSING: preset library reference"
```
Expected: no output (both checks pass silently).

- [ ] **Step 5: Commit**

```bash
git add README.md
git commit -m "docs: document the inception checklist and preset library in the kit README"
```

---

## Task 9: End-to-end fixture verification

**Files:** none modified — this task only exercises Tasks 1-8 together
against a clean fixture project.

**Interfaces:**
- Consumes: every artifact produced by Tasks 1-8.
- Produces: nothing persisted in the repo; disposable fixtures under `/tmp`.

- [ ] **Step 1: Build a fully clean fixture from scratch**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-inception-fixture-clean
mkdir -p /tmp/agent-kit-inception-fixture-clean
cd /tmp/agent-kit-inception-fixture-clean
git init -q
tools_dir=/Users/kognido/game-dev/kognido-studio/tools/agent-kit
"$tools_dir/tools/kit-sync.sh" --dry-run /tmp/agent-kit-inception-fixture-clean
```
Expected: dry-run output lists `create` for `docs/agent/inception-checklist.md`
exactly once, and the scaffold-time pointer note appears once, immediately
after the `docs/agent/design-context.md` creation line.

- [ ] **Step 2: Run the real sync**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh /tmp/agent-kit-inception-fixture-clean
```
Expected: `kit-sync: done → /tmp/agent-kit-inception-fixture-clean`.

- [ ] **Step 3: Run check-drift.sh and confirm a full pass**

Run:
```bash
cd /tmp/agent-kit-inception-fixture-clean
touch docs/agent/project-architecture.md
git add -A
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh 2>&1
echo "exit: $?"
```
Expected: `check-drift: OK` and `exit: 0`. (The `project-architecture.md`
placeholder is the same known, pre-existing gap prior slices' end-to-end
tasks have documented — this plan does not create that file, only isolates
it so this task's own result is unambiguous.)

- [ ] **Step 4: Confirm the existing kit-copy-integrity check covers `inception-checklist.md` with zero new check-drift.sh code**

This is the check specified in this plan's Global Constraints — verify it
here rather than asserting it.

Run:
```bash
cd /tmp/agent-kit-inception-fixture-clean
echo "# hand-edited, must be flagged" >> docs/agent/inception-checklist.md
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh 2>&1 | grep -q "kit-managed file 'docs/agent/inception-checklist.md' does not match .kit-manifest" && echo "PASS: hand-edit detected by the existing generic check" || echo "FAIL: hand-edit not detected"
tools_dir=/Users/kognido/game-dev/kognido-studio/tools/agent-kit
"$tools_dir/tools/kit-sync.sh" /tmp/agent-kit-inception-fixture-clean
bash "$tools_dir/tools/check-drift.sh" 2>&1 | grep -q "inception-checklist" && echo "FAIL: still flagged after resync" || echo "PASS: clears after resync"
rm docs/agent/inception-checklist.md
bash "$tools_dir/tools/check-drift.sh" 2>&1 | grep -q "kit-managed file 'docs/agent/inception-checklist.md' is missing" && echo "PASS: missing-file detected by the existing generic check" || echo "FAIL: missing-file not detected"
```
Expected:
```
PASS: hand-edit detected by the existing generic check
PASS: clears after resync
PASS: missing-file detected by the existing generic check
```

- [ ] **Step 5: Confirm the preset extracted correctly by diffing against the fixture's own copy of design-context.md after a manual copy-in**

This simulates the inception checklist's step 1 ("copy a preset") to
confirm the preset's Design Philosophy section is self-contained, valid
markdown that drops cleanly into `design-context.md`.

Run:
```bash
cd /tmp/agent-kit-inception-fixture-clean
tools_dir=/Users/kognido/game-dev/kognido-studio/tools/agent-kit
"$tools_dir/tools/kit-sync.sh" /tmp/agent-kit-inception-fixture-clean
cp "$tools_dir/templates/design-contexts/the-pattern.md" docs/agent/design-context.md
bash "$tools_dir/tools/check-drift.sh" 2>&1 | grep -i "design-context" && echo "FAIL: copied-in preset flagged by design-context existence check" || echo "PASS: preset copy satisfies the existence check"
grep -q "^## Design Philosophy" docs/agent/design-context.md && echo "PASS: Design Philosophy heading present in copied file"
```
Expected:
```
PASS: preset copy satisfies the existence check
PASS: Design Philosophy heading present in copied file
```

- [ ] **Step 6: Clean up the fixture**

Run:
```bash
rm -rf /tmp/agent-kit-inception-fixture-clean
```

No commit for this task — verification only, fixtures are disposable and
outside the repo.

---

## Self-Review

**1. Spec coverage** (against `docs/superpowers/specs/2026-07-13-kit-policy-decoupling-and-asset-gate.md`
§8 and its Open Question 1):
- Preset library, `templates/design-contexts/`, The Pattern's becomes the
  first preset, extracted (manifesto + avoidance mapping + disclosure
  stance), selecting copies rather than links → Task 1, Task 2. ✓
- The flow covers manifesto (write new / copy preset / point at series-level
  doc), per-tier response mapping, disclosure stance, initial fidelity band,
  identity-defining classifications (may start empty), initial ensemble
  registry (may start with one game-level `EN-1`) → Task 3 (all six as
  numbered checklist steps). ✓
- Open Question 1, inception flow shape (script prompts / guided
  first-session protocol / hybrid) → resolved as the hybrid, confirmed with
  Mathias before writing this plan (see Architecture section and the
  conversation's own record); implemented as Task 4 (scaffold + pointer)
  and Task 6 (Deliberation-mode checklist walk-through). ✓
- Mid-inception default cross-reference (`agent-operations.md` §3, already
  shipped in Slice 1 with a forward-reference to "the kit's project
  inception flow") now resolves to a concrete file → Task 7. ✓

**Explicitly out of scope for this plan** (per the roadmap's own slice
boundaries in `docs/superpowers/plans/ROADMAP-kit-policy-decoupling.md`):
any edits inside `the_pattern` or `runes_of_the_claimants`'s own repos (this
plan only reads this kit repo's git history for extraction, per its Global
Constraints); the `PD-###` → `AS-###` migration; Slice 0; the three
promotion-to-main criteria; the series-level design-context open question
(roadmap Open Question 4) — the checklist's Manifesto step names this as a
still-open question rather than resolving it. None of those are touched by
any task above.

**2. Placeholder scan:** no `TBD`/`TODO`/"add appropriate" language in any
step; every step shows complete file content or an exact command with exact
expected output. The preset's Fidelity Band, Identity-Defining Assets, and
Tunable Constants sections keep the base template's own
`<PROJECT-SPECIFIC>` placeholder text deliberately (see Global Constraints'
"No fabricated preset content") — this is the template's documented
contract for those fields, not a plan-writing shortcut.

**3. Type/interface consistency:** the path `docs/agent/inception-checklist.md`
and the pointer phrase `templates/design-contexts/` are spelled identically
across Tasks 3, 4, 5, 6, 7, and 8 (checked by re-reading each occurrence
while writing this plan). `kit-sync.sh`'s `managed_src`/`managed_dst` array
insertion in Task 4 keeps both arrays' new entry at the same index (position
3 of 4), preserving the index-alignment the manifest-writing loop and
Slice 3's Task 6 precedent both depend on.
