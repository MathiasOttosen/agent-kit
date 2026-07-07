# Conceptual Model Ledger + Mode Terminology Fixes Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix the "tier" vs "Mode" terminology collision and dead-document placement found in the 2026-07-07 tuning notes, and add a new `CONCEPTUAL_MODEL.md` whiteboard ledger so conceptual dialogue persists across sessions and syncs bidirectionally with concrete design/experiment work.

**Architecture:** All changes are to the agent-kit's canonical/template files (`docs/agent-context.md`, `docs/agent-operations.md`, `templates/mode-contracts/*.md`, `templates/ledgers/*.md`, `tools/kit-sync.sh`, `tools/check-drift.sh`). No application code, no runtime logic — this is a docs-and-tooling kit, so "tests" are grep-based content assertions and actual execution of the two shell scripts. The final task regenerates the per-tool mode files from the edited fragments and runs the real sync against the one already-instantiated project (`runes_of_the_claimants`) to prove the whole pipeline still works end to end.

**Tech Stack:** Markdown, Bash (`kit-sync.sh`, `check-drift.sh`), git.

## Global Constraints

- Use **Mode** (Deliberation / Experimentation / Solidification / Maintenance / Implementation) for document/decision confidence language everywhere. **Tier** is reserved exclusively for the AI-usage/disclosure axis (Tier 0–4) in `agent-context.md` Part 2. Never use "tier" to describe a document's own confidence/posture.
- `CM-#` IDs are **not** zero-padded (deliberately distinct from `EXP-###`/`PD-###`/`WK-###`, signaling lighter weight) — write `CM-1`, `CM-2`, not `CM-001`.
- `CONCEPTUAL_MODEL.md` is exempt from the closure/resolution expectation the other three ledgers carry. Do not add branch-coherence, staleness, or referential-integrity checks for it — existence-only, per the approved spec's explicit Non-Goals.
- Every markdown edit in this plan is an addition or targeted amendment to existing files — do not reformat or reflow unrelated surrounding text.
- Spec of record: `docs/superpowers/specs/2026-07-07-conceptual-model-ledger-design.md`. If anything in this plan seems to contradict it, the spec wins — stop and flag rather than silently picking one.

---

### Task 1: Create the `CONCEPTUAL_MODEL.md` ledger template

**Files:**
- Create: `templates/ledgers/CONCEPTUAL_MODEL.md`

**Interfaces:**
- Produces: a ledger file at this path with heading `# Conceptual Model`, a `<!-- FORMAT SPEC ... -->` comment block documenting the `CM-#` ID scheme and status vocabulary (`open-gating`, `open-deferred`, `hypothesis`, `provisional`, `resolved`, `invalidated`), and a `## Threads` section. Tasks 2–8 all reference this file's path and vocabulary.

- [ ] **Step 1: Confirm the file does not yet exist**

Run: `test -f templates/ledgers/CONCEPTUAL_MODEL.md && echo EXISTS || echo MISSING`
Expected: `MISSING`

- [ ] **Step 2: Write the ledger template**

Write `templates/ledgers/CONCEPTUAL_MODEL.md` with exactly this content:

```markdown
# Conceptual Model

<!-- FORMAT SPEC — read before writing a thread.

Whiteboard, not spec. Threads here can be half-formed, contradictory, or
stale — that's expected, not a defect. This file exists so a conceptual
thread survives between sessions; reconciling it is what Deliberation-mode
dialogue is for, not a precondition for writing something down here.

Tracks unresolved-understanding risk: conceptual theses and open questions
raised in Deliberation-mode dialogue, not yet reconciled with concrete design
or experiments. Unlike the other three ledgers, this one is exempt from the
closure expectation — contradictions and staleness are allowed to sit here
indefinitely.

IDs: CM-# — assigned sequentially, never reused. Not zero-padded (kept short
since this file is edited live, mid-conversation, more often than the other
ledgers).

Status vocabulary (exactly these):
  open-gating       — unresolved; another stated decision assumes an answer
                       to this, so answering it may reshape that decision
  open-deferred     — unresolved; safe to postpone, nothing else depends on
                       a specific answer yet
  hypothesis        — a named, falsifiable claim not yet promoted to an
                       EXP-### entry (see boundary below)
  provisional       — a working thesis: currently believed, not yet tested
  resolved          — settled; prose states the resolution and date
  invalidated       — turned out wrong; prose states what replaced it and date

Entry = one `### [CM-#] short title` heading + these bold fields:
  - **Status:**
  - **Linked:** <EXP-###/PD-###/WK-### or a design doc path — add once this
    graduates into one of those; omit otherwise>

