# Kit/Policy Decoupling + the Asset Quality Gate

*Mode: **Deliberation**. Justified because this restructures the kit's layer
boundaries and a ledger two instantiated projects depend on. Unlike a first-pass
Deliberation doc, most decisions below are closed — each was adjudicated by
Mathias in the 2026-07-13 session this spec records — but the numeric values and
several implementation shapes remain placeholders pending Slice 0, so this is
not yet a Solidification document.*

*2026-07-13 · Supersedes the same-day draft `2026-07-13-asset-quality-gate-fork.md`
(never committed; its fork premise was overturned in-session). Deliverable is
this spec only — no implementation plan, no template/tool/canonical-doc edits.*

---

## Thesis

The original request framed this as a fork: a sibling kit that inverts the
AI-asset default. Deliberation dissolved that framing. The actual change is a
**decoupling**: `agent-kit` stops having an opinion about AI usage — or any
design philosophy — at all. Part 1's manifesto and the AI-avoidance stance are
not wrong; they are *the_pattern's and runes_of_the_claimants'* truths, stored
at the wrong layer. This branch extracts them. The kit becomes design-agnostic
process infrastructure; every project supplies its own design context and AI
policy on top of it.

Two things made the fork unnecessary:

1. **The quality gate subsumes avoidance.** "Avoid AI Tier 3 entirely" is the
   gate with the experiential bar set to *never accept*. Avoidance is not a
   different mechanism — it is the gate at maximum strictness, and strictness
   is a per-project setting.
2. **A branch + promotion test gives the isolation a fork was buying.** Work
   happens on a branch of this repo; promotion to main is gated on the criteria
   in §10. A branch you can decline to merge is cheaper than a sibling repo you
   maintain forever.

**Branch:** `feat/kit-policy-decoupling` (working name).

---

## Decision record (adjudicated 2026-07-13)

| # | Question | Ruling |
|---|---|---|
| 1 | Fork vs. alternatives | **Branch + Slice 0 promotion.** No sibling repo. The branch's scope: remove every self-imposed generative-AI restriction from the *kit layer* — in gating and in the development process itself. Restrictions survive only as per-project policy. |
| 2 | Does Part 1 survive in the kit? | **Decoupled.** Design philosophy moves to the project/series layer. The kit keeps process only. |
| 3 | Which projects move? | **the_pattern and runes keep their philosophy and avoidance principle unchanged** — re-expressed as their local policy. The kit evolves past the restriction so *new* projects can adopt different principles while reusing the structure. |
| 4 | Ledger Option A vs B | **Option A** — `PLACEHOLDER_DEBT.md` → `ASSET_LEDGER.md` (`AS-###`). |
| 5 | Disclosure | **Recorded fact, not a gate.** Tracking survives regardless of author intent, because it affects the production phase. |
| 6 | Experiential verdict artifact | **One ensemble review note per session**, cited by every verdict it issued. |
| 7 | Identity-defining assets | **A stricter experiential bar inside the gate, set per project** — not a kit-level carve-out. Classification tests in §5. |
| 8 | Contextual verdicts / staleness | **Accepted, judgment-triggered.** Ensemble review runs at epic cadence, not regression-test cadence — an added or changed asset does not trigger an immediate composition review. |
| 9 | Ensembles | **First-class, defined, layered, tracked entities** (§6). |
| 10 | Instruments | **Registry, not ledger.** Plus: Deliberation-mode assistance must actively surface instrumentation opportunities, not silently discard them as low-effect. |
| 11 | Session topology | **Cut** from canonical context. At most a short README note. |
| 12 | New-project inception | **A wizard or assisted flow** establishes design principles and AI policy when the kit enters a project without them; known policies from existing projects (e.g. the_pattern's) are selectable presets (§8). |

---

## Non-Goals

- **No weakening of authored coherence for projects that want it.** the_pattern
  and runes keep their exact current posture; the migration must be
  behavior-neutral for them (§10).
- **No mechanical staleness triggers or per-commit ensemble review.** Staleness
  is proposed by the agent and confirmed by Mathias, batched at review sessions.
- **No cross-project policy references.** A preset selected at inception is a
  *copy*, not a live link; divergence after copying is expected and fine.
- **No sixth operating mode**, no new MCP/bridge tools (the replay harness stays
  a project-side autoload), no automation of experiential judgment.
- **No fixed numeric targets.** Attempt budgets, instrument-trigger counts, and
  fidelity-band values are placeholders pending Slice 0.

---

## §1. The layer split

| Stays in the kit (process) | Moves to the project layer (policy) |
|---|---|
| Modes, mode contracts, shared decision rule, ledgers, drift/sync tooling | Design manifesto (Part 1), per project or series |
| The gate **mechanism**: lifecycle, three verification classes, "only the human adjudicates experiential" | The gate **bars**: how strict, for which asset classes — including "never accept" |
| Tier **taxonomy** — what Tier 0–4 descriptively are | Tier **response mapping** — avoid / pause / gate-freely, per tier |
| Provenance + disclosure **tracking** (recording is process) | Disclosure **stance** — what is actually disclosed at ship |
| Asset ledger, ensemble registry format, review-note convention | Fidelity band, ensemble definitions, identity-defining classifications |

**The new project-layer artifact:** `docs/agent/design-context.md` — fillable,
never overwritten by sync, created by the inception flow (§8). It holds: the
project's manifesto (or a pointer to a series-level one), the AI-usage response
mapping per tier, the disclosure stance, the fidelity band, and the
identity-defining asset classifications. `AGENTS.md`/`CLAUDE.md` required
reading gains this file; `check-drift.sh` pointer checks and line budgets adjust
accordingly.

**What shrinks in the kit:** `agent-context.md` loses Part 1 (replaced by a
pointer: "design philosophy is project-supplied — see `design-context.md`") and
Part 2's response column + hard-rule *stances* (the taxonomy and the tracking
obligation stay). Part 3 (mode discipline) is pure process and stays.

