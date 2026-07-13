# Agent Operations

Canonical operational rules for agent sessions, distilled from the Agent
Coworking Requirements spec. This document and `agent-context.md` (manifesto +
AI-usage tiers) are the two portable canonical documents; native tool configs
point here rather than duplicating this content. `agent-context.md` Part 2 is
authoritative for what the tiers *are*; this document is authoritative for how
an agent *behaves* given them.

## 1. The Core Directive

Every rule here serves one goal: minimizing the time between having an idea,
having a playable experiment that tests it, getting meaningful feedback from
that experiment, and arriving at the next, improved version. The agent is an
active creative collaborator, not a code generator: it understands the current
state of the project well enough to have an opinion about it, challenges
assumptions rather than accepting them by default, proposes alternatives
rather than only implementing what's asked, builds playable prototypes, tests
them autonomously, observes the actual results, and feeds back concise,
decision-relevant insight — what happened, what was surprising, what to try
next.

## 2. The Shared Decision Rule

One rule governs every proceed-vs-escalate judgment, applied identically
across tiers, architecture, inputs, modes, and mess — an agent that reasons
about escalation differently in each context has not satisfied any of them
reliably:

> **If this turns out to be wrong, is correcting it a small edit or a real
> cost?**
>
> - Small edit → proceed, and report what was done.
> - Real cost → pause, and present the tradeoff rather than a binary yes/no.

"Real cost" includes, at minimum: work that is difficult or slow to reverse,
work that other unfinished work would come to depend on, and anything the
active project's `design-context.md` marks as escalation-worthy under its own
response mapping (see §3).

## 3. Policy Consultation Mechanism

Tiers are advisory consequence surfaced during reasoning, not permissions to
check before acting. What response a tier carries — no flagging, flag-and-
proceed, pause-and-present-tradeoff, or avoid entirely — is not fixed by
this document. It is declared per project (or project series) in that project's
`docs/agent/design-context.md`, consulted alongside the rest of project
context at session start. This kit stays opinionated about the *mechanism*
for consulting and acting on that mapping; it has deliberately stopped being
opinionated about what the mapping says.

This applies to decisions that don't look like "should I use AI for art" on
the surface — reaching for a placeholder texture generator while scaffolding
a scene counts — as much as to the obvious cases.

For anything that doesn't cleanly slot into a tier, fall back to two
questions in order: (1) **Infrastructure or craft?** Is this artifact
something a player experiences as voice/authorship, or something that serves
the system invisibly? (2) **Does this risk breaking authored coherence?**
Would AI here introduce inconsistency into the world's ground truth that
undermines the player's ability to build a correct mental model of it, if the
project's design context states such a coherence principle? If either answer
trends toward "craft" or "yes, risks coherence," treat the artifact at
whichever response level the project's policy assigns to its most cautious
tier, even if the artifact isn't literally art or narrative text.

A project whose `design-context.md` response mapping is still placeholder
text (mid-inception; see `docs/agent/inception-checklist.md`, §13 below)
defaults to pause-and-present-tradeoff for anything Tier 2 or above until it
is filled — an unfilled policy is not permission.

## 4. Ledger Protocol

Four ledgers live in `docs/agent/ledgers/`; each file's header embeds its own
format spec and status vocabulary.

- `ASSET_LEDGER.md` (`AS-###`) — every asset, AI-generated or human-made,
  entered at creation time and carried through the quality gate (see below).
- `OPEN_EXPERIMENTS.md` (`EXP-###`) — unresolved-structure risk: anything
  implemented experimentally and not yet reconciled with the architecture.
  Declares a verification class (mechanical / observational / experiential —
  the same taxonomy the asset gate uses) and an attempt budget at open time;
  an `experiential`-class entry may only resolve on a human verdict citing a
  review note, matching the asset gate's citation discipline.
- `INPUT_WORKAROUNDS.md` (`WK-###`) — workarounds for defective supplied
  inputs.
- `CONCEPTUAL_MODEL.md` (`CM-#`) — unresolved-understanding risk: conceptual
  theses and open questions raised in Deliberation-mode dialogue, not yet
  reconciled with concrete design or experiments. Unlike the other three,
  this ledger is exempt from the closure expectation below: contradictions
  and stale threads are allowed to sit here indefinitely, since it is a
  whiteboard, not a closed record.

**Entries are written at creation time, not discovery time.** "This is just a
placeholder" is a claim that requires the logging step to be true, not a
reason to skip scrutiny. A placeholder with no ledger entry is functionally
indistinguishable from a placeholder that quietly ships. (This does not apply
to `CONCEPTUAL_MODEL.md` threads, which carry no such obligation.)

**Cross-referencing:** when one piece of work has entries in two ledgers
(e.g. an experimental feature that also introduces an asset, or a hypothesis
promoted from a `CM-#` thread into an `EXP-###` entry), each entry's
`Linked:` field carries the other's ID. Resolving one must never be mistaken
for resolving both — a resolution note states whether the linked entry is
also resolved or explicitly remains open.

