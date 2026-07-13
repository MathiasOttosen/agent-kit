# Design Context Preset — The Pattern

This preset carries The Pattern's actual design philosophy and AI-usage
policy, extracted verbatim from this kit's own history — the content that
lived in `agent-context.md` Part 1 and Part 2 before the kit/policy
decoupling (commit `82bf8dd`; see
`docs/superpowers/specs/2026-07-13-kit-policy-decoupling-and-asset-gate.md`).
Runes of the Claimants shares this same philosophy.

**How to use this preset:** at project inception (see
`docs/agent/inception-checklist.md`), copy this file's section content over
`docs/agent/design-context.md`'s placeholders. This is a copy, not a link —
diverge freely afterward; nothing here stays synced to this file or to
The Pattern's own project once copied. Copying the Design Philosophy
verbatim is expected — it's prose, not a decision. The AI-Usage Response
Mapping and Disclosure Stance sections below are not: per the checklist's
steps 2 and 3, restate them deliberately for the new project even if they
end up identical, rather than treating the copy itself as the decision.

---

## Design Philosophy


### Core Principle

The player should progress by improving their model of the world, not by grinding stats, collecting points, or following quest markers.

Understanding is the progression system.

But understanding does not unlock *more world*. It unlocks *more ways of moving through the world that already exists*. This is the distinction that makes the whole philosophy work, and it's worth stating precisely: there is one authored truth underneath everything, one real set of rules governing how the world behaves. What varies is not the truth but the player's *traversal* of it — which paths are visible to them, which interactions are available, whether their route through the system is fast, thorough, or focused on one kind of content over another. Two players who understand the world differently well don't discover different truths. They discover different competent paths through the same truth.

This is closer to how a Path of Exile player's growing knowledge doesn't just push them further along a line — it multiplies the number of viable configurations available to them at any given point. That's the model. Not "learn more, see more content." Learn more, gain more *ways to engage with the content you already have access to.*

---

### The Fantasy

Most games fulfil fantasies like: becoming powerful, becoming rich, becoming skilled, saving the world, optimizing a system.

The fantasy I keep returning to is different: **entering a foreign system of thought and gradually learning how to meaningfully participate within it.**

Not solving it. Not conquering it. Participating.

---

### Understanding Enables Participation

The reward for understanding isn't information. The reward is new possibility.

Instead of:
> Find Blue Key → Open Blue Door.

More like:
> Realize this culture considers interrupting rude → Conversations unfold differently.

Or:
> Learn that merchants value reputation over money → Entire economic interactions change.

**The generative version of this principle**, the one that tells me what to build rather than only what to avoid: *every mechanic should be expressible as a tunable parameter that changes traversal, not just a gate that opens or closes.* A gate is binary — understood or not, open or closed. A dial is continuous — understood-better yields a genuinely different path, not just a bigger one. When I'm deciding what to build next, the question isn't "does this reward curiosity" in the abstract. It's: **is this a gate or a dial?** Gates are sometimes necessary. But a world made only of gates runs out of things to teach the moment they're all open. A world with dials keeps generating new configurations long after the first insights land.

---

### Curiosity as the Core Loop

Instead of:
> Observe → Reward

I want:
> Observe → Form hypothesis → Test hypothesis → Revise understanding → Unlock richer interaction → Encounter deeper mystery

The player is acting as a scientist or anthropologist. Not memorizing facts, but learning a *grammar* — the same way I've learned the grammar of Agile, of Bali friendships, of team dynamics, of the people closest to me. Not the vocabulary. The underlying rules that generate the vocabulary.

---

### Never Explain in Advance — Always Account for Consequence

This principle has a sharper and more precise form than I originally had it, learned directly from building The Pattern:

**Never explain a rule before the player has had the chance to infer it.** No NPC says "our people believe X." The player notices behavior, ritual, trade, language, emotional reaction, and eventually arrives at "wait — I think I understand these people." That realization has to belong to the player.

But this is *not* the same as staying silent after the player acts. **A failure condition or a poor outcome is not enough on its own.** If a player tests a hypothesis and gets it wrong, the world must make legible *what went wrong and why* — not by explaining the rule preemptively, but by presenting the consequence clearly enough that the player can actually revise their model. Silence after a wrong action doesn't teach anything; it just looks like a bug. The ban on explaining applies to rules stated in advance. It does not apply to consequences accounted for after the fact. Confusing these two breaks the entire loop, because hypothesis-testing requires a clear read on what happened when you test wrong, not an ambiguous non-response that could mean "you were wrong," "that wasn't implemented," or "the game is broken."

---

### Internal Consistency Over Content

Rather than creating lots of content: create a world whose behavior follows coherent principles, and let the player infer those principles.