**Kit-embedded AI restrictions removed by this branch** (the complete sweep):

- `agent-operations.md` §2: "anything crossing a Tier 2+ boundary" as a
  hard-coded real cost → becomes "anything the project's asset policy marks as
  escalation-worthy."
- `agent-operations.md` §3: the tier response mapping → moves to
  `design-context.md`; the kit describes the *mechanism* for consulting it.
- `agent-context.md` Part 2: "avoid entirely for shipped output," the
  pause-before-generating rules → project policy.
- `PLACEHOLDER_DEBT.md`'s premise that an AI asset is inherently non-final →
  replaced by the gate lifecycle (§4).
- `experimentation.md`'s "Tier 2+ placeholder gets its PD-### entry in the same
  turn" → becomes "an AI-generated asset gets its `candidate` entry with
  provenance in the same turn."

For the_pattern and runes, their `design-context.md` reinstates today's exact
behavior — pauses, avoidance, all of it — by policy rather than by kit default.

---

## §2. What survives, restructured (unchanged from the draft)

- **Authored coherence** — becomes the experiential/coherence class inside the
  gate for any project whose policy engages it; it would bite a badly-conceived
  human-made asset identically.
- **Provenance** — recorded on every generated asset at creation; not a gate.
  Closes the live gap that `PD-###` had no provenance field at all.
- **Entry-at-creation-time** — non-negotiable; applies with more force once
  assets can ship.
- **Tier vocabulary** — survives as descriptive taxonomy in the kit.

---

## §3. The gate lifecycle

```
candidate → accepted | rejected | superseded
accepted  → stale — pending re-review → (re-)accepted | superseded
```

- **candidate** — generated, logged, not cleared to ship.
- **accepted** — cleared to ship; the only status that permits shipping. The
  verdict is **contextual, not intrinsic**: it names the ensemble(s) it was
  judged in and the review note that issued it (§6–7).
- **rejected** — failed a class; falls under the attempt budget (§9.2).
- **superseded** — displaced by a later candidate; the later entry's `Linked:`
  names it.
