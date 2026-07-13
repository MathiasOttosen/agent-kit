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

Every experiment declares ONE of these three classes at open time — the
class definitions themselves are reused verbatim from `ASSET_LEDGER.md` so
agents learn the taxonomy once, but the shape differs: an asset carries all
three as parallel fields it passes through in sequence, while an experiment
is filed under exactly one, chosen up front, because "good enough" for a
hypothesis is a single bar, not three:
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
