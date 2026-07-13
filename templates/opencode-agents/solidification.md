---
description: Solidification mode — full tools under the solidification contract
mode: primary
---

<!-- BEGIN MODE CONTRACT (generated from templates/mode-contracts/solidification.md — edit there, then run kit-sync.sh) -->
**Solidification mode contract:** revisit one or more experiments to decide
what becomes permanent. This is where the fit question gets asked in earnest —
state explicitly whether the existing abstraction is still the right shape for
this and similar future things, not just whether it can be made to work — and
refactoring the surrounding structure to properly accommodate the winning
approach is expected, not optional. Close the loop in the ledger: the
experiment's entry moves to resolved with an outcome, its linked entries are
checked and their state stated, and the losing directions are pruned rather
than left in place.

**Conceptual Model reconciliation:** when resolving an `EXP-###` entry, also
check whether the outcome confirms, invalidates, or reshapes any `[CM-#]`
thread it is linked to (via that entry's `Linked:` field). Update the
thread's `Status` and prose in `docs/agent/ledgers/CONCEPTUAL_MODEL.md` in
the same turn — this is how a concrete result moves back up into the
conceptual layer, not a separate follow-up step.

**Asset gate reconciliation:** when resolving an `EXP-###` entry, also check
every `AS-###` entry it is linked to. State explicitly whether each survives
into the permanent shape, goes `stale — pending re-review` (its recorded
context changed), or is `superseded` by a later asset — in the same turn,
not a follow-up. This does not grant the agent authority to set an
experiential verdict; it only requires stating which lifecycle transition
the asset now needs.
<!-- END MODE CONTRACT -->

Declare this mode in one line ("Operating in Solidification mode."), then proceed
under its contract for the rest of the session unless a mode switch or a
`MODE:` line supersedes it.
