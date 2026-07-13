# Kit/Policy Decoupling — Foundation Layer Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Split `agent-kit`'s canonical docs and tooling so design philosophy
and AI-usage response policy move from kit-wide defaults into a new
per-project `docs/agent/design-context.md`, with `kit-sync.sh` and
`check-drift.sh` wired to scaffold and lint it.

**Architecture:** The two canonical kit docs (`docs/agent-context.md`,
`docs/agent-operations.md`) are edited to strip project-specific philosophy
and response-mapping content, replacing it with pointers to a new fillable
per-project file. The three native-config templates
(`templates/AGENTS.md`, `templates/CLAUDE.md`, `templates/opencode.json`) and
both kit tools (`tools/kit-sync.sh` scaffolding, `tools/check-drift.sh`
linting) are updated to treat `design-context.md` exactly like the kit's
existing fillable-file class (`AGENTS.md`/`CLAUDE.md`/the four ledgers):
created once by sync, never overwritten, its presence and pointer wiring
checked mechanically thereafter.

**Tech Stack:** Bash (`kit-sync.sh`, `check-drift.sh`), Markdown (canonical
docs, templates), JSON (`opencode.json`). No application runtime — this repo
ships text and shell tooling only. There is no unit-test framework; every
task's tests are shell assertions the implementer runs directly (`grep`,
`bash -n`, running the tools themselves against a scratch fixture project),
matching the verification style already used by `check-drift.sh` and the
existing `docs/superpowers/specs/2026-07-07-conceptual-model-ledger-design.md`
validation approach.

## Global Constraints

- **Line budgets are a tripwire, not a law.** `templates/AGENTS.md` must stay
  ≤45 lines and `templates/CLAUDE.md` ≤25 lines unless a task consciously
  raises the budget in `tools/check-drift.sh` with a comment explaining why
  (`tools/check-drift.sh:82-93`). This plan's edits must fit under the
  existing budgets without raising them.
- **Kit-managed files are edited only in the kit repo, never in a project
  copy.** All edits in this plan happen in `agent-kit` itself; nothing here
  touches an instantiated project.
- **Fillable files are create-if-absent only.** `kit-sync.sh` must never
  overwrite an existing project file for anything in its `fillable_src`/
  `fillable_dst` arrays — `design-context.md` joins that array and inherits
  that guarantee; do not special-case it.
- **Work happens on a feature branch, never main.** Branch: `feat/kit-policy-decoupling`.
- **No unilateral deletion.** Nothing in this plan deletes existing ledger
  entries, template files, or historical spec content; `agent-coworking-requirements.md`
  and `agent-coworking-implementation-plan.md` (frozen root-level docs) are not
  touched by this plan.

---

## Task 1: Remove Part 1 and reduce Part 2 in `docs/agent-context.md`

**Files:**
- Modify: `docs/agent-context.md:19-197` (Part 1 in full; Part 2's table, hard
  rules, and fallback test)

**Interfaces:**
- Consumes: nothing from other tasks in this plan.
- Produces: the string `"Design philosophy is project-supplied"` now present
  in the file (Task 4 and Task 6 do not depend on this exact string, but later
  plans referencing "the kit's project-layer pointer" mean this sentence).
  Part 3 (`# Part 3: Document Confidence and Mode Discipline`, currently lines
  201-241) is untouched — verified explicitly in this task's test.

- [x] **Step 1: Write the verification script and confirm it fails against current content**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
bash -c '
old_present=0
new_present=0
grep -q "The player should progress by improving their model of the world" docs/agent-context.md && old_present=1
grep -q "avoid entirely for shipped output" docs/agent-context.md && old_present=1
grep -q "AI-assisted exploration only, never as final asset" docs/agent-context.md && old_present=1
grep -qF "Design philosophy is project-supplied" docs/agent-context.md && new_present=1
grep -q "Mandatory Mode declaration" docs/agent-context.md || { echo "FAIL: Part 3 missing"; exit 1; }
if [ "$old_present" = 1 ] && [ "$new_present" = 0 ]; then
  echo "EXPECTED-FAIL: old content still present, new pointer absent"
  exit 1