- **stale — pending re-review** — the asset didn't change, but its recorded
  context did materially (e.g. a higher-fidelity neighbor was accepted).
  **Judgment-triggered only:** proposed by the agent, confirmed by Mathias,
  normally batched at a review session. Never fired mechanically per commit.

Status strings follow the existing "exactly these strings" discipline.

---

## §4. The three verification classes

Classes are **layers every asset passes through, not bins assets are sorted
into**. Reused verbatim for experiments (§9.1) so agents learn the taxonomy
once.

| Class | Checks | Adjudicator |
|---|---|---|
| **mechanical** | format, resolution/sample rate, loudness, loop points, import settings, size/poly/texture budget, clean import | agent |
| **observational** | renders/plays in context via the engine bridge; no visible/audible artifacts; readable at gameplay distance / audible at gameplay volume; **inside the project's declared fidelity band and palette/tonal spec** | agent — reports without rounding an ambiguous result to a pass |
| **experiential / coherence** | serves the design; introduces no world-truth inconsistency; reads as authored, not arbitrary — **judged in ensemble, not in isolation** | **only Mathias** |

**Hard rule (kit-level, policy-independent):** the agent may never mark an
asset `accepted` on mechanical or observational evidence alone. The strongest
permitted agent report is "mechanically and observationally clean; ready for
your judgment."

**The fidelity band** (project-layer, in `design-context.md`): a declared
envelope — resolution range, palette, animation frame counts, audio production
ceiling. It lets the observational class catch most composite-gap risk
mechanically, before Mathias's time is spent; the experiential class judges the
residue no band can capture.

---

## §5. Identity-defining assets

Whether a stricter path exists is project policy; the kit ships the
classification tests and the knob. Any one test triggering marks the asset
identity-defining in `design-context.md`:

1. **Recurrence** — appears/plays across the whole game rather than one place.
2. **Marketing surface** — store page, trailer, key art.
3. **First contact** — among the first things a player sees or hears.
4. **The description test** — a player saying what the game *is* would
   plausibly reference it.

An identity-defining classification raises the experiential bar (up to and
including "human-made only") without changing the mechanism.

---

## §6. Ensembles — first-class, defined, layered

An experiential verdict is a property of an asset **in its ensemble**, so
ensembles cannot stay implicit. New project-layer registry:
`docs/agent/ensembles.md`.

- **Entries:** `EN-#` (short IDs, non-padded — edited live like `CM-#`). Each
  carries: a **layer** on two axes — *spatial scope* (scene / level / game) and
  *presentation mode* (gameplay / cutscene / UI / marketing) — a freeform
  **definition** of what belongs and why it coheres, and a **member list**
  (asset paths / `AS-###` IDs).
- **Lifecycle:** a registry, not a ledger — ensembles are not debt. Definitions
  **mature**: entries are edited in place as understanding sharpens; members
  are added as assets are accepted into them; git history is the changelog.
  An asset may belong to multiple ensembles (a character sprite sits in a
  scene ensemble and the game-wide character ensemble).
- **Review targets an ensemble instance**, not an asset: a session reviews one
  or more named `EN-#`s at their layer, issuing verdicts for everything in
  view. This is both more accurate (gaps are only visible in composition) and
  cheaper (one sitting, many verdicts).
