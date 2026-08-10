# Godot ↔ Agent Capability Backlog

A running, cross-project registry of improvements to **how an agent interacts
with the Godot engine** and **how work gets tested and verified** — harvested
from real project sessions rather than imagined in the abstract.

**This is a registry, not a ledger** — same lifecycle as `ensembles.md` and
`instruments.md`. Entries mature in place and are edited freely; git history is
the changelog. Nothing here is required to reach a terminal state.

IDs: `GV-#`, sequential, never reused, not zero-padded.

**Entry format:** `### [GV-#] <title>` plus these bold fields, then prose.
- **Status:** `observed` (seen once, not yet generalised) · `recurring` (hit in
  more than one project or session) · `candidate` (worth building into the kit)
  · `adopted` (now shipped by the kit — say where) · `rejected` (say why)
- **Class:** `engine-interaction` · `verification` · `agent-config` · `tooling`
- **Origin:** project + date it surfaced
- **Portability:** why it does or doesn't generalise past its origin project

**The bar for adding an entry:** it cost real time, produced a wrong
conclusion, or would have. Speculative "might be nice" ideas belong in a
planning doc, not here — this file's value is that every line is paid for.

---

## Entries

### [GV-1] Same-version control run before declaring a visual regression
- **Status:** candidate
- **Class:** verification
- **Origin:** The Pattern, 2026-08-10 (Godot 4.6.1 → 4.7.1 upgrade)
- **Portability:** high — applies to any before/after comparison, not just
  engine upgrades

A cross-version screenshot diff showed the journal states differing 4–7× above
the measured noise floor, localised to four sigil markers. It read as a clean
regression. Running the *same comparison within one engine version* reproduced
the identical magnitudes — the difference was unseeded game-side RNG in marker
colour, present on both versions.

**Without the control, this session would have reported a false regression on
a real upgrade.** The rule to encode: an A/B diff is only evidence of change
once an A/A diff of the same states has established what "no change" measures.
This is the visual analogue of the kit's existing insistence that mechanical
verification compare *named* failures rather than failure counts.

### [GV-2] Eliminate capture noise rather than calibrating around it
- **Status:** candidate — **revised 2026-08-10, see the update at the end**
- **Class:** verification
- **Origin:** The Pattern, 2026-08-10
- **Portability:** high — any project whose scenes animate, which is most games

Screenshot thresholds cannot be guessed. Measured on The Pattern: static scenes
diffed at exactly 0.0000% run-to-run, while animated room states ranged
0.021%–0.197% *with nothing changed at all*. A single global threshold is
therefore either too loose for the static scenes or too tight for the animated
ones. The working answer was a two-tier threshold, derived from measurement.

Also worth carrying: the noise floor is **engine-version-specific**. 4.7.1's
own run-to-run variance was materially higher than 4.6.1's on the same states,
so a floor measured before an upgrade cannot be assumed valid after it.

**Revision, 2026-08-10 — measure the floor, then go remove it.** Everything
above is still the right *first* move: you cannot know what to fix until you
have measured. But treating the resulting floor as permanent was wrong. The
noise had exactly two sources, and both are removable:

1. **Variable frame delta** → `--fixed-fps 60` (`[GV-3]`). Cut it ~15×.
2. **Unseeded RNG** → seed the global RNG in the capture harness. This was the
   larger remaining share, and the less obvious one: it was driving a
   *particle/sparkle* effect and a *colour* selection, neither of which looks
   like "randomness" when you are staring at a timing problem.

With both applied, all 9 capture states in The Pattern diff at **exactly
0.0000%** across repeat runs. The two-tier threshold was deleted and the
instrument now runs at `--threshold=0.0`, where any non-zero result is signal.

The general form: **a tolerance threshold is a debt, not a solution.** Every
unit of tolerance is a real change the harness can no longer see — the
project's own hook had been telling agents to accept up to 0.10% drift on its
most detailed screen. Seed the RNG in the *capture harness*, not the game, so
gameplay randomness is untouched.

### [GV-3] `--fixed-fps N` for deterministic captures
- **Status:** candidate
- **Class:** engine-interaction
- **Origin:** The Pattern, 2026-08-10
- **Portability:** high — a plain engine flag, no project coupling

