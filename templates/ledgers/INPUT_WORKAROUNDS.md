# Input Workarounds Ledger

<!-- FORMAT SPEC — read before writing an entry.

Tracks workarounds for defective supplied inputs. The test for what counts:
would this code still need to exist if the input had been supplied correctly?
If no, it's a workaround and gets an entry the moment it is implemented.

IDs: WK-### — zero-padded to 3, assigned sequentially, never reused,
immutable even after resolution.

Status vocabulary (exactly these):
  open
  deferred — until <concrete trigger or date>, decided <date>
  resolved — <outcome>, <date>

Entry = one `## [WK-###] short title` heading + these bold fields:
  - **Status:**
  - **Created:** <date> (<which branch of the decision rule was applied>)
  - **Input:** <the supplied file/structure>
  - **Defect:** <the specific technical defect>
  - **Workaround does:** <what the compensating code does and where it lives>
  - **Source fix looks like:** <what fixing the input at the source means,
    and how the workaround then deletes>
  - **Decision:** <flag-and-proceed (small edit) or paused-and-asked (real cost)>
  - **Linked:** <PD-###/EXP-### if related work exists in another ledger; omit if none>

The Decision field records which branch of the shared decision rule was
applied, keeping escalation behavior auditable across sessions.

Lifecycle: after creation only Status, Linked, and an appended
`Resolution note` may be edited — everything else is a historical record.
Resolved entries MOVE to the `## Resolved` section below, never deleted.
Resolving an entry with a Linked field requires stating in the resolution
note whether the linked entry is also resolved or explicitly remains open.

Example entry:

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
-->

## Open

## Resolved