fi
echo "UNEXPECTED-PASS"
'
```
Expected: `EXPECTED-FAIL: old content still present, new pointer absent` (exit 1) —
this confirms the assertions are meaningful before the edit lands.

- [x] **Step 2: Replace Part 1 (lines 19-137) with a project-layer pointer**

Replace the entire block from `# Part 1: Design Philosophy` (line 21) through
the blank line immediately before `# Part 2: AI-Usage Tiers and Disclosure
Stance` (through line 137) with:

```markdown
# Part 1: Design Philosophy — Project-Supplied

Design philosophy is project-supplied, not universal to this kit. Each
project (or project series) states its own manifesto, design metric, and
sense of what a game *should be* in `docs/agent/design-context.md` — created
via the kit's project inception flow, not shipped as a kit default. Two
existing projects, The Pattern and Runes of the Claimants, share one such
philosophy (curiosity-driven traversal, "unknown ≠ random," minimal
presentation); it lives in their `design-context.md`, not here.

This kit remains opinionated about *process* — how decisions get made, how
risk gets tracked, how Mode governs confidence (Part 3) — regardless of what
any given project is trying to build. It has deliberately stopped being
opinionated about what a game should be.
```

- [x] **Step 3: Reduce Part 2's tier table to remove prescriptive response language**

Locate the table starting at (pre-edit) line 152 and replace it in full with:

```markdown
## The tiers

| Tier | Domain | Disclosure | Notes |
|---|---|---|---|
| 0 | Infrastructure — code, build pipelines, tests, CI, docs | None expected | Invisible to players. |
| 1 | Design/systems reasoning — mechanics, architecture, world logic discussed with an agent | None expected | Authorship of decisions stays mine regardless of tool used to think them through. |
| 2 | Sound — ambient, SFX, adaptive layers | **Required** | Signature/thematic music carries materially higher reputational risk than generic ambient/SFX if it defines the game's public identity — an internal gradient a project may choose to reflect in its own response mapping. |
| 3 | Final visual art — key art, character art, pixel art | **Required** | Highest reputational risk and lowest reversibility once suspected, regardless of accuracy of the suspicion. |
| 4 | Narrative/worldbuilding text — anything that constitutes authored world-truth | **Required**; treat as a design-integrity issue first, reputational issue second | Narrative content risks introducing interpretive noise into a world whose coherence depends on there being one authored truth — the specific risk a project's own coherence criterion, if it states one, exists to catch. |
```

- [x] **Step 4: Rewrite the two hard rules to separate tracking from response**

Replace the `## Two hard rules` section with:

```markdown
## Two hard rules

- **Disclosure applies at Tier 2 and above.** Not blanket disclosure of every
  tool used — disclosure scoped to what a player would recognize as touching
  craft or authorship. What actually gets disclosed, and how, is the
  project's own disclosure stance (`design-context.md`); this rule only fixes
  the floor of what must be *tracked*.
- **Private/prototype status does not reduce the tier or waive tracking.** It
  changes the *timeline* of any obligation the project's own response mapping
  attaches to a tier, not whether the tier's tracking obligation exists.
  Tracking mechanics are specified in `agent-operations.md`.
```

- [x] **Step 5: Rewrite the fallback test to remove the hardcoded "Tier 3/4 caution" response**

Replace the closing section (`## The underlying test, for anything that
doesn't cleanly fit a tier`) so its last line reads:

```markdown
If either answer trends toward "craft" or "yes, risks coherence," classify
the artifact at Tier 3/4 even if it isn't literally art or narrative text —
what response that classification carries is the project's own response
mapping (`agent-operations.md` §3), not this document's concern.
```

(Only the final paragraph changes; the two numbered questions above it are
unchanged — copy them forward as-is.)

- [x] **Step 6: Re-run the verification script**

