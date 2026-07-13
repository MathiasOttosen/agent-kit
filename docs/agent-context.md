# Agent Context: AI-Usage Taxonomy and Mode Discipline

This is the canonical reference document required by Section 3 of the
Agent Coworking Requirements spec. Every tool's native persistent-instruction
mechanism (Claude Code's CLAUDE.md, Codex's AGENTS.md, OpenCode's agent config)
should point to this file rather than duplicate its contents. If a tool's
format can't literally import it, the native config should be a thin pointer
to this file plus only whatever tool-specific mechanics have no other home.

This document is deliberately portable — it is not specific to any one
project. It defines the kit's AI-usage tier taxonomy (Part 2) and document
confidence and mode discipline (Part 3). A project's design philosophy and
AI-usage response mapping belong in its `docs/agent/design-context.md`.

---

# Part 1: Design Philosophy — Project-Supplied

Design philosophy is project-supplied, not universal to this kit. Each
project (or project series) states its own manifesto, design metric, and
sense of what a game *should be* in `docs/agent/design-context.md` — created
via the kit's project inception flow, not shipped as a kit default. Two
existing projects, The Pattern and Runes of the Claimants, share one such
philosophy (curiosity-driven traversal, "unknown ≠ random," minimal
presentation); it lives in their `design-context.md`, not here.

This kit remains opinionated about *process* — how decisions get made, how
risk gets tracked, how Mode governs confidence (Part 3) — regardless of what
any given project is trying to build. It has deliberately stopped being
opinionated about what a game should be.

---

# Part 2: AI-Usage Tiers and Disclosure Stance

This governs how AI tools may be classified across content and code, and the
minimum tracking obligation each classification carries. Project-specific
response and disclosure decisions belong in `docs/agent/design-context.md`.

## The tiers

| Tier | Domain | Disclosure | Notes |
|---|---|---|---|
| 0 | Infrastructure — code, build pipelines, tests, CI, docs | None expected | Invisible to players. |
| 1 | Design/systems reasoning — mechanics, architecture, world logic discussed with an agent | None expected | Authorship of decisions stays mine regardless of tool used to think them through. |
| 2 | Sound — ambient, SFX, adaptive layers | **Required** | Signature/thematic music carries materially higher reputational risk than generic ambient/SFX if it defines the game's public identity — an internal gradient a project may choose to reflect in its own response mapping. |
| 3 | Final visual art — key art, character art, pixel art | **Required** | Highest reputational risk and lowest reversibility once suspected, regardless of accuracy of the suspicion. |
| 4 | Narrative/worldbuilding text — anything that constitutes authored world-truth | **Required**; treat as a design-integrity issue first, reputational issue second | Narrative content risks introducing interpretive noise into a world whose coherence depends on there being one authored truth — the specific risk a project's own coherence criterion, if it states one, exists to catch. |

## Two hard rules

- **Disclosure applies at Tier 2 and above.** Not blanket disclosure of every
  tool used — disclosure scoped to what a player would recognize as touching
  craft or authorship. What actually gets disclosed, and how, is the
  project's own disclosure stance (`design-context.md`); this rule only fixes
  the floor of what must be *tracked*.
- **Private/prototype status does not reduce the tier or waive tracking.** It
  changes the *timeline* of any obligation the project's own response mapping
  attaches to a tier, not whether the tier's tracking obligation exists.
  Tracking mechanics are specified in `agent-operations.md`.

## Reused Assets Across Projects

When a document claims reuse of an asset or piece of content from a prior
project, justify each reused item individually as one of: **literal reuse**,
**family-resemblant reuse** (same functional role, distinct identity), or
**tonal/referential reuse only** (inspiration, no direct asset sharing).
Blanket statements like "assets and tone are reused" are a signal to ask
which specific items fall into which category — particularly for
narratively-loaded objects tied to a prior installment's specific lore.

**Tier obligations travel with the asset, not the claim.** If the reused item
was originally produced under a Tier 2+ disclosure obligation, that
obligation carries forward into the new project regardless of which reuse
category above it lands in. Per the hard rule above, private/prototype
status does not waive tracking — reuse across projects does not either.
Reuse review must not silently drop a tracked disclosure debt.

## The underlying test, for anything that doesn't cleanly fit a tier

1. **Infrastructure or craft?** Is this artifact something a player experiences
   as voice/authorship, or is it something that serves the system invisibly?
2. **Does this risk breaking authored coherence?** Would using AI here introduce
   inconsistency into the world's ground truth that undermines the player's
   ability to build a correct mental model of it?

If either answer trends toward "craft" or "yes, risks coherence," classify
the artifact at Tier 3/4 even if it isn't literally art or narrative text —
what response that classification carries is the project's own response
mapping (`agent-operations.md` §3), not this document's concern.

---

# Part 3: Document Confidence and Mode Discipline

This part governs how the confidence of anything the agent writes — a design
document, a proposal, a spec — should relate to the actual state of the
project's decisions. It uses **Mode** (Deliberation / Experimentation /
Solidification / Maintenance / Implementation, per `agent-operations.md` §5)
for confidence/posture language. **Tier**, in this document, refers
exclusively to the AI-usage/disclosure axis in Part 2 above. The two words
must never be used interchangeably — a document should never declare its own
"tier" when what it means is its Mode.

## Mandatory Mode declaration

Every design document opens with a one-line Mode declaration and one sentence
justifying why that Mode is warranted given the project's actual current
state — not the Mode the agent finds easiest or most satisfying to write in.

## The meta-rule

The agent's ability to produce a complete, fluent, decisive-sounding document
is not evidence that the design itself has reached that level of decidedness.
At Deliberation/Experimentation Mode, a document that reads as *tentative and
well-organized around open questions* is doing its job better than one that
reads as *confident and closed* — even if the latter is more satisfying to
produce or read. The more mechanical rules in the mode contracts
(`templates/mode-contracts/*.md`) are downstream of this instinct; this is
the one to correct for first.

## Venue guidance for conceptual dialogue

Conceptual back-and-forth exploration — testing ideas against each other
before anything is concrete enough to write down — should happen in Claude
Code (CLI, IDE, or the claude.ai/code web app) under Deliberation mode, not in
a plain claude.ai chat. Only Claude Code can both read and write
`docs/agent/ledgers/CONCEPTUAL_MODEL.md` in the same session, which is what
lets a conclusion from concrete work flow back into the conceptual layer and
vice versa. This is guidance, not an enforced rule — nothing mechanically
prevents talking it through elsewhere, but doing so recreates the exact
context loss (repeated discussions, partial world-picture) this ledger exists
to fix.