Adding `--fixed-fps 60` to headless capture runs cut run-to-run animation noise
roughly 15× (worst state: 0.1971% → 0.0132%). Frame delta stops tracking real
time, so a fixed number of settle frames lands on a reproducible animation
phase. This should be the default for any capture intended for diffing.

It does **not** fix RNG-driven nondeterminism (see `[GV-1]`) — timing and
randomness are separate problems, and only the first one this flag solves.

### [GV-4] Ship a pixel-diff instrument in the kit
- **Status:** candidate
- **Class:** tooling
- **Origin:** The Pattern, 2026-08-10 (built there as `[IN-1]`)
- **Portability:** high — nothing in it is project-specific

Two useful design choices to carry, both of which fell out of getting it wrong
first:

1. **Write it in GDScript, not Python.** It then needs no toolchain beyond the
   engine binary already required to produce the captures, and honouring a
   `GODOT_BIN` override lets the identical command run under two engine
   versions during an upgrade.
2. **Run it as its own `.gdignore`'d micro-project.** Executed inside the game
   project it loaded the game's autoloads and ran the entire 936-test suite on
   every invocation. A sibling directory with its own minimal `project.godot`
   and a `.gdignore` isolates it completely.

Prior art worth not repeating: The Pattern specced a pixel-diff in April 2026
against a homemade MCP bridge that was later retired, so nothing was ever
built. Binding an instrument to a specific bridge is what killed it — see
`[GV-6]`.

### [GV-5] Scriptable, scene-parameterised capture harness
- **Status:** candidate
- **Class:** verification
- **Origin:** The Pattern, 2026-08-10
- **Portability:** medium — the pattern generalises, the state knobs do not

A capture script that takes `--scene` plus state arguments and writes a PNG
gives repeatable visual verification **without requiring the editor to be
open**, which the MCP-bridge route does require. Two defects found in The
Pattern's existing one are the generalisable warnings:

- It only ever loaded one hardcoded scene, so most of the game was unreachable
  by visual verification and nobody had noticed.
- Its "open the journal" flag had **never worked** — the scene ships that node
  as `visible = false` and an autoload flips it on during scene handoff, which
  instantiating the scene directly bypasses. A capture harness that constructs
  state directly will silently diverge from what the running game does; assert
  the state you think you set, or verify the first capture by eye.

Also: prefer snapping past animations (kill the tween, assign the end value)
over `await`-ing real time. Waiting is what makes captures timing-dependent.

### [GV-6] Agent config must point at documentation, never at tool names
- **Status:** recurring
- **Class:** agent-config
- **Origin:** The Pattern, 2026-08-10; the underlying rule predates it
- **Portability:** high — this is a property of agent configs, not of Godot

A `PostToolUse` hook fired a **mandatory** instruction to call
`inspect_ui_scene()` / `start_ui_session()`. Those tools belonged to an MCP
bridge that had been retired and replaced months earlier. The hook kept firing
an instruction no agent could satisfy, on every UI edit.

