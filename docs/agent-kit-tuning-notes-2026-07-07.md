# Agent Kit Tuning Notes — Preventing Premature Implementation Rush

*2026-07-07 · Prompted by the Runes of the Claimants design spec revision*

---

## What happened

The 2026-07-05 `runes-of-the-claimants-design.md` document, produced via superpowers MCP,
read as a **Solidification-tier** artifact: fixed content targets ("6-10 endings"), a
closing "Feasibility & Recommendation" section rendering a go/shelve-adjacent verdict, and
a "Deferred Decisions" list that framed every open question as minor and non-blocking.

In practice, the project was at **Deliberation/Experimentation** tier. Several of the items
in that "deferred" list turned out, on inspection, to be gating decisions — answering one
reshaped others (e.g., the ending-evaluation model change from "check on every attach"
to "evaluate once at budget exhaustion" invalidated the doc's framing of budget-timeout and
authored-ending-match as two separate systems; the crystal-reuse assumption in "assets
inherited" turned out to be structurally wrong once the protagonist was clarified as a
different scholar in a different place). None of this was a small correction — each
required re-deriving a chunk of the document's logic, which is expensive rework that a
correctly-tiered first draft would have avoided by simply not asserting things it wasn't
entitled to assert yet.

The document wasn't *wrong* about the ideas in it — the underlying instincts (sigil/stroke
mechanic, PDTA-style opacity, cosmological tone continuity) were sound. The failure was
**confidence exceeding the state of the design** — writing in the voice of a finished
decision when the actual state of knowledge was "this is our best current guess, untested."

---

## Root causes

1. **No explicit tier declaration.** The document never stated what tier it was operating
   at, so there was no check against which its own contents could be measured. A
   Deliberation-tier idea and a Solidification-tier spec look identical in prose if neither
   is labeled.

2. **Closure-implying section headers used regardless of actual certainty.**
   "Feasibility & Recommendation," fixed numeric ranges ("6-10 endings"), and a flat
   "Deferred Decisions" list are all Solidification-register moves. They were applied here
   reflexively, not because the underlying design had earned that level of confidence.

3. **"Deferred" was used as a single bucket for two different kinds of open question:**
   - *Safe-to-postpone* — doesn't reshape other systems once answered (e.g., exact stroke
     shape vocabulary content).
   - *Gating* — reshapes or invalidates other stated decisions once answered (e.g., how
     ending-evaluation timing works; whether the crystal can be reused).

   Flattening these together let gating decisions hide in a list that reads as low-stakes,
   which is exactly backwards — gating decisions are the ones that should block writing the
   rest of the document, not follow it as an appendix.

4. **No hypothesis framing for unproven mechanics.** the_pattern's own process already uses
   named, falsifiable hypotheses for exactly this situation (the sixteen-hypothesis Godot
   experimentation phase). That framing wasn't applied here even though the underlying
   mechanics (stroke-snapping feel, vocabulary-unlock mechanisms, near-miss diagnostic
   feedback) were just as unproven as anything in that phase.

5. **Asset reuse was stated at too coarse a grain.** "Visual and audio assets... reused from
   the_pattern_asset-factory" bundled a genuinely reusable thing (palette, general art
   direction) with a non-reusable thing (the crystal — a specific narrative object tied to
   the_pattern's particular cast and cosmological event) under one blanket claim. The
   distinction only surfaced once the protagonist question was asked directly.

6. **No thin-slice scope stated before broader content scope was.** Ending counts and
   vocabulary size were asserted before any minimum testable version of the core loop was
   defined. This inverts the order that should hold under an aggressively-scoped
   experimental process: the thin slice should be defined first, and broader content
   figures should be downstream outputs of what the slice teaches, not upfront inputs
   asserted alongside it.

---

## Proposed additions to `agent-context.md` / the requirements spec

These are meant as durable process rules, not one-off fixes for this document.

**1. Mandatory tier declaration.**
Every design document the agent produces must open with an explicit tier label
(Deliberation / Experimentation / Solidification / Maintenance / Implementation) and one
sentence justifying why that tier is warranted given the project's actual current state —
not the tier the agent finds easiest or most satisfying to write in.

**2. Closure-language gating by tier.**
Sections like "Recommendation," "Feasibility," or fixed numeric content targets are
disallowed at Deliberation/Experimentation tier unless the number is itself the output of
a completed test (in which case, cite the test). At those tiers, use ranges explicitly
marked as placeholders ("TBD, pending Slice 0") rather than numbers presented as decided.

**3. Split "deferred" into "deferred" and "gating."**
Before filing an open question under "Deferred Decisions," the agent must check: does any
other stated decision in this document assume a particular answer to this question? If
yes, it's gating — it belongs in a separate, more prominent section, and ideally should be
resolved (or explicitly flagged as blocking) before the rest of the document is written
around an assumed answer.

**4. Hypothesis framing required for unproven mechanics.**
Any mechanic that hasn't been validated in a prior build must be stated as a named,
falsifiable hypothesis with an explicit "good enough" bar — not as a described feature.
Where multiple candidate approaches exist for the same need (e.g., three possible
vocabulary-unlock mechanisms), the agent should default to proposing **sequential,
one-at-a-time testing against a "good enough" bar**, not parallel development of all
candidates, unless the person directs otherwise.

**5. Per-asset reuse justification, not blanket claims.**
When a document claims reuse from a prior project, each reused item should be justified
individually as one of: *literal reuse*, *family-resemblant reuse* (same functional role,
distinct identity), or *tonal/referential reuse only* (inspiration, no direct asset
sharing). Blanket statements like "assets and tone are reused" should be treated as a
signal to ask which specific items fall into which category — particularly for
narratively-loaded objects tied to prior installments' specific lore.

**6. Explicit "Non-Goals" and "Open Questions (Gating)" sections, always.**
Every Deliberation/Experimentation-tier document should carry both, separate from any
general "Deferred Decisions" list, so a reader can immediately see what's ruled out and
what's still load-bearing without reading the whole document to reconstruct it.

**7. Thin-slice scope stated before broader content scope.**
Before stating target counts for content (endings, vocabulary size, interactable count,
etc.), the agent should define the minimum testable slice that validates the riskiest
unproven assumption underlying those counts. Broader figures should be framed as
placeholders pending that slice's outcome, not asserted alongside it.

**8. Meta-rule: confidence of prose should track confidence of the underlying design.**
The agent's ability to produce a complete, fluent, decisive-sounding document should not be
treated as evidence that the design itself has reached that level of decidedness. At
Deliberation/Experimentation tier, a document that reads as *tentative and well-organized
around open questions* is doing its job better than one that reads as *confident and
closed* — even if the latter is more satisfying to produce or read. This is the core
instinct to correct for; the more mechanical rules above are downstream of it.

---

## Suggested placement

Rules 1–3 and 8 are general-purpose and belong in `agent-context.md` itself (the
manifesto/tiering guide), since they apply across all projects, not just Runes or
the_pattern. Rules 4–7 are more specific to how design documents get structured and
probably belong in the requirements spec's Deliberation/Experimentation mode definition,
alongside the existing escalation rules and tier-to-agent-response mapping.
