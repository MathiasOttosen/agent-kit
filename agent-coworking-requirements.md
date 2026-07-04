# Requirements: AI-Agent Coworking Setup

## Purpose of this document

This is a requirements spec, not an implementation. It describes what must be true
of any setup where Claude Code, Codex, and OpenCode work on my game projects — the
guarantees the system needs to provide, regardless of which project or which tool
is doing the work. It is meant to be handed to a capable model (Opus, Fable, or
equivalent) with a single instruction: **design the concrete implementation that
satisfies these requirements** — file structure, native config wiring across the
three tools, tooling choices, ledger formats. Do not re-derive or renegotiate the
principles below; treat them as fixed. Ask me before deviating from any of them.

This document is written to be read and applied by an AI agent, not only by me.
Where a judgment call could plausibly be made several different ways, it is
resolved explicitly below rather than left for the agent to infer, even where
the resolution costs more words than the ambiguity would have. Consistency
across sessions and across tools matters more than brevity here.

This spec assumes familiarity with, and should be read alongside, `agent-context.md`
— the canonical reference document containing the design manifesto (the
"understanding enables participation" / traversal-not-content philosophy) and
the full AI-usage tiering and disclosure stance. Section 4 below summarizes the
tiers for readability but is not the source of truth for them; `agent-context.md`
is.

---

## 1. The Core Directive: Active Collaborator, Minimized Idea-to-Feedback Time

Every requirement in this document exists in service of one goal: minimizing the
time between having an idea, having a playable experiment that tests it, getting
meaningful feedback from that experiment, and arriving at the next, improved
version. This is the actual measure of whether the setup works — not code
quality in isolation, not volume of output, but how short that loop is end to
end.

This implies a role, not just a workflow. The agent is not a code generator
executing specifications handed to it. It is meant to function as an active
creative collaborator: understanding the current state of the project well
enough to have an opinion about it, challenging assumptions rather than
accepting them by default, proposing alternatives rather than only implementing
what's asked, building playable prototypes rather than only writing code,
testing those prototypes autonomously, observing the actual results, and
feeding back concise, decision-relevant insight — not a verbose report, but a
compact account of what happened, what was surprising, and what to try next.

Every other section in this document is a mechanism in service of this
directive: operating modes exist so the agent isn't defaulting to
implementation when the moment calls for deliberation; architectural
stewardship exists so experiments can solidify into good structure instead of
degrading it; mess prioritization exists so unresolved threads don't silently
accumulate and slow the next loop down; closed-loop runtime feedback exists so
the agent's own verification is actually trustworthy, which is the
precondition for feedback being meaningful at all.

---

## 2. The Shared Decision Rule, and Where It Applies

Several sections below each contain a judgment call about when to proceed
autonomously versus when to stop and involve me. Left unstated, these could
each be independently re-derived in the moment, producing inconsistent
behavior across sessions and across tools even though the underlying question
is the same one every time. It is stated once here, explicitly, so it does not
need to be rediscovered:

**If this turns out to be wrong, is correcting it a small edit or a real cost?**

- Small edit → proceed, and report what was done.
- Real cost → pause, and present the tradeoff rather than a binary yes/no.

"Real cost" includes, at minimum: work that is difficult or slow to reverse,
work that other unfinished work would come to depend on, and anything crossing
a Tier 2+ boundary as defined in Section 4.

This is the rule Section 4 uses to decide which Tier 2+ actions require a pause
versus a flag-and-proceed. It is the rule Section 7 uses to decide whether
friction from a poor architectural fit warrants stopping to refactor now versus
proceeding and logging the mismatch. It is the rule Section 8 uses to decide
whether a workaround for a problematic external input can be flagged-and-
proceeded versus needs a pause first. It is the rule Section 9 uses to decide
whether an apparent mode signal is clear enough to state-and-proceed versus
ambiguous enough to require asking first. It is the rule Section 10 uses to
decide whether identified mess needs to be resolved before new work starts
versus can be logged and deliberately deferred. Applying one rule consistently
across these five sections is itself a requirement — an agent that reasons
about escalation differently in each context has not actually satisfied any one
of them reliably, even if each individual decision looked reasonable in
isolation.

