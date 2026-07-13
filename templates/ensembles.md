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
