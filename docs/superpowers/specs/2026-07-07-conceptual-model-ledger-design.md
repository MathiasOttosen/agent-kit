# Agent Kit — Document-Confidence Mode Conventions + Conceptual Model Ledger

*Mode: Solidification — this spec is a decided design, ready to hand to an implementation
plan. (Note the axis: this is a Mode declaration, distinct from AI-usage Tier — see Part A
below, which exists specifically to stop those two words from colliding.)*

*2026-07-07 · Follow-up to `docs/agent-kit-tuning-notes-2026-07-07.md`*

---

## Context

`agent-kit-tuning-notes-2026-07-07.md` diagnosed a real failure: a design document
(`runes_of_the_claimants/docs/superpowers/specs/2026-07-05-runes-of-the-claimants-design.md`)
was written with Solidification-level confidence — fixed numbers, a recommendation
section, a flat "Deferred Decisions" list — while the underlying project was still at
Deliberation/Experimentation. Several "deferred" items turned out to be gating decisions
that invalidated other stated decisions once answered, causing expensive rework. That
document proposed eight process rules to prevent recurrence.

Evaluating those rules against the kit's actual architecture surfaced two problems worth
fixing at the same time, both agreed on before this doc was written:

1. **Terminology collision.** The tuning notes call the Deliberation/Experimentation/
   Solidification/Maintenance/Implementation axis a "tier." The kit already reserves
   "Tier" exclusively for the AI-usage/disclosure axis (Tier 0–4) and calls the other axis
   "Mode" everywhere (`agent-operations.md` §5, the `/mode:*` commands, `mode-contracts/`).
   This has already caused a real collision: the v2 revision of the Runes design doc opens
   with `*Tier: Deliberation / Experimentation*`, sitting in the same project as sentences
   like "Tier 2+ boundary" meaning something else entirely.
2. **Placement targeting a non-live document.** The tuning notes suggested placing rules
   in `agent-coworking-requirements.md`, which is a frozen handoff spec — it is not in
   `kit-sync.sh`'s managed or fillable file lists, so nothing loaded by any project ever
   reads it. The live artifacts are `docs/agent-context.md`, `docs/agent-operations.md`,
   and `templates/mode-contracts/*.md` (single source, spliced into per-tool files by
   `kit-sync.sh`).

Separately, a related but distinct need came up: conceptual back-and-forth exploration
(the kind that happens before a design is concrete enough to write down at all) currently
happens in plain claude.ai chat, which has zero repository access. As the project evolves,
that venue has no persistent memory of prior conceptual conclusions, causing repeated
discussions and a partial world-picture. The two problems are related — both are about a
document/conversation asserting or losing more certainty than the project's actual state
warrants — so this spec addresses both together.

---

## Part A — Terminology, Placement, and Rule Refinements

Resolves the eight rules from the tuning notes, corrected for the two problems above.

**Word choice:** every rule below uses **Mode** (Deliberation / Experimentation /
Solidification / Maintenance / Implementation) for document/decision confidence. **Tier**
remains reserved exclusively for the AI-usage/disclosure axis (Tier 0–4) in
`agent-context.md` Part 2. No document should use "tier" to describe its own confidence
level.

**Placement, by rule:**

| Rule | Content | Destination |
|---|---|---|
| 1 | Every design doc opens with a Mode declaration + one-sentence justification | `agent-context.md`, new **Part 3** |
| 2 | Closure-language ("Recommendation," fixed numeric targets) disallowed below Solidification unless citing a completed test | `templates/mode-contracts/deliberation.md`, `experimentation.md` |
| 3 | Split "deferred" into gating vs. safe-to-postpone | `templates/mode-contracts/deliberation.md`, `experimentation.md` — now expressed via `CONCEPTUAL_MODEL.md` threads (Part B) rather than a flat in-document list |
| 4 | Unproven mechanics stated as named, falsifiable hypotheses; default to sequential one-at-a-time testing | `templates/mode-contracts/deliberation.md`, with an explicit boundary against `EXP-###` (Part B) |
| 5 | Per-asset reuse justified individually (literal / family-resemblant / tonal-only) | `agent-context.md` **Part 2** — this is a tier/disclosure question, not a mode question, so it stays with the tier material |
| 6 | "Non-Goals" and "Open Questions (Gating)" sections always present at Deliberation/Experimentation mode | `templates/mode-contracts/deliberation.md`, `experimentation.md` |
| 7 | Thin-slice scope stated before broader content-count scope | `templates/mode-contracts/deliberation.md` |
| 8 | Meta-rule: prose confidence should track design confidence, not the model's ability to sound decisive | `agent-context.md`, new **Part 3** |

**Refinements made to the original rule text:**