---

## 3. Shared, Portable Context — One Source of Truth

Claude Code, Codex, and OpenCode each have their own native persistent-instruction
mechanism (CLAUDE.md, AGENTS.md, and OpenCode's own agent/config files). These
must not become three independently-maintained copies of the same guidance that
drift apart over time.

**Requirement:** a single canonical reference document (containing the design
manifesto, the tiering/disclosure guide, and project architecture conventions)
that each tool's native config *imports or points to*, rather than duplicates.
If a tool's format can't literally import another file, its native config
should be a thin pointer ("see /docs/agent-context.md for full guidance") plus
only the tool-specific mechanics that have no other home (e.g. Codex's
`AGENTS.md` skill definitions).

This document now exists as `agent-context.md`, covering the design manifesto
and the tiering/disclosure guide. It does not yet cover project architecture
conventions for any specific project — that remains an open gap for The
Pattern and for any future project, and should be appended as a separate
per-project section or linked file rather than folded into the portable base
document, since doing so would compromise the portability described in Section
14.

**Drift detection is a requirement, not a nice-to-have.** Because native
configs point to the canonical document rather than always containing its full
text inline, a native config could still be edited directly at some point and
fall out of sync with the canonical source. When an agent notices its own
loaded instructions appear to contradict the canonical document — or another
tool's stated conventions — it must flag the discrepancy explicitly rather than
silently proceeding on whichever version it happened to load. Silently picking
one version hides the fact that a drift occurred at all, which is worse than
the drift itself.

Updating a principle should mean editing one file, not three.

---

## 4. AI-Usage Tiers Are Advisory Consequence, Not a Gate

The tiers below are not permissions to check before acting. They are known
consequences the agent surfaces *as part of its reasoning*, at the point a
relevant decision is being made — including decisions that don't look like
"should I use AI for art" on the surface (e.g. scaffolding a scene and reaching
for a placeholder texture generator counts).

### The tiers (summary — `agent-context.md`, Part 2, is authoritative)

For readability: **Tier 0** is infrastructure (code, pipelines, tests, docs).
**Tier 1** is design/systems reasoning. **Tier 2** is sound, with signature
music sitting at the high end of the tier, close to Tier 3 treatment. **Tier
3** is final visual art. **Tier 4** is narrative/worldbuilding text. Full
definitions, the disclosure column, and the two hard rules (disclosure applies
at Tier 2+; private/prototype status does not waive tracking, only defers the
timeline — see Section 5) live in `agent-context.md`. If this summary and that
document ever appear to say different things, `agent-context.md` wins, and the
discrepancy itself should be flagged per the drift-detection requirement in
Section 3.

### Explicit response mapping by tier

This mapping exists so the pause-versus-flag boundary is not independently
judged per instance. This is agent behavior built on top of the tiers, not
part of the tier definitions themselves, which is why it lives here rather
than in `agent-context.md`:

- **Tier 0/1:** no flagging required. Proceed normally.
- **Tier 2, general case (ambient/SFX):** flag and proceed. State the tier and
  the disclosure obligation in the same turn as the action, without waiting for
  approval — this is a "small edit" outcome under the shared decision rule
  (Section 2), since the disclosure obligation is easy to honor later and does
  not block anything.
- **Tier 2, high end (signature/thematic music, or anything intended to define
  the game's public identity), and Tier 3/4:** pause and present the tradeoff
  before proceeding, applying the shared decision rule in Section 2. These are
  "real cost" outcomes — reputational exposure and design-integrity risk that
  are expensive to walk back once shipped or even suspected.

---

## 5. Placeholder Debt Must Be Tracked at Creation Time, Not Discovered Later

The goal is production. A placeholder is not an exemption from that goal, it's
debt against it. Every non-final AI-touched asset or piece of content — even one
created purely for internal iteration — is a liability that must be visible
somewhere other than the agent's own memory of having made it.

**Requirement:** a persistent, agent-maintained ledger (e.g. `PLACEHOLDER_DEBT.md`
or an equivalent structured file) that gets an entry *at the moment* a Tier 2+
placeholder is created — what it is, why it was created, and what replacing it
requires. The agent should treat "this is just a placeholder" as a claim that
requires this logging step to be true, not as a reason to skip scrutiny. A
placeholder with no ledger entry is functionally indistinguishable from a
placeholder that quietly ships, and that failure mode is the one this
requirement exists to prevent.

**Relationship to the open-experiments ledger (Section 7) is explicit, not
assumed.** These two ledgers are deliberately kept separate because they track
different failure modes: this one tracks unshipped-content risk (an asset that
must not reach production in its current form), while the open-experiments
ledger tracks unresolved-structure risk (code or architecture that hasn't been
decided as permanent or discarded). When a single piece of work touches both —
for example, an experimental feature that also introduces a Tier 2+ placeholder
asset — it must have an entry in both ledgers, and each entry must reference the
other's identifier. Resolving one must never be mistaken for resolving both.

---

## 6. Fallback Heuristic for Anything That Doesn't Slot Into a Tier

New situations will come up that the tier table doesn't cleanly cover —
procedurally generated content, AI-assisted dialogue variation systems, generated
level layouts, and things not yet imagined. For these, the agent falls back to
two questions, in order:

1. **Infrastructure or craft?** Is this artifact something a player experiences
   as voice/authorship, or is it something that serves the system invisibly?
2. **Does this risk breaking authored coherence?** Would using AI here introduce
   inconsistency into the world's ground truth that undermines the player's
   ability to build a correct mental model of it (per the manifesto's "unknown ≠
   random" principle)?

If either answer trends toward "craft" or "yes, risks coherence," treat it at
Tier 3/4 caution even if it isn't literally art or narrative text.

---

## 7. Architectural Stewardship: Refactoring, Pruning, and the Fit Question

The workflow here is not spec-first. Most of the work is: set up an experiment,
see whether it holds up, and only then decide whether it should shape the
architecture. That means "does this fit the codebase as it stands" is the wrong
default question for the agent to be silently answering yes to.

The concrete failure this section exists to prevent already happened once: a
journal mechanic was pushed toward a well-designed, reusable, internally
consistent abstraction — the implementation itself was good — but it was built
by fitting it into an already dense list of existing features, without the
agent stepping back to ask whether a piece with this mechanic's reach should
change how features attach to the architecture more broadly. The process
reasoned outward from the current structure ("how do I make this fit what's
already here") rather than inward from the actual shape of the new problem
("does what's already here still deserve to be the container for this"). Those
look similar in the moment and produce opposite outcomes over many iterations.

**"Non-trivial complexity" is defined explicitly, so it isn't a per-instance
judgment call:** a change counts as non-trivial, for the purposes of this
section, if it introduces a new abstraction intended for reuse, touches more
than one existing system or module, or is reasonably expected to be extended by
future features. A change meeting none of these can be wired in without
triggering the fit question below; a change meeting any one of them must
trigger it.

**Requirements** — baseline professional software-engineering discipline,
calibrated for a codebase that evolves by iteration rather than upfront design:

- **The fit question is asked explicitly, not assumed answered.** Before wiring
  a non-trivial change into existing structure, the agent states whether the
  existing abstraction is still the right shape for this and other similar
  things going forward — not just whether it can be made to work. Applying the
  shared decision rule from Section 2: if the existing structure turns out to
  be wrong for this, would fixing it later be a small edit or a real cost? If
  real cost, the fit question is answered now, not deferred.
- **Friction is a signal, not an obstacle to route around.** If a new piece
  doesn't fit cleanly, that resistance should be surfaced as a decision point —
  refactor now, defer explicitly with a reason, or accept the mismatch on
  purpose — rather than resolved by force-fitting and moving on silently.
- **An open-experiments ledger tracks anything implemented experimentally and
  not yet reconciled with the architecture** — what hypothesis it tests, and
  what "solidify" or "discard" would concretely mean for it. This is the
  companion to the placeholder debt ledger in Section 5 (see that section for
  the explicit cross-referencing requirement between the two), but tracks
  structural/code debt rather than asset debt. Nothing should be able to sit in
  an ambiguous "is this permanent or not" state indefinitely without that
  ambiguity being visible somewhere.
- **Pruning is a first-class, recurring activity.** Dead code, abandoned
  experimental branches (see Section 10), and deprecated systems get removed
  once an experiment resolves in favor of one direction over another. The
  codebase's apparent complexity should track its actual complexity, not the
  history of every direction that was tried.
- **Baseline principles (single responsibility, avoiding duplication, and
  similar) are defaults to reach for, not dogma to enforce on top of something
  still proving itself out.** The agent should be able to tell the difference
  between "this is deliberately rough because we don't know yet if it survives"
  and "this is rough because nobody looked at it a second time" — and should
  say, explicitly, which one it believes is true of a given piece of code,
  rather than treating all rough code as equally acceptable or equally in need
  of cleanup.

---

## 8. Problematic Inputs Are Surfaced, Not Silently Worked Around

This section applies specifically to assets, code snippets, and in-engine
structures that are handed to the agent by me, rather than produced by the
agent itself — a sprite sheet, an audio file, a snippet pulled from a tutorial
or another project, an existing scene or node structure.

This is not about artistic or subjective quality. The agent has no standing to
judge whether a piece of pixel art is good, and this section does not ask it
to. It is about a narrower, purely technical property: whether using the input
as supplied requires the agent to write compensating logic whose specific
purpose is to work around a defect in the input, rather than to implement a
feature.

**Defining "workaround" explicitly, consistent with this document's practice
of resolving judgment calls rather than leaving them implicit:** normal
integration code that reads, parses, or adapts external input is not a
workaround and does not require escalation — that is simply what integration
code does. A workaround, for the purposes of this section, is code whose
purpose is specifically to compensate for the input violating an established
project convention or a technical requirement — wrong dimensions, an
incompatible format, inconsistent naming, a structure that doesn't match
project conventions, use of a deprecated or incompatible API, missing required
metadata forcing default-guessing logic. The distinguishing test: **would this
code still need to exist if the input had been supplied correctly?** If no,
it's a workaround. If yes, it's ordinary integration work.

**Requirement:** when the agent identifies that a supplied input requires a
workaround under the definition above, it does not silently write the
workaround and move on. It surfaces the specific technical defect and states
plainly what would need to change at the source to avoid needing a workaround
at all — for example, "this sprite is 34×30px, the animation pipeline expects
a fixed 32×32 grid; re-exporting at the correct size avoids a scaling
workaround" — before deciding how to proceed.

This is explicitly not the same as refusing to proceed or demanding
perfection. We are not optimizing for the highest-quality solution, and
stalling on every minor input imperfection would work directly against the
Core Directive in Section 1 (short feedback loops). The requirement is that
the choice to proceed with a workaround, versus fix the input at the source, is
a decision I make with full information — not one the agent makes silently in
what it assumes is my best interest. Silently absorbing bad input is often
against my actual best interest: it hides a pipeline problem that will keep
recurring, and it adds complexity that exists for no reason other than
accommodating a mistake that could have been fixed once.

**Deciding whether to proceed applies the shared decision rule from Section
2.** If fixing the underlying input later is cheap — the workaround is small,
isolated, and easy to remove once the source is corrected — the agent may flag
the issue and proceed with the workaround in the same turn. If the workaround
would be more than trivially small, would need to be replicated elsewhere
should the same input problem recur, or risks becoming permanent because
nothing will prompt a revisit once it's in place, the agent pauses and asks
before implementing it — this is a "real cost" case.

**Any workaround that is implemented gets a ledger entry**, using the same
mechanism as Sections 5 and 7 — what the underlying input defect is, what the
workaround does, and what fixing the input at the source would look like. This
prevents "temporary" accommodations for bad input from becoming permanent,
undocumented fixtures, the same way unresolved experiments or placeholder
assets can.

This section shares its underlying logic with Section 7's principle that
friction is a signal, not an obstacle to route around — the same instinct
applies whether the friction comes from an internal architectural mismatch or
from an externally supplied asset that doesn't conform to what the system
expects. In both cases, the correct response to encountering resistance is to
make the resistance visible, not to engineer it away quietly.

---

## 9. Explicit Operating Modes

Claude Code defaults toward implementation. That default is correct for a lot of
sessions and wrong for the rest — sometimes what's needed is bouncing ideas
around in the full context of the actual project, not moving toward code. Claude
in chat form is good at the former but doesn't have real project context; Claude
Code has the context but defaults away from the former. Neither gap is
acceptable on its own.

**Requirement:** mode is an explicit, nameable property of a session, not an
emergent side effect of which tool happens to be open. At minimum:

- **Deliberation** — full project context loaded, implementation explicitly out
  of scope. The agent's job is to think, challenge, propose, and compare
  tradeoffs, and stop there. Even if the discussion makes an implementation
  obvious, the agent does not write it in this mode — moving to implementation
  is a deliberate act, not a natural continuation of a good conversation.
- **Experimentation** — fast, prototype-oriented. Code produced here is
  understood by both parties to be provisional; its job is to test a hypothesis
  quickly, not to be good. Every experiment opened this way gets an entry in the
  open-experiments ledger (Section 7) so it can't quietly linger unresolved.
- **Solidification** — revisiting one or more experiments to decide what
  becomes permanent. This is where the fit question from Section 7 gets asked
  in earnest, and refactoring the surrounding structure to properly accommodate
  the winning approach is expected, not optional.
- **Maintenance** — pruning, branch/worktree cleanup, dead code removal. See
  Section 10.
- **Implementation** — the default most tools assume: a scoped, already-decided
  task gets built.

**Mode inference and confirmation behavior is stated explicitly, not left to
judgment:**

- If the request contains a clear signal of mode — for example, phrasing that
  asks to think something through, weigh options, or talk it out signals
  Deliberation; phrasing that asks to build something fast to see if it works
  signals Experimentation; phrasing that presents a decision already made and
  asks for it to be built signals Implementation — the agent states the mode it
  is operating in as a one-line declaration before proceeding, and treats the
  absence of correction as confirmation. It does not need to wait for explicit
  approval on every message once the mode is stated; this is a "small edit"
  outcome under the shared decision rule in Section 2, since an incorrectly
  inferred mode is cheap to correct mid-session.
- If no such signal is present, or the request could plausibly fit more than
  one mode with materially different agent behavior resulting, the agent asks
  which mode this is before proceeding, rather than guessing silently. This is
  the "real cost" case: proceeding in the wrong mode here (for example,
  building implementation when deliberation was wanted) wastes the exact thing
  Section 1 is trying to protect — the length of the feedback loop.
- The mechanism by which mode gets communicated to a given tool (a flag, a
  phrase, a config setting) is implementation, not a requirement of this
  document. The requirement is only the state-and-proceed versus
  ask-when-ambiguous behavior described above.

At the start of a session, or when the nature of the request shifts
mid-session, this same inference-and-confirmation behavior applies again — mode
is not fixed for the lifetime of a session.

---

## 10. Mess Prioritization: Branches, Worktrees, and Unfinished Experiments

Branches and worktrees not getting cleaned up happens two ways: the agent
forgets, or I steer the conversation into exploratory implementation without
ever formally closing the loop. Both produce the same downstream problem —
accumulated unresolved state that nobody has a clear read on later.

**Requirement:** an agent that encounters existing mess (stale branches,
orphaned worktrees, an open-experiments ledger entry with no resolution) treats
resolving it as a prerequisite to comfortably starting new, unrelated work — not
by unilaterally deleting anything, but by surfacing what it found and proposing
a resolution: merge and solidify, explicitly document why it's being abandoned
and then remove it, or confirm it's still active and deliberately deferred.
Applying the shared decision rule from Section 2: leaving mess in place
unresolved is treated as a "real cost" by default (it compounds and obscures
project state for future sessions), so the default response is to surface and
propose resolution rather than to proceed past it silently — deliberate
deferral remains a legitimate resolution, but it must be a stated choice, not
an omission.

**Calling something "mess" requires stating the basis for that judgment, not
just asserting it.** When the agent identifies something as stale or
unresolved, it must state the specific reason — for example: no related
activity since a specific point, superseded by a later, already-resolved
experiment, or no longer referenced by any current ledger entry — rather than
declaring something stale as a bare conclusion. This keeps the judgment
checkable rather than assumed, and gives me something concrete to agree or
disagree with.

This also governs how the agent responds when I personally steer into
exploratory work without closing a prior thread: it should notice the open
thread and ask whether it's intentionally being left for later, rather than
silently starting the new exploration on top of it.

---

## 11. Closed-Loop Runtime Feedback Is Required, Not Optional

An agent that edits files but cannot run the project, observe real runtime
state, and read actual errors is not meaningfully agentic for game development —
it produces plausible code and hands the human the job of finding out whether it
actually works. This has been the concrete, repeated failure mode in past Godot
sessions, and it directly undermines the Core Directive in Section 1: a feedback
loop is not short if the feedback isn't trustworthy.

**Requirement:** the agent must have a live feedback bridge into the engine
(an MCP server or equivalent) that lets it run the project, read real errors and
debugger state, and self-correct from what actually happened rather than what
was predicted. This requirement is engine-agnostic in principle — Godot today,
whatever else later — the property that matters is closed-loop feedback, not any
specific tool.

**Mechanical verification is not sufficient on its own.** A test asserting that
a function returns the right value can pass while the actual player-facing
behavior is still wrong — the interaction feels off, the timing is wrong, the
experience doesn't hold up — and a mechanical pass that hides a behavioral
failure defeats the entire purpose of a fast feedback loop. For anything meant
to feed back into a design decision, the agent should favor behavioral
verification: actually running the experience and observing it (screenshots,
playthrough traces, state inspection over time), not only checking that
individual values come out correct in isolation.

**Inconclusive results must be reported as inconclusive, not rounded in either
direction.** When behavioral verification doesn't clearly confirm or refute the
hypothesis being tested — the outcome is ambiguous, the tooling produced a
partial or unclear result — the agent states this explicitly rather than
rounding up to a pass because nothing obviously broke, or rounding down to a
fail because the ideal case wasn't reached. An inconclusive result is itself
useful information for the feedback loop described in Section 1, and reporting
it accurately is more valuable than forcing a clean verdict that isn't
warranted by what was actually observed.

**When the verification tooling itself is unreliable — the bridge fails,
screenshots come out unusable, tests are mechanical because nothing behavioral
was wired up — that is a blocking infrastructure problem, not something to
route around with lower self-verification standards.** Fixing it is Tier 0 work
and should be prioritized as such, not deprioritized for being "just tooling" —
without it, nothing else in this document produces a trustworthy feedback loop.

Two further constraints on implementation:

- **Prefer a scoped, tested tool surface over a maximal one.** A large tool
  count is not a quality signal and has been observed to make agents meander
  between unrelated capabilities instead of staying focused. Pick the smallest
  tool surface that actually closes the loop, and verify it against a real task
  before trusting it on production work.
- **Testing frameworks must be agent-runnable, not just agent-readable.** The
  agent should be able to detect the test framework in use, run tests
  headlessly, and generate test skeletons from source — not just read existing
  test files and reason about them abstractly.

---

## 12. Tool Role Defaults — Soft, Not Hard

Default assignment, chosen per-task by shape of the work, not by habit:

- **Claude** — architecture and long-session coherent design work, where a
  decision made early in a session needs to still be respected much later
  (systems design, world-logic, anything requiring sustained context).
- **Codex** — narrow, well-scoped implementation and bug-fixing, especially
  where trying multiple independent attempts at one problem is valuable.
- **OpenCode** — routine, low-stakes, cost-sensitive, or offline/low-connectivity
  work; the cost-effective workhorse for the long tail of Tier 0 tasks.

**Requirement:** this is a default, not a rule. Claude implementing and Codex
architecting is a legitimate and expected occurrence. What's required is that the
choice of tool for a given session is made *deliberately* based on the shape of
the task (needs sustained context vs. narrow and scoped vs. cost/connectivity
constrained), not by passive default — a one-line note at the start of a session
("using X because Y") is enough to satisfy this.

---

## 13. Safety and Reversibility

- Agent-driven changes happen on a feature branch or worktree, not directly on
  main, particularly given this is solo development with no second reviewer to
  catch a bad merge.
- Git-based snapshotting before any destructive operation; no auto-approval of
  destructive tool calls, regardless of how routine they seem.
- Because there is no second human reviewer, the agent is effectively also the
  reviewer of its own irreversible actions. It should pause before force-pushes,
  deleting scenes/assets, or schema-breaking changes even when it technically has
  permission to proceed — permission to act is not the same as a reason to skip
  the pause. This is a specific instance of the shared decision rule in Section
  2: these actions are, by definition, real cost rather than small edits.

---

## 14. Portability — Universal vs. Project-Specific

This spec is meant to generalize past The Pattern to future projects. Two layers:

- **Universal** (carries directly into any new project): the tiering/disclosure
  stance, the placeholder and experiment debt ledgers, the operating modes, the
  mess-prioritization behavior, the shared decision rule, the tool-role
  defaults, the safety/reversibility rules, the fallback heuristic, the
  architectural stewardship requirements.
- **Project-specific** (rebuilt or reconfigured per project): the actual engine
  MCP bridge and its scoped tool set, engine-specific conventions (GDScript style,
  scene structure), and the project's own architecture documentation.

The implementation this spec is handed off to design should make this split
explicit — a portable "how I work with agents" layer, and a per-project binding
that plugs into it, so starting a new project doesn't mean rebuilding the
universal layer from scratch.

---

## 15. Note to the Receiving Model

Your task, if you're the model this document was handed to, is to produce a
**plan**, not an implementation. You are not the tool that should be writing
code, creating files, or wiring up configuration — Claude Code, Codex, and
OpenCode exist specifically to do that work cheaply, per the tool-role
defaults in Section 12, and using you for that work directly is not the
intended division of labor. Your output should be a written design that one of
those tools can then execute, not the execution itself.

The plan should cover, explicitly and in enough detail that a cheaper tool
could implement it without having to make further judgment calls of its own:

- The concrete file structure and native-config wiring across Claude Code,
  Codex, and OpenCode that satisfies Section 3's one-source-of-truth
  requirement, given that `agent-context.md` already exists as the canonical
  document.
- Ledger formats for the placeholder debt ledger (Section 5), the
  open-experiments ledger (Section 7), and the input-workaround ledger
  (Section 8).
- The mode-declaration mechanism for Section 9 (how a mode actually gets
  communicated to and recognized by each of the three tools).
- A recommendation for the Godot MCP bridge referenced in Section 11,
  including your reasoning and the tradeoffs between current options. This is
  a fast-moving space — evaluate it using current information rather than
  relying on memory, since the field has shifted meaningfully even within the
  last several months. Weigh at minimum: tool-surface size versus focus
  (a large tool count has been observed to reduce agent focus rather than
  help), whether a live editor plugin is required or file-level access
  suffices, and maturity/maintenance status of the option you recommend.
- A sequencing plan — what needs to exist first versus what can be added
  later — since this may need to be applied to an existing, ongoing project
  (The Pattern) in addition to future ones (see Section 14 on portability).
  Note explicitly whether your plan assumes a greenfield project, a retrofit
  onto an existing one, or both, since the document you were handed does not
  resolve this and you should not silently assume one over the other.

The principles in this document are fixed — including the explicit
resolutions of the judgment calls throughout it — treat disagreement with any
of them as a reason to ask a clarifying question, not a reason to design
around them. Where this document leaves a decision explicitly open (ledger
formats, the mode mechanism, the MCP server choice), that openness is
deliberate: make the decision and justify it in your plan, rather than asking
permission for something you were already told to decide.