Run: the same script from Step 1.
Expected:
```
UNEXPECTED-PASS
```
(The script's own naming is inverted from its purpose — "UNEXPECTED-PASS" here
means the *edit* succeeded: old content is gone, the new pointer is present,
and Part 3 is intact. Confirm the exit code is 0.)

- [x] **Step 7: Commit**

```bash
git add docs/agent-context.md
git commit -m "docs: decouple design philosophy and response mapping out of agent-context.md"
```

---

## Task 2: Decouple response mapping out of `docs/agent-operations.md`

**Files:**
- Modify: `docs/agent-operations.md:23-39` (§2 Shared Decision Rule, closing
  line) and `docs/agent-operations.md:40-64` (§3, full section)

**Interfaces:**
- Consumes: nothing from Task 1 (independent; both reference the same concept
  but neither's exact string is grepped by the other).
- Produces: heading `## 3. Policy Consultation Mechanism` and the string
  `docs/agent/design-context.md`, which Task 6's `check-drift.sh` edit will
  reference by file path only (not by heading text) — no coupling risk.

- [x] **Step 1: Write the verification script and confirm it fails against current content**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
bash -c '
grep -q "anything crossing a Tier 2+ boundary" docs/agent-operations.md || { echo "FAIL: old §2 text missing before edit"; exit 1; }
grep -q "## 3. Tier Response Mapping" docs/agent-operations.md || { echo "FAIL: old §3 heading missing before edit"; exit 1; }
if grep -q "## 3. Policy Consultation Mechanism" docs/agent-operations.md; then
  echo "UNEXPECTED-PASS"
  exit 0
fi
echo "EXPECTED-FAIL: new heading not present yet"
exit 1
'
```
Expected: `EXPECTED-FAIL: new heading not present yet` (exit 1).

- [x] **Step 2: Reword §2's closing line**

Replace the final paragraph of §2 (currently: `"Real cost" includes, at
minimum: work that is difficult or slow to reverse, work that other
unfinished work would come to depend on, and anything crossing a Tier 2+
boundary.`) with:

```markdown
"Real cost" includes, at minimum: work that is difficult or slow to reverse,
work that other unfinished work would come to depend on, and anything the
active project's `design-context.md` marks as escalation-worthy under its own
response mapping (see §3).
```

- [x] **Step 3: Replace §3 in full**

Replace the entire `## 3. Tier Response Mapping` section with:

```markdown
## 3. Policy Consultation Mechanism

Tiers are advisory consequence surfaced during reasoning, not permissions to
check before acting. What response a tier carries — no flagging, flag-and-
proceed, or pause-and-present-tradeoff — is not fixed by this document. It is
declared per project (or project series) in that project's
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
text (mid-inception; see the kit's project inception flow) defaults to
pause-and-present-tradeoff for anything Tier 2 or above until it is filled —
an unfilled policy is not permission.
```

- [x] **Step 4: Re-run the verification script**

Run: the same script from Step 1.
Expected:
```
UNEXPECTED-PASS
```
(Confirm exit code 0 — meaning both old strings are gone from their old form
and the new heading is present. Also spot-check the old strings are actually
gone: `grep -q "anything crossing a Tier 2+ boundary" docs/agent-operations.md`
must now fail, and `grep -q "## 3. Tier Response Mapping" docs/agent-operations.md`
must now fail. Add these two checks to confirm before committing.)

```bash
grep -q "anything crossing a Tier 2+ boundary" docs/agent-operations.md && echo "FAIL: old §2 text still present"
grep -q "## 3. Tier Response Mapping" docs/agent-operations.md && echo "FAIL: old §3 heading still present"
grep -qF "docs/agent/design-context.md" docs/agent-operations.md || echo "FAIL: new pointer missing"
```
Expected: no output (all three checks pass silently).

- [x] **Step 5: Commit**

```bash
git add docs/agent-operations.md
git commit -m "docs: replace hardcoded tier response mapping with policy consultation mechanism"
```

---

## Task 3: Create `templates/design-context.md`

**Files:**
- Create: `templates/design-context.md`
- Modify: `README.md` (Contents section, templates/ listing)

**Interfaces:**
- Consumes: nothing.
- Produces: file `templates/design-context.md` containing exactly these five
  section headers (Task 4, 5, 6, and 7 depend on this file existing at this
  path — none depend on its prose content):
  `## Design Philosophy`, `## AI-Usage Response Mapping`,
  `## Disclosure Stance`, `## Fidelity Band`, `## Identity-Defining Assets`.

- [x] **Step 1: Write the verification script and confirm it fails (file doesn't exist yet)**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/design-context.md && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: file does not exist yet"
```
Expected: `EXPECTED-FAIL: file does not exist yet`.

- [x] **Step 2: Create the template**

Create `templates/design-context.md`:

```markdown
# Design Context — <PROJECT NAME>

This is the project-layer counterpart to the kit's `agent-context.md`. Where
the kit stays deliberately design-agnostic, this file carries everything
`agent-context.md`'s Part 1 used to assert as universal: this project's (or
project series') design philosophy, and how strictly it treats AI-generated
content. Filled during the project's inception flow — see the kit's
`README.md` — and never overwritten by `kit-sync.sh` once it exists.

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
```

- [x] **Step 3: Add the file to the README's Contents listing**

In `README.md`, in the `templates/` block of the Contents section (currently
listing `AGENTS.md`, `CLAUDE.md`, `opencode.json`, `ledgers/`,
`mode-contracts/`, `claude-commands/mode/`, `opencode-agents/`), add a line
immediately after the `CLAUDE.md` line:

```
  design-context.md       thin per-project design-philosophy + AI-policy template (fill <placeholders>)
```

- [x] **Step 4: Re-run the verification script and check all five headers**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
test -f templates/design-context.md && echo "file exists"
for h in "## Design Philosophy" "## AI-Usage Response Mapping" "## Disclosure Stance" "## Fidelity Band" "## Identity-Defining Assets"; do
  grep -qF "$h" templates/design-context.md || echo "MISSING: $h"
done
grep -qF "design-context.md" README.md || echo "MISSING: README Contents entry"
```
Expected:
```
file exists
```
(no `MISSING:` lines).

- [x] **Step 5: Commit**

```bash
git add templates/design-context.md README.md
git commit -m "feat: add design-context.md template for per-project design philosophy and AI policy"
```

---

## Task 4: Wire native-config templates to require `design-context.md`

**Files:**
- Modify: `templates/AGENTS.md` (full replacement, 24 → 28 lines)
- Modify: `templates/CLAUDE.md:1-4` (add one `@import` line)
- Modify: `templates/opencode.json:3-7` (add one array entry)

**Interfaces:**
- Consumes: Task 3's file path `docs/agent/design-context.md` (the
  project-relative destination path design-context.md will land at once
  synced — this is what all three configs must point to).
- Produces: the exact strings `docs/agent/design-context.md` (in AGENTS.md
  and opencode.json) and `@docs/agent/design-context.md` (in CLAUDE.md) —
  Task 6 greps for these two exact forms.

- [x] **Step 1: Write the verification script and confirm it fails**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
bash -c '
fail=0
grep -qF "docs/agent/design-context.md" templates/AGENTS.md || { echo "EXPECTED-FAIL: AGENTS.md missing pointer"; fail=1; }
grep -qF "@docs/agent/design-context.md" templates/CLAUDE.md || { echo "EXPECTED-FAIL: CLAUDE.md missing import"; fail=1; }
grep -qF "\"docs/agent/design-context.md\"" templates/opencode.json || { echo "EXPECTED-FAIL: opencode.json missing entry"; fail=1; }
[ "$fail" = 1 ] && exit 1
echo "UNEXPECTED-PASS"
'
```
Expected: all three `EXPECTED-FAIL` lines print (exit 1).

- [x] **Step 2: Replace `templates/AGENTS.md` in full**

```markdown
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
```

- [x] **Step 3: Add the import line to `templates/CLAUDE.md`**

Insert a new line 5 (`@docs/agent/design-context.md`) after the existing
`@docs/agent/agent-context.md` line and before `@docs/agent/project-architecture.md`,
so the top of the file reads:

```
@AGENTS.md
@docs/agent/agent-operations.md
@docs/agent/agent-context.md
@docs/agent/design-context.md
@docs/agent/project-architecture.md
```

(Everything from the blank line and `# Claude Code specifics` onward, including
the `SUPERPOWERS PRECEDENCE` block, is unchanged.)

- [x] **Step 4: Add the entry to `templates/opencode.json`**

```json
{
  "$schema": "https://opencode.ai/config.json",
  "instructions": [
    "docs/agent/agent-operations.md",
    "docs/agent/agent-context.md",
    "docs/agent/design-context.md",
    "docs/agent/project-architecture.md"
  ]
}
```

- [x] **Step 5: Re-run the verification script**

Run: the same script from Step 1.
Expected:
```
UNEXPECTED-PASS
```
Also confirm line-budget compliance:
```bash
wc -l templates/AGENTS.md templates/CLAUDE.md
python3 -c "import json; json.load(open('templates/opencode.json'))" && echo "opencode.json: valid JSON"
```
Expected: `templates/AGENTS.md` ≤ 45 lines (should read 28), `templates/CLAUDE.md`
≤ 25 lines (should read 22), and `opencode.json: valid JSON`.

- [x] **Step 6: Commit**

```bash
git add templates/AGENTS.md templates/CLAUDE.md templates/opencode.json
git commit -m "feat: point native-config templates at design-context.md"
```

---

## Task 5: Wire `tools/kit-sync.sh` to scaffold `design-context.md`

**Files:**
- Modify: `tools/kit-sync.sh:122-139` (`fillable_src`/`fillable_dst` arrays)

**Interfaces:**
- Consumes: Task 3's `templates/design-context.md` (source file must exist for
  the array entry to copy real content).
