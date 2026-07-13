# The Five Upgrades (Topology Cut) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the kit-layer mechanism for four of the spec's five upgrades
(§9): `EXP-###` verification classes + the class/bar-match rule, attempt
budgets + the pivot rule, an instruments registry (`docs/agent/instruments.md`,
`IN-#`), and the tunable-constant rule — wired into
`OPEN_EXPERIMENTS.md`, a new `instruments.md` template, `design-context.md`,
`agent-operations.md`, the Deliberation/Experimentation/Implementation mode
contracts, `kit-sync.sh`, and `check-drift.sh`. **The fifth upgrade, the
replay harness, is explicitly out of scope** — the spec's Non-Goals state it
"stays a project-side autoload," never a kit artifact, so no task below
touches it.

**Architecture:** Follows the exact pattern the two prior slices
(`docs/superpowers/plans/2026-07-13-kit-policy-decoupling-foundation.md`,
`docs/superpowers/plans/2026-07-13-asset-gate-foundation.md`) established: a
template defines the format, `agent-operations.md` documents the mechanism,
mode-contract fragments in `templates/mode-contracts/*.md` carry the
per-mode obligations and get spliced into their three per-tool generated
copies via `kit-sync.sh`'s regen step, `kit-sync.sh` scaffolds any new
fillable file (create-if-absent), and `check-drift.sh` treats absence or a
broken citation/record as drift without ever adjudicating the judgment
itself. The `EXP-###` verification-class taxonomy and citation discipline
are reused verbatim from Slice 2's `ASSET_LEDGER.md` — the roadmap's
sequencing notes require Slice 2 before this one for exactly this reason.

**Tech Stack:** Bash (`kit-sync.sh`, `check-drift.sh`), Markdown (canonical
docs, templates). No application runtime. Every task's tests are shell
assertions run directly (`grep`, `bash -n`, running the tools against a
scratch fixture), matching the verification style of the prior two plans.

**Spec of record:** `docs/superpowers/specs/2026-07-13-kit-policy-decoupling-and-asset-gate.md`
— this plan covers §9 items 1-4 (verification classes on `EXP-###`, attempt
budgets + pivot rule, instruments, tunable-constant rule). Item 5 (replay
harness) is explicitly excluded per the spec's Non-Goals. If anything in
this plan seems to contradict the spec, the spec wins — stop and flag rather
than silently picking one.

## Global Constraints

- **Work happens on a feature branch, never main.** Branch:
  `feat/the-five-upgrades`.
- **Kit-managed files are edited only in the kit repo, never in a project
  copy.** All edits in this plan happen in `agent-kit` itself.
- **Fillable files are create-if-absent only.** `kit-sync.sh` must never
  overwrite an existing project file — `instruments.md` joins the fillable
  array and inherits that guarantee, exactly as `ensembles.md` did in Slice 2.
- **`EXP-###` stays zero-padded** (unchanged). **`IN-#` is non-padded**,
  matching `EN-#`/`CM-#`'s lighter registry/whiteboard convention — do not
  pad it.
- **No unilateral deletion.** Nothing existing is removed; only additive
  fields, sections, and files.
- **No numeric placeholders presented as decided.** The attempt-budget and
  attempts-used integers that appear in template *example* entries are
  illustrative only (matching how existing examples already use concrete
  illustrative dates and values without asserting a kit-wide default); the
  instrumentation trigger count `N` in `agent-operations.md` stays explicitly
  "pending Slice 0" prose, never a number.
- **The experiential-verdict hard rule extends to `EXP-###`, mechanism-only:**
  the agent may never itself resolve a real `experiential`-class entry — that
  authority is Mathias's alone. Every "resolved — confirmed" string that
  appears below is template *example* content only, never filled by the
  implementer for a real entry (there are no real entries in this plan; it
  ships mechanism, not usage).
- **Replay harness is out of scope.** Per the spec's Non-Goals ("no new
  MCP/bridge tools... the replay harness stays a project-side autoload"), no
  task in this plan creates or references replay-harness code, templates, or
  tooling.

---

## Task 1: Extend `templates/ledgers/OPEN_EXPERIMENTS.md` with verification classes and attempt budgets

**Files:**
- Modify: `templates/ledgers/OPEN_EXPERIMENTS.md` (full rewrite of the
  FORMAT SPEC comment block; `## Open` / `## Resolved` section headers
  unchanged)

**Interfaces:**
- Consumes: nothing.
- Produces: three new bold fields (`Verification class`, `Attempt budget`,
  `Attempts used`), a `Pivot note` convention, and a citation requirement for
  resolved `experiential`-class entries (`docs/agent/reviews/<file>.md`) —
  Task 7's `check-drift.sh` checks parse exactly these field labels and this
  citation pattern; no other task depends on this file's prose.

- [ ] **Step 1: Confirm the new fields are not yet present**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "Verification class" templates/ledgers/OPEN_EXPERIMENTS.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: field not present yet"
```
Expected: `EXPECTED-FAIL: field not present yet`.

- [ ] **Step 2: Replace the file in full**

Write `templates/ledgers/OPEN_EXPERIMENTS.md`:

```markdown
# Open Experiments Ledger

<!-- FORMAT SPEC — read before writing an entry.

Tracks unresolved-structure risk: anything implemented experimentally and not
yet reconciled with the architecture. An experiment opened in Experimentation
mode gets its entry BEFORE code is written, not after.

IDs: EXP-### — zero-padded to 3, assigned sequentially, never reused,
immutable even after resolution. Experiment branches are named
`exp/EXP-###-slug`; the drift script cross-checks branches against open
entries here.

Status vocabulary (exactly these):
  open
  deferred — until <concrete trigger or date>, decided <date>
  resolved — <outcome>, <date>

Every experiment declares a verification class at open time — reused
verbatim from `ASSET_LEDGER.md` so agents learn the taxonomy once:
  mechanical    — an automated check/test/benchmark passes; agent-adjudicated.
  observational — observed behavior in the running system via the engine
                  bridge; agent-adjudicated, reported without rounding an
                  ambiguous result to a pass.
  experiential  — judged by a human; the strongest permitted agent report is
                  that the experiment is ready for judgment, never a
                  resolution. ONLY Mathias may resolve an experiential-class
                  entry, and the resolution must cite a review note at
                  `docs/agent/reviews/<file>.md` — the same citation
                  discipline as the asset gate's experiential class.