...followed by freeform prose: current thinking, competing views if any
(two threads may openly contradict each other rather than being forced into
agreement), why it matters, what would resolve it.

Boundary against OPEN_EXPERIMENTS.md: a `hypothesis`-status thread is NOT an
EXP-### entry. It only becomes one once it moves into Experimentation mode
and code is written — at that point the new EXP-### entry's Linked field
points back here, and this thread's Linked field points forward to it.

Lifecycle, unlike the other three ledgers: prose and Status may both be
edited freely and repeatedly as understanding shifts — this file is meant to
be rewritten in place, not only appended to. Git history is the changelog.
Threads are never required to reach `resolved`/`invalidated` before other
work proceeds; an open, stale thread is a legitimate state here, not mess.

Example entry:

### [CM-1] Does the sigil interaction need drag, or is click-to-node enough?
- **Status:** resolved — click-to-node chosen, 2026-07-07
- **Linked:** docs/superpowers/specs/2026-07-07-runes-of-the-claimants-design-v2.md

Drag risked fine-motor precision problems on a small, dense canvas.
Click-to-node resolves that, at some cost to the "toying with something"
feel drag would have given. Revisit if playtesting shows click-to-node feels
too mechanical.
-->

## Threads
```

- [ ] **Step 3: Verify the file's key structural markers**

Run:
```bash
grep -c "^# Conceptual Model$" templates/ledgers/CONCEPTUAL_MODEL.md
grep -c "^## Threads$" templates/ledgers/CONCEPTUAL_MODEL.md
grep -c "IDs: CM-#" templates/ledgers/CONCEPTUAL_MODEL.md
grep -c "open-gating" templates/ledgers/CONCEPTUAL_MODEL.md
```
Expected: `1`, `1`, `1`, `1` (one match each, in that order).

- [ ] **Step 4: Commit**

```bash
git add templates/ledgers/CONCEPTUAL_MODEL.md
git commit -m "Add CONCEPTUAL_MODEL.md whiteboard ledger template"
```

---

### Task 2: Wire the new ledger into `kit-sync.sh`

**Files:**
- Modify: `tools/kit-sync.sh` (the `fillable_src`/`fillable_dst` arrays, currently at lines 116–131)

**Interfaces:**
- Consumes: `templates/ledgers/CONCEPTUAL_MODEL.md` (Task 1).
- Produces: `kit-sync.sh <project>` creates `docs/agent/ledgers/CONCEPTUAL_MODEL.md` in any target project if absent, and never overwrites it if present (same fillable-file semantics as the other three ledgers).

- [ ] **Step 1: Confirm current behavior omits the new ledger**

Run: `./tools/kit-sync.sh --dry-run /tmp/kit-sync-test-1 | grep CONCEPTUAL_MODEL`
Expected: no output (empty) — the file isn't wired up yet.

- [ ] **Step 2: Edit the fillable arrays**

In `tools/kit-sync.sh`, change:

```bash
fillable_src=(
  "templates/AGENTS.md"
  "templates/CLAUDE.md"
  "templates/opencode.json"
  "templates/ledgers/PLACEHOLDER_DEBT.md"
  "templates/ledgers/OPEN_EXPERIMENTS.md"
  "templates/ledgers/INPUT_WORKAROUNDS.md"
)
fillable_dst=(
  "AGENTS.md"
  "CLAUDE.md"
  "opencode.json"
  "docs/agent/ledgers/PLACEHOLDER_DEBT.md"
  "docs/agent/ledgers/OPEN_EXPERIMENTS.md"
  "docs/agent/ledgers/INPUT_WORKAROUNDS.md"
)
```

to:

```bash
fillable_src=(
  "templates/AGENTS.md"
  "templates/CLAUDE.md"
  "templates/opencode.json"
  "templates/ledgers/PLACEHOLDER_DEBT.md"
  "templates/ledgers/OPEN_EXPERIMENTS.md"
  "templates/ledgers/INPUT_WORKAROUNDS.md"
  "templates/ledgers/CONCEPTUAL_MODEL.md"
)
fillable_dst=(
  "AGENTS.md"
  "CLAUDE.md"
  "opencode.json"
  "docs/agent/ledgers/PLACEHOLDER_DEBT.md"
  "docs/agent/ledgers/OPEN_EXPERIMENTS.md"
  "docs/agent/ledgers/INPUT_WORKAROUNDS.md"
  "docs/agent/ledgers/CONCEPTUAL_MODEL.md"
)
```

- [ ] **Step 3: Verify with a dry run against a scratch directory**

Run: `./tools/kit-sync.sh --dry-run /tmp/kit-sync-test-2 | grep CONCEPTUAL_MODEL`
Expected: `create  docs/agent/ledgers/CONCEPTUAL_MODEL.md (fill <placeholders> after sync)`

- [ ] **Step 4: Verify a real sync creates it, and a second sync doesn't clobber it**

```bash
rm -rf /tmp/kit-sync-test-3
./tools/kit-sync.sh /tmp/kit-sync-test-3
test -f /tmp/kit-sync-test-3/docs/agent/ledgers/CONCEPTUAL_MODEL.md && echo CREATED
echo "hand-edit" >> /tmp/kit-sync-test-3/docs/agent/ledgers/CONCEPTUAL_MODEL.md
./tools/kit-sync.sh /tmp/kit-sync-test-3
grep -q "hand-edit" /tmp/kit-sync-test-3/docs/agent/ledgers/CONCEPTUAL_MODEL.md && echo PRESERVED
```
Expected: `CREATED` then `PRESERVED`.

- [ ] **Step 5: Clean up scratch directories and commit**

```bash
rm -rf /tmp/kit-sync-test-1 /tmp/kit-sync-test-2 /tmp/kit-sync-test-3
git add tools/kit-sync.sh
git commit -m "Wire CONCEPTUAL_MODEL.md into kit-sync.sh as a fillable ledger"
```

---

### Task 3: Add an existence-only drift check for the new ledger

**Files:**
- Modify: `tools/check-drift.sh` (insert after the ledger/branch-coherence section, currently ending at line 163, before the `# ---- result` block at line 165)