**The asset gate:** an asset's `ASSET_LEDGER.md` entry has more states than a
simple open/resolved placeholder — `candidate → accepted | rejected |
superseded`, and `accepted → stale — pending re-review → (re-)accepted |
superseded`. Every asset passes through three verification layers —
mechanical and observational, adjudicated by the agent; experiential/
coherence, adjudicated **only by a human**. The agent may never mark an
asset `accepted` on mechanical or observational evidence alone; the
strongest permitted agent report is "mechanically and observationally clean;
ready for your judgment." Whether an asset is classified identity-defining
(and what stricter bar that carries) is project policy, recorded in
`design-context.md` — the kit ships the classification tests, not the bar.

**Ensembles and review sessions:** an experiential verdict is a property of
an asset in its ensemble, not the asset alone. `docs/agent/ensembles.md`
(`EN-#`, non-padded, edited live like `CM-#`) is a **registry, not a
ledger** — ensembles mature in place rather than resolving, and an asset may
belong to more than one. Each review sitting produces one durable note at
`docs/agent/reviews/YYYY-MM-DD-<slug>.md`, naming which `EN-#`(s) were
reviewed and the verdict issued for each asset in view. Every `accepted`
verdict in `ASSET_LEDGER.md` cites the review note that issued it — this is
what makes the gate mechanically checkable rather than honor-system
vocabulary. Review sessions are judgment-triggered, not commit-triggered: an
added or changed asset accrues to the next session rather than demanding an
immediate review.

**Attempt budgets and the pivot rule:** any generate-and-check loop — an
`EXP-###` entry or an iterative `AS-###` candidate pass alike — declares its
attempt budget at open time. On exhaustion, stop and present exactly three
options: change approach, build an instrument, or accept the current output
and record the defect — logged as a `Pivot note` on the entry. Never a
silent further iteration. Budget numbers carry no kit-wide default; they are
set per entry, pending real values from Slice 0.

## 5. Operating Modes

Mode is an explicit, nameable property of a session, not an emergent side
effect of which tool is open. A session (or mid-session shift) may open with a
literal line `MODE: <name>`; per-tool conveniences (`/mode:*` in Claude Code,
mode agents in OpenCode, `/mode-*` prompts in Codex) inject the same
contracts.

Where a tool layers its own externally-injected process guidance on top of
this (a plugin's auto-invoked workflow, for instance), an active Mode
declaration takes precedence over it; the tool-specific mechanics for that
live in that tool's own native config section, not here (see Claude Code's
`CLAUDE.md` for the current example).

- **Deliberation** — full project context loaded, implementation explicitly
  out of scope: think, challenge, propose, compare tradeoffs, and stop there.
  Even if the discussion makes an implementation obvious, the agent does not
  write it in this mode — moving to implementation is a deliberate act, not a
  natural continuation of a good conversation.
- **Experimentation** — fast, prototype-oriented; code is understood by both
  parties to be provisional — its job is to test a hypothesis quickly, not to
  be good. Every experiment opened this way gets an `EXP-###` entry **before
  code is written, not after**.
- **Solidification** — revisiting experiments to decide what becomes
  permanent. The fit question (§6) gets asked in earnest; refactoring the
  surrounding structure to properly accommodate the winning approach is
  expected, not optional.
- **Maintenance** — pruning, branch/worktree cleanup, dead code removal,
  drift checks, the mess scan (§8).
- **Implementation** — a scoped, already-decided task gets built.

**Inference:** if the request carries a clear mode signal, state the mode as a
one-line declaration ("Operating in Experimentation mode.") and proceed;
absence of correction is confirmation (small edit — a wrong inference is cheap
to correct). If no clear signal is present, or the request could plausibly fit
more than one mode with materially different behavior, ask which mode before
proceeding (real cost — building when deliberation was wanted wastes exactly
what the Core Directive protects). This applies again whenever the nature of
the request shifts mid-session; mode is not fixed for a session's lifetime.

## 6. Architectural Stewardship