A "good enough" bar must be stated in terms its declared class can actually
deliver — "feels responsive" filed under `observational` is malformed; that
mismatch is caught in Deliberation before the entry is opened (see the
Deliberation mode contract's class/bar-match rule), not silently accepted
here.

Entry = one `## [EXP-###] short title` heading + these bold fields:
  - **Status:**
  - **Opened:** <date> (<mode/session context>)
  - **Hypothesis:** <what this experiment tests>
  - **Verification class:** <mechanical | observational | experiential> —
    declared at open time; determines what evidence may resolve this entry.
  - **Attempt budget:** <N> — declared at open time; an integer chosen per
    entry, no kit-wide default (pending Slice 0).
  - **Attempts used:** <N> — starts at 0, incremented as attempts occur.
  - **Solidify means:** <concretely, what promoting this to permanent looks like>
  - **Discard means:** <concretely, what removal looks like, incl. linked entries>
  - **Location:** <branch and/or files touched>
  - **Linked:** <PD-###/WK-### if related work exists in another ledger; omit if none>

Both exits are written down at open time so nothing sits in "is this
permanent?" ambiguity.

**The pivot rule:** once Attempts used reaches Attempt budget, stop — do not
take a further silent attempt. Append a `**Pivot note:**` line stating the
date and exactly one of three options: change approach, build an instrument
(see `docs/agent/instruments.md`), or accept the current output and record
the defect. More than one Pivot note is expected if the newly chosen
approach also exhausts its own budget.

Lifecycle: after creation only Status, Attempts used, Linked, an appended
`Pivot note` (on budget exhaustion), and an appended `Resolution note` may be
edited — everything else is a historical record. Resolved entries MOVE to
the `## Resolved` section below, never deleted. Resolving an entry with a
Linked field requires stating in the resolution note whether the linked
entry is also resolved or explicitly remains open. Resolving an
`experiential`-class entry requires the resolution note to cite a review
note at `docs/agent/reviews/<file>.md`.

Example entry:

## [EXP-014] Tick-boundary silence as legibility signal
- **Status:** open
- **Opened:** 2026-07-12 (Experimentation mode)
- **Hypothesis:** a full audio dropout at each tick boundary makes the observer
  blink legible without any visual tutorialization
- **Verification class:** observational — dropout audibility confirmed via
  engine-bridge playback in the running scene
- **Attempt budget:** 3
- **Attempts used:** 1
- **Solidify means:** promote dropout into the audio bus architecture as a
  first-class tick-synced duck; refit existing ambient layers to respect it
- **Discard means:** delete `exp/EXP-014-tick-silence` branch; remove the bus
  hack in `audio/TickDuck.gd`; PD-006 becomes unlinked and needs its own decision
- **Location:** branch `exp/EXP-014-tick-silence`; touches `audio/`, `core/tick/`
- **Linked:** PD-006

## [EXP-009] Void-space traversal pacing, second pass
- **Status:** resolved — confirmed, 2026-07-22
- **Opened:** 2026-07-18 (Experimentation mode)
- **Hypothesis:** slowing base traversal speed 15% makes the void-space
  layout read as deliberate rather than empty
- **Verification class:** experiential — pacing is a felt property, not a
  measurable one
- **Attempt budget:** 2
- **Attempts used:** 1
- **Solidify means:** the 15% speed reduction becomes the shipped default in
  `movement_tuning.tres`
- **Discard means:** revert `movement_tuning.tres` to its prior value; delete
  `exp/EXP-009-pacing-v2` branch
- **Location:** branch `exp/EXP-009-pacing-v2`; touches `movement_tuning.tres`
- **Linked:** none
- **Resolution note:** confirmed in the void-space traversal ensemble review,
  `docs/agent/reviews/2026-07-22-void-pacing.md` — reads as deliberate, not
  empty.
-->

## Open

## Resolved
```

- [ ] **Step 3: Confirm the new structure is present**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
for s in "Verification class" "Attempt budget" "Attempts used" "Pivot note" "## Open" "## Resolved"; do
  grep -qF "$s" templates/ledgers/OPEN_EXPERIMENTS.md || echo "MISSING: $s"
done
```
Expected: no output (no `MISSING:` lines).

- [ ] **Step 4: Commit**

```bash
git add templates/ledgers/OPEN_EXPERIMENTS.md
git commit -m "feat: add verification classes, attempt budgets, and the pivot rule to OPEN_EXPERIMENTS.md"
```

---

## Task 2: Create `templates/instruments.md`

**Files:**
- Create: `templates/instruments.md`

**Interfaces:**
- Consumes: nothing.
- Produces: file at this path with heading `# Instruments`, ID scheme `IN-#`
  (non-padded), and section header `## Instruments` (Task 6 and Task 7
  depend on this path and that section header).

- [ ] **Step 1: Confirm the file does not yet exist**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/instruments.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: file does not exist yet"
```
Expected: `EXPECTED-FAIL: file does not exist yet`.

- [ ] **Step 2: Create the registry template**

Create `templates/instruments.md`:

```markdown
# Instruments

Registry of tools built to replace repeated manual judgment with a
measurement — a debug overlay, a comparison harness, a metrics probe. The
instrument itself is always Tier 0 infrastructure (`agent-context.md` Part
2); whatever it produces is tiered and gated on its own merits, not
inherited from the instrument's Tier 0 status — an instrument that renders
reference images still puts those images through the normal AI-usage tiers.

<!-- FORMAT SPEC — read before writing an entry.

Adjudicated like `ensembles.md`: an instrument is proposed by the agent when
the trigger rule fires (N repeated adjustments of the same class — the
agent's own or an observed human's — pending Slice 0 for N; see
`agent-operations.md`'s Instrumentation section) and confirmed by Mathias
before being built and entered here.

IDs: IN-# — short, non-padded (`IN-1`, not `IN-001`), edited live like
`EN-#`/`CM-#` — deliberately lighter-weight than the zero-padded ledger IDs.

Entry = one `## [IN-#] short name` heading + these bold fields:
  - **Purpose:** <what repeated manual judgment this replaces>
  - **Trigger:** <the specific repeated-adjustment pattern that prompted it>
  - **Location:** <path to the instrument's code/tool>
  - **Feeds:** <ledger entries or verification classes whose evidence this
    instrument now supplies; omit if none yet>

Lifecycle: entries are never resolved or removed — like `ensembles.md`, they
mature in place. Git history is the changelog; there is no separate
resolution note.

Example entry:

## [IN-1] Loop-point silence probe
- **Purpose:** replacing repeated by-ear loop-seam checks on ambient audio
  candidates with a measured silence-gap report
- **Trigger:** three ambient `AS-###` candidates in a row needed a manual
  re-listen for an audible seam before mechanical verification could pass
- **Location:** `tools/instruments/loop_silence_probe.py`
- **Feeds:** `ASSET_LEDGER.md` mechanical verification for audio assets
-->

## Instruments
```

- [ ] **Step 3: Confirm the file now exists with the required structure**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/instruments.md && echo "file exists"
grep -q "^# Instruments" templates/instruments.md || echo "MISSING: title heading"
grep -qF "IN-#" templates/instruments.md || echo "MISSING: IN-# id scheme"
grep -qF "## Instruments" templates/instruments.md || echo "MISSING: section heading"
```
Expected:
```
file exists
```
(no `MISSING:` lines).

- [ ] **Step 4: Commit**

```bash
git add templates/instruments.md
git commit -m "feat: add instruments.md registry template"
```

---

## Task 3: Add a Tunable Constants section to `templates/design-context.md`

**Files:**
- Modify: `templates/design-context.md` (append one section)

**Interfaces:**
- Consumes: nothing.
- Produces: a `## Tunable Constants` heading in the project-layer policy
  file; not consumed mechanically by any other task (the tunable-constant
  rule's mode-contract clauses in Task 5 reference this heading
  descriptively, not via a `check-drift.sh` check — matching how the
  existing Fidelity Band and Identity-Defining Assets sections are
  existence-checked only at the file level, never at the section level).

- [ ] **Step 1: Confirm the section is not yet present**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "## Tunable Constants" templates/design-context.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: section not present yet"
```
Expected: `EXPECTED-FAIL: section not present yet`.

- [ ] **Step 2: Append the section**

Append to the end of `templates/design-context.md` (after the existing
`## Identity-Defining Assets` section):

```markdown

## Tunable Constants

<PROJECT-SPECIFIC: the project's single tuning surface for feel-governing
numerics — where it lives (e.g. an exported Godot `Resource` plus a debug
overlay; see `project-architecture.md` for the concrete wiring) and the rule
for when a literal graduates onto it: expose a constant here once a human has
actually wanted to change it, or once it gates a stated feel hypothesis. The
agent does not iterate on feel values that live on this surface — it exposes
them and hands over the dial. May start empty.>
```

- [ ] **Step 3: Confirm the section landed and the file still ends cleanly**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "## Tunable Constants" templates/design-context.md || echo "MISSING: Tunable Constants heading"
tail -1 templates/design-context.md | grep -qF ">" || echo "MISSING: file does not end with the placeholder's closing >"
```
Expected: no output (both checks pass silently).

- [ ] **Step 4: Commit**

```bash
git add templates/design-context.md
git commit -m "feat: add Tunable Constants section to design-context.md template"
```

---

## Task 4: Document verification classes, attempt budgets, and instrumentation in `docs/agent-operations.md`

**Files:**
- Modify: `docs/agent-operations.md:79-80` (the `OPEN_EXPERIMENTS.md` bullet
  in `## 4. Ledger Protocol`)
- Modify: `docs/agent-operations.md:124-126` (append a paragraph after
  "Ensembles and review sessions")
- Modify: `docs/agent-operations.md:265` (append `## 12. Instrumentation`
  after the end of `## 11. Drift Rule`)

**Interfaces:**
- Consumes: Task 1's field names (`Verification class`, `Attempt budget`,
  `Attempts used`, `Pivot note`), Task 2's registry path/name
  (`instruments.md`, `IN-#`).
- Produces: canonical-doc prose only; no other task in this plan greps this
  file's content (matches how Task 4 of the prior plan produced prose that
  later tasks referenced only descriptively).

