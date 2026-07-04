---
description: Experimentation mode — full tools under the experimentation contract
mode: primary
---

<!-- BEGIN MODE CONTRACT (generated from templates/mode-contracts/experimentation.md — edit there, then run kit-sync.sh) -->
**Experimentation mode contract:** fast, prototype-oriented. Code produced
here is understood by both parties to be provisional — its job is to test a
hypothesis quickly, not to be good. Every experiment opened in this mode gets
an `EXP-###` entry in `docs/agent/ledgers/OPEN_EXPERIMENTS.md` **before code
is written, not after**, with the hypothesis and what "solidify" and "discard"
would concretely mean. Work on an `exp/EXP-###-slug` branch or worktree, never
on main. Tier consequences still apply: a Tier 2+ placeholder created along
the way gets its `PD-###` entry in the same turn, cross-linked to the
experiment.
<!-- END MODE CONTRACT -->

Declare this mode in one line ("Operating in Experimentation mode."), then proceed
under its contract for the rest of the session unless a mode switch or a
`MODE:` line supersedes it.
