# Conceptual Model

<!-- FORMAT SPEC — read before writing a thread.

Whiteboard, not spec. Threads here can be half-formed, contradictory, or
stale — that's expected, not a defect. This file exists so a conceptual
thread survives between sessions; reconciling it is what Deliberation-mode
dialogue is for, not a precondition for writing something down here.

Tracks unresolved-understanding risk: conceptual theses and open questions
raised in Deliberation-mode dialogue, not yet reconciled with concrete design
or experiments. Unlike the other three ledgers, this one is exempt from the
closure expectation — contradictions and staleness are allowed to sit here
indefinitely.

IDs: CM-# — assigned sequentially, never reused. Not zero-padded (kept short
since this file is edited live, mid-conversation, more often than the other
ledgers).

Status vocabulary (exactly these):
  open-gating       — unresolved; another stated decision assumes an answer
                       to this, so answering it may reshape that decision
  open-deferred     — unresolved; safe to postpone, nothing else depends on
                       a specific answer yet
  hypothesis        — a named, falsifiable claim not yet promoted to an
                       EXP-### entry (see boundary below)
  provisional       — a working thesis: currently believed, not yet tested
  resolved          — settled; prose states the resolution and date
  invalidated       — turned out wrong; prose states what replaced it and date

Entry = one `### [CM-#] short title` heading + these bold fields:
  - **Status:**
  - **Linked:** <EXP-###/PD-###/WK-### or a design doc path — add once this
    graduates into one of those; omit otherwise>

...followed by freeform prose: current thinking, competing views if any
(two threads may openly contradict each other rather than being forced into
agreement), why it matters, what would resolve it.

Boundary against OPEN_EXPERIMENTS.md: a `hypothesis`-status thread is NOT an
EXP-### entry. It only becomes one once it moves into Experimentation mode
and code is written — at that point the new EXP-### entry's Linked field
points back here, and this thread's Linked field points forward to it.

Lifecycle, unlike the other three ledgers: prose and Status may both be
edited freely and repeatedly as understanding shifts — this file is meant to
be rewritten in place, not only appended to. Git history is the changelog.
Threads are never required to reach `resolved`/`invalidated` before other
work proceeds; an open, stale thread is a legitimate state here, not mess.

Example entry:

### [CM-1] Does the sigil interaction need drag, or is click-to-node enough?
- **Status:** resolved — click-to-node chosen, 2026-07-07
- **Linked:** docs/superpowers/specs/2026-07-07-runes-of-the-claimants-design-v2.md

Drag risked fine-motor precision problems on a small, dense canvas.
Click-to-node resolves that, at some cost to the "toying with something"
feel drag would have given. Revisit if playtesting shows click-to-node feels
too mechanical.
-->

## Threads