- [ ] **Step 1: Write the verification script and confirm it fails against current content**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "^## 12. Instrumentation" docs/agent-operations.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: section 12 not present yet"
```
Expected: `EXPECTED-FAIL: section 12 not present yet`.

- [ ] **Step 2: Replace the `OPEN_EXPERIMENTS.md` bullet**

Replace:
```markdown
- `OPEN_EXPERIMENTS.md` (`EXP-###`) — unresolved-structure risk: anything
  implemented experimentally and not yet reconciled with the architecture.
```
with:
```markdown
- `OPEN_EXPERIMENTS.md` (`EXP-###`) — unresolved-structure risk: anything
  implemented experimentally and not yet reconciled with the architecture.
  Declares a verification class (mechanical / observational / experiential —
  the same taxonomy the asset gate uses) and an attempt budget at open time;
  an `experiential`-class entry may only resolve on a human verdict citing a
  review note, matching the asset gate's citation discipline.
```

- [ ] **Step 3: Append the attempt-budgets paragraph after "Ensembles and review sessions"**

After:
```markdown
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
insert:
```markdown

**Attempt budgets and the pivot rule:** any generate-and-check loop — an
`EXP-###` entry or an iterative `AS-###` candidate pass alike — declares its
attempt budget at open time. On exhaustion, stop and present exactly three
options: change approach, build an instrument, or accept the current output
and record the defect — logged as a `Pivot note` on the entry. Never a
silent further iteration. Budget numbers carry no kit-wide default; they are
set per entry, pending real values from Slice 0.
```

- [ ] **Step 4: Append `## 12. Instrumentation` at the end of the file**

After the final line of `## 11. Drift Rule` (`...run by the optional
pre-commit hook.`), append:

```markdown

## 12. Instrumentation

Instruments — debug overlays, comparison harnesses, metrics probes — replace
repeated manual judgment with a measurement. The instrument itself is always
Tier 0 infrastructure (`agent-context.md` Part 2); whatever it produces is
tiered and gated on its own merits, not inherited from the instrument's own
Tier 0 status — an instrument that renders reference frames still puts those
frames through the normal AI-usage tiers.

**Trigger rule:** N repeated adjustments of the same class — the agent's own
or an observed human's — propose an instrument before continuing, rather
than repeating the adjustment a further time. N carries no kit-wide default;
pending Slice 0.

**Discovery surface:** `docs/agent/instruments.md` — an adjudicated
registry, not a ledger; entries mature in place like `ensembles.md`,
proposed by the agent and confirmed by Mathias before being built.

**Deliberation-mode obligation:** during Deliberation, actively examine and
represent instrumentation opportunities surfaced during discussion, rather
than assumingly discarding them for perceived lack of effect — see the
Deliberation mode contract.
```

- [ ] **Step 5: Re-run the verification script and confirm all edits landed**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "^## 12. Instrumentation" docs/agent-operations.md || echo "MISSING: section 12"
grep -qF "Declares a verification class" docs/agent-operations.md || echo "MISSING: OPEN_EXPERIMENTS.md bullet update"
grep -qF "Attempt budgets and the pivot rule" docs/agent-operations.md || echo "MISSING: pivot rule paragraph"
grep -qF "Discovery surface:\` \`docs/agent/instruments.md\`" docs/agent-operations.md >/dev/null 2>&1; grep -qF "docs/agent/instruments.md" docs/agent-operations.md || echo "MISSING: instruments.md reference"
```
Expected: no output (no `MISSING:` lines).

- [ ] **Step 6: Commit**

```bash
git add docs/agent-operations.md
git commit -m "docs: document verification classes, attempt budgets, and instrumentation in agent-operations.md"
```

---

## Task 5: Update Deliberation, Experimentation, and Implementation mode contracts

**Files:**
- Modify: `templates/mode-contracts/deliberation.md` (append two paragraphs)
- Modify: `templates/mode-contracts/experimentation.md` (edit the opening
  paragraph, append two paragraphs)
- Modify: `templates/mode-contracts/implementation.md` (append one paragraph)
- Regenerate (via `tools/kit-sync.sh`, no hand edits): `templates/claude-commands/mode/{deliberation,experimentation,implementation}.md`,
  `templates/opencode-agents/{deliberation,experimentation,implementation}.md`,
  `templates/codex-prompts/mode-{deliberation,experimentation,implementation}.md`

**Interfaces:**
- Consumes: Task 1's field names (`Verification class`, `Attempt budget`,
  `Pivot note`), Task 2's registry path (`docs/agent/instruments.md`),
  Task 3's `design-context.md` heading (`Tunable Constants`).
- Produces: nothing consumed by later tasks in this plan.

- [ ] **Step 1: Write the verification script and confirm it fails against current content**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "Class/bar-match rule" templates/mode-contracts/deliberation.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: not present yet"
```
Expected: `EXPECTED-FAIL: not present yet`.

- [ ] **Step 2: Append two paragraphs to `templates/mode-contracts/deliberation.md`**

After the final bullet (`...target counts for content ... Broader figures
are placeholders pending that slice's outcome, not asserted alongside it.`),
append:

```markdown

**Class/bar-match rule:** when a hypothesis destined for `EXP-###` is
discussed, state its "good enough" bar in terms its intended verification
class can actually deliver — a bar like "feels responsive" filed under
`observational` is malformed, and that mismatch is said explicitly here,
before the entry is opened in Experimentation mode.

**Instrumentation opportunities:** when discussion surfaces a repeated
manual adjustment of the same kind — yours or Mathias's, observed across the
conversation or session history — actively examine and represent the option
of building an instrument for it (`docs/agent/instruments.md`) rather than
assumingly discarding the idea for perceived lack of effect.
```

- [ ] **Step 3: Edit the opening paragraph of `templates/mode-contracts/experimentation.md`**

Replace:
```markdown
**Experimentation mode contract:** fast, prototype-oriented. Code produced
here is understood by both parties to be provisional — its job is to test a
hypothesis quickly, not to be good. Every experiment opened in this mode gets
an `EXP-###` entry in `docs/agent/ledgers/OPEN_EXPERIMENTS.md` **before code
is written, not after**, with the hypothesis and what "solidify" and "discard"
would concretely mean. Work on an `exp/EXP-###-slug` branch or worktree, never
on main. Tier consequences still apply: any asset generated along the
way — AI-touched or not — gets its `AS-###` candidate entry with provenance
in the same turn, cross-linked to the experiment.
```
with:
```markdown
**Experimentation mode contract:** fast, prototype-oriented. Code produced
here is understood by both parties to be provisional — its job is to test a
hypothesis quickly, not to be good. Every experiment opened in this mode gets
an `EXP-###` entry in `docs/agent/ledgers/OPEN_EXPERIMENTS.md` **before code
is written, not after**, with the hypothesis, its verification class, its
attempt budget, and what "solidify" and "discard" would concretely mean.
Work on an `exp/EXP-###-slug` branch or worktree, never on main. Tier
consequences still apply: any asset generated along the way — AI-touched or
not — gets its `AS-###` candidate entry with provenance in the same turn,
cross-linked to the experiment.
```

- [ ] **Step 4: Append two paragraphs to `templates/mode-contracts/experimentation.md`**

After the existing `**Conceptual Model cross-linking:**` paragraph and
before `**Document conventions...`, insert:

```markdown

**Attempt budget exhaustion:** on reaching the entry's declared attempt
budget, stop — never take a further silent attempt. Present exactly three
options (change approach, build an instrument, or accept the current output
and record the defect) and log the choice as a `Pivot note` on the entry.

**Tunable constants:** a feel-governing numeric literal introduced or
adjusted in this mode is not iterated on directly once a human has actually
wanted to change it, or once it gates a stated feel hypothesis — at that
point it is exposed on the project's tuning surface (`design-context.md`
Tunable Constants), not tweaked further in place.
```

- [ ] **Step 5: Append one paragraph to `templates/mode-contracts/implementation.md`**

After the existing paragraph (ending `...and report inconclusive results as
inconclusive.`), append:

```markdown