- **Cadence guard (Mathias's explicit ruling):** ensemble review is an
  epic-level outcome, not a regression test. An added or changed asset does
  **not** trigger an immediate composition review; it accrues to the next
  session. The agent's job between sessions is to *note* candidate staleness
  and composition risks, not to demand review.

---

## §7. Review sessions and the durable artifact

**One note per review session:** `docs/agent/reviews/YYYY-MM-DD-<slug>.md` —
which `EN-#`(s) were reviewed, in what composition/build state, and the
verdicts issued (accept / reject / stale-confirm / re-accept), one line each.

- Every experiential verdict in `ASSET_LEDGER.md` **cites the review note**
  that issued it. This is what makes the gate enforceable rather than
  honor-system vocabulary: `check-drift.sh` verifies citation *presence* and
  cited-file *existence*, without pretending to verify judgment content.
- The note doubles as the record of the verdict's context — the composite
  dimension and the enforceability question are solved by the same artifact.

---

## §8. Project inception flow (new)

Applying the kit to a project without it must not start from a blank
philosophy. An assisted flow establishes `design-context.md` at instantiation:

- **Preset library:** `templates/design-contexts/` — named, copyable policy
  sets. the_pattern's (manifesto + avoidance mapping + disclosure stance)
  becomes the first preset, extracted during migration. Selecting a preset
  **copies** it; no live cross-project references.
- **The flow covers:** manifesto (write new / copy preset / point at a
  series-level doc), per-tier response mapping, disclosure stance, initial
  fidelity band, identity-defining classifications (may start empty), and the
  initial ensemble registry (may start with one game-level `EN-1`).
- **Two implementation shapes**, choice deferred to the implementation plan:
  (a) `kit-sync.sh --init` interactive prompts; (b) a guided first-session
  protocol — an inception checklist the first Deliberation session in a new
  project walks through, with the presets as inputs. (b) fits the kit's
  existing texture (contracts over scripts) and handles the parts that are
  genuinely conversational — writing a manifesto is not a form field. (a) is
  better for the mechanical subset. A hybrid is plausible: sync scaffolds the
  file with placeholders and prints the pointer; Deliberation fills it.

---

## §9. The five upgrades (topology cut)

1. **Verification classes on `EXP-###`** — class chosen at open time;
   an `experiential`-class experiment may never be resolved on observational
   evidence; a "good enough" bar must be stated in terms its declared class
   can deliver ("feels responsive" filed as `observational` is malformed and
   the agent says so). Gating for ledger format → templates → `check-drift.sh`.
2. **Attempt budgets + pivot rule** — any generate-and-check loop declares a
   budget at open time (recorded in `AS-###`/`EXP-###`). On exhaustion: stop
   and present exactly three options — change approach, build an instrument,
   or accept current output and record the defect. Never a silent further
   iteration. Budget numbers are placeholders pending Slice 0.
3. **Instruments** — `## Instrumentation` section in `agent-operations.md`:
   instruments are Tier 0; their outputs are tiered/gated on their own merits.
   Trigger rule: N repeated adjustments of the same class (agent's or observed
   human's) → propose an instrument before continuing (N pending Slice 0).
   Discovery surface: **registry**, `docs/agent/instruments.md` (adjudicated).
   **Plus the new Deliberation-contract clause:** during Deliberation, the
   agent actively examines and represents instrumentation opportunities rather
   than assumingly discarding them for perceived lack of effect.
4. **Tunable-constant rule** — feel-governing numerics exposed through a single
   project tuning surface (exported Godot `Resource` + debug overlay), never
   buried as literals. The agent does not iterate on feel values; it exposes
   them and hands over the dial. Scope guard: expose when a human has actually
   wanted to change one, or when the constant gates a stated feel hypothesis.
   Lands in `design-context.md`/`project-architecture.md` + Experimentation and
   Implementation contracts.
5. **Replay harness** — project-side GDScript input-record/replay autoload;
   zero new bridge surface (driven through the existing simulate-input tool).
   Honestly: the one real engineering task in this list, and a per-project
   binding, not a kit artifact.

*(Former #6, session topology: cut per decision record. At most a README note.)*

---

## §10. Migration and promotion criteria

**Migration (per §7-of-draft constraints, all still binding):** entry at
creation time; immutable never-reused IDs (`PD-###` are not renumbered — each
existing entry is resolved with a note pointing at its `AS-###` re-home);
resolved entries move to `Resolved`, never deleted; feature branch, never main;
no unilateral deletion — skipped items recorded `deferred` with a concrete
trigger. the_pattern's and runes' Part 1 + response mapping text moves into
their local `design-context.md` essentially verbatim.

**Promotion to main requires all three:**

1. **Slice 0 — the gate works.** One real asset need in a project with a
   permissive policy, run through the full loop: generate → candidate entry
   with provenance → mechanical/observational adjudication without rounding →
   ensemble review session → experiential verdict citing the note. Bar: the
   gate ships something avoidance would have deferred, **and** at least one
   class does real work (an honest observational catch, or an experiential
   catch invisible to the other classes). If it only rubber-stamps, it added
   ceremony without protection.
2. **Behavior-neutral migration.** the_pattern and runes re-synced from the
   branch + their local `design-context.md`: `check-drift.sh` passes and a
   scenario walkthrough (simulated Tier 2 action → flag-and-proceed + ledger
   entry; simulated Tier 3 request → pause-and-tradeoff) produces today's
   behavior exactly, now sourced from policy instead of kit default.
3. **`PD-###` → `AS-###` migration completed** under the never-delete rules.

---

## §11. Tooling changes (enumerated, not implemented)

- **`check-drift.sh`** — asset-path existence per non-resolved `AS-###`;
  `accepted` without an experiential verdict citing a review note; cited
  review-note file missing; `experiential`-class `EXP-###` resolved without a
  cited session; attempt budget exceeded with no stop-and-present record;
  pointer checks updated for `design-context.md`; conscious line-budget raise
  if pointer lines are added; existence checks for `ensembles.md` and
  `instruments.md` (existence-only — registries, like `CONCEPTUAL_MODEL.md`,
  carry no closure semantics to lint).
- **`kit-sync.sh`** — `ASSET_LEDGER.md` replaces `PLACEHOLDER_DEBT.md` in the
  fillable arrays; `design-context.md`, `ensembles.md`, `instruments.md`,
  `reviews/` join the fillable/scaffolded set; `templates/design-contexts/`
  preset library; the inception hook (§8, shape TBD); note the rename of an
  existing project's `PLACEHOLDER_DEBT.md` is a migration step, not a sync
  feature — sync only creates-if-absent.
- **Mode contracts** — `experimentation.md`: asset-gate clause (candidate entry
  + provenance in the same turn), verification class + attempt budget at
  `EXP-###` open time, tunable-constant clause. `solidification.md`: resolving
  an experiment also reconciles linked `AS-###` entries (survives / stale /
  superseded). `implementation.md`: tunable-constant clause.
  `deliberation.md`: two additions — the class/bar-match rule (a bar must be
  deliverable by its declared class), and the instrumentation-opportunity
  clause (§9.3).
- **`agent-context.md`** — Part 1 replaced with the project-layer pointer;
  Part 2 reduced to taxonomy + tracking obligation; reused-assets rule updated:
  provenance and mechanical verdicts travel with a reused asset; observational
  and experiential verdicts do **not** — re-gated in the receiving project's
  design context (the cross-project instance of verdict contextuality).
- **`agent-operations.md`** — §2 decision-rule rewording, §3 becomes the
  policy-consultation mechanism, §4 ledger list updated (`AS-###` replaces
  `PD-###`), new `## Instrumentation` section, review-session convention.
- **README** — branch/promotion status while in flight; the optional
  session-topology note.

---

## Open Questions (Gating)

Few remain, and none block starting the implementation plan for the decoupling
itself. (No live `CONCEPTUAL_MODEL.md` exists at the kit layer to host these —
they become `CM-#` threads in consuming projects where applicable.)

1. **Inception flow shape** — script prompts, guided first-session protocol, or
   the hybrid (§8). Gates only the `kit-sync.sh` portion of the plan.
2. **Numeric placeholders** — attempt-budget defaults, instrument-trigger N,
   initial fidelity-band values. All pending Slice 0; none may be presented as
   decided before it.
3. **Which project hosts Slice 0** — requires a project with a permissive
   policy; per decision #3 that is a *new* project, which makes Slice 0 and the
   inception flow's first real use the same event. Worth deciding deliberately
   whether that coupling is a feature (one test, two mechanisms) or a risk
   (a Slice 0 failure becomes ambiguous between gate and inception problems).
4. **Series-level design context** — the_pattern and runes share a philosophy;
   whether their `design-context.md`s point at one shared series document or
   carry copies. Copies are consistent with the no-live-references rule for
   presets; a series doc is truer to their actual relationship. Small, but it
   sets the precedent for how "project series" is expressed.

---

*End of spec. Implementation plan is a separate, deliberate act.*