**Interfaces:**
- Consumes: destination path `docs/agent/ledgers/CONCEPTUAL_MODEL.md` (Task 2's convention).
- Produces: `check-drift.sh` fails with a specific message if the file is missing; otherwise silent (no branch-coherence or staleness logic, per Global Constraints).

- [ ] **Step 1: Confirm current script doesn't check the new ledger**

Run: `grep -c CONCEPTUAL_MODEL tools/check-drift.sh`
Expected: `0`

- [ ] **Step 2: Insert the existence check**

In `tools/check-drift.sh`, immediately after this existing block:

```bash
elif [ ! -f "$ledger" ]; then
  fail "$ledger not found — run kit-sync.sh"
fi
```

(the end of section `4. ledger/branch coherence`, right before the `# ---- result` comment), insert:

```bash

# --------------------------------------------- 4b. conceptual model existence
# Existence-only — this ledger is a whiteboard, not a closed record, so no
# staleness or referential-integrity checks apply to it (see the kit's
# conceptual-model-ledger design spec).
cm_ledger="docs/agent/ledgers/CONCEPTUAL_MODEL.md"
[ -f "$cm_ledger" ] || fail "$cm_ledger not found — run kit-sync.sh"
```

- [ ] **Step 3: Verify the check fires when the file is missing**

```bash
cd /tmp/kit-sync-test-check && rm -rf ./* 2>/dev/null; cd -
mkdir -p /tmp/kit-sync-test-check
./tools/kit-sync.sh /tmp/kit-sync-test-check
rm /tmp/kit-sync-test-check/docs/agent/ledgers/CONCEPTUAL_MODEL.md
(cd /tmp/kit-sync-test-check && /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh 2>&1 | grep CONCEPTUAL_MODEL)
```
Expected: a line containing `docs/agent/ledgers/CONCEPTUAL_MODEL.md not found — run kit-sync.sh`

- [ ] **Step 4: Verify the check passes when the file is present**

```bash
./tools/kit-sync.sh /tmp/kit-sync-test-check
(cd /tmp/kit-sync-test-check && /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh 2>&1 | grep -c CONCEPTUAL_MODEL)
```
Expected: `0` (no complaint — other checks may still fail in this scratch dir for unrelated reasons like no git repo; only confirm no `CONCEPTUAL_MODEL` line appears)

- [ ] **Step 5: Clean up and commit**

```bash
rm -rf /tmp/kit-sync-test-check
git add tools/check-drift.sh
git commit -m "Add existence-only drift check for CONCEPTUAL_MODEL.md"
```

---

### Task 4: Document the fourth ledger in `agent-operations.md` §4

**Files:**
- Modify: `docs/agent-operations.md` (§4 "Ledger Protocol", lines 66–87)

**Interfaces:**
- Consumes: `CM-#` ID scheme and whiteboard framing (Task 1).
- Produces: documented Ledger Protocol section covering all four ledgers, read by anyone loading `agent-operations.md` (which is kit-managed and copied into every project).

- [ ] **Step 1: Confirm current section only documents three ledgers**

Run: `grep -c "CM-#" docs/agent-operations.md`
Expected: `0`

- [ ] **Step 2: Replace the section**

Replace this exact block in `docs/agent-operations.md`:

```markdown
## 4. Ledger Protocol

Three ledgers live in `docs/agent/ledgers/`; each file's header embeds its own
format spec and status vocabulary.

- `PLACEHOLDER_DEBT.md` (`PD-###`) — unshipped-content risk: every non-final
  AI-touched Tier 2+ asset, even one created purely for internal iteration.
- `OPEN_EXPERIMENTS.md` (`EXP-###`) — unresolved-structure risk: anything
  implemented experimentally and not yet reconciled with the architecture.
- `INPUT_WORKAROUNDS.md` (`WK-###`) — workarounds for defective supplied
  inputs.

**Entries are written at creation time, not discovery time.** "This is just a
placeholder" is a claim that requires the logging step to be true, not a
reason to skip scrutiny. A placeholder with no ledger entry is functionally
indistinguishable from a placeholder that quietly ships.

**Cross-referencing:** when one piece of work has entries in two ledgers
(e.g. an experimental feature that also introduces a Tier 2+ placeholder),
each entry's `Linked:` field carries the other's ID. Resolving one must never
be mistaken for resolving both — a resolution note states whether the linked
entry is also resolved or explicitly remains open.
```

with:

```markdown
## 4. Ledger Protocol

Four ledgers live in `docs/agent/ledgers/`; each file's header embeds its own
format spec and status vocabulary.

- `PLACEHOLDER_DEBT.md` (`PD-###`) — unshipped-content risk: every non-final
  AI-touched Tier 2+ asset, even one created purely for internal iteration.
- `OPEN_EXPERIMENTS.md` (`EXP-###`) — unresolved-structure risk: anything
  implemented experimentally and not yet reconciled with the architecture.
- `INPUT_WORKAROUNDS.md` (`WK-###`) — workarounds for defective supplied
  inputs.
- `CONCEPTUAL_MODEL.md` (`CM-#`) — unresolved-understanding risk: conceptual
  theses and open questions raised in Deliberation-mode dialogue, not yet
  reconciled with concrete design or experiments. Unlike the other three,
  this ledger is exempt from the closure expectation below: contradictions
  and stale threads are allowed to sit here indefinitely, since it is a
  whiteboard, not a closed record.

**Entries are written at creation time, not discovery time.** "This is just a
placeholder" is a claim that requires the logging step to be true, not a
reason to skip scrutiny. A placeholder with no ledger entry is functionally
indistinguishable from a placeholder that quietly ships. (This does not apply
to `CONCEPTUAL_MODEL.md` threads, which carry no such obligation.)

**Cross-referencing:** when one piece of work has entries in two ledgers
(e.g. an experimental feature that also introduces a Tier 2+ placeholder, or
a hypothesis promoted from a `CM-#` thread into an `EXP-###` entry), each
entry's `Linked:` field carries the other's ID. Resolving one must never be
mistaken for resolving both — a resolution note states whether the linked
entry is also resolved or explicitly remains open.
```

- [ ] **Step 3: Verify**

```bash
grep -c "Four ledgers live" docs/agent-operations.md
grep -c '`CONCEPTUAL_MODEL.md` (`CM-#`)' docs/agent-operations.md
```
Expected: `1`, `1`

- [ ] **Step 4: Commit**

```bash
git add docs/agent-operations.md
git commit -m "Document CONCEPTUAL_MODEL.md as the fourth ledger in agent-operations.md"
```

---

### Task 5: Add Part 3 to `agent-context.md`, amend Part 2 for reuse-tier inheritance

**Files:**
- Modify: `docs/agent-context.md`

**Interfaces:**
- Produces: a new "Part 3: Document Confidence and Mode Discipline" section (rules 1, 8, venue guidance) and an amended Part 2 with a "Reused Assets Across Projects" subsection (rule 5).

- [ ] **Step 1: Confirm neither addition exists yet**

```bash
grep -c "Part 3: Document Confidence" docs/agent-context.md
grep -c "Reused Assets Across Projects" docs/agent-context.md
```
Expected: `0`, `0`

- [ ] **Step 2: Insert the Part 2 amendment**

In `docs/agent-context.md`, immediately after this existing block (the end of the "Two hard rules" section):

```markdown
- **Private/prototype status does not reduce the tier or waive tracking.** It
  changes the *timeline* of the obligation (replace before production, rather
  than never ship), not whether the obligation exists. Debt-tracking mechanics
  for this are specified in the Agent Coworking Requirements document.
```

insert a new subsection (before the `## The underlying test...` heading that currently follows it):

```markdown

## Reused Assets Across Projects

When a document claims reuse of an asset or piece of content from a prior
project, justify each reused item individually as one of: **literal reuse**,
**family-resemblant reuse** (same functional role, distinct identity), or
**tonal/referential reuse only** (inspiration, no direct asset sharing).
Blanket statements like "assets and tone are reused" are a signal to ask
which specific items fall into which category — particularly for
narratively-loaded objects tied to a prior installment's specific lore.

**Tier obligations travel with the asset, not the claim.** If the reused item
was originally produced under a Tier 2+ disclosure obligation, that
obligation carries forward into the new project regardless of which reuse
category above it lands in. Per the hard rule above, private/prototype
status does not waive tracking — reuse across projects does not either.
Reuse review must not silently drop a tracked disclosure debt.
```

- [ ] **Step 3: Append Part 3 at the end of the file**

Append to the end of `docs/agent-context.md` (after the existing final line, "...even if it isn't literally art or narrative text."):

```markdown

---

# Part 3: Document Confidence and Mode Discipline

This part governs how the confidence of anything the agent writes — a design
document, a proposal, a spec — should relate to the actual state of the
project's decisions. It uses **Mode** (Deliberation / Experimentation /
Solidification / Maintenance / Implementation, per `agent-operations.md` §5)
for confidence/posture language. **Tier**, in this document, refers
exclusively to the AI-usage/disclosure axis in Part 2 above. The two words
must never be used interchangeably — a document should never declare its own
"tier" when what it means is its Mode.

## Mandatory Mode declaration

Every design document opens with a one-line Mode declaration and one sentence
justifying why that Mode is warranted given the project's actual current
state — not the Mode the agent finds easiest or most satisfying to write in.

## The meta-rule

The agent's ability to produce a complete, fluent, decisive-sounding document
is not evidence that the design itself has reached that level of decidedness.
At Deliberation/Experimentation Mode, a document that reads as *tentative and
well-organized around open questions* is doing its job better than one that
reads as *confident and closed* — even if the latter is more satisfying to
produce or read. The more mechanical rules in the mode contracts
(`templates/mode-contracts/*.md`) are downstream of this instinct; this is
the one to correct for first.

## Venue guidance for conceptual dialogue

Conceptual back-and-forth exploration — testing ideas against each other
before anything is concrete enough to write down — should happen in Claude
Code (CLI, IDE, or the claude.ai/code web app) under Deliberation mode, not in
a plain claude.ai chat. Only Claude Code can both read and write
`docs/agent/ledgers/CONCEPTUAL_MODEL.md` in the same session, which is what
lets a conclusion from concrete work flow back into the conceptual layer and
vice versa. This is guidance, not an enforced rule — nothing mechanically
prevents talking it through elsewhere, but doing so recreates the exact
context loss (repeated discussions, partial world-picture) this ledger exists
to fix.
```

- [ ] **Step 4: Verify**

```bash
grep -c "^# Part 3: Document Confidence and Mode Discipline$" docs/agent-context.md
grep -c "^## Reused Assets Across Projects$" docs/agent-context.md
grep -c "must never be used interchangeably" docs/agent-context.md
```
Expected: `1`, `1`, `1`

- [ ] **Step 5: Commit**

```bash
git add docs/agent-context.md
git commit -m "Add Part 3 (document confidence/mode discipline) and reuse-tier inheritance to agent-context.md"
```

---

### Task 6: Update the Deliberation mode contract

**Files:**
- Modify: `templates/mode-contracts/deliberation.md`

**Interfaces:**
- Consumes: `CM-#` format (Task 1), Part 3 conventions (Task 5).
- Produces: the fragment `kit-sync.sh` splices into `templates/claude-commands/mode/deliberation.md`, `templates/opencode-agents/deliberation.md`, and `templates/codex-prompts/mode-deliberation.md` in Task 9.

- [ ] **Step 1: Confirm current content is just the original single paragraph**

Run: `wc -l templates/mode-contracts/deliberation.md`
Expected: `7` (the file is currently 7 lines of content, no trailing blank-line-sensitive checks needed — just confirming it hasn't already been edited)

- [ ] **Step 2: Replace the file's full content**

Write `templates/mode-contracts/deliberation.md` with exactly:

```markdown
**Deliberation mode contract:** full project context loaded, implementation
explicitly out of scope. Your job is to think, challenge, propose, and compare
tradeoffs — and stop there. Even if the discussion makes an implementation
obvious, you do not write it in this mode: no code, no file edits, no
scaffolding "to save time later." Moving to implementation is a deliberate
act, not a natural continuation of a good conversation; it requires an
explicit mode change.

**Conceptual Model ledger:** read `docs/agent/ledgers/CONCEPTUAL_MODEL.md` at
the start of every Deliberation session, alongside the rest of project
context. Create or edit `[CM-#]` threads live, as understanding shifts during
the conversation — not batched at session end. Leaving a thread open and
unresolved is expected; it is not mess.

**Document conventions, when this mode produces a written design doc:**
- Open with a one-line Mode declaration and a one-sentence justification for
  why that mode is warranted given the project's actual current state (see
  `agent-context.md` Part 3).
- No closure language below Solidification: no "Recommendation" or
  "Feasibility" verdict sections, no fixed numeric content targets, unless
  the number is the output of a completed test (cite it). Use explicit
  placeholders ("TBD, pending Slice 0") instead.
- Every open question gets checked against existing stated decisions before
  filing: if another decision in the document assumes a particular answer to
  it, it is gating, not deferred. The document's "Open Questions (Gating)"
  section lists the relevant `[CM-#]` thread IDs with a one-line gloss each —
  it points at the ledger, it does not restate it.
- Any mechanic that hasn't been validated in a prior build is stated as a
  named, falsifiable hypothesis with an explicit "good enough" bar, tracked
  as a `[CM-#]` thread with `Status: hypothesis` — not as a described
  feature. This is not yet an `EXP-###` entry; it only becomes one once it
  moves into Experimentation mode and code is written. Where multiple
  candidate approaches exist for the same need, default to proposing
  sequential, one-at-a-time testing against the "good enough" bar, not
  parallel development of all candidates, unless directed otherwise.
- Always include an explicit "Non-Goals" section, separate from "Open
  Questions (Gating)."
- State the minimum testable slice that validates the riskiest unproven
  assumption before stating target counts for content (endings, vocabulary
  size, interactable count, etc.). Broader figures are placeholders pending
  that slice's outcome, not asserted alongside it.
```

- [ ] **Step 3: Verify**

```bash
grep -c "Conceptual Model ledger" templates/mode-contracts/deliberation.md
grep -c "Document conventions, when this mode produces a written design doc" templates/mode-contracts/deliberation.md
grep -c "not yet an .EXP-### entry" templates/mode-contracts/deliberation.md
```
Expected: `1`, `1`, `1`

- [ ] **Step 4: Commit**

```bash
git add templates/mode-contracts/deliberation.md
git commit -m "Expand Deliberation mode contract with document conventions and CONCEPTUAL_MODEL.md wiring"
```

---

### Task 7: Update the Experimentation mode contract

**Files:**
- Modify: `templates/mode-contracts/experimentation.md`

**Interfaces:**
- Consumes: `CM-#`/`EXP-###` cross-link convention (Task 1, Task 6).
- Produces: the fragment spliced into the three per-tool Experimentation files in Task 9.

- [ ] **Step 1: Confirm current content is unchanged**

Run: `wc -l templates/mode-contracts/experimentation.md`
Expected: `9`

- [ ] **Step 2: Replace the file's full content**

Write `templates/mode-contracts/experimentation.md` with exactly:

```markdown
**Experimentation mode contract:** fast, prototype-oriented. Code produced
here is understood by both parties to be provisional — its job is to test a
hypothesis quickly, not to be good. Every experiment opened in this mode gets
an `EXP-###` entry in `docs/agent/ledgers/OPEN_EXPERIMENTS.md` **before code
is written, not after**, with the hypothesis and what "solidify" and "discard"
would concretely mean. Work on an `exp/EXP-###-slug` branch or worktree, never
on main. Tier consequences still apply: a Tier 2+ placeholder created along
the way gets its `PD-###` entry in the same turn, cross-linked to the
experiment.

**Conceptual Model cross-linking:** when the hypothesis being coded
originated as a `[CM-#]` thread in `docs/agent/ledgers/CONCEPTUAL_MODEL.md`,
the new `EXP-###` entry's `Linked:` field points back to that `CM-#`, and the
`CM-#` thread's `Linked:` field is updated to point forward to the new
`EXP-###` in the same turn.

**Document conventions, if this mode produces a written design doc alongside
the code:** same closure-language restriction as Deliberation mode — no
"Recommendation" sections or fixed numeric targets below Solidification
confidence, unless citing a completed test.
```

- [ ] **Step 3: Verify**

```bash
grep -c "Conceptual Model cross-linking" templates/mode-contracts/experimentation.md
grep -c "same closure-language restriction as Deliberation mode" templates/mode-contracts/experimentation.md
```
Expected: `1`, `1`

- [ ] **Step 4: Commit**

```bash
git add templates/mode-contracts/experimentation.md
git commit -m "Add CONCEPTUAL_MODEL.md cross-linking to Experimentation mode contract"
```

---

### Task 8: Update the Solidification mode contract

**Files:**
- Modify: `templates/mode-contracts/solidification.md`

**Interfaces:**
- Consumes: `CM-#` status vocabulary (Task 1).
- Produces: the fragment spliced into the three per-tool Solidification files in Task 9.

- [ ] **Step 1: Confirm current content is unchanged**

Run: `wc -l templates/mode-contracts/solidification.md`
Expected: `9`

- [ ] **Step 2: Replace the file's full content**

Write `templates/mode-contracts/solidification.md` with exactly:

```markdown
**Solidification mode contract:** revisit one or more experiments to decide
what becomes permanent. This is where the fit question gets asked in earnest —
state explicitly whether the existing abstraction is still the right shape for
this and similar future things, not just whether it can be made to work — and
refactoring the surrounding structure to properly accommodate the winning
approach is expected, not optional. Close the loop in the ledger: the
experiment's entry moves to resolved with an outcome, its linked entries are
checked and their state stated, and the losing directions are pruned rather
than left in place.

**Conceptual Model reconciliation:** when resolving an `EXP-###` entry, also
check whether the outcome confirms, invalidates, or reshapes any `[CM-#]`
thread it is linked to (via that entry's `Linked:` field). Update the
thread's `Status` and prose in `docs/agent/ledgers/CONCEPTUAL_MODEL.md` in
the same turn — this is how a concrete result moves back up into the
conceptual layer, not a separate follow-up step.
```

- [ ] **Step 3: Verify**

```bash
grep -c "Conceptual Model reconciliation" templates/mode-contracts/solidification.md
grep -c "not a separate follow-up step" templates/mode-contracts/solidification.md
```
Expected: `1`, `1`

- [ ] **Step 4: Commit**

```bash
git add templates/mode-contracts/solidification.md
git commit -m "Add CONCEPTUAL_MODEL.md reconciliation step to Solidification mode contract"
```

---

### Task 9: Regenerate per-tool mode files and validate end to end

**Files:**
- Modify (generated, via script — do not hand-edit): `templates/claude-commands/mode/{deliberation,experimentation,solidification}.md`, `templates/opencode-agents/{deliberation,experimentation,solidification}.md`, `templates/codex-prompts/mode-{deliberation,experimentation,solidification}.md`
- Modify (generated, via script): `runes_of_the_claimants/docs/agent/agent-context.md`, `runes_of_the_claimants/docs/agent/agent-operations.md`, `runes_of_the_claimants/.claude/commands/mode/*.md`, `runes_of_the_claimants/.opencode/agent/*.md`, `runes_of_the_claimants/tools/agent/check-drift.sh`, `runes_of_the_claimants/docs/agent/.kit-manifest`
- Create: `runes_of_the_claimants/docs/agent/ledgers/CONCEPTUAL_MODEL.md`

**Interfaces:**
- Consumes: all edits from Tasks 1–8.
- Produces: a fully regenerated, drift-clean agent-kit, and a real project (`runes_of_the_claimants`) updated to the new kit version — this is the end-to-end proof the whole plan actually works, not just that each file parses.

Note: this step writes into `/Users/kognido/game-dev/runes_of_the_claimants`, which is a separate real project outside this repo. It only touches kit-managed files (safe to overwrite — that's their contract) and creates the one new fillable ledger file; it does not touch any hand-authored project content. Confirm this is acceptable before running Step 3 for real if working non-interactively.

- [ ] **Step 1: Dry-run the regeneration inside agent-kit itself**

Run: `./tools/kit-sync.sh --dry-run /tmp/kit-sync-final-check 2>&1 | head -20`
Expected: lines showing `regen   (kit) templates/claude-commands/mode/deliberation.md` (and the same for experimentation.md, solidification.md, across all three per-tool directories) — confirming the mode-contract edits from Tasks 6–8 are detected as pending changes.

- [ ] **Step 2: Run the regeneration for real**

Run: `./tools/kit-sync.sh /tmp/kit-sync-final-check`

This updates the nine generated per-tool mode files in `templates/claude-commands/mode/`, `templates/opencode-agents/`, and `templates/codex-prompts/` in place (the `regen` step in `kit-sync.sh` runs unconditionally against the kit's own template tree, independent of the `<project-path>` argument).

- [ ] **Step 3: Verify the generated files picked up the new content**

```bash
grep -c "Conceptual Model ledger" templates/claude-commands/mode/deliberation.md
grep -c "Conceptual Model ledger" templates/opencode-agents/deliberation.md
grep -c "Conceptual Model ledger" templates/codex-prompts/mode-deliberation.md
grep -c "Conceptual Model cross-linking" templates/claude-commands/mode/experimentation.md
grep -c "Conceptual Model reconciliation" templates/claude-commands/mode/solidification.md
```
Expected: `1` for each.

- [ ] **Step 4: Dry-run against the real project, then sync it for real**

```bash
./tools/kit-sync.sh --dry-run /Users/kognido/game-dev/runes_of_the_claimants 2>&1 | grep -E "CONCEPTUAL_MODEL|update|create"
```
Expected: a `create  docs/agent/ledgers/CONCEPTUAL_MODEL.md` line, plus `update` lines for `docs/agent/agent-context.md`, `docs/agent/agent-operations.md`, `.claude/commands/mode/*.md`, `.opencode/agent/*.md`, `tools/agent/check-drift.sh`.

Once confirmed, run for real:
```bash
./tools/kit-sync.sh /Users/kognido/game-dev/runes_of_the_claimants
```

- [ ] **Step 5: Run the drift check against the real project**

```bash
(cd /Users/kognido/game-dev/runes_of_the_claimants && tools/agent/check-drift.sh)
```
Expected: `check-drift: OK`

- [ ] **Step 6: Confirm no stray "tier" language was introduced for mode/confidence concepts**

```bash
grep -rn "Tier: Deliberation\|Tier: Experimentation\|Tier: Solidification" docs/ templates/ /Users/kognido/game-dev/runes_of_the_claimants/docs/agent/ 2>/dev/null
```
Expected: no output. (This does not check the pre-existing `runes_of_the_claimants/docs/superpowers/specs/*.md` design docs, which are outside this plan's scope — see Non-Goals in the spec.)

- [ ] **Step 7: Commit the regenerated template files in agent-kit**

```bash
git add templates/claude-commands templates/opencode-agents templates/codex-prompts
git commit -m "Regenerate per-tool mode files from updated mode-contracts"
```

- [ ] **Step 8: Clean up the scratch directory**

```bash
rm -rf /tmp/kit-sync-final-check
```

---

## Self-Review Notes

- **Spec coverage:** all 8 file-level changes from the spec's "File-Level Change List" map onto Tasks 1–8 one-to-one; Task 9 covers the spec's "Validation Approach" section items 1, 2, and 4 directly, and item 3 (the CM→EXP→Solidification walkthrough) is covered structurally by the mode-contract text itself (Tasks 6–8) rather than re-executed live here, since it requires an actual multi-session conversation to demonstrate rather than a scriptable check.
- **Placeholder scan:** no TBD/TODO; every step has literal file content or literal commands with expected output.
- **Type/name consistency:** `CM-#` (unpadded) is used consistently across Tasks 1, 6, 7, 8, and the spec. `docs/agent/ledgers/CONCEPTUAL_MODEL.md` path is consistent across Tasks 2, 3, 4, 6, 7, 8, 9. Ledger cross-reference field name `Linked:` matches the existing convention in all three prior ledgers.