**Tunable constants:** the same rule as Experimentation mode applies here —
a feel-governing numeric a human has actually wanted to adjust, or that
gates a stated feel hypothesis, is exposed on the project's tuning surface
(`design-context.md` Tunable Constants), never buried as a literal or
iterated on directly by the agent.
```

- [ ] **Step 6: Confirm the fragment edits landed**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
grep -q "Class/bar-match rule" templates/mode-contracts/deliberation.md || echo "FAIL: deliberation.md class/bar-match missing"
grep -q "Instrumentation opportunities" templates/mode-contracts/deliberation.md || echo "FAIL: deliberation.md instrumentation clause missing"
grep -qF "its verification class, its" templates/mode-contracts/experimentation.md || echo "FAIL: experimentation.md opening paragraph not updated"
grep -q "Attempt budget exhaustion" templates/mode-contracts/experimentation.md || echo "FAIL: experimentation.md pivot clause missing"
grep -qF "Tunable constants" templates/mode-contracts/experimentation.md || echo "FAIL: experimentation.md tunable-constant clause missing"
grep -qF "Tunable constants" templates/mode-contracts/implementation.md || echo "FAIL: implementation.md tunable-constant clause missing"
```
Expected: no output (all six checks pass silently).

- [ ] **Step 7: Run a real sync against a scratch project to trigger fragment regeneration**

`kit-sync.sh`'s step 1 splices each `templates/mode-contracts/*.md` fragment
into the three per-tool generated files **inside the kit repo itself**
whenever it runs without `--dry-run` (verified against `tools/kit-sync.sh`
lines 56-86 before writing this plan; the same mechanism Slice 2's Task 5
exercised). Any project path works as the sync target; only the kit's own
template regeneration matters here.

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-fiveup-scratch
mkdir -p /tmp/agent-kit-fiveup-scratch
tools/kit-sync.sh /tmp/agent-kit-fiveup-scratch
```
Expected: `kit-sync: done → /tmp/agent-kit-fiveup-scratch`.

- [ ] **Step 8: Confirm all nine per-tool generated files picked up the edits**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
for f in templates/claude-commands/mode/deliberation.md templates/opencode-agents/deliberation.md templates/codex-prompts/mode-deliberation.md; do
  grep -q "Class/bar-match rule" "$f" || echo "MISSING in $f"
  grep -q "Instrumentation opportunities" "$f" || echo "MISSING in $f"
done
for f in templates/claude-commands/mode/experimentation.md templates/opencode-agents/experimentation.md templates/codex-prompts/mode-experimentation.md; do
  grep -q "Attempt budget exhaustion" "$f" || echo "MISSING in $f"
  grep -qF "Tunable constants" "$f" || echo "MISSING in $f"
done
for f in templates/claude-commands/mode/implementation.md templates/opencode-agents/implementation.md templates/codex-prompts/mode-implementation.md; do
  grep -qF "Tunable constants" "$f" || echo "MISSING in $f"
done
rm -rf /tmp/agent-kit-fiveup-scratch
```
Expected: no output (no `MISSING` lines).

- [ ] **Step 9: Commit**

```bash
git add templates/mode-contracts/deliberation.md templates/mode-contracts/experimentation.md templates/mode-contracts/implementation.md \
  templates/claude-commands/mode/deliberation.md templates/opencode-agents/deliberation.md templates/codex-prompts/mode-deliberation.md \
  templates/claude-commands/mode/experimentation.md templates/opencode-agents/experimentation.md templates/codex-prompts/mode-experimentation.md \
  templates/claude-commands/mode/implementation.md templates/opencode-agents/implementation.md templates/codex-prompts/mode-implementation.md
git commit -m "feat: wire verification classes, attempt budgets, instrumentation, and tunable constants into mode contracts"
```

---

## Task 6: Wire `tools/kit-sync.sh` to scaffold `instruments.md`

**Files:**
- Modify: `tools/kit-sync.sh:10-16` (header comment, step 3 file list)
- Modify: `tools/kit-sync.sh:124-147` (`fillable_src`/`fillable_dst` arrays)

**Interfaces:**
- Consumes: Task 2's `templates/instruments.md`.
- Produces: a fixture project directory containing
  `docs/agent/instruments.md` after sync — Task 7 and Task 8 exercise this.

- [ ] **Step 1: Set up a scratch fixture and confirm the dry run doesn't mention `instruments.md` yet**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-fiveup-fixture
mkdir -p /tmp/agent-kit-fiveup-fixture
tools/kit-sync.sh --dry-run /tmp/agent-kit-fiveup-fixture | grep -i "instruments.md" && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: instruments.md not in dry-run output yet"
```
Expected: `EXPECTED-FAIL: instruments.md not in dry-run output yet`.

- [ ] **Step 2: Update the header comment's step-3 file list**

Replace:
```bash
#   3. Fillable/accumulating files (created only if absent — never clobbers
#      filled placeholders or ledger entries):
#        AGENTS.md, CLAUDE.md, opencode.json, docs/agent/design-context.md,
#        docs/agent/ensembles.md, docs/agent/reviews/README.md,
#        docs/agent/ledgers/*.md
```
with:
```bash
#   3. Fillable/accumulating files (created only if absent — never clobbers
#      filled placeholders or ledger entries):
#        AGENTS.md, CLAUDE.md, opencode.json, docs/agent/design-context.md,
#        docs/agent/ensembles.md, docs/agent/instruments.md,
#        docs/agent/reviews/README.md, docs/agent/ledgers/*.md
```

- [ ] **Step 3: Add `instruments.md` to the fillable arrays**

Current:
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

Replace with:
```bash
fillable_src=(
  "templates/AGENTS.md"
  "templates/CLAUDE.md"
  "templates/opencode.json"
  "templates/design-context.md"
  "templates/ensembles.md"
  "templates/instruments.md"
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
  "docs/agent/instruments.md"
  "docs/agent/reviews/README.md"
  "docs/agent/ledgers/ASSET_LEDGER.md"
  "docs/agent/ledgers/OPEN_EXPERIMENTS.md"
  "docs/agent/ledgers/INPUT_WORKAROUNDS.md"
  "docs/agent/ledgers/CONCEPTUAL_MODEL.md"
)
```

- [ ] **Step 4: Re-run the dry run against the same fixture**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh --dry-run /tmp/agent-kit-fiveup-fixture | grep -i "instruments.md"
```
Expected:
```
create  docs/agent/instruments.md (fill <placeholders> after sync)
```