- **Rule 5** gains one clause: when a reused item was originally produced under a Tier 2+
  disclosure obligation, that obligation carries forward into the new project regardless of
  which reuse category it lands in (literal/family-resemblant/tonal) — consistent with
  `agent-context.md`'s existing "private/prototype status does not reduce the tier or waive
  tracking" rule. Reuse review must not silently drop a tracked disclosure debt.
- **Rule 6** is scoped explicitly to Deliberation/Experimentation-mode documents only, so it
  does not accrete onto Solidification-tier specs where closure is earned and appropriate.
  Its "Open Questions (Gating)" section is redefined in Part B: it lists relevant
  `CONCEPTUAL_MODEL.md` thread IDs with a one-line gloss, rather than restating their
  content — so the document can't drift out of sync with the live source, which is exactly
  the failure mode rule 3 exists to prevent.
- **Rule 4** gains an explicit boundary: a named hypothesis stated in a Deliberation-mode
  document is not yet an `EXP-###` ledger entry. It only becomes one once it moves into
  Experimentation mode and code is written (existing `OPEN_EXPERIMENTS.md` trigger,
  unchanged). Before that point it lives as a `CONCEPTUAL_MODEL.md` thread (Part B).

---

## Part B — The Conceptual Model Ledger

### Problem this solves

Conceptual exploration — the fluid, back-and-forth phase where ideas are tested against
each other before anything is concrete — currently happens in plain claude.ai chat, which
has no access to the project at all. Concrete work (Experimentation, Solidification) can
crystallize or invalidate conceptual assumptions, and that needs to flow back up into the
conceptual layer; conceptual shifts likewise need to flag which concrete decisions may now
be suspect. Plain chat can't participate in that loop in either direction, so conclusions
get re-derived repeatedly and nothing accumulates.

**Resolution on venue:** true bidirectional sync requires the same session to both read and
write the same file. A read-only connector into a chat (even if one were wired up) would
only close the loop in one direction — someone would still have to manually transcribe
conclusions back into the repo. Claude Code (CLI, IDE, or the claude.ai/code web app)
already has full read/write repository access and a conversational surface, so it satisfies
both the "feels like just talking it through" requirement and the "closes the loop"
requirement without inventing new sync machinery. This is guidance, not a mechanical rule —
nothing stops someone from talking it through elsewhere, but doing so re-creates the exact
problem this design fixes. This note is placed in `agent-context.md` Part 3.

### The artifact: `CONCEPTUAL_MODEL.md`

A fourth ledger, added to `templates/ledgers/` alongside `PLACEHOLDER_DEBT.md`,
`OPEN_EXPERIMENTS.md`, and `INPUT_WORKAROUNDS.md`. Fillable-once (created empty per
project, never overwritten by `kit-sync.sh`, accumulates thereafter — same treatment as the
other three).

It differs from the other three in one deliberate way: **it is a whiteboard, not a closed
record.** The other ledgers track debt that should eventually reach a resolved state; this
one is allowed to hold contradictions, half-formed ideas, and stale threads indefinitely,
because that's what a live conceptual model actually looks like mid-project. Forcing it
toward closure would defeat its purpose.