- Produces: a fixture project directory containing
  `docs/agent/design-context.md` after sync — Task 6 and Task 7 exercise this.

- [x] **Step 1: Set up a scratch fixture project and confirm the dry run doesn't mention the new file**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-fixture
mkdir -p /tmp/agent-kit-fixture
tools/kit-sync.sh --dry-run /tmp/agent-kit-fixture | grep -i "design-context" && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: design-context.md not in dry-run output yet"
```
Expected: `EXPECTED-FAIL: design-context.md not in dry-run output yet`.

- [x] **Step 2: Add the entry to the fillable arrays**

In `tools/kit-sync.sh`, the `fillable_src`/`fillable_dst` arrays currently read:

```bash
fillable_src=(
  "templates/AGENTS.md"
  "templates/CLAUDE.md"
  "templates/opencode.json"
  "templates/ledgers/PLACEHOLDER_DEBT.md"
  "templates/ledgers/OPEN_EXPERIMENTS.md"
  "templates/ledgers/INPUT_WORKAROUNDS.md"
  "templates/ledgers/CONCEPTUAL_MODEL.md"
)
fillable_dst=(
  "AGENTS.md"
  "CLAUDE.md"
  "opencode.json"
  "docs/agent/ledgers/PLACEHOLDER_DEBT.md"
  "docs/agent/ledgers/OPEN_EXPERIMENTS.md"
  "docs/agent/ledgers/INPUT_WORKAROUNDS.md"
  "docs/agent/ledgers/CONCEPTUAL_MODEL.md"
)
```

Replace with:

```bash
fillable_src=(
  "templates/AGENTS.md"
  "templates/CLAUDE.md"
  "templates/opencode.json"
  "templates/design-context.md"
  "templates/ledgers/PLACEHOLDER_DEBT.md"
  "templates/ledgers/OPEN_EXPERIMENTS.md"
  "templates/ledgers/INPUT_WORKAROUNDS.md"
  "templates/ledgers/CONCEPTUAL_MODEL.md"
)
fillable_dst=(
  "AGENTS.md"
  "CLAUDE.md"
  "opencode.json"
  "docs/agent/design-context.md"
  "docs/agent/ledgers/PLACEHOLDER_DEBT.md"
  "docs/agent/ledgers/OPEN_EXPERIMENTS.md"
  "docs/agent/ledgers/INPUT_WORKAROUNDS.md"
  "docs/agent/ledgers/CONCEPTUAL_MODEL.md"
)
```

- [x] **Step 3: Re-run the dry run against the same fixture**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh --dry-run /tmp/agent-kit-fixture | grep "design-context"
```
Expected:
```
create  docs/agent/design-context.md (fill <placeholders> after sync)
```