The fix that generalises: agent-facing config should name **stable in-repo
paths and the document that owns the current answer**, not the current answer
itself. The Pattern already had this rule written down ("no function names in
agent prompts") — and the hook still violated it, because the rule lived in
architecture docs while the hook lived in `.claude/`. Rules only bind where
someone is looking.

Kit implication: a bridge-agnostic indirection — one document per project that
names the live bridge and its allowlist, which every hook and prompt points at.

### [GV-7] Standardise the headless test-run contract across projects
- **Status:** recurring
- **Class:** tooling
- **Origin:** The Pattern + narrative-design-system plugin, 2026-08-10
- **Portability:** high

Two Godot projects in the same session, both with a homemade `test_runner.gd`
autoload, disagreed on invocation: one runs on any headless boot, the other
requires `-- --test` and otherwise silently boots its demo scene and runs
forever. That cost a 10-minute timeout before the difference was noticed.

Two things the kit should fix:
- A single documented entrypoint contract (`scripts/run_tests.sh`, uniform exit
  codes) so an agent never has to infer invocation per project.
- Make the runner **fail loudly when given no work** rather than falling
  through to running the game.

Related: a canonical command documented as `… | tail -30` kept the "N passed,
M failed" summary but discarded the FAIL *names* — and names are what a
regression diff needs. Always write a full log; tail only for display.

### [GV-8] UID fragility around fresh checkouts and autoloads
- **Status:** recurring
- **Class:** engine-interaction
- **Origin:** The Pattern + narrative-design-system plugin, 2026-08-10
- **Portability:** high — affects any Godot 4 project using `uid://` references

Two distinct bites in one session:
- A **fresh git worktree cannot run headless tests at all** until imported
  once: `run/main_scene` is a `uid://`, and with no `.godot/uid_cache.bin` the
  run aborts with "Main scene's path could not be resolved from UID" before a
  single test executes. `--headless --import` first is a required step in any
  fresh-checkout automation, not an optimisation.
- The plugin project carries a standing test asserting an autoload points at a
  script path rather than a stale UID — i.e. this class of breakage was common
  enough there to be worth a permanent test.

Kit implication: a fresh-checkout bootstrap step, and possibly a drift check
for UID-referenced autoloads.

### [GV-9] Symlinked addons create cross-repo mutation risk
- **Status:** observed
- **Class:** engine-interaction
- **Origin:** The Pattern, 2026-08-10
- **Portability:** medium — only projects consuming a plugin from a sibling repo

The Pattern reaches its narrative plugin through a **git-tracked symlink** into
a separate repo holding 39 tracked `.uid` files. Opening or importing the
consuming project can therefore rewrite files tracked by a *different* repo,
and a git worktree does **not** isolate this: the symlink is absolute, so every
worktree resolves to the same plugin source tree.

In practice the 4.7.1 import turned out clean — no `.uid` churn — but that was
only knowable because a clean-status control was recorded first. The
generalisable step is cheap: capture `git -C <other repo> status` before and
after any engine-level operation on a project with symlinked dependencies.

### [GV-11] Verify engine defaults empirically; migration guides are hypotheses
- **Status:** candidate
- **Class:** engine-interaction
- **Origin:** The Pattern, 2026-08-10
- **Portability:** high — applies to every engine upgrade

The official 4.7 migration guide's "Changed Defaults" table states Window
Stretch `mode`/`aspect` move from `disabled`/`keep` to `canvas_items`/`expand`.
That is **not** what 4.7.1 ships: probing both engines directly shows
`mode=disabled`, `aspect=keep` on each. Nothing changed.

This drove a whole high-severity risk item and a defensive code change that
turned out to be a no-op. The cost was low only because the pin was harmless;
the same misplaced confidence on a behavioural default could have produced a
real bug hunt in the wrong place.

**The cheap check:** a throwaway project plus
`ProjectSettings.property_get_revert("<setting>")` under each engine binary
settles any defaults question in about a minute. A second tell arrives for
free — Godot only persists non-default values, so if the editor *strips* a
setting you pinned, that setting is at its default.

Kit implication: for engine upgrades, treat the migration guide as a list of
things to *test*, not a list of things that are true.

### [GV-12] Verify exports by running them, not by building them
- **Status:** candidate
- **Class:** verification
- **Origin:** The Pattern, 2026-08-10
- **Portability:** high — strongest for Web, useful for every platform

An export exiting 0 with a full artifact set proves the exporter ran, not that
the game works. For the 4.7.1 Web export the stronger check cost only a few
minutes: serve the output over a local HTTP server that sets
`Cross-Origin-Opener-Policy: same-origin` and
`Cross-Origin-Embedder-Policy: require-corp` (Godot 4 web builds need
cross-origin isolation when threads are enabled), load it in a browser, confirm
the first screen renders, check the console is clean, then drive one input and
confirm the screen changes.

That last step is what separates "it painted something" from "it runs". Worth
being a standard done-criterion wherever a project ships a web build.

### [GV-10] Verification-class discipline held up under a real upgrade
- **Status:** observed
- **Class:** verification
- **Origin:** The Pattern, 2026-08-10
- **Portability:** high — this is kit process, already shipped

Worth recording as positive evidence rather than a defect. The
mechanical/observational/experiential split did real work on the 4.7.1 upgrade:
mechanical caught nothing (identical named failures), observational caught the
one thing that looked like a regression and then disproved it, and the
experiential layer correctly remained the human's to sign. The agent never had
to guess whether "looks fine" was good enough.

The one gap: the kit has no stated method for the observational layer on
*visual* work — which is what `[GV-1]` through `[GV-5]` are collectively
proposing to fill.
