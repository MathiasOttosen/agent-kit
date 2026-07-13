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
