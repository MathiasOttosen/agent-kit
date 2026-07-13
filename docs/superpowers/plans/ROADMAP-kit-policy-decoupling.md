# Roadmap — Kit/Policy Decoupling + Asset Quality Gate

Cross-session index for implementing
`docs/superpowers/specs/2026-07-13-kit-policy-decoupling-and-asset-gate.md`
in full. The spec is one deliberation; the implementation is several
sequential plans, each independently mergeable. **This file is the
resumption anchor** — trust it and `git log` over conversational memory,
especially after a compaction or a new session. Update it (status +
plan/commit links) every time a slice's plan is written or executed; do not
let a plan's own internal checkboxes be the only record of where things
stand.

**How to resume:** find the first row below that is not `done`. If its
`Plan` column is empty, write that plan next (see "Sequencing notes"). If
it's `planned`, execute it (subagent-driven-development preferred). If
`in progress`, check its own plan file's checkboxes and the ledger at
`.superpowers/sdd/progress.md` for exact resume position.

## Status legend

`not started` — no plan written yet · `planned` — plan exists, not executed
· `in progress` — plan partially executed · `done` — plan executed and
verified, commits landed.

## Slices

| # | Slice | Spec §§ | Status | Plan | Commits |
|---|---|---|---|---|---|
| 1 | Kit/Policy Decoupling Foundation — `design-context.md` split out of `agent-context.md`/`agent-operations.md`, native-config + `kit-sync.sh`/`check-drift.sh` wiring | §1, §2 | **done** | [2026-07-13-kit-policy-decoupling-foundation.md](2026-07-13-kit-policy-decoupling-foundation.md) | `82bf8dd`..`33988c2`, `7b5b718` |
| 2 | Asset Gate Foundation — `ASSET_LEDGER.md` (gate lifecycle, three verification classes, identity-defining tests), `ensembles.md` registry, `docs/agent/reviews/` convention, tooling wiring | §3, §4, §5, §6, §7 | **done** | [2026-07-13-asset-gate-foundation.md](2026-07-13-asset-gate-foundation.md) | `963823c`..`f521fff` |
| 3 | The Five Upgrades — `EXP-###` verification classes + class/bar-match rule, attempt budgets + pivot rule, instruments registry (`instruments.md`), tunable-constant rule; replay harness binding excluded per spec Non-Goals (per-project, not a kit artifact) | §9 | **done** | [2026-07-13-the-five-upgrades.md](2026-07-13-the-five-upgrades.md) | `d585ab1`..`0543c45` |
| 4 | Inception Flow + Preset Library — `templates/design-contexts/` preset library (the_pattern's extracted verbatim from pre-decoupling git history as first preset), `docs/inception-checklist.md`; Open Question 1 resolved as the hybrid (kit-sync.sh scaffolds + prints pointer, Deliberation session fills it) | §8, Open Question 1 | **done** | [2026-07-13-inception-flow-and-preset-library.md](2026-07-13-inception-flow-and-preset-library.md) | `ed05a8b`..`9a1791e` |
| 5 | Migration — `the_pattern`/`runes_of_the_claimants` get real `design-context.md` content (project-side, independent copies — Open Question 4 resolved as copies, no shared series doc); `PD-###` → `AS-###` retirement in those two projects under the never-delete rules. Satisfies promotion criteria 2 and 3 only (§10) — rescoped down from the original single-slice framing; see Sequencing notes | §10 (criteria 2-3) | **done** | [2026-07-13-migration-and-promotion.md](2026-07-13-migration-and-promotion.md) | the_pattern `64fa185`..`072542a` (branch `feat/asset-gate-migration`, not yet merged); runes `f7149fe`..`868ec5e` (branch `feat/asset-gate-migration`, not yet merged) |
| 6 | Slice 0 & Promotion — one real asset need in a permissive-policy project run through the full gate loop (candidate → provenance → mechanical/observational adjudication → ensemble review → experiential verdict citing a review note); satisfies promotion criterion 1; the actual promotion-to-main decision once all three criteria hold | §10 (criterion 1, the promotion decision) | not started | — | — |

## Sequencing notes

- **2 before 3:** the upgrades in §9 (`EXP-###` classes, tunable-constant
  rule) reference the same verification-class taxonomy Slice 2 defines for
  assets — writing 3 first would duplicate or fork that taxonomy.
- **2 before 4:** the preset library's entries are `design-context.md`
  copies that include a filled AI-usage response mapping and fidelity band —
  those fields' shape is defined by Slice 2's ledger/gate format, so presets
  written before Slice 2 would need rework.
- **2, 3, and 4 all before 5:** Slice 5's promotion bar #1 (Slice 0) requires
  running one real asset through candidate → accepted, which needs the gate
  (2) to exist; its scenario walkthrough exercises tier response mapping,
  which the inception flow (4) is what actually produces for a *new*
  project. Per the spec's Open Question 3, Slice 0 and the inception flow's
  first real use may turn out to be the same event — a call to make
  explicitly when starting Slice 5, not before.
- **Numeric placeholders** (attempt-budget defaults, instrument-trigger
  counts, fidelity-band values) are deferred to Slice 0 by the spec itself
  (Non-Goal, decision record #2) — no slice above may present one as
  decided; Slice 5 is where they finally get real values, from real use.
- Nothing in Slices 2-4 touches `the_pattern` or `runes_of_the_claimants` —
  all kit-repo work. Slice 5 is the first slice that edits those projects,
  and it does so in *their* repos, not this one.
- **Slice 5 split from Slice 0/promotion (decided 2026-07-13, at Slice 5's
  start, per the spec's own instruction not to decide this before then):**
  Slice 0 requires a project with a *permissive* AI-usage policy — which,
  per decision record #3, the_pattern and runes explicitly do not have and do
  not get (they keep their avoidance principle unchanged). No existing local
  project both has agent-kit instantiated and a non-avoidant policy.
  `project-freed-1` (a brand-new, unstarted concept — one seed doc, no git
  repo, no Godot project yet) was chosen as Slice 0's future host over
  onboarding a more mature un-instantiated project, but forcing kit
  instantiation and a real asset need onto it before it has enough of a game
  shell to generate one honestly would fabricate the "real" in "one real
  asset need." Slice 5 therefore covers only the_pattern/runes migration
  (promotion criteria 2-3); Slice 6 covers Slice 0 itself (criterion 1) and
  the promotion decision, gated on `project-freed-1` (or whatever project is
  live at the time) reaching a point where a genuine asset need exists —
  not scheduled to a date.

## Open Questions status (spec §"Open Questions (Gating)")

The spec document itself is a frozen decision record from its adjudication
session and is not edited after the fact; resolutions of its still-open
items are tracked here instead, per this file's own role as the living
resumption anchor.

- **Q2 (numeric placeholders)** — still open; explicitly pending Slice 6's
  real use, per the spec itself. Not decided in Slice 5.
- **Q3 (which project hosts Slice 0)** — resolved 2026-07-13: `project-freed-1`,
  once it has a real asset need (see the sequencing note above). Not the_pattern
  or runes (decision record #3 rules them out) and not forced onto
  `project-freed-1` before it's ready.
- **Q4 (series-level design context)** — resolved 2026-07-13: **independent
  copies**, not a shared series doc. Consistent with the kit's existing
  no-cross-project-live-references convention (Non-Goals). the_pattern's and
  runes' `design-context.md`s each carry the full philosophy text; divergence
  after this point is expected and fine.

## Non-goals (carried from the spec, apply to every slice)

- No sixth operating mode, no new MCP/bridge tools, no automation of
  experiential judgment (that stays human-only, permanently — not a gap any
  future slice closes).
- No fixed numeric targets presented as decided before Slice 0.
- No cross-project policy references — preset selection copies, never links.
- No mechanical/per-commit staleness or ensemble-review triggers — always
  judgment-triggered and batched at review sessions.