- [ ] **Step 5: Run a real sync and confirm the file lands with matching content**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh /tmp/agent-kit-fiveup-fixture
diff templates/instruments.md /tmp/agent-kit-fiveup-fixture/docs/agent/instruments.md && echo "MATCH: instruments.md"
```
Expected:
```
kit-sync: done → /tmp/agent-kit-fiveup-fixture
MATCH: instruments.md
```

- [ ] **Step 6: Confirm sync never overwrites an already-filled file**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
echo "# Hand-filled content, must survive" > /tmp/agent-kit-fiveup-fixture/docs/agent/instruments.md
tools/kit-sync.sh /tmp/agent-kit-fiveup-fixture
cat /tmp/agent-kit-fiveup-fixture/docs/agent/instruments.md
```
Expected:
```
kit-sync: done → /tmp/agent-kit-fiveup-fixture
# Hand-filled content, must survive
```

- [ ] **Step 7: Clean up and commit**

```bash
rm -rf /tmp/agent-kit-fiveup-fixture
git add tools/kit-sync.sh
git commit -m "feat: scaffold instruments.md via kit-sync.sh"
```

---

## Task 7: Wire `tools/check-drift.sh` to lint experiment verification classes, attempt budgets, and instrument registry existence

**Files:**
- Modify: `tools/check-drift.sh` (new checks inserted after the existing
  `4b. conceptual model existence` block and before `5. asset gate`; a
  second new check inserted after `5b. ensemble registry existence`, before
  the `result` section)

**Interfaces:**
- Consumes: Task 1's `docs/agent/ledgers/OPEN_EXPERIMENTS.md` field names
  (`## [EXP-###]`, `**Status:**`, `**Verification class:**`, `**Attempt
  budget:**`, `**Attempts used:**`, `**Pivot note:**`), Task 2's
  `docs/agent/instruments.md` path.
- Produces: a `check-drift.sh` that fails with a stated reason when
  `instruments.md` is missing, when a resolved `experiential`-class
  `EXP-###` entry doesn't cite an existing review note, or when an entry's
  Attempts used has reached its Attempt budget with no `Pivot note` recorded
  — exercised in Task 8.

- [ ] **Step 1: Confirm the script is valid bash before editing**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
bash -n tools/check-drift.sh && echo "syntax OK"
```
Expected: `syntax OK`.

- [ ] **Step 2: Insert the experiment checks after the `4b` block**

Immediately after:
```bash
cm_ledger="docs/agent/ledgers/CONCEPTUAL_MODEL.md"
[ -f "$cm_ledger" ] || fail "$cm_ledger not found — run kit-sync.sh"
```
and before:
```bash
# -------------------------------------------------------- 5. asset gate
```
insert:

```bash
# --------------------- 4c. experiment verification classes and attempt budgets
# OPEN_EXPERIMENTS.md entries are parsed for two things, mirroring the asset
# gate's citation discipline: (a) an experiential-class entry resolved
# without citing an existing review note; (b) an entry whose recorded
# Attempts used has reached its Attempt budget with no Pivot note recorded —
# the mechanical trace of a stop-and-present-tradeoff step being skipped.
# Neither check verifies the judgment itself, only the citation/record's
# presence, per the same "enforceable rather than honor-system" design as
# the asset gate's checks.
ledger="docs/agent/ledgers/OPEN_EXPERIMENTS.md"
if [ -f "$ledger" ]; then
  exp_field() { # exp_field <id> <label>
    awk -v id="$1" -v label="$2" '
      /<!--/ { comment=1 } comment { if (/-->/) comment=0; next }
      $0 ~ "^## \\[" id "\\]" { found=1; next }
      found && $0 ~ ("\\*\\*" label ":\\*\\*") {
        sub(/^.*\*\*[^*]+:\*\*[[:space:]]*/, ""); print; exit
      }
      found && /^## / { exit }
    ' "$ledger"
  }
  exp_body() { # exp_body <id> — full entry text, for free-text citation scans
    awk -v id="$1" '
      /<!--/ { comment=1 } comment { if (/-->/) comment=0; next }
      $0 ~ "^## \\[" id "\\]" { found=1; next }
      found && /^## / { exit }
      found { print }
    ' "$ledger"
  }
  for id in $(grep -oE '^## \[EXP-[0-9]+\]' "$ledger" | grep -oE 'EXP-[0-9]+'); do
    status="$(exp_field "$id" Status)"
    vclass="$(exp_field "$id" "Verification class")"
    body="$(exp_body "$id")"
    case "$status" in
      resolved*)
        case "$vclass" in
          experiential*)
            note_path="$(printf '%s\n' "$body" | grep -oE 'docs/agent/reviews/[A-Za-z0-9._-]+\.md' | head -1)"
            if [ -z "$note_path" ]; then
              fail "$id is experiential-class and resolved but its resolution does not cite a review note (docs/agent/reviews/*.md)"
            elif [ ! -f "$note_path" ]; then
              fail "$id cites review note '$note_path' but that file does not exist"
            fi
            ;;
        esac
        ;;
    esac
    budget="$(exp_field "$id" "Attempt budget" | grep -oE '^[0-9]+')"
    used="$(exp_field "$id" "Attempts used" | grep -oE '^[0-9]+')"
    if [ -n "$budget" ] && [ -n "$used" ] && [ "$used" -ge "$budget" ]; then
      printf '%s\n' "$body" | grep -q '\*\*Pivot note:\*\*' ||
        fail "$id has used $used/$budget attempts (budget exhausted) with no Pivot note recorded — stop-and-present-tradeoff was skipped"
    fi
  done
