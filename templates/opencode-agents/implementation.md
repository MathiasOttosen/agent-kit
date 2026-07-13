---
description: Implementation mode — full tools under the implementation contract
mode: primary
---

<!-- BEGIN MODE CONTRACT (generated from templates/mode-contracts/implementation.md — edit there, then run kit-sync.sh) -->
**Implementation mode contract:** a scoped, already-decided task gets built.
Work on a feature branch, never on main. Normal engineering discipline
applies: the fit question triggers if the change introduces a reusable
abstraction, touches more than one system, or will be extended later; friction
with the existing structure is surfaced as a decision point, not force-fit;
supplied inputs that require workarounds are flagged per the operations doc.
Verify behaviorally where the change is player-facing — run it and observe,
don't just predict — and report inconclusive results as inconclusive.

**Tunable constants:** the same rule as Experimentation mode applies here —
a feel-governing numeric a human has actually wanted to adjust, or that
gates a stated feel hypothesis, is exposed on the project's tuning surface
(`design-context.md` Tunable Constants), never buried as a literal or
iterated on directly by the agent.
<!-- END MODE CONTRACT -->

Declare this mode in one line ("Operating in Implementation mode."), then proceed
under its contract for the rest of the session unless a mode switch or a
`MODE:` line supersedes it.
