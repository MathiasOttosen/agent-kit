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

Entry = one `## [EXP-###] short title` heading + these bold fields:
  - **Status:**
  - **Opened:** <date> (<mode/session context>)
  - **Hypothesis:** <what this experiment tests>
  - **Solidify means:** <concretely, what promoting this to permanent looks like>
  - **Discard means:** <concretely, what removal looks like, incl. linked entries>
  - **Location:** <branch and/or files touched>
  - **Linked:** <PD-###/WK-### if related work exists in another ledger; omit if none>

Both exits are written down at open time so nothing sits in "is this
permanent?" ambiguity.

Lifecycle: after creation only Status, Linked, and an appended
`Resolution note` may be edited — everything else is a historical record.
Resolved entries MOVE to the `## Resolved` section below, never deleted.
Resolving an entry with a Linked field requires stating in the resolution
note whether the linked entry is also resolved or explicitly remains open.

Example entry:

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
-->

## Open

## Resolved