fi
```

- [ ] **Step 3: Insert the instruments registry existence check after `5b`**

Immediately after:
```bash
ensembles="docs/agent/ensembles.md"
[ -f "$ensembles" ] || fail "$ensembles not found — run kit-sync.sh"
```
and before:
```bash
# -------------------------------------------------------------------- result
```
insert:

```bash
# ------------------------------------------------ 5c. instruments registry existence
# Existence-only — like ensembles.md, this registry carries no closure
# semantics to lint; only its presence matters mechanically.
instruments="docs/agent/instruments.md"
[ -f "$instruments" ] || fail "$instruments not found — run kit-sync.sh"
```

- [ ] **Step 4: Confirm syntax after the edit**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
bash -n tools/check-drift.sh && echo "syntax OK"
```
Expected: `syntax OK`.

- [ ] **Step 5: Build a fixture and confirm the instruments-missing check fires**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-fiveup-drift
mkdir -p /tmp/agent-kit-fiveup-drift
tools/kit-sync.sh /tmp/agent-kit-fiveup-drift
cd /tmp/agent-kit-fiveup-drift
git init -q
rm docs/agent/instruments.md
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh
echo "exit: $?"
```
Expected: output includes
```
DRIFT: docs/agent/instruments.md not found — run kit-sync.sh
```
and a non-zero exit.

- [ ] **Step 6: Restore, then confirm the experiential-without-citation check fires**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh /tmp/agent-kit-fiveup-drift
cd /tmp/agent-kit-fiveup-drift
cat >> docs/agent/ledgers/OPEN_EXPERIMENTS.md <<'EOF'

## [EXP-001] Test experiment resolved without citation
- **Status:** resolved — confirmed, 2026-07-13
- **Opened:** 2026-07-13 (test fixture)
- **Hypothesis:** test fixture hypothesis
- **Verification class:** experiential
- **Attempt budget:** 2
- **Attempts used:** 1
- **Solidify means:** n/a — test fixture
- **Discard means:** n/a — test fixture
- **Location:** n/a — test fixture
- **Linked:** none
EOF
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh
echo "exit: $?"
```
Expected: output includes
```
DRIFT: EXP-001 is experiential-class and resolved but its resolution does not cite a review note (docs/agent/reviews/*.md)
```
and a non-zero exit.

- [ ] **Step 7: Confirm the missing-cited-file check fires, then confirm citing a real file clears it**

Append a second, independent entry rather than mutating EXP-001 in place —
matches the append-only fixture-editing convention established in Slice 2's
Task 7.

Run:
```bash
cd /tmp/agent-kit-fiveup-drift
cat >> docs/agent/ledgers/OPEN_EXPERIMENTS.md <<'EOF'

## [EXP-002] Test experiment citing a missing review note
- **Status:** resolved — confirmed, 2026-07-13
- **Opened:** 2026-07-13 (test fixture)
- **Hypothesis:** test fixture hypothesis
- **Verification class:** experiential
- **Attempt budget:** 2
- **Attempts used:** 1
- **Solidify means:** n/a — test fixture
- **Discard means:** n/a — test fixture
- **Location:** n/a — test fixture
- **Linked:** none
- **Resolution note:** confirmed, `docs/agent/reviews/2026-07-13-nonexistent.md`
EOF
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh
echo "exit: $?"
```
Expected: output includes
```
DRIFT: EXP-002 cites review note 'docs/agent/reviews/2026-07-13-nonexistent.md' but that file does not exist
```
and a non-zero exit.

Then:
```bash
cd /tmp/agent-kit-fiveup-drift
mkdir -p docs/agent/reviews
echo "# Test review note" > docs/agent/reviews/2026-07-13-nonexistent.md
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh | grep "EXP-002" && echo "FAIL: EXP-002 still flagged" || echo "EXP-002 checks all clear"
```
Expected: `EXP-002 checks all clear`. (EXP-001's failure from Step 6 is
expected to still be present — it was never fixed.)

- [ ] **Step 8: Confirm the attempt-budget-exhausted-without-pivot check fires, then confirm a Pivot note clears it**

Run:
```bash
cd /tmp/agent-kit-fiveup-drift
cat >> docs/agent/ledgers/OPEN_EXPERIMENTS.md <<'EOF'

## [EXP-003] Test experiment with exhausted budget and no pivot
- **Status:** open
- **Opened:** 2026-07-13 (test fixture)
- **Hypothesis:** test fixture hypothesis
- **Verification class:** observational
- **Attempt budget:** 2
- **Attempts used:** 2
- **Solidify means:** n/a — test fixture
- **Discard means:** n/a — test fixture
- **Location:** n/a — test fixture
- **Linked:** none
EOF
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh
echo "exit: $?"
```
Expected: output includes
```
DRIFT: EXP-003 has used 2/2 attempts (budget exhausted) with no Pivot note recorded — stop-and-present-tradeoff was skipped
```
and a non-zero exit.

Then append a Pivot note to the same entry (a second, independent append —
`OPEN_EXPERIMENTS.md`'s lifecycle rule permits appending `Pivot note` after
creation, unlike the other fields):
```bash
cd /tmp/agent-kit-fiveup-drift
cat >> docs/agent/ledgers/OPEN_EXPERIMENTS.md <<'EOF'
- **Pivot note:** 2026-07-13 — accept current output and record the defect (test fixture)
EOF
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh | grep "EXP-003" && echo "FAIL: EXP-003 still flagged" || echo "EXP-003 checks all clear"
```
Expected: `EXP-003 checks all clear`.

- [ ] **Step 9: Clean up and commit**

```bash
rm -rf /tmp/agent-kit-fiveup-drift
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
git add tools/check-drift.sh
git commit -m "feat: lint OPEN_EXPERIMENTS.md verification classes, attempt budgets, and instruments.md existence in check-drift.sh"
```

---

## Task 8: End-to-end fixture verification

**Files:** none modified — this task only exercises Tasks 1-7 together
against a clean fixture project.

**Interfaces:**
- Consumes: every artifact produced by Tasks 1-7.
- Produces: nothing persisted in the repo; disposable fixtures under `/tmp`.

