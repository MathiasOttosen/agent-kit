# Asset Gate Foundation — Ledger, Lifecycle, Ensembles & Review Sessions Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Build the kit-layer mechanism for the asset quality gate: a new
`ASSET_LEDGER.md` ledger (`AS-###`) with the gate's candidate/accepted/
rejected/superseded/stale lifecycle and its three verification classes, a new
`ensembles.md` registry (`EN-#`), and the `docs/agent/reviews/` review-note
convention that makes an `accepted` verdict mechanically citable — with
`kit-sync.sh` and `check-drift.sh` wired to scaffold and lint all three.

**Architecture:** Follows the exact pattern the foundation-layer plan
(`docs/superpowers/plans/2026-07-13-kit-policy-decoupling-foundation.md`)
established for `design-context.md`: a new template, a canonical-doc section
describing the mechanism, a `kit-sync.sh` fillable-array entry (create-if-
absent), and `check-drift.sh` checks that treat absence/malformation as
drift. `ASSET_LEDGER.md` supersedes `PLACEHOLDER_DEBT.md` for *new* project
instantiations only — existing projects keep their `PLACEHOLDER_DEBT.md`
until a separate, deliberate migration (out of scope here, per the spec's
`§10` migration rules and the foundation plan's explicit note that renaming
an existing project's ledger is a migration step, not a sync feature).

**Tech Stack:** Bash (`kit-sync.sh`, `check-drift.sh`), Markdown (canonical
docs, templates). No application runtime. Every task's tests are shell
assertions run directly (`grep`, `bash -n`, running the tools against a
scratch fixture), matching the verification style of the foundation plan.

**Spec of record:** `docs/superpowers/specs/2026-07-13-kit-policy-decoupling-and-asset-gate.md`
— this plan covers §3 (gate lifecycle), §4 (three verification classes),
§5 (identity-defining classification tests, kit-owned mechanism only — the
bar itself stays project policy), §6 (ensembles registry), and §7 (review
sessions + citation). If anything in this plan seems to contradict the
spec, the spec wins — stop and flag rather than silently picking one.

## Global Constraints

- **Work happens on a feature branch, never main.** Branch:
  `feat/asset-gate-foundation`.
- **Kit-managed files are edited only in the kit repo, never in a project
  copy.** All edits in this plan happen in `agent-kit` itself.
- **Fillable files are create-if-absent only.** `kit-sync.sh` must never
  overwrite an existing project file for anything in its `fillable_src`/
  `fillable_dst` arrays — `ASSET_LEDGER.md`, `ensembles.md`, and
  `reviews/README.md` all join that array and inherit that guarantee.
- **`AS-###` is zero-padded** (matches `PD-###`/`EXP-###`/`WK-###`); **`EN-#`
  is non-padded** (matches `CM-#`) — this distinction is a deliberate
  spec decision (heavier ledger IDs vs. lighter registry/whiteboard IDs).
  Do not pad `EN-#`.
- **No unilateral deletion.** `templates/ledgers/PLACEHOLDER_DEBT.md` is
  **not deleted** by this plan — it is removed only from `kit-sync.sh`'s
  active fillable arrays, so new projects get `ASSET_LEDGER.md` instead;
  existing projects keep their copy untouched until a separate migration
  plan addresses them. Nothing in `the_pattern` or `runes_of_the_claimants`
  is touched by this plan.
- **No numeric placeholders presented as decided.** Attempt-budget defaults,
  instrument-trigger counts, and fidelity-band values are explicitly out of
  scope per the spec's Non-Goals — nothing in this plan states one.
- **The experiential-verdict hard rule is absolute and mechanism-only:** the
  agent may never itself set an `Experiential verification` field to
  `accepted` in any ledger entry this plan's tooling creates or edits during
  implementation — that field is illustrated in template *example* content
  only, never filled by the implementer for a real asset (there are no real
  assets in this plan; it ships mechanism, not usage).

---

## Task 1: Create `templates/ledgers/ASSET_LEDGER.md`

**Files:**
- Create: `templates/ledgers/ASSET_LEDGER.md`

**Interfaces:**
- Consumes: nothing.
- Produces: file at this path with heading `# Asset Ledger`, ID scheme
  `AS-###`, status vocabulary (`candidate`, `accepted`, `rejected`,
  `superseded`, `stale — pending re-review`), and section headers `## Open`
  / `## Resolved` (Tasks 6 and 7 depend on this path and these two section
  headers; no other task depends on the file's prose).

- [x] **Step 1: Confirm the file does not yet exist**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/ledgers/ASSET_LEDGER.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: file does not exist yet"
```
Expected: `EXPECTED-FAIL: file does not exist yet`.

- [x] **Step 2: Create the ledger template**

Create `templates/ledgers/ASSET_LEDGER.md`:

```markdown
# Asset Ledger

<!-- FORMAT SPEC — read before writing an entry.

Tracks every asset — AI-generated or human-made — through the quality gate,
entered AT CREATION TIME, not discovery time. Supersedes `PLACEHOLDER_DEBT.md`
(`PD-###`) for new projects: the gate subsumes avoidance, since "avoid AI
entirely" is just this gate at maximum strictness. A project already
carrying `PLACEHOLDER_DEBT.md` migrates to this ledger deliberately, not
automatically — see the kit's kit-policy-decoupling-and-asset-gate spec.

IDs: AS-### — zero-padded to 3, assigned sequentially, never reused,
immutable even after resolution — matches PD-###'s discipline exactly.

Status vocabulary (exactly these):
  candidate
  accepted
  rejected
  superseded
  stale — pending re-review

Lifecycle:
  candidate → accepted | rejected | superseded
  accepted  → stale — pending re-review → (re-)accepted | superseded

Every asset passes through three verification layers, recorded per entry —
layers every asset passes through, not bins it is sorted into:
  mechanical    — format, resolution/sample rate, loudness, loop points,
                  import settings, size/poly/texture budget, clean import;
                  agent-adjudicated.
  observational — renders/plays in context via the engine bridge; no visible/
                  audible artifacts; inside the project's declared fidelity
                  band; agent-adjudicated, reported without rounding an
                  ambiguous result to a pass.
  experiential  — serves the design, introduces no world-truth
                  inconsistency, reads as authored — judged in ensemble, not
                  isolation. ONLY a human may set this field to `accepted`.
                  The strongest permitted agent report on this field is
                  "mechanically and observationally clean; ready for your
                  judgment" — never `accepted`.

An entry may only be marked `accepted` once its Experiential verification
field itself states `accepted` AND cites a review note that exists at
`docs/agent/reviews/<file>.md` — that citation's presence and the cited
file's existence are what `check-drift.sh` enforces; it does not, and
cannot, verify the judgment itself.

Identity-defining classification — any ONE test triggering marks an asset
identity-defining (whether a stricter bar applies, and how strict, is
project policy in `design-context.md`; the kit ships the tests only):
  1. Recurrence        — appears/plays across the whole game, not one place.
  2. Marketing surface  — store page, trailer, key art.
  3. First contact      — among the first things a player sees or hears.
  4. Description test   — a player saying what the game *is* would
                           plausibly reference it.

Entry = one `## [AS-###] short title` heading + these bold fields:
  - **Status:**
  - **Created:** <date> (<mode/session context>)
  - **Tier:** <tier + which response mapping was applied, per
    design-context.md>
  - **What it is:** <description>, `<asset file path>`
  - **Provenance:** <how it was made — tool/model if AI-touched, or
    "human-made"; recorded regardless of this project's disclosure stance>
  - **Identity-defining:** <no | yes — <which test(s) triggered>>
  - **Mechanical verification:** <pass | fail — <note>>
  - **Observational verification:** <pass | fail | ambiguous — <note>>
  - **Experiential verification:** <pending | rejected — <note> | accepted
    — <EN-# if applicable>, `docs/agent/reviews/<file>.md`>
  - **Linked:** <AS-###/EXP-###/PD-### if related; omit if none>

Lifecycle: after creation only Status, the three verification fields,
Identity-defining (if reclassified), Linked, and an appended `Resolution
note` may be edited — Created/Tier/What it is/Provenance are a historical
record. Resolved entries (rejected/superseded) move to the `## Resolved`
section below, never deleted. Resolving an entry with a `Linked` field
requires stating in the resolution note whether the linked entry is also
resolved or explicitly remains open.

Example entry:

## [AS-007] Void-space ambient loop, second pass
- **Status:** accepted
- **Created:** 2026-07-20 (Experimentation session)
- **Tier:** 2 — general (ambient), flag-and-proceed per design-context.md
- **What it is:** AI-generated 45s ambient loop, `assets/audio/void_amb_v2.ogg`
- **Provenance:** generated with an AI audio tool, human-selected from 3 takes
- **Identity-defining:** no
- **Mechanical verification:** pass — loop point clean, within loudness spec
- **Observational verification:** pass — reads correctly at gameplay volume
  in the void-space scene
- **Experiential verification:** accepted — EN-1, `docs/agent/reviews/2026-07-25-void-ensemble.md`
- **Linked:** EXP-014, AS-006 (supersedes)
-->

## Open

## Resolved
```

- [x] **Step 3: Confirm the file now exists with the required structure**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/ledgers/ASSET_LEDGER.md && echo "file exists"
for h in "## Open" "## Resolved"; do
  grep -qF "$h" templates/ledgers/ASSET_LEDGER.md || echo "MISSING: $h"
done
grep -q "^# Asset Ledger" templates/ledgers/ASSET_LEDGER.md || echo "MISSING: title heading"
grep -qF "AS-###" templates/ledgers/ASSET_LEDGER.md || echo "MISSING: AS-### id scheme"
```
Expected:
```
file exists
```
(no `MISSING:` lines).

- [x] **Step 4: Commit**

```bash
git add templates/ledgers/ASSET_LEDGER.md
git commit -m "feat: add ASSET_LEDGER.md template with gate lifecycle and verification classes"
```

---

## Task 2: Create `templates/ensembles.md`

**Files:**
- Create: `templates/ensembles.md`

**Interfaces:**
- Consumes: nothing.
- Produces: file at this path with heading `# Ensembles`, ID scheme `EN-#`
  (non-padded), and section header `## Ensembles` (Tasks 6 and 7 depend on
  this path and that section header).

- [x] **Step 1: Confirm the file does not yet exist**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/ensembles.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: file does not exist yet"
```
Expected: `EXPECTED-FAIL: file does not exist yet`.

- [x] **Step 2: Create the registry template**

Create `templates/ensembles.md`:

```markdown
# Ensembles

This is the project-layer counterpart to `ASSET_LEDGER.md`'s experiential
verification class. It is a **registry, not a ledger** — ensembles carry no
closure semantics. An experiential verdict is a property of an asset *in its
ensemble*, so ensembles cannot stay implicit; they are what review sessions
(`docs/agent/reviews/`) review and cite.

<!-- FORMAT SPEC — read before writing an entry.

IDs: EN-# — short, non-padded (`EN-1`, not `EN-001`), edited live like `CM-#`
— deliberately lighter-weight than the zero-padded ledger IDs.

Entry = one `## [EN-#] short name` heading + these bold fields:
  - **Layer:** <spatial scope: scene | level | game> / <presentation mode:
    gameplay | cutscene | UI | marketing>
  - **Definition:** <freeform — what belongs in this ensemble and why it
    coheres; this prose MATURES over time, edited in place as understanding
    sharpens, not replaced wholesale>
  - **Members:** <asset paths and/or AS-### IDs; an asset may appear in more
    than one ensemble's member list>

Lifecycle: entries are never resolved or removed — they mature in place.
Members are added as assets are accepted into them (an accepted `AS-###`
entry should name the ensemble(s) it was reviewed in, in its Experiential
verification field). Git history is the changelog; there is no separate
resolution note.

Cadence guard: ensemble review is an epic-level outcome, not a regression
test. An added or changed asset does not trigger an immediate review of the
ensembles it joins — it accrues to the next review session. Between
sessions, note candidate staleness and composition risk; do not demand
review.

Example entry:

## [EN-1] Void-space traversal ensemble
- **Layer:** scene / gameplay
- **Definition:** everything a player perceives while traversing the
  void-space level — ambient audio bed, particle drift, UI minimap ping.
  Coheres on "weightless uncertainty, never randomness" (see
  `design-context.md`).
- **Members:** AS-006 (superseded), AS-007, assets/vfx/void_particles.tres
-->

## Ensembles
```

- [x] **Step 3: Confirm the file now exists with the required structure**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/ensembles.md && echo "file exists"
grep -qF "## Ensembles" templates/ensembles.md || echo "MISSING: ## Ensembles section"
grep -q "^# Ensembles" templates/ensembles.md || echo "MISSING: title heading"
grep -qF "EN-#" templates/ensembles.md || echo "MISSING: EN-# id scheme"
```
Expected:
```
file exists
```
(no `MISSING:` lines).

- [x] **Step 4: Commit**

```bash
git add templates/ensembles.md
git commit -m "feat: add ensembles.md registry template"
```

---

## Task 3: Create `templates/reviews/README.md`

**Files:**
- Create: `templates/reviews/README.md`

**Interfaces:**
- Consumes: nothing.
- Produces: file at `templates/reviews/README.md`, whose sync destination
  `docs/agent/reviews/README.md` (Task 6) is what makes the
  `docs/agent/reviews/` directory exist in synced projects — real review
  notes (`YYYY-MM-DD-<slug>.md`) are dropped in beside it during actual
  sessions, outside this plan's scope.

- [x] **Step 1: Confirm the file does not yet exist**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/reviews/README.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: file does not exist yet"
```
Expected: `EXPECTED-FAIL: file does not exist yet`.

- [x] **Step 2: Create the directory landmark file**

Create `templates/reviews/README.md`:

```markdown
# Review Sessions

One file per ensemble review sitting, named `YYYY-MM-DD-<slug>.md`, sibling
to this README. The convention and the citation requirement are documented
in `agent-operations.md` — this directory holds the notes themselves,
produced during actual sessions, not generated from this template.

A session note states: which `EN-#`(s) (`ensembles.md`) were reviewed, in
what composition/build state, and the verdict issued for each asset in view
(accept / reject / stale-confirm / re-accept), one line each. Every
`accepted` verdict recorded in `ASSET_LEDGER.md` must cite the note that
issued it, by this directory's relative file path.
```

- [x] **Step 3: Confirm the file now exists**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/reviews/README.md && echo "file exists" || echo "MISSING"
grep -qF "YYYY-MM-DD-<slug>.md" templates/reviews/README.md || echo "MISSING: naming convention"
```
Expected:
```
file exists
```
(no `MISSING:` lines).

- [x] **Step 4: Commit**

```bash
git add templates/reviews/README.md
git commit -m "feat: add reviews/ directory landmark for review-session notes"
```

---

## Task 4: Document the gate mechanism in `docs/agent-operations.md` §4

**Files:**
- Modify: `docs/agent-operations.md:72-101` (`## 4. Ledger Protocol`)

**Interfaces:**
- Consumes: Task 1's ledger path/name (`ASSET_LEDGER.md`, `AS-###`), Task 2's
  registry path/name (`ensembles.md`, `EN-#`), Task 3's directory
  (`docs/agent/reviews/`).
- Produces: the string `ASSET_LEDGER.md` replacing `PLACEHOLDER_DEBT.md` in
  the ledger list (Task 7's `check-drift.sh` greps for `ASSET_LEDGER.md` by
  file path only, not by this doc's heading text — no coupling risk), and
  the string `docs/agent/reviews/` (referenced only descriptively by later
  tasks, not grepped).

- [x] **Step 1: Write the verification script and confirm it fails against current content**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
bash -c '
grep -q "PLACEHOLDER_DEBT.md\`\` (\`\`PD-###\`\`)" docs/agent-operations.md 2>/dev/null
old_present=0
grep -qF "\`PLACEHOLDER_DEBT.md\` (\`PD-###\`)" docs/agent-operations.md && old_present=1
new_present=0
grep -qF "\`ASSET_LEDGER.md\` (\`AS-###\`)" docs/agent-operations.md && new_present=1
if [ "$old_present" = 1 ] && [ "$new_present" = 0 ]; then
  echo "EXPECTED-FAIL: old ledger bullet still present, new one absent"
  exit 1
fi
echo "UNEXPECTED-PASS"
'
```
Expected: `EXPECTED-FAIL: old ledger bullet still present, new one absent` (exit 1).

- [x] **Step 2: Replace the `## 4. Ledger Protocol` section in full**

Replace lines 72-101 (from `## 4. Ledger Protocol` through the paragraph
ending `...entry is also resolved or explicitly remains open.`, i.e.
everything up to but not including the blank line before `## 5. Operating
Modes`) with:

```markdown
## 4. Ledger Protocol

Four ledgers live in `docs/agent/ledgers/`; each file's header embeds its own
format spec and status vocabulary.

- `ASSET_LEDGER.md` (`AS-###`) — every asset, AI-generated or human-made,
  entered at creation time and carried through the quality gate (see below).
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
(e.g. an experimental feature that also introduces an asset, or a hypothesis
promoted from a `CM-#` thread into an `EXP-###` entry), each entry's
`Linked:` field carries the other's ID. Resolving one must never be mistaken
for resolving both — a resolution note states whether the linked entry is
also resolved or explicitly remains open.

**The asset gate:** an asset's `ASSET_LEDGER.md` entry has more states than a
simple open/resolved placeholder — `candidate → accepted | rejected |
superseded`, and `accepted → stale — pending re-review → (re-)accepted |
superseded`. Every asset passes through three verification layers —
mechanical and observational, adjudicated by the agent; experiential/
coherence, adjudicated **only by a human**. The agent may never mark an
asset `accepted` on mechanical or observational evidence alone; the
strongest permitted agent report is "mechanically and observationally clean;
ready for your judgment." Whether an asset is classified identity-defining
(and what stricter bar that carries) is project policy, recorded in
`design-context.md` — the kit ships the classification tests, not the bar.

**Ensembles and review sessions:** an experiential verdict is a property of
an asset in its ensemble, not the asset alone. `docs/agent/ensembles.md`
(`EN-#`, non-padded, edited live like `CM-#`) is a **registry, not a
ledger** — ensembles mature in place rather than resolving, and an asset may
belong to more than one. Each review sitting produces one durable note at
`docs/agent/reviews/YYYY-MM-DD-<slug>.md`, naming which `EN-#`(s) were
reviewed and the verdict issued for each asset in view. Every `accepted`
verdict in `ASSET_LEDGER.md` cites the review note that issued it — this is
what makes the gate mechanically checkable rather than honor-system
vocabulary. Review sessions are judgment-triggered, not commit-triggered: an
added or changed asset accrues to the next session rather than demanding an
immediate review.
```

- [x] **Step 3: Re-run the verification script**

Run: the same script from Step 1.
Expected:
```
UNEXPECTED-PASS
```
Also confirm the old bullet is fully gone and Part 5 is intact:
```bash
grep -qF "\`PLACEHOLDER_DEBT.md\` (\`PD-###\`)" docs/agent-operations.md && echo "FAIL: old bullet still present"
grep -q "^## 5. Operating Modes" docs/agent-operations.md || echo "FAIL: section 5 heading missing"
```
Expected: no output (both checks pass silently).

- [x] **Step 4: Commit**

```bash
git add docs/agent-operations.md
git commit -m "docs: document the asset gate, ensembles, and review sessions in agent-operations.md"
```

---

## Task 5: Update mode contracts for the asset gate

**Files:**
- Modify: `templates/mode-contracts/experimentation.md` (one sentence)
- Modify: `templates/mode-contracts/solidification.md` (append one
  paragraph)
- Regenerate (via `tools/kit-sync.sh`, no hand edits): `templates/claude-commands/mode/experimentation.md`,
  `templates/opencode-agents/experimentation.md`,
  `templates/codex-prompts/mode-experimentation.md`,
  `templates/claude-commands/mode/solidification.md`,
  `templates/opencode-agents/solidification.md`,
  `templates/codex-prompts/mode-solidification.md`

**Interfaces:**
- Consumes: Task 1's `AS-###` ID scheme.
- Produces: nothing consumed by later tasks in this plan — this task is
  independent of Tasks 6-7's tooling wiring.

- [x] **Step 1: Write the verification script and confirm it fails against current content**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
bash -c '
grep -qF "gets its \`PD-###\` entry in the same turn" templates/mode-contracts/experimentation.md || { echo "FAIL: old experimentation.md text missing before edit"; exit 1; }
grep -q "Asset gate reconciliation" templates/mode-contracts/solidification.md && { echo "UNEXPECTED-PASS"; exit 0; }
echo "EXPECTED-FAIL: new solidification.md paragraph not present yet"
exit 1
'
```
Expected: `EXPECTED-FAIL: new solidification.md paragraph not present yet` (exit 1).

- [x] **Step 2: Edit `templates/mode-contracts/experimentation.md`**

Replace:
```markdown
on main. Tier consequences still apply: a Tier 2+ placeholder created along
the way gets its `PD-###` entry in the same turn, cross-linked to the
experiment.
```
with:
```markdown
on main. Tier consequences still apply: any asset generated along the
way — AI-touched or not — gets its `AS-###` candidate entry with provenance
in the same turn, cross-linked to the experiment.
```

- [x] **Step 3: Append a new paragraph to `templates/mode-contracts/solidification.md`**

After the existing `**Conceptual Model reconciliation:**` paragraph, append:

```markdown

**Asset gate reconciliation:** when resolving an `EXP-###` entry, also check
every `AS-###` entry it is linked to. State explicitly whether each survives
into the permanent shape, goes `stale — pending re-review` (its recorded
context changed), or is `superseded` by a later asset — in the same turn,
not a follow-up. This does not grant the agent authority to set an
experiential verdict; it only requires stating which lifecycle transition
the asset now needs.
```

- [x] **Step 4: Confirm the fragment edits landed**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -qF "gets its \`AS-###\` candidate entry with provenance" templates/mode-contracts/experimentation.md || echo "FAIL: experimentation.md edit missing"
grep -qF "\`PD-###\` entry in the same turn" templates/mode-contracts/experimentation.md && echo "FAIL: old text still present"
grep -q "Asset gate reconciliation" templates/mode-contracts/solidification.md || echo "FAIL: solidification.md edit missing"
```
Expected: no output (all three checks pass silently).

- [x] **Step 5: Run a real sync against a scratch project to trigger fragment regeneration**

`kit-sync.sh`'s step 1 splices each `templates/mode-contracts/*.md` fragment
into the three per-tool generated files **inside the kit repo itself**
whenever it runs without `--dry-run` (this is how earlier commits like
`05efed5` regenerated those files — verified by reading `tools/kit-sync.sh`
lines 40-66 before writing this plan). Any project path works as the
sync target; only the kit's own template regeneration matters here.

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-modecontract-scratch
mkdir -p /tmp/agent-kit-modecontract-scratch
tools/kit-sync.sh /tmp/agent-kit-modecontract-scratch
```
Expected: `kit-sync: done → /tmp/agent-kit-modecontract-scratch`.

- [x] **Step 6: Confirm all six per-tool generated files picked up both edits**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
for f in templates/claude-commands/mode/experimentation.md templates/opencode-agents/experimentation.md templates/codex-prompts/mode-experimentation.md; do
  grep -qF "gets its \`AS-###\` candidate entry with provenance" "$f" || echo "MISSING in $f"
  grep -qF "\`PD-###\` entry in the same turn" "$f" && echo "OLD TEXT STILL IN $f"
done
for f in templates/claude-commands/mode/solidification.md templates/opencode-agents/solidification.md templates/codex-prompts/mode-solidification.md; do
  grep -q "Asset gate reconciliation" "$f" || echo "MISSING in $f"
done
rm -rf /tmp/agent-kit-modecontract-scratch
```
Expected: no output (no `MISSING` or `OLD TEXT` lines).

- [x] **Step 7: Commit**

```bash
git add templates/mode-contracts/experimentation.md templates/mode-contracts/solidification.md \
  templates/claude-commands/mode/experimentation.md templates/opencode-agents/experimentation.md templates/codex-prompts/mode-experimentation.md \
  templates/claude-commands/mode/solidification.md templates/opencode-agents/solidification.md templates/codex-prompts/mode-solidification.md
git commit -m "feat: wire AS-### asset gate references into experimentation and solidification mode contracts"
```

---

## Task 6: Wire `tools/kit-sync.sh` to scaffold the three new files

**Files:**
- Modify: `tools/kit-sync.sh:1-23` (header comment, step 3 file list)
- Modify: `tools/kit-sync.sh:122-139` (`fillable_src`/`fillable_dst` arrays)

**Interfaces:**
- Consumes: Task 1's `templates/ledgers/ASSET_LEDGER.md`, Task 2's
  `templates/ensembles.md`, Task 3's `templates/reviews/README.md`.
- Produces: a fixture project directory containing
  `docs/agent/ledgers/ASSET_LEDGER.md`, `docs/agent/ensembles.md`, and
  `docs/agent/reviews/README.md` after sync, and **not** containing
  `docs/agent/ledgers/PLACEHOLDER_DEBT.md` for a *new* project — Task 7
  exercises all of this.

- [x] **Step 1: Set up a scratch fixture and confirm the dry run doesn't mention the new files yet**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-gate-fixture
mkdir -p /tmp/agent-kit-gate-fixture
tools/kit-sync.sh --dry-run /tmp/agent-kit-gate-fixture | grep -iE "asset_ledger|ensembles|reviews/README" && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: new files not in dry-run output yet"
```
Expected: `EXPECTED-FAIL: new files not in dry-run output yet`.

- [x] **Step 2: Update the header comment's step-3 file list**

Replace:
```bash
#   3. Fillable/accumulating files (created only if absent — never clobbers
#      filled placeholders or ledger entries):
#        AGENTS.md, CLAUDE.md, opencode.json, docs/agent/design-context.md,
#        docs/agent/ledgers/*.md
```
with:
```bash
#   3. Fillable/accumulating files (created only if absent — never clobbers
#      filled placeholders or ledger entries):
#        AGENTS.md, CLAUDE.md, opencode.json, docs/agent/design-context.md,
#        docs/agent/ensembles.md, docs/agent/reviews/README.md,
#        docs/agent/ledgers/*.md
```

- [x] **Step 3: Replace `PLACEHOLDER_DEBT.md` with the three new entries in the fillable arrays**

Current:
```bash
fillable_src=(
  "templates/AGENTS.md"
  "templates/CLAUDE.md"
  "templates/opencode.json"
  "templates/design-context.md"
  "templates/ledgers/PLACEHOLDER_DEBT.md"
  "templates/ledgers/OPEN_EXPERIMENTS.md"
  "templates/ledgers/INPUT_WORKAROUNDS.md"
  "templates/ledgers/CONCEPTUAL_MODEL.md"
)
fillable_dst=(
  "AGENTS.md"
  "CLAUDE.md"
  "opencode.json"
  "docs/agent/design-context.md"
  "docs/agent/ledgers/PLACEHOLDER_DEBT.md"
  "docs/agent/ledgers/OPEN_EXPERIMENTS.md"
  "docs/agent/ledgers/INPUT_WORKAROUNDS.md"
  "docs/agent/ledgers/CONCEPTUAL_MODEL.md"
)
```

Replace with:
```bash
fillable_src=(
  "templates/AGENTS.md"
  "templates/CLAUDE.md"
  "templates/opencode.json"
  "templates/design-context.md"
  "templates/ensembles.md"
  "templates/reviews/README.md"
  "templates/ledgers/ASSET_LEDGER.md"
  "templates/ledgers/OPEN_EXPERIMENTS.md"
  "templates/ledgers/INPUT_WORKAROUNDS.md"
  "templates/ledgers/CONCEPTUAL_MODEL.md"
)
fillable_dst=(
  "AGENTS.md"
  "CLAUDE.md"
  "opencode.json"
  "docs/agent/design-context.md"
  "docs/agent/ensembles.md"
  "docs/agent/reviews/README.md"
  "docs/agent/ledgers/ASSET_LEDGER.md"
  "docs/agent/ledgers/OPEN_EXPERIMENTS.md"
  "docs/agent/ledgers/INPUT_WORKAROUNDS.md"
  "docs/agent/ledgers/CONCEPTUAL_MODEL.md"
)
```

(`templates/ledgers/PLACEHOLDER_DEBT.md` itself is untouched on disk — it is
only removed from this array, per this plan's "No unilateral deletion"
constraint.)

- [x] **Step 4: Re-run the dry run against the same fixture**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh --dry-run /tmp/agent-kit-gate-fixture | grep -iE "asset_ledger|ensembles|reviews/README"
tools/kit-sync.sh --dry-run /tmp/agent-kit-gate-fixture | grep -i "placeholder_debt" && echo "FAIL: PLACEHOLDER_DEBT.md still scaffolded for new projects"
```
Expected:
```
create  docs/agent/ensembles.md (fill <placeholders> after sync)
create  docs/agent/reviews/README.md (fill <placeholders> after sync)
create  docs/agent/ledgers/ASSET_LEDGER.md (fill <placeholders> after sync)
```
(exact order may vary; the `placeholder_debt` grep must print nothing beyond
its own "FAIL" echo not firing — i.e. no output from that line at all).

- [x] **Step 5: Run a real sync and confirm all three files land with matching content**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh /tmp/agent-kit-gate-fixture
diff templates/ledgers/ASSET_LEDGER.md /tmp/agent-kit-gate-fixture/docs/agent/ledgers/ASSET_LEDGER.md && echo "MATCH: ASSET_LEDGER.md"
diff templates/ensembles.md /tmp/agent-kit-gate-fixture/docs/agent/ensembles.md && echo "MATCH: ensembles.md"
diff templates/reviews/README.md /tmp/agent-kit-gate-fixture/docs/agent/reviews/README.md && echo "MATCH: reviews/README.md"
```
Expected:
```
kit-sync: done → /tmp/agent-kit-gate-fixture
MATCH: ASSET_LEDGER.md
MATCH: ensembles.md
MATCH: reviews/README.md
```

- [x] **Step 6: Confirm sync never overwrites an already-filled file**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
echo "# Hand-filled content, must survive" > /tmp/agent-kit-gate-fixture/docs/agent/ledgers/ASSET_LEDGER.md
tools/kit-sync.sh /tmp/agent-kit-gate-fixture
cat /tmp/agent-kit-gate-fixture/docs/agent/ledgers/ASSET_LEDGER.md
```
Expected:
```
kit-sync: done → /tmp/agent-kit-gate-fixture
# Hand-filled content, must survive
```

- [x] **Step 7: Clean up and commit**

```bash
rm -rf /tmp/agent-kit-gate-fixture
git add tools/kit-sync.sh
git commit -m "feat: scaffold ASSET_LEDGER.md, ensembles.md, and reviews/README.md via kit-sync.sh"
```

---

## Task 7: Wire `tools/check-drift.sh` to lint the new ledger and registry

**Files:**
- Modify: `tools/check-drift.sh` (new checks inserted after the existing
  `4b. conceptual model existence` block, before the `result` section — i.e.
  after line 188, before line 190 in the pre-edit file)

**Interfaces:**
- Consumes: Task 1's `docs/agent/ledgers/ASSET_LEDGER.md` path and entry
  format (`## [AS-###]`, `**Status:**`, `**What it is:**` with a
  backtick-quoted path, `**Experiential verification:**`), Task 2's
  `docs/agent/ensembles.md` path.
- Produces: a `check-drift.sh` that fails with a stated reason when
  `ASSET_LEDGER.md` or `ensembles.md` are missing, when a non-superseded
  `AS-###` entry's recorded asset path doesn't exist on disk, when an
  `accepted` entry's Experiential verification field doesn't cite a review
  note, or when the cited review note file doesn't exist — exercised in
  Task 8.

- [x] **Step 1: Confirm the script is valid bash before editing**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
bash -n tools/check-drift.sh && echo "syntax OK"
```
Expected: `syntax OK`.

- [x] **Step 2: Insert the new checks after the `4b` block**

Immediately after:
```bash
cm_ledger="docs/agent/ledgers/CONCEPTUAL_MODEL.md"
[ -f "$cm_ledger" ] || fail "$cm_ledger not found — run kit-sync.sh"
```
and before:
```bash
# -------------------------------------------------------------------- result
```
insert:

```bash
# -------------------------------------------------------- 5. asset gate
# ASSET_LEDGER.md entries are parsed for three things: (a) a non-superseded
# entry's recorded asset path must exist on disk — a mechanical drift signal
# distinguishing a real gap from a stale record; (b) an `accepted` entry's
# Experiential verification field must cite a review note; (c) that cited
# file must actually exist. None of this verifies the judgment itself —
# only the citation's presence and the cited file's existence, per the
# spec's explicit "enforceable rather than honor-system" design.
as_ledger="docs/agent/ledgers/ASSET_LEDGER.md"
if [ -f "$as_ledger" ]; then
  as_field() { # as_field <id> <label>
    awk -v id="$1" -v label="$2" '
      /<!--/ { comment=1 } comment { if (/-->/) comment=0; next }
      $0 ~ "^## \\[" id "\\]" { found=1; next }
      found && $0 ~ ("\\*\\*" label ":\\*\\*") {
        sub(/^.*\*\*[^*]+:\*\*[[:space:]]*/, ""); print; exit
      }
      found && /^## / { exit }
    ' "$as_ledger"
  }
  for id in $(grep -oE '^## \[AS-[0-9]+\]' "$as_ledger" | grep -oE 'AS-[0-9]+'); do
    status="$(as_field "$id" Status)"
    case "$status" in
      superseded*) : ;; # asset may legitimately be gone
      *)
        whatitis="$(as_field "$id" "What it is")"
        path="$(printf '%s\n' "$whatitis" | grep -oE '`[^`]+`' | head -1 | tr -d '`')"
        if [ -n "$path" ] && [ ! -e "$path" ]; then
          fail "$id (status: $status) references asset path '$path' which does not exist on disk"
        fi
        ;;
    esac
    case "$status" in
      accepted*)
        exp="$(as_field "$id" "Experiential verification")"
        echo "$exp" | grep -q '^accepted' ||
          fail "$id has Status: accepted but its Experiential verification field does not itself state accepted"
        note_path="$(printf '%s\n' "$exp" | grep -oE 'docs/agent/reviews/[A-Za-z0-9._-]+\.md' | head -1)"
        if [ -z "$note_path" ]; then
          fail "$id is accepted but its Experiential verification field does not cite a review note (docs/agent/reviews/*.md)"
        elif [ ! -f "$note_path" ]; then
          fail "$id cites review note '$note_path' but that file does not exist"
        fi
        ;;
    esac
  done