- [x] **Step 4: Run a real sync and confirm the file lands with matching content**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh /tmp/agent-kit-fixture
diff templates/design-context.md /tmp/agent-kit-fixture/docs/agent/design-context.md && echo "MATCH"
```
Expected:
```
kit-sync: done → /tmp/agent-kit-fixture
MATCH
```

- [x] **Step 5: Confirm sync never overwrites an already-filled file**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
echo "# Hand-filled content, must survive" > /tmp/agent-kit-fixture/docs/agent/design-context.md
tools/kit-sync.sh /tmp/agent-kit-fixture
cat /tmp/agent-kit-fixture/docs/agent/design-context.md
```
Expected:
```
kit-sync: done → /tmp/agent-kit-fixture
# Hand-filled content, must survive
```

- [x] **Step 6: Commit**

```bash
git add tools/kit-sync.sh
git commit -m "feat: scaffold design-context.md via kit-sync.sh (create-if-absent)"
```

---

## Task 6: Wire `tools/check-drift.sh` to lint the new pointer and file

**Files:**
- Modify: `tools/check-drift.sh:39-52` (`claude_imports` array)
- Modify: `tools/check-drift.sh:54-66` (`agents_paths` array — shared by the
  `AGENTS.md` and `opencode.json` checks)
- Modify: `tools/check-drift.sh` (new existence-only check block, placed after
  §1's pointer checks)

**Interfaces:**
- Consumes: Task 4's exact pointer strings (`@docs/agent/design-context.md`,
  `docs/agent/design-context.md`) and Task 5's destination path.
