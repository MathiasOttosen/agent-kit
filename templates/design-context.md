# Design Context — <PROJECT NAME>

This is the project-layer counterpart to the kit's `agent-context.md`. Where
the kit stays deliberately design-agnostic, this file carries everything
`agent-context.md`'s Part 1 used to assert as universal: this project's (or
project series') design philosophy, and how strictly it treats AI-generated
content. Filled during the project's inception flow — see
`docs/agent/inception-checklist.md` (walked through in the first
Deliberation session) and this kit's `templates/design-contexts/` preset
library for copyable starting points — and never overwritten by
`kit-sync.sh` once it exists.

## Design Philosophy

<PROJECT-SPECIFIC: the project's design manifesto — core principle, design
metric, whatever a Deliberation session needs to run a decision through. If
this project shares a philosophy with a series, state that here and point at
the shared document rather than duplicating it. If seeded from a known
preset (e.g. The Pattern's), the preset is copied, not linked — diverge
freely rather than treating it as tied to the source project.>

## AI-Usage Response Mapping

<PROJECT-SPECIFIC: for each Tier in `agent-context.md` Part 2, state this
project's response — no flagging required, flag-and-proceed, pause-and-
present-tradeoff, or avoid entirely. Until this section is filled, the kit's
safe default applies: pause-and-present-tradeoff for Tier 2 and above
(`agent-operations.md` §3).>

## Disclosure Stance

<PROJECT-SPECIFIC: what actually gets disclosed at ship, to whom, and when.
Provenance is tracked as a recorded fact by the kit regardless of this
stance — this section governs what happens with that record, not whether
it's kept.>

## Fidelity Band

<PROJECT-SPECIFIC: the declared envelope for generated-asset quality —
resolution range, palette, animation frame counts, audio production
ceiling. Consumed by the asset gate's observational verification class if
this project adopts it; leave as placeholder text if it hasn't yet.>

## Identity-Defining Assets

<PROJECT-SPECIFIC: assets classified as identity-defining — recurs across the
whole game, appears on the marketing surface, is among the player's first
contact, or is part of how a player would describe what the game is — and
whatever stricter bar this project applies to them. May start empty.>

## Tunable Constants

<PROJECT-SPECIFIC: the project's single tuning surface for feel-governing
numerics — where it lives (e.g. an exported Godot `Resource` plus a debug
overlay; see `project-architecture.md` for the concrete wiring) and the rule
for when a literal graduates onto it: expose a constant here once a human has
actually wanted to change it, or once it gates a stated feel hypothesis. The
agent does not iterate on feel values that live on this surface — it exposes
them and hands over the dial. May start empty.>
