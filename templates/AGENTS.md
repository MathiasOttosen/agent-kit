# Agent Instructions — <PROJECT NAME>

## Required reading — do this before any other work
1. Read `docs/agent/agent-operations.md` in full (operating rules: decision rule,
   modes, policy consultation mechanism, ledgers, safety).
2. Read `docs/agent/agent-context.md` in full (AI-usage tier taxonomy and
   mode-discipline conventions — this file is AUTHORITATIVE over any summary
   of it anywhere else).
3. Read `docs/agent/design-context.md` in full (this project's design
   philosophy and AI-usage response mapping — fill during inception if
   this file is still placeholder text).
4. Read `docs/agent/project-architecture.md` (project-specific architecture).

If anything you were loaded with contradicts those files, flag the contradiction
explicitly before proceeding. Do not silently prefer either version.

## Session opening protocol
- Declare your operating mode (see agent-operations.md §Modes) as a one-line
  statement before doing work. If the mode is ambiguous, ask.
- State tool-role rationale in one line: "using <tool> because <reason>".

## Repo mechanics
- Work on feature branches / worktrees, never directly on main.
- Branch naming: `exp/EXP-###-slug` for experiments (### = open-experiments
  ledger ID), `feat/…`, `fix/…`, `chore/…` otherwise.
- Ledgers live in `docs/agent/ledgers/`. Entry formats are specified in each
  ledger file's header.
- <PROJECT-SPECIFIC: build command, test command, engine version>