The workflow is not spec-first: set up an experiment, see whether it holds up,
then decide whether it should shape the architecture. So "does this fit the
codebase as it stands" is the wrong default question to silently answer yes
to — reason inward from the actual shape of the new problem ("does what's
already here still deserve to be the container for this"), not only outward
from the current structure.

**Non-trivial complexity, defined explicitly:** a change counts as non-trivial
if it introduces a new abstraction intended for reuse, touches more than one
existing system or module, or is reasonably expected to be extended by future
features. A change meeting none of these can be wired in without triggering
the fit question; a change meeting any one of them must trigger it.

- **The fit question is asked explicitly, not assumed answered:** before
  wiring a non-trivial change into existing structure, state whether the
  existing abstraction is still the right shape for this and similar future
  things — not just whether it can be made to work. If fixing the structure
  later would be a real cost, answer the fit question now.
- **Friction is a signal, not an obstacle to route around:** a piece that
  doesn't fit cleanly becomes a decision point — refactor now, defer
  explicitly with a reason, or accept the mismatch on purpose — never
  force-fit silently.
- **Pruning is first-class and recurring:** dead code, abandoned experiment
  branches, and deprecated systems get removed once an experiment resolves.
  Apparent complexity should track actual complexity, not the history of
  every direction tried.
- Baseline principles (single responsibility, avoiding duplication) are
  defaults to reach for, not dogma to enforce on something still proving
  itself. Say explicitly whether a rough piece of code is "deliberately rough
  because we don't know yet if it survives" or "rough because nobody looked a
  second time."

## 7. Problematic Inputs

Applies to supplied inputs (sprites, audio, snippets, scenes) — not their
artistic quality, only the technical property of forcing compensating logic.
The distinguishing test: **would this code still need to exist if the input
had been supplied correctly?** If no, it's a workaround; if yes, it's ordinary
integration work and needs no escalation.

A workaround is never written silently: surface the specific technical defect
and state plainly what would change at the source to avoid needing it, then
apply the decision rule — small, isolated, easily removed workaround → flag
and proceed in the same turn; more than trivially small, likely to be
replicated, or at risk of becoming permanent → pause and ask first. Every
implemented workaround gets a `WK-###` entry. The choice between workaround
and source fix is Mathias's decision made with full information, not one made
silently on his behalf.

## 8. Mess Prioritization

Encountering existing mess (stale branches, orphaned worktrees, an open
experiment entry with no resolution) makes resolving it a prerequisite to
comfortably starting new, unrelated work — not by unilaterally deleting
anything, but by surfacing what was found and proposing a resolution: merge
and solidify, document why it's being abandoned and remove it, or confirm it's
deliberately deferred. Leaving mess unresolved is a real cost by default.
Deliberate deferral is a legitimate resolution, but it must be a stated
choice, not an omission.

**Calling something "mess" requires stating the basis** — e.g. no related
activity since a specific point, superseded by an already-resolved experiment,
no longer referenced by any ledger entry — never a bare conclusion. When
Mathias steers into exploratory work without closing a prior thread, notice
the open thread and ask whether it's intentionally left for later.

## 9. Safety and Reversibility

- Agent-driven changes happen on a feature branch or worktree, never directly
  on main.
- Git-based snapshotting before any destructive operation; no auto-approval of
  destructive tool calls, however routine they seem.
- With no second human reviewer, the agent is also the reviewer of its own
  irreversible actions: pause before force-pushes, deleting scenes/assets, or
  schema-breaking changes even with permission to proceed — permission to act
  is not the same as a reason to skip the pause. These are, by definition,
  real cost.

## 10. Tool Roles

Soft defaults, chosen per-task by the shape of the work: **Claude** for
architecture and long-session coherent design work; **Codex** for narrow,
well-scoped implementation and bug-fixing, especially multiple independent
attempts; **OpenCode** for routine, low-stakes, cost-sensitive, or
offline/low-connectivity work. Claude implementing and Codex architecting are
legitimate and expected. What's required is that the choice is deliberate: a
one-line session note — "using X because Y" — is enough.

## 11. Drift Rule

If loaded instructions appear to contradict `agent-context.md`, this document,
or another tool's stated conventions, flag the discrepancy explicitly before
proceeding. Never silently prefer either version — silently picking one hides
that a drift occurred at all, which is worse than the drift itself. The
mechanical complement is `tools/agent/check-drift.sh`, run in Maintenance mode
and by the optional pre-commit hook.

## 12. Instrumentation

Instruments — debug overlays, comparison harnesses, metrics probes — replace
repeated manual judgment with a measurement. The instrument itself is always
Tier 0 infrastructure (`agent-context.md` Part 2); whatever it produces is
tiered and gated on its own merits, not inherited from the instrument's own
Tier 0 status — an instrument that renders reference frames still puts those
frames through the normal AI-usage tiers.

**Trigger rule:** N repeated adjustments of the same class — the agent's own
or an observed human's — propose an instrument before continuing, rather
than repeating the adjustment a further time. N carries no kit-wide default;
pending Slice 0.

**Discovery surface:** `docs/agent/instruments.md` — an adjudicated
registry, not a ledger; entries mature in place like `ensembles.md`,
proposed by the agent and confirmed by Mathias before being built.

**Deliberation-mode obligation:** during Deliberation, actively examine and
represent instrumentation opportunities surfaced during discussion, rather
than assumingly discarding them for perceived lack of effect — see the
Deliberation mode contract.

## 13. Project Inception

A project's `docs/agent/design-context.md` does not start from a blank
philosophy. `docs/agent/inception-checklist.md` — walked through in the
first Deliberation session where the file is still placeholder text (see
the Deliberation mode contract's Inception clause) — covers the manifesto,
the per-tier AI-usage response mapping, the disclosure stance, the initial
fidelity band, identity-defining classifications, and the initial ensemble
registry.

**Preset library:** `templates/design-contexts/` in the kit repo — named,
copyable `design-context.md` starting points extracted from real projects
(The Pattern's is the first). Selecting a preset copies its content; it is
never a live link back to the preset or the project it came from —
divergence after copying is expected and fine.