This is closer to simulation than storytelling.

**Unknown ≠ random.** The world should appear mysterious but never arbitrary. Every event has an explanation. The player simply doesn't know it yet.

---

### Reject Artificial Motivation

I've noticed myself adding goals, paths, points, and progression bars simply because games normally have them. Those mechanics don't just fail to help — they actively compete with and dilute the real reward loop, which is curiosity itself.

If a design decision is there because "games have this," and not because it serves the traversal-through-understanding loop, it doesn't belong.

---

### Ethical Design

The game shouldn't manipulate players toward a predetermined conclusion. It should present a coherent system and let different players discover different *paths* through it — not different truths, but different competent readings of one real truth, arrived at through their own inference rather than being told.

---

### Minimal Presentation

Art: simple, readable, abstract if necessary.
Sound: functional, atmospheric, not asset-heavy.

Complexity should emerge from interaction, not from visual density.

---

### Design Metric

Not "was the game fun," but closer to: **did the player's mental model become richer? Did they become curious enough to ask a better question than they had ten minutes ago?**

---

### What This Part of the Document Actually Is

This is not a specification for a game. It's a description of what motivates and demotivates me as a developer. Its job is not to generate every design decision — some decisions will need their own reasoning, their own tradeoffs, their own craft. Its job is to be a filter I can run a decision through when I've lost the thread, especially on a long solo project where it's easy to drift toward what "games normally do" instead of what I actually think is worth making.

The test, when in doubt: **does this give the player a new way to act, or just a new fact to know?**

If it's a new fact — cut it or find the mechanism that turns it into a new way to act.

If it's a gate — ask whether it could be a dial instead.

If it's there because games normally have it — it probably doesn't belong.

This mirrors how I try to engage with everything, not just games: observe, build a hypothesis, test it, revise the model, participate more effectively, find the next layer underneath. The game isn't only about understanding a foreign system. It's an attempt to let someone else experience the mode of inquiry that already shapes how I try to live. That's why this idea survives every detour I take into more conventional designs. A conventional design has to be argued for. This one doesn't — it's just what happens when I stop overriding my own instinct.


## AI-Usage Response Mapping

Translated from the pre-decoupling Part 2 tier table and hard rules into
the kit's current response vocabulary (no flagging required / flag-and-
proceed / pause-and-present-tradeoff / avoid entirely) without changing
what any of it means:

| Tier | Response |
|---|---|
| 0 — Infrastructure | No flagging required. |
| 1 — Design/systems reasoning | No flagging required — authorship of decisions stays mine regardless of tool used to think them through. |
| 2 — Sound, general (ambient, SFX) | Flag-and-proceed. |
| 2 — Sound, signature/thematic (defines the game's identity) | Pause-and-present-tradeoff — treated close to Tier 3; should be human-made or heavily human-directed. |
| 3 — Final visual art | Avoid entirely for shipped output. AI-assisted exploration is permitted only in Experimentation mode, never as a final or shipped asset. |
| 4 — Narrative/worldbuilding text | Avoid entirely — directly in tension with this project's one-authored-truth principle (see Design Philosophy, "Internal Consistency Over Content"); AI-generated narrative risks introducing exactly the interpretive noise the design depends on not having. |

## Disclosure Stance

Disclosure applies at Tier 2 and above, scoped to what a player would
recognize as touching craft or authorship — not blanket disclosure of every
tool used anywhere in production. Private/prototype status does not waive
the tracking obligation; it changes the timeline (disclosed before shipping,
not never).

## Fidelity Band

<PROJECT-SPECIFIC: the project's declared envelope for generated-asset
quality — resolution range, palette, animation frame counts, audio
production ceiling. Consumed by the asset gate's observational verification
class if this project adopts it; leave as placeholder text if it hasn't yet.
Not part of this preset — The Pattern's pre-decoupling policy predates the
asset gate and has no equivalent content to carry forward here.>

## Identity-Defining Assets

<PROJECT-SPECIFIC: assets classified as identity-defining — recurs across the
whole game, appears on the marketing surface, is among the player's first
contact, or is part of how a player would describe what the game is — and
whatever stricter bar this project applies to them. May start empty. Not
part of this preset for the same reason as Fidelity Band above.>

## Tunable Constants

<PROJECT-SPECIFIC: the project's single tuning surface for feel-governing
numerics — where it lives (e.g. an exported Godot `Resource` plus a debug
overlay; see `project-architecture.md` for the concrete wiring) and the rule
for when a literal graduates onto it: expose a constant here once a human has
actually wanted to change it, or once it gates a stated feel hypothesis. The
agent does not iterate on feel values that live on this surface — it exposes
them and hands over the dial. May start empty. Not part of this preset for
the same reason as Fidelity Band above.>
