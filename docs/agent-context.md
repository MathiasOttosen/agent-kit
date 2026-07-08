# Agent Context: Design Philosophy and AI-Usage Stance

This is the canonical reference document required by Section 3 of the
Agent Coworking Requirements spec. Every tool's native persistent-instruction
mechanism (Claude Code's CLAUDE.md, Codex's AGENTS.md, OpenCode's agent config)
should point to this file rather than duplicate its contents. If a tool's
format can't literally import it, the native config should be a thin pointer
to this file plus only whatever tool-specific mechanics have no other home.

This document is deliberately portable — it is not specific to any one
project. It covers design philosophy (Part 1) and AI-usage tiers and
disclosure stance (Part 2), both of which should carry unchanged into future
projects. What it does not yet contain is project-specific architecture
documentation (the third component Section 3 calls for) — that should be
appended as a separate, per-project section or linked file, since folding
project-specific detail into this base document would break its portability.
For The Pattern specifically, that gap is currently unfilled.

---

# Part 1: Design Philosophy

## Core Principle

The player should progress by improving their model of the world, not by grinding stats, collecting points, or following quest markers.

Understanding is the progression system.

But understanding does not unlock *more world*. It unlocks *more ways of moving through the world that already exists*. This is the distinction that makes the whole philosophy work, and it's worth stating precisely: there is one authored truth underneath everything, one real set of rules governing how the world behaves. What varies is not the truth but the player's *traversal* of it — which paths are visible to them, which interactions are available, whether their route through the system is fast, thorough, or focused on one kind of content over another. Two players who understand the world differently well don't discover different truths. They discover different competent paths through the same truth.

This is closer to how a Path of Exile player's growing knowledge doesn't just push them further along a line — it multiplies the number of viable configurations available to them at any given point. That's the model. Not "learn more, see more content." Learn more, gain more *ways to engage with the content you already have access to.*

---

## The Fantasy

Most games fulfil fantasies like: becoming powerful, becoming rich, becoming skilled, saving the world, optimizing a system.

The fantasy I keep returning to is different: **entering a foreign system of thought and gradually learning how to meaningfully participate within it.**

Not solving it. Not conquering it. Participating.

---

## Understanding Enables Participation

The reward for understanding isn't information. The reward is new possibility.

Instead of:
> Find Blue Key → Open Blue Door.

More like:
> Realize this culture considers interrupting rude → Conversations unfold differently.

Or:
> Learn that merchants value reputation over money → Entire economic interactions change.

**The generative version of this principle**, the one that tells me what to build rather than only what to avoid: *every mechanic should be expressible as a tunable parameter that changes traversal, not just a gate that opens or closes.* A gate is binary — understood or not, open or closed. A dial is continuous — understood-better yields a genuinely different path, not just a bigger one. When I'm deciding what to build next, the question isn't "does this reward curiosity" in the abstract. It's: **is this a gate or a dial?** Gates are sometimes necessary. But a world made only of gates runs out of things to teach the moment they're all open. A world with dials keeps generating new configurations long after the first insights land.

---

## Curiosity as the Core Loop

Instead of:
> Observe → Reward

I want:
> Observe → Form hypothesis → Test hypothesis → Revise understanding → Unlock richer interaction → Encounter deeper mystery

The player is acting as a scientist or anthropologist. Not memorizing facts, but learning a *grammar* — the same way I've learned the grammar of Agile, of Bali friendships, of team dynamics, of the people closest to me. Not the vocabulary. The underlying rules that generate the vocabulary.

---

## Never Explain in Advance — Always Account for Consequence

This principle has a sharper and more precise form than I originally had it, learned directly from building The Pattern:

**Never explain a rule before the player has had the chance to infer it.** No NPC says "our people believe X." The player notices behavior, ritual, trade, language, emotional reaction, and eventually arrives at "wait — I think I understand these people." That realization has to belong to the player.

But this is *not* the same as staying silent after the player acts. **A failure condition or a poor outcome is not enough on its own.** If a player tests a hypothesis and gets it wrong, the world must make legible *what went wrong and why* — not by explaining the rule preemptively, but by presenting the consequence clearly enough that the player can actually revise their model. Silence after a wrong action doesn't teach anything; it just looks like a bug. The ban on explaining applies to rules stated in advance. It does not apply to consequences accounted for after the fact. Confusing these two breaks the entire loop, because hypothesis-testing requires a clear read on what happened when you test wrong, not an ambiguous non-response that could mean "you were wrong," "that wasn't implemented," or "the game is broken."

---

## Internal Consistency Over Content

Rather than creating lots of content: create a world whose behavior follows coherent principles, and let the player infer those principles.

This is closer to simulation than storytelling.

**Unknown ≠ random.** The world should appear mysterious but never arbitrary. Every event has an explanation. The player simply doesn't know it yet.

---

## Reject Artificial Motivation

I've noticed myself adding goals, paths, points, and progression bars simply because games normally have them. Those mechanics don't just fail to help — they actively compete with and dilute the real reward loop, which is curiosity itself.

If a design decision is there because "games have this," and not because it serves the traversal-through-understanding loop, it doesn't belong.

---

## Ethical Design

The game shouldn't manipulate players toward a predetermined conclusion. It should present a coherent system and let different players discover different *paths* through it — not different truths, but different competent readings of one real truth, arrived at through their own inference rather than being told.

---

## Minimal Presentation

Art: simple, readable, abstract if necessary.
Sound: functional, atmospheric, not asset-heavy.

Complexity should emerge from interaction, not from visual density.

---

## Design Metric

Not "was the game fun," but closer to: **did the player's mental model become richer? Did they become curious enough to ask a better question than they had ten minutes ago?**

---

## What This Part of the Document Actually Is

This is not a specification for a game. It's a description of what motivates and demotivates me as a developer. Its job is not to generate every design decision — some decisions will need their own reasoning, their own tradeoffs, their own craft. Its job is to be a filter I can run a decision through when I've lost the thread, especially on a long solo project where it's easy to drift toward what "games normally do" instead of what I actually think is worth making.

The test, when in doubt: **does this give the player a new way to act, or just a new fact to know?**

If it's a new fact — cut it or find the mechanism that turns it into a new way to act.

If it's a gate — ask whether it could be a dial instead.

If it's there because games normally have it — it probably doesn't belong.

This mirrors how I try to engage with everything, not just games: observe, build a hypothesis, test it, revise the model, participate more effectively, find the next layer underneath. The game isn't only about understanding a foreign system. It's an attempt to let someone else experience the mode of inquiry that already shapes how I try to live. That's why this idea survives every detour I take into more conventional designs. A conventional design has to be argued for. This one doesn't — it's just what happens when I stop overriding my own instinct.

---

# Part 2: AI-Usage Tiers and Disclosure Stance

This governs how AI tools may be used across content and code, and when that
use must be disclosed publicly. The Agent Coworking Requirements document
builds agent behavior (when to pause, when to flag, when to proceed) on top of
this table — this document is the source of truth for what the tiers *are*;
the requirements document is the source of truth for how an agent *behaves*
given them. If the two ever appear to disagree, this document is authoritative,
and the disagreement itself should be treated as a drift event worth flagging
and correcting.

## The tiers

| Tier | Domain | Disclosure | Notes |
|---|---|---|---|
| 0 | Infrastructure — code, build pipelines, tests, CI, docs | None expected | Invisible to players. Use freely. |
| 1 | Design/systems reasoning — mechanics, architecture, world logic discussed with an agent | None expected | Authorship of decisions stays mine regardless of tool used to think them through. |
| 2 | Sound — ambient, SFX, adaptive layers | **Required** | Internal gradient: generic ambient/SFX has real slack; signature/thematic music sits at the high end of this tier personally, close to Tier 3 treatment — should be human-made or heavily human-directed if it's going to define the game's identity. |
| 3 | Final visual art — key art, character art, pixel art | **Required**; in practice, avoid entirely for shipped output | Highest reputational risk and lowest reversibility once suspected, regardless of accuracy of the suspicion. AI-assisted exploration only, never as final asset. |
| 4 | Narrative/worldbuilding text — anything that constitutes authored world-truth | **Required**; treat as a design-integrity issue first, reputational issue second | Directly in tension with the design philosophy's requirement of one coherent authored truth (Part 1). AI-generated narrative content risks introducing exactly the interpretive noise the design depends on not having. |

## Two hard rules

- **Disclosure applies at Tier 2 and above.** Not blanket disclosure of every
  tool used — disclosure scoped to what a player would recognize as touching
  craft or authorship.
- **Private/prototype status does not reduce the tier or waive tracking.** It
  changes the *timeline* of the obligation (replace before production, rather
  than never ship), not whether the obligation exists. Debt-tracking mechanics
  for this are specified in the Agent Coworking Requirements document.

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
   ability to build a correct mental model of it (per Part 1's "unknown ≠
   random" principle)?

If either answer trends toward "craft" or "yes, risks coherence," treat it at
Tier 3/4 caution even if it isn't literally art or narrative text.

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