Format (embedded in the file's own header, per existing ledger convention):

```markdown
# Conceptual Model

Whiteboard, not spec. Threads here can be half-formed, contradictory, or
stale — that's expected, not a defect. This file exists so a conceptual
thread survives between sessions; reconciling it is what Deliberation-mode
dialogue is for, not a precondition for writing something down here.

## Threads

### [CM-1] <short title>
**Status:** open-gating | open-deferred | hypothesis | provisional | resolved | invalidated
**Linked:** <EXP-###, PD-###, WK-###, or design doc path — added once this graduates, optional otherwise>

<freeform prose: current thinking, competing views if any, why it matters,
what would resolve it. Two [CM-#] threads are allowed to contradict each
other openly rather than being forced into false agreement.>
```

Only `Status` and `Linked` are structured; everything else is prose, on purpose, so the
format doesn't fight the whiteboard intent with ceremony.

### Mode wiring (how the bidirectional flow actually happens)

- **Deliberation mode** (`templates/mode-contracts/deliberation.md`): reads
  `CONCEPTUAL_MODEL.md` at session start alongside the rest of project context. Threads are
  created or edited *live*, during the conversation, not batched at session end — matching
  the whiteboard framing.
- **Experimentation mode** (`templates/mode-contracts/experimentation.md`): when a
  hypothesis originates from a `[CM-#]` thread and is promoted to code (an `EXP-###` entry,
  per rule 4's boundary), the new `EXP-###`'s `Linked:` field points back to the `CM-#`, and
  the thread's `Linked:` field is updated to point forward.
- **Solidification mode** (`templates/mode-contracts/solidification.md`): when an
  `EXP-###` resolves, check whether the outcome confirms, invalidates, or reshapes any
  linked `CM-#` thread, and update that thread's `Status`/prose in the same turn. This is
  the mechanical form of "results move back up to conceptual talks" — tied to a state
  transition that already has to happen, not a separate step to remember.
- A `[CM-#]` thread never *requires* resolution before other work proceeds. Leaving one
  open and stale is a legitimate, expected state — the one place in the kit where the usual
  mess-prioritization instinct (`agent-operations.md` §8) does not apply.

### Kit mechanics

- `tools/kit-sync.sh`: add `templates/ledgers/CONCEPTUAL_MODEL.md` to the `fillable_src`/
  `fillable_dst` arrays (identical treatment to the other three ledgers).
- `tools/check-drift.sh`: add an existence-only check for
  `docs/agent/ledgers/CONCEPTUAL_MODEL.md` (mirrors the existing check for
  `OPEN_EXPERIMENTS.md`). Deliberately **no** branch-coherence or staleness check — that
  machinery exists for `OPEN_EXPERIMENTS.md` because unresolved experiments are mess by
  definition; unresolved `CM-#` threads are not.
- `docs/agent-operations.md` §4 (Ledger Protocol): add a fourth bullet describing
  `CONCEPTUAL_MODEL.md (CM-#)` as tracking "unresolved-understanding risk," explicitly
  noting it is exempt from the closure expectation the other three carry. Extend the
  existing cross-referencing paragraph to include `CM-#` alongside `EXP-###`/`PD-###`/
  `WK-###`.

### Edge cases

- **Two contradictory threads:** allowed indefinitely; not a drift-check failure. Resolving
  the contradiction is a Deliberation-mode activity, triggered by someone noticing it
  matters, not by tooling.
- **A `CM-#` thread with a dangling `Linked:` reference** (e.g., the `EXP-###` it points to
  was pruned): not mechanically checked, since enforcing referential integrity here would
  reintroduce the closure pressure this ledger is designed to avoid. Left to human/agent
  judgment during Deliberation sessions.
- **A design doc's "Open Questions (Gating)" section citing a `CM-#` that no longer exists:**
  same as above — not mechanically checked. If this becomes a recurring problem in
  practice, a future revision can add a lightweight check, but it is explicitly out of
  scope here (see Non-Goals).

---

## Non-Goals

- No cross-repo/series-level conceptual layer (shared cosmology/tone across the_pattern,
  Runes, and future microgames). Explicitly deferred — this spec is scoped to the
  per-project ledger only.
- No mechanical enforcement of `CM-#` thread resolution, referential integrity of `Linked:`
  fields, or contradiction detection. The whiteboard's value depends on low ceremony.
- No automated sync between `CONCEPTUAL_MODEL.md` and any chat surface outside Claude Code.
  Venue guidance is advisory, not a gate.
- No change to the existing `EXP-###`/`PD-###`/`WK-###` ledger formats or semantics beyond
  adding `CM-#` to their cross-referencing vocabulary.

---

## Validation Approach

This is a process/docs change, not runtime code, so "testing" means confirming the
mechanism holds up under a realistic scenario rather than running a test suite:

1. Run `kit-sync.sh --dry-run` against `runes_of_the_claimants` after the changes and
   confirm `CONCEPTUAL_MODEL.md` is proposed for creation, the three mode-contract files
   show as updated, and no unrelated files are touched.
2. Run `kit-sync.sh` for real, then `check-drift.sh` — confirm it passes and specifically
   confirm the new existence check fires correctly if the ledger file is deleted.
3. Walk through one realistic thread end-to-end by hand: open a `[CM-#]` hypothesis in
   Deliberation mode → promote it to an `EXP-###` in Experimentation mode with a `Linked:`
   back-reference → resolve the experiment in Solidification mode → confirm the `CM-#`
   thread's status gets updated as part of that resolution, not as an afterthought.
4. Confirm `agent-context.md`'s new Part 3 and amended Part 2 don't reintroduce the word
   "tier" for mode/confidence language anywhere (the collision this spec exists to fix).

---

## File-Level Change List

1. `docs/agent-context.md` — new Part 3 (rules 1, 8, venue guidance); amend Part 2 (rule 5).
2. `templates/mode-contracts/deliberation.md` — rules 2, 3, 4, 6, 7; read `CONCEPTUAL_MODEL.md`
   at session start; live-edit threads during the conversation.
3. `templates/mode-contracts/experimentation.md` — rule 2; `EXP-###` ↔ `CM-#` cross-linking
   on hypothesis promotion.
4. `templates/mode-contracts/solidification.md` — update linked `CM-#` thread on `EXP-###`
   resolution.
5. `templates/ledgers/CONCEPTUAL_MODEL.md` — new file, whiteboard ledger format above.
6. `tools/kit-sync.sh` — add the new ledger to the fillable-file lists.
7. `tools/check-drift.sh` — existence-only check for the new ledger.
8. `docs/agent-operations.md` §4 — fourth ledger bullet; extend cross-referencing paragraph.