- [ ] **Step 1: Build a fully clean fixture from scratch**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-fiveup-fixture-clean
mkdir -p /tmp/agent-kit-fiveup-fixture-clean
cd /tmp/agent-kit-fiveup-fixture-clean
git init -q
tools_dir=/Users/kognido/game-dev/kognido-studio/tools/agent-kit
"$tools_dir/tools/kit-sync.sh" --dry-run /tmp/agent-kit-fiveup-fixture-clean
```
Expected: dry-run output lists `create` for `docs/agent/instruments.md`
exactly once.

- [ ] **Step 2: Run the real sync**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh /tmp/agent-kit-fiveup-fixture-clean
```
Expected: `kit-sync: done → /tmp/agent-kit-fiveup-fixture-clean`.

- [ ] **Step 3: Run check-drift.sh and confirm a full pass**

Run:
```bash
cd /tmp/agent-kit-fiveup-fixture-clean
git add -A
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh
echo "exit: $?"
```
Expected: `check-drift: OK` and `exit: 0`. (If an unrelated pre-existing
check fails — e.g. the `project-architecture.md` pointer, which this plan
does not create — that is the same known, expected gap the prior two plans'
end-to-end tasks documented; create an empty placeholder
`docs/agent/project-architecture.md` in the fixture only, to isolate the
result, and re-run.)

- [ ] **Step 4: Confirm each new drift check fires independently, then clean up**

Run:
```bash
cd /tmp/agent-kit-fiveup-fixture-clean
rm docs/agent/instruments.md
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh | grep "instruments.md" && echo "instruments check fires"
tools_dir=/Users/kognido/game-dev/kognido-studio/tools/agent-kit
"$tools_dir/tools/kit-sync.sh" /tmp/agent-kit-fiveup-fixture-clean
cat >> docs/agent/ledgers/OPEN_EXPERIMENTS.md <<'EOF'

## [EXP-001] End-to-end fixture check: exhausted budget, no pivot
- **Status:** open
- **Opened:** 2026-07-13 (test fixture)
- **Hypothesis:** test fixture hypothesis
- **Verification class:** observational
- **Attempt budget:** 1
- **Attempts used:** 1
- **Solidify means:** n/a — test fixture
- **Discard means:** n/a — test fixture
- **Location:** n/a — test fixture
- **Linked:** none
EOF
bash "$tools_dir/tools/check-drift.sh" | grep "EXP-001" && echo "attempt-budget check fires"
```
Expected:
```
DRIFT: docs/agent/instruments.md not found — run kit-sync.sh
instruments check fires
DRIFT: EXP-001 has used 1/1 attempts (budget exhausted) with no Pivot note recorded — stop-and-present-tradeoff was skipped
attempt-budget check fires
```

- [ ] **Step 5: Clean up the fixture**

Run:
```bash
rm -rf /tmp/agent-kit-fiveup-fixture-clean
```

No commit for this task — verification only, fixtures are disposable and
outside the repo.

---

## Self-Review

**1. Spec coverage** (against `docs/superpowers/specs/2026-07-13-kit-policy-decoupling-and-asset-gate.md`
§9, items 1-4; item 5 explicitly excluded):
- Item 1, verification classes on `EXP-###` + class/bar-match rule → Task 1
  (ledger format), Task 4 (canonical doc), Task 5 (deliberation.md
  class/bar-match clause). ✓
- Item 2, attempt budgets + pivot rule → Task 1 (ledger fields + pivot rule
  prose), Task 4 (canonical doc paragraph), Task 5 (experimentation.md
  budget-exhaustion clause), Task 7 (mechanical check). ✓
- Item 3, instruments — registry not ledger, Tier 0 + outputs gated on own
  merits, trigger rule, discovery surface, Deliberation-mode obligation →
  Task 2 (registry template), Task 4 (`## 12. Instrumentation` section),
  Task 5 (deliberation.md instrumentation-opportunities clause), Task 6
  (kit-sync.sh scaffolding), Task 7 (existence check). ✓
- Item 4, tunable-constant rule — single tuning surface, agent exposes
  rather than iterates, scope guard, lands in design-context.md +
  Experimentation/Implementation contracts → Task 3 (design-context.md
  section), Task 5 (both mode-contract clauses). ✓
- Item 5, replay harness → explicitly excluded per the spec's own Non-Goals
  ("the replay harness stays a project-side autoload"); no task touches it,
  stated in Global Constraints. ✓

**Explicitly out of scope for this plan** (per the roadmap's own slice
boundaries in `docs/superpowers/plans/ROADMAP-kit-policy-decoupling.md`):
the preset library and inception-flow shape decision (§8, Slice 4); any
edits inside `the_pattern` or `runes_of_the_claimants`, the `PD-###` →
`AS-###` migration, and Slice 0 (§10, Slice 5). None of those are touched by
any task above.

**2. Placeholder scan:** no `TBD`/`TODO`/"add appropriate" language in any
step; every step shows complete file content or an exact command with exact
expected output. Numeric values in template example entries (attempt
budgets of 2-3, attempts-used counts) are illustrative only, matching the
precedent set by `ASSET_LEDGER.md`'s and the prior `OPEN_EXPERIMENTS.md`'s
own example entries — none are stated as a kit-wide default; the
instrumentation trigger count `N` is explicitly left as prose ("pending
Slice 0") everywhere it appears (Task 2, Task 4).

**3. Type/interface consistency:** field names — `Verification class`,
`Attempt budget`, `Attempts used`, `Pivot note` — are spelled identically
across Tasks 1, 4, 5, and 7 (checked by re-reading each occurrence while
writing this plan). `IN-#` (non-padded) is used consistently across Tasks 2,
4, 6, and 7, matching `EN-#`/`CM-#`'s existing convention and never
confused with the zero-padded `AS-###`/`EXP-###`/`WK-###` family. The
citation pattern `docs/agent/reviews/<file>.md` and its regex
`docs/agent/reviews/[A-Za-z0-9._-]+\.md` are identical to the pattern
`check-drift.sh` already uses for `ASSET_LEDGER.md` (Task 7 reuses it
verbatim for `OPEN_EXPERIMENTS.md`, confirmed by reading the existing
`as_field`/citation block in `tools/check-drift.sh` before writing Task 7).

---