- Produces: a `check-drift.sh` that fails with a stated reason when
  `design-context.md` or its pointers are missing, and passes when they are
  present — exercised end-to-end in Task 7.

- [x] **Step 1: Confirm the script is valid bash before editing**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
bash -n tools/check-drift.sh && echo "syntax OK"
```
Expected: `syntax OK`.

- [x] **Step 2: Run check-drift.sh against the Task 5 fixture and confirm it does NOT yet catch a missing design-context.md**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -f /tmp/agent-kit-fixture/docs/agent/design-context.md
(cd /tmp/agent-kit-fixture && git init -q 2>/dev/null; bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh 2>&1) | grep -i "design-context" && echo "UNEXPECTED-PASS" || echo "EXPECTED-FAIL: no check for design-context.md yet"
```
Expected: `EXPECTED-FAIL: no check for design-context.md yet`.

- [x] **Step 3: Add `design-context.md` to `claude_imports`**

Replace:

```bash
claude_imports=(
  "@AGENTS.md"
  "@docs/agent/agent-operations.md"
  "@docs/agent/agent-context.md"
  "@docs/agent/project-architecture.md"
)
```

with:

```bash
claude_imports=(
  "@AGENTS.md"
  "@docs/agent/agent-operations.md"
  "@docs/agent/agent-context.md"
  "@docs/agent/design-context.md"
  "@docs/agent/project-architecture.md"
)
```

- [x] **Step 4: Add `design-context.md` to `agents_paths`**

Replace:

```bash
agents_paths=(
  "docs/agent/agent-operations.md"
  "docs/agent/agent-context.md"
  "docs/agent/project-architecture.md"
)
```

with:

```bash
agents_paths=(
  "docs/agent/agent-operations.md"
  "docs/agent/agent-context.md"
  "docs/agent/design-context.md"
  "docs/agent/project-architecture.md"
)
```

