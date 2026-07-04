# Placeholder Debt Ledger

<!-- FORMAT SPEC — read before writing an entry.

Tracks unshipped-content risk: every non-final AI-touched Tier 2+ asset or
piece of content, entered AT CREATION TIME, not discovery time.

IDs: PD-### — zero-padded to 3, assigned sequentially, never reused,
immutable even after resolution.

Status vocabulary (exactly these):
  open
  deferred — until <concrete trigger or date>, decided <date>
  resolved — <outcome>, <date>

Entry = one `## [PD-###] short title` heading + these bold fields:
  - **Status:**
  - **Created:** <date> (<mode/session context>)
  - **Tier:** <tier + which response mapping was applied>
  - **What it is:** <the asset, including file path>
  - **Why created:**
  - **Replacement requires:**
  - **Linked:** <EXP-###/WK-### if related work exists in another ledger; omit if none>

Lifecycle: after creation only Status, Linked, and an appended
`Resolution note` may be edited — everything else is a historical record.
Resolved entries MOVE to the `## Resolved` section below, never deleted.
Resolving an entry with a Linked field requires stating in the resolution
note whether the linked entry is also resolved or explicitly remains open.

Example entry:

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
-->

## Open

## Resolved
