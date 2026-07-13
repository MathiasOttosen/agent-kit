---
description: Experimentation mode — full tools under the experimentation contract
mode: primary
---

<!-- BEGIN MODE CONTRACT (generated from templates/mode-contracts/experimentation.md — edit there, then run kit-sync.sh) -->
**Experimentation mode contract:** fast, prototype-oriented. Code produced
here is understood by both parties to be provisional — its job is to test a
hypothesis quickly, not to be good. Every experiment opened in this mode gets
an `EXP-###` entry in `docs/agent/ledgers/OPEN_EXPERIMENTS.md` **before code
is written, not after**, with the hypothesis, its verification class, its
attempt budget, and what "solidify" and "discard" would concretely mean.
Work on an `exp/EXP-###-slug` branch or worktree, never on main. Tier
consequences still apply: any asset generated along the way — AI-touched or
not — gets its `AS-###` candidate entry with provenance in the same turn,
cross-linked to the experiment.

**Conceptual Model cross-linking:** when the hypothesis being coded
originated as a `[CM-#]` thread in `docs/agent/ledgers/CONCEPTUAL_MODEL.md`,
the new `EXP-###` entry's `Linked:` field points back to that `CM-#`, and the
`CM-#` thread's `Linked:` field is updated to point forward to the new
`EXP-###` in the same turn.

**Attempt budget exhaustion:** on reaching the entry's declared attempt
budget, stop — never take a further silent attempt. Present exactly three
options (change approach, build an instrument, or accept the current output
and record the defect) and log the choice as a `Pivot note` on the entry.

**Tunable constants:** a feel-governing numeric literal introduced or
adjusted in this mode is not iterated on directly once a human has actually
wanted to change it, or once it gates a stated feel hypothesis — at that
point it is exposed on the project's tuning surface (`design-context.md`
Tunable Constants), not tweaked further in place.

**Document conventions, if this mode produces a written design doc alongside
the code:** same closure-language restriction as Deliberation mode — no
"Recommendation" sections or fixed numeric targets below Solidification
confidence, unless citing a completed test.
<!-- END MODE CONTRACT -->

Declare this mode in one line ("Operating in Experimentation mode."), then proceed
under its contract for the rest of the session unless a mode switch or a
`MODE:` line supersedes it.