else
  fail "$as_ledger not found — run kit-sync.sh"
fi

# ------------------------------------------------ 5b. ensemble registry existence
# Existence-only — like CONCEPTUAL_MODEL.md, this registry carries no
# closure semantics to lint; only its presence matters mechanically.
ensembles="docs/agent/ensembles.md"
[ -f "$ensembles" ] || fail "$ensembles not found — run kit-sync.sh"
```

- [x] **Step 3: Confirm syntax after the edit**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
bash -n tools/check-drift.sh && echo "syntax OK"
```
Expected: `syntax OK`.

- [x] **Step 4: Build a fixture and confirm the new checks fire on missing files**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-gate-drift
mkdir -p /tmp/agent-kit-gate-drift
tools/kit-sync.sh /tmp/agent-kit-gate-drift
cd /tmp/agent-kit-gate-drift
git init -q
rm docs/agent/ledgers/ASSET_LEDGER.md docs/agent/ensembles.md
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh
echo "exit: $?"
```
Expected: output includes
```
DRIFT: docs/agent/ledgers/ASSET_LEDGER.md not found — run kit-sync.sh
DRIFT: docs/agent/ensembles.md not found — run kit-sync.sh
```
and a non-zero exit.

- [x] **Step 5: Restore the files, then confirm the asset-path check fires**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh /tmp/agent-kit-gate-drift
cd /tmp/agent-kit-gate-drift
cat >> docs/agent/ledgers/ASSET_LEDGER.md <<'EOF'

## [AS-001] Test asset with a missing file
- **Status:** candidate
- **Created:** 2026-07-13 (test fixture)
- **Tier:** 2
- **What it is:** test fixture asset, `assets/does_not_exist.png`
- **Provenance:** human-made
- **Identity-defining:** no
- **Mechanical verification:** pass
- **Observational verification:** pass
- **Experiential verification:** pending
- **Linked:** none
EOF
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh
echo "exit: $?"
```
Expected: output includes
```
DRIFT: AS-001 (status: candidate) references asset path 'assets/does_not_exist.png' which does not exist on disk
```
and a non-zero exit.