(This single array is consumed by both the `AGENTS.md` loop and the
`opencode.json` loop later in the script — no separate edit needed for the
opencode check.)

- [x] **Step 5: Add an existence-only check for `design-context.md`**

Immediately after the closing of section "2b. superpowers precedence marker"
(before "3. kit-copy integrity"), insert:

```bash
# ------------------------------------------------ 2c. design-context existence
# design-context.md is fillable like project-architecture.md, but unlike
# project-architecture.md it ships from a kit template (see kit-sync.sh), so
# its absence after a sync is a meaningful drift signal, not an expected gap.
dc="docs/agent/design-context.md"
[ -f "$dc" ] || fail "$dc not found — run kit-sync.sh"
```

- [x] **Step 6: Confirm syntax, then re-run against the fixture with the file still missing**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
bash -n tools/check-drift.sh && echo "syntax OK"
(cd /tmp/agent-kit-fixture && bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh 2>&1)
```
Expected: `syntax OK`, followed by output containing:
```
DRIFT: docs/agent/design-context.md not found — run kit-sync.sh
```
and a non-zero exit (confirm with `echo $?` showing a value other than 0).

- [x] **Step 7: Restore the file via sync and confirm check-drift.sh now passes on this specific check**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh /tmp/agent-kit-fixture
(cd /tmp/agent-kit-fixture && bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh 2>&1) | grep -i "design-context"
```
Expected: no output (the design-context-specific failure line is gone; other,
unrelated drift failures from the minimal fixture — e.g. missing `.kit-manifest`
entries for files not yet created in this fixture — are out of scope for this
task and are addressed in Task 7's full walkthrough).

- [x] **Step 8: Commit**

```bash
git add tools/check-drift.sh
git commit -m "feat: lint design-context.md pointer wiring and existence in check-drift.sh"
```

---

## Task 7: End-to-end fixture verification

**Files:** none modified — this task only exercises Tasks 1-6 together
against a clean fixture project to confirm the whole foundation layer is
internally consistent.

**Interfaces:**
- Consumes: every artifact produced by Tasks 1-6.
- Produces: nothing persisted in the repo; a disposable fixture under `/tmp`.

- [x] **Step 1: Build a fully clean fixture from scratch**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
rm -rf /tmp/agent-kit-fixture-clean
mkdir -p /tmp/agent-kit-fixture-clean
cd /tmp/agent-kit-fixture-clean
git init -q
tools_dir=/Users/kognido/game-dev/kognido-studio/tools/agent-kit
"$tools_dir/tools/kit-sync.sh" --dry-run /tmp/agent-kit-fixture-clean
```
Expected: dry-run output lists `create` for `AGENTS.md`, `CLAUDE.md`,
`opencode.json`, `docs/agent/design-context.md`, all four ledgers, and the
kit-managed copies (`docs/agent/agent-context.md`, `docs/agent/agent-operations.md`,
`tools/agent/check-drift.sh`, mode command/agent files) — confirm
`docs/agent/design-context.md` appears exactly once in the `create` list.

- [x] **Step 2: Run the real sync**

Run:
```bash
cd /Users/kognido/game-dev/kognido-studio/tools/agent-kit
tools/kit-sync.sh /tmp/agent-kit-fixture-clean
```
Expected: `kit-sync: done → /tmp/agent-kit-fixture-clean`.

- [x] **Step 3: Run check-drift.sh and confirm a full pass**

Run:
```bash
cd /tmp/agent-kit-fixture-clean
git add -A
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh
echo "exit: $?"
```
Expected: `check-drift: OK` and `exit: 0`.

(If any *unrelated* pre-existing check fails — for example the
`project-architecture.md` pointer check, since this plan does not create that
file — that is expected per the kit's existing design (§README: "grow
`docs/agent/project-architecture.md` from the first Deliberation sessions");
confirm the failure is specifically that pre-existing gap and not anything
introduced by this plan, then create an empty placeholder
`docs/agent/project-architecture.md` in the fixture only, to isolate the
result, and re-run.)

- [x] **Step 4: Confirm the drift check actually fires — delete the file and re-check**

Run:
```bash
cd /tmp/agent-kit-fixture-clean
rm docs/agent/design-context.md
bash /Users/kognido/game-dev/kognido-studio/tools/agent-kit/tools/check-drift.sh
echo "exit: $?"
```
Expected: output includes `DRIFT: docs/agent/design-context.md not found —
run kit-sync.sh` and a non-zero exit code.

- [x] **Step 5: Confirm the pointer check fires independently — restore the file but strip the CLAUDE.md import**

Run:
```bash
cd /tmp/agent-kit-fixture-clean
tools_dir=/Users/kognido/game-dev/kognido-studio/tools/agent-kit
"$tools_dir/tools/kit-sync.sh" /tmp/agent-kit-fixture-clean
sed -i.bak '/@docs\/agent\/design-context.md/d' CLAUDE.md
bash "$tools_dir/tools/check-drift.sh"
echo "exit: $?"
mv CLAUDE.md.bak CLAUDE.md
```
Expected: output includes
`DRIFT: CLAUDE.md is missing import '@docs/agent/design-context.md' — canonical content will not load into Claude Code`
and a non-zero exit code.

- [x] **Step 6: Clean up the fixture**

Run:
```bash
rm -rf /tmp/agent-kit-fixture /tmp/agent-kit-fixture-clean
```

No commit for this task — it is verification only, and its fixtures are
disposable and outside the repo.

---

## Self-Review

**1. Spec coverage** (against `docs/superpowers/specs/2026-07-13-kit-policy-decoupling-and-asset-gate.md`
§1 "The layer split," restricted to what this plan claims to cover):
- Part 1 removed from `agent-context.md`, replaced with project-layer pointer → Task 1. ✓
- Part 2 reduced to taxonomy + tracking obligation, response mapping stripped → Task 1. ✓
- `agent-operations.md` §2 decision-rule rewording → Task 2. ✓
- `agent-operations.md` §3 becomes policy-consultation mechanism → Task 2. ✓
- New `design-context.md` template with all five documented fields (manifesto,
  response mapping, disclosure stance, fidelity band, identity-defining
  assets) → Task 3. ✓
- AGENTS.md/CLAUDE.md/opencode.json required-reading wiring → Task 4. ✓
- `kit-sync.sh` fillable-array wiring, create-if-absent semantics preserved →
  Task 5. ✓
- `check-drift.sh` pointer + existence checks → Task 6. ✓
- End-to-end confirmation the whole layer is coherent → Task 7. ✓

**Explicitly out of scope for this plan** (belongs to later plans per the
dependency ordering agreed before writing this plan): `ASSET_LEDGER.md` /
`PD-###` → `AS-###` migration, gate lifecycle, ensembles/review notes,
instruments registry, `EXP-###` verification classes, tunable-constant rule,
the preset library under `templates/design-contexts/`, the inception-flow
shape decision, and any edits inside `the_pattern` or `runes_of_the_claimants`
themselves. None of those are touched by any task above.

**2. Placeholder scan:** no `TBD`/`TODO`/"add appropriate" language in any
step; every step shows complete file content or an exact command with exact
expected output.

**3. Type/interface consistency:** the destination path `docs/agent/design-context.md`
is identical across Task 3 (README mention), Task 4 (all three configs), Task 5
(`kit-sync.sh` dst array), Task 6 (`check-drift.sh` checks), and Task 7 (fixture
verification) — checked by re-reading each occurrence while writing this plan.
The two pointer *forms* are intentionally different by design (`@docs/agent/design-context.md`
for Claude Code's import syntax vs. the bare path for `AGENTS.md`/`opencode.json`)
and each task's grep uses the correct form for its file.

---

*Plan complete and saved to `docs/superpowers/plans/2026-07-13-kit-policy-decoupling-foundation.md`.*