- [x] **Step 6: Confirm the accepted-without-citation check fires**

Append a second, independent entry rather than mutating AS-001 in place —
`sed`'s range-address substitution syntax (`0,/pat/{...}`) is a GNU
extension that fails on BSD `sed` (macOS's default), so every edit below
uses a plain append instead.

Run:
```bash
cd /tmp/agent-kit-gate-drift
mkdir -p assets && touch assets/exists.png
cat >> docs/agent/ledgers/ASSET_LEDGER.md <<'EOF'

## [AS-002] Accepted without citation
- **Status:** accepted
- **Created:** 2026-07-13 (test fixture)
- **Tier:** 2
- **What it is:** test fixture asset, `assets/exists.png`
- **Provenance:** human-made
- **Identity-defining:** no
- **Mechanical verification:** pass
- **Observational verification:** pass
- **Experiential verification:** accepted
- **Linked:** none
EOF
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh
echo "exit: $?"
```
Expected: output includes both AS-001's still-present failure from Step 5
and:
```
DRIFT: AS-002 is accepted but its Experiential verification field does not cite a review note (docs/agent/reviews/*.md)
```
with a non-zero exit. (AS-002's own asset-path check does not fire — its
file exists.)

- [x] **Step 7: Confirm the missing-cited-file check fires**

Run:
```bash
cd /tmp/agent-kit-gate-drift
touch assets/exists2.png
cat >> docs/agent/ledgers/ASSET_LEDGER.md <<'EOF'

## [AS-003] Accepted citing a missing review note
- **Status:** accepted
- **Created:** 2026-07-13 (test fixture)
- **Tier:** 2
- **What it is:** test fixture asset, `assets/exists2.png`
- **Provenance:** human-made
- **Identity-defining:** no
- **Mechanical verification:** pass
- **Observational verification:** pass
- **Experiential verification:** accepted — EN-1, `docs/agent/reviews/2026-07-25-nonexistent.md`
- **Linked:** none
EOF
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh
echo "exit: $?"
```
Expected: output includes
```
DRIFT: AS-003 cites review note 'docs/agent/reviews/2026-07-25-nonexistent.md' but that file does not exist
```
and a non-zero exit.

- [x] **Step 8: Confirm citing a real file clears that specific check**

Run:
```bash
cd /tmp/agent-kit-gate-drift
mkdir -p docs/agent/reviews
echo "# Test review note" > docs/agent/reviews/2026-07-25-nonexistent.md
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh | grep "AS-003" && echo "FAIL: AS-003 still flagged" || echo "AS-003 checks all clear"
```
Expected: `AS-003 checks all clear`. (AS-001 and AS-002's failures are
expected to still be present — they were never fixed, only AS-003's
specific citation gap was.)

- [x] **Step 9: Clean up and commit**

```bash
rm -rf /tmp/agent-kit-gate-drift
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
git add tools/check-drift.sh
git commit -m "feat: lint ASSET_LEDGER.md and ensembles.md existence, asset paths, and review-note citations in check-drift.sh"
```

---

## Task 8: End-to-end fixture verification

**Files:** none modified — this task only exercises Tasks 1-7 together
against a clean fixture project.

**Interfaces:**
- Consumes: every artifact produced by Tasks 1-7.
- Produces: nothing persisted in the repo; disposable fixtures under `/tmp`.

- [x] **Step 1: Build a fully clean fixture from scratch**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-gate-fixture-clean
mkdir -p /tmp/agent-kit-gate-fixture-clean
cd /tmp/agent-kit-gate-fixture-clean
git init -q
tools_dir=/Users/kognido/game-dev/kognido-studio/tools/agent-kit
"$tools_dir/tools/kit-sync.sh" --dry-run /tmp/agent-kit-gate-fixture-clean
```
Expected: dry-run output lists `create` for `docs/agent/ledgers/ASSET_LEDGER.md`,
`docs/agent/ensembles.md`, and `docs/agent/reviews/README.md` exactly once
each, and does **not** list `PLACEHOLDER_DEBT.md`.

- [x] **Step 2: Run the real sync**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh /tmp/agent-kit-gate-fixture-clean
```
Expected: `kit-sync: done → /tmp/agent-kit-gate-fixture-clean`.

- [x] **Step 3: Run check-drift.sh and confirm a full pass**

Run:
```bash
cd /tmp/agent-kit-gate-fixture-clean
git add -A
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh
echo "exit: $?"
```
Expected: `check-drift: OK` and `exit: 0`. (If an unrelated pre-existing
check fails — e.g. the `project-architecture.md` pointer, which this plan
does not create — that is the same known, expected gap the foundation
plan's Task 7 documented; create an empty placeholder
`docs/agent/project-architecture.md` in the fixture only, to isolate the
result, and re-run.)

- [x] **Step 4: Confirm each new drift check fires independently, then clean up**

Run:
```bash
cd /tmp/agent-kit-gate-fixture-clean
rm docs/agent/ledgers/ASSET_LEDGER.md
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh | grep "ASSET_LEDGER" && echo "asset ledger check fires"
tools_dir=/Users/kognido/game-dev/kognido-studio/tools/agent-kit
"$tools_dir/tools/kit-sync.sh" /tmp/agent-kit-gate-fixture-clean
rm docs/agent/ensembles.md
bash "$tools_dir/tools/check-drift.sh" | grep "ensembles.md" && echo "ensembles check fires"
```
Expected:
```
DRIFT: docs/agent/ledgers/ASSET_LEDGER.md not found — run kit-sync.sh
asset ledger check fires
DRIFT: docs/agent/ensembles.md not found — run kit-sync.sh
ensembles check fires
```

- [x] **Step 5: Clean up the fixture**

Run:
```bash
rm -rf /tmp/agent-kit-gate-fixture-clean
```

No commit for this task — verification only, fixtures are disposable and
outside the repo.

---

## Self-Review

**1. Spec coverage** (against `docs/superpowers/specs/2026-07-13-kit-policy-decoupling-and-asset-gate.md`,
restricted to what this plan claims — §3, §4, §5, §6, §7):
- Gate lifecycle (`candidate → accepted | rejected | superseded`; `accepted
  → stale — pending re-review → (re-)accepted | superseded`) → Task 1. ✓
- Three verification classes, hard rule (agent never marks `accepted` alone)
  → Task 1 (ledger format spec) and Task 4 (canonical doc). ✓
- Identity-defining classification tests (kit ships tests, not the bar) →
  Task 1. ✓
- Ensembles registry (`EN-#`, layer, definition, members, cadence guard) →
  Task 2. ✓
- Review sessions (one note per sitting, citation requirement) → Task 3
  (directory landmark) and Task 4 (canonical doc convention). ✓
- `check-drift.sh` citation enforcement (presence + cited-file existence,
  without verifying judgment) → Task 7. ✓
- Mode-contract wiring (`AS-###` in Experimentation, reconciliation in
  Solidification) per spec §11 → Task 5. ✓
- `kit-sync.sh` wiring, `ASSET_LEDGER.md` replacing `PLACEHOLDER_DEBT.md` in
  the fillable arrays per decision #4, create-if-absent preserved → Task 6. ✓
- End-to-end confirmation the whole layer is coherent → Task 8. ✓

**Explicitly out of scope for this plan** (per the spec's own dependency
ordering, tracked as separate slices in
`docs/superpowers/plans/ROADMAP-kit-policy-decoupling.md`): `EXP-###`
verification classes, attempt budgets + pivot rule, instruments registry,
tunable-constant rule, replay harness (§9); the preset library and
inception-flow shape decision (§8); any edits inside `the_pattern` or
`runes_of_the_claimants`, and the `PD-###` → `AS-###` migration for
*existing* projects (§10). None of those are touched by any task above.

**2. Placeholder scan:** no `TBD`/`TODO`/"add appropriate" language in any
step; every step shows complete file content or an exact command with exact
expected output. Numeric values (fidelity band, attempt budgets) are never
stated as decided, per this plan's Global Constraints.

**3. Type/interface consistency:** `AS-###` (zero-padded) vs. `EN-#`
(non-padded) is used consistently across Tasks 1, 2, 4, 5, and 7 — checked
by re-reading each occurrence while writing this plan. The path
`docs/agent/reviews/` and the citation pattern
`docs/agent/reviews/<file>.md` are identical across Tasks 3, 4, and 7's
`check-drift.sh` regex. `ASSET_LEDGER.md`'s `## Open` / `## Resolved`
section headers match the sibling ledgers' (`OPEN_EXPERIMENTS.md`,
`INPUT_WORKAROUNDS.md`) existing convention exactly, confirmed by reading
those files before writing Task 1.

---

*Plan complete and saved to `docs/superpowers/plans/2026-07-13-asset-gate-foundation.md`.*
