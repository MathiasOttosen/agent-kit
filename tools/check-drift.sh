#!/usr/bin/env bash
# check-drift.sh — mechanical drift lint for agent-kit projects.
#
# Runs from anywhere inside a project that was instantiated with kit-sync.sh
# (this file is copied to <project>/tools/agent/check-drift.sh). Four checks:
#   1. Pointer integrity   — native configs still point at the canonical docs
#   2. Thinness budget     — native configs haven't accreted duplicated guidance
#   3. Kit-copy integrity  — kit-managed copies match .kit-manifest, with a
#                            hand-edit vs kit-updated diagnosis
#   4. Ledger/branch coherence — exp/EXP-### branches <-> open ledger entries
#
# Exits non-zero if any check fails. Run manually in Maintenance mode; also
# installed as an optional pre-commit hook (skip with --no-verify — it exists
# to be noticed, not to gate).

set -u

fail_count=0
fail() {
  echo "DRIFT: $1" >&2
  fail_count=$((fail_count + 1))
}

# Resolve project root: prefer git, fall back to script location (tools/agent/..)
script_dir="$(cd "$(dirname "$0")" && pwd)"
root="$(git rev-parse --show-toplevel 2>/dev/null || echo "$script_dir/../..")"
root="$(cd "$root" && pwd)"
cd "$root"

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

# ---------------------------------------------------------------- 1. pointers
claude_imports=(
  "@AGENTS.md"
  "@docs/agent/agent-operations.md"
  "@docs/agent/agent-context.md"
  "@docs/agent/design-context.md"
  "@docs/agent/project-architecture.md"
)
if [ -f CLAUDE.md ]; then
  for imp in "${claude_imports[@]}"; do
    grep -qF "$imp" CLAUDE.md ||
      fail "CLAUDE.md is missing import '$imp' — canonical content will not load into Claude Code"
  done
else
  fail "CLAUDE.md not found at project root"
fi

agents_paths=(
  "docs/agent/agent-operations.md"
  "docs/agent/agent-context.md"
  "docs/agent/design-context.md"
  "docs/agent/project-architecture.md"
)
if [ -f AGENTS.md ]; then
  for p in "${agents_paths[@]}"; do
    grep -qF "$p" AGENTS.md ||
      fail "AGENTS.md is missing required-reading path '$p' — Codex/OpenCode won't be directed to the canonical docs"
  done
else
  fail "AGENTS.md not found at project root"
fi

if [ -f opencode.json ]; then
  for p in "${agents_paths[@]}"; do
    grep -qF "\"$p\"" opencode.json ||
      fail "opencode.json instructions is missing '$p' — OpenCode will not load the canonical content"
  done
else
  fail "opencode.json not found at project root"
fi

# ---------------------------------------------------------------- 2. thinness
# Budgets are a tripwire, not a law. Exceeding one is the smell that guidance
# is being duplicated into a native config instead of edited in the canonical
# files. Fix: move content to the canonical docs — or consciously raise the
# budget here with a comment saying why.
agents_budget=45
claude_budget=25
if [ -f AGENTS.md ]; then
  lines=$(wc -l < AGENTS.md | tr -d ' ')
  [ "$lines" -le "$agents_budget" ] ||
    fail "AGENTS.md is $lines lines (budget: $agents_budget). Move content to the canonical docs or consciously raise the budget in this script with a comment saying why."
fi
if [ -f CLAUDE.md ]; then
  lines=$(wc -l < CLAUDE.md | tr -d ' ')
  [ "$lines" -le "$claude_budget" ] ||
    fail "CLAUDE.md is $lines lines (budget: $claude_budget). Move content to the canonical docs or consciously raise the budget in this script with a comment saying why."
fi

# ------------------------------------------ 2b. superpowers precedence marker
# Existence-only — CLAUDE.md is fillable and this block is a narrow kit-
# managed exception within it (see kit-sync.sh step 3b); full staleness
# tracking isn't worth the manifest-format change it would require.
if [ -f CLAUDE.md ]; then
  grep -q "<!-- BEGIN SUPERPOWERS PRECEDENCE" CLAUDE.md ||
    fail "CLAUDE.md is missing the SUPERPOWERS PRECEDENCE block — run kit-sync.sh, or if this project predates the feature, backfill it manually first"
fi

# ------------------------------------------------ 2c. design-context existence
# design-context.md is fillable like project-architecture.md, but unlike
# project-architecture.md it ships from a kit template (see kit-sync.sh), so
# its absence after a sync is a meaningful drift signal, not an expected gap.
dc="docs/agent/design-context.md"
[ -f "$dc" ] || fail "$dc not found — run kit-sync.sh"

# ----------------------------------------------------- 3. kit-copy integrity
# Manifest line format: <sha256>  <project-relpath>  <kit-relpath>
manifest="docs/agent/.kit-manifest"
if [ -f "$manifest" ]; then
  kit_path="$(sed -n 's/^# kit-path: //p' "$manifest" | head -1)"
  while read -r want_hash rel kit_rel; do
    [ -n "$want_hash" ] || continue
    case "$want_hash" in \#*) continue ;; esac
    if [ ! -f "$rel" ]; then
      fail "kit-managed file '$rel' is missing (listed in .kit-manifest) — run kit-sync.sh"
      continue
    fi
    have_hash="$(sha256 "$rel")"
    if [ "$have_hash" != "$want_hash" ]; then
      fail "kit-managed file '$rel' does not match .kit-manifest: project copy was hand-edited (revert it, or upstream the edit to the kit and run kit-sync.sh)"
    elif [ -n "$kit_path" ] && [ -n "$kit_rel" ] && [ -f "$kit_path/$kit_rel" ]; then
      # Project copy matches the manifest — but has the kit moved on?
      if [ "$(sha256 "$kit_path/$kit_rel")" != "$want_hash" ]; then
        fail "kit-managed file '$rel' is stale: kit updated since last sync — run kit-sync.sh"
      fi
    fi
  done < "$manifest"
else
  fail "docs/agent/.kit-manifest not found — run kit-sync.sh to (re)instantiate the kit"
fi

# ------------------------------------------------ 4. ledger/branch coherence
ledger="docs/agent/ledgers/OPEN_EXPERIMENTS.md"
if [ -f "$ledger" ] && git rev-parse --git-dir >/dev/null 2>&1; then
  # Status of an EXP id as recorded in the ledger ("" if no entry).
  exp_status() {
    awk -v id="$1" '
      /<!--/ { comment=1 } comment { if (/-->/) comment=0; next }
      $0 ~ "^## \\[" id "\\]" { found=1; next }
      found && /^\*\*|^- \*\*Status:\*\*/ && /Status:/ {
        sub(/^.*Status:\*\*[[:space:]]*/, ""); print; exit
      }
      found && /^## / { exit }
    ' "$ledger"
  }

  # Every exp/EXP-### branch (incl. worktree-checked-out) needs an open entry.
  for branch in $(git for-each-ref --format='%(refname:short)' 'refs/heads/exp/'); do
    id="$(echo "$branch" | grep -oE 'EXP-[0-9]+' | head -1)"
    [ -n "$id" ] || { fail "branch '$branch' does not carry an EXP-### id (convention: exp/EXP-###-slug)"; continue; }
    status="$(exp_status "$id")"
    if [ -z "$status" ]; then
      fail "branch '$branch' exists but $id has no entry in OPEN_EXPERIMENTS.md — the experiment was opened without its ledger entry"
    else
      case "$status" in
        open*|deferred*) : ;;
        *) fail "branch '$branch' exists but $id is marked '$status' in OPEN_EXPERIMENTS.md — resolved experiments should have their branches pruned" ;;
      esac
    fi
  done

  # Every open entry naming a Location branch needs that branch to exist.
  while IFS=$'\t' read -r heading status_line location_line; do
    echo "$status_line" | grep -qE 'Status:\*\*[[:space:]]*open' || continue
    id="$(echo "$heading" | grep -oE 'EXP-[0-9]+')"
    lb="$(echo "$location_line" | grep -oE 'exp/EXP-[0-9]+[A-Za-z0-9_-]*' | head -1)"
    [ -n "$lb" ] || continue
    git show-ref --verify --quiet "refs/heads/$lb" ||
      fail "$id is open with Location branch '$lb', but that branch does not exist — resolve the entry or restore/rename the branch"
  done < <(awk '/<!--/{c=1} c{if(/-->/)c=0; next}
                /^## \[EXP-/{id=$0} /Status:/{s=$0} /Location:/{print id "\t" s "\t" $0}' "$ledger")
elif [ ! -f "$ledger" ]; then
  fail "$ledger not found — run kit-sync.sh"
fi

# --------------------------------------------- 4b. conceptual model existence
# Existence-only — this ledger is a whiteboard, not a closed record, so no
# staleness or referential-integrity checks apply to it (see the kit's
# conceptual-model-ledger design spec).
cm_ledger="docs/agent/ledgers/CONCEPTUAL_MODEL.md"
[ -f "$cm_ledger" ] || fail "$cm_ledger not found — run kit-sync.sh"

# --------------------- 4c. experiment verification classes and attempt budgets
# OPEN_EXPERIMENTS.md entries are parsed for two things, mirroring the asset
# gate's citation discipline: (a) an experiential-class entry resolved
# without citing an existing review note; (b) an entry whose recorded
# Attempts used has reached its Attempt budget with no Pivot note recorded —
# the mechanical trace of a stop-and-present-tradeoff step being skipped.
# Neither check verifies the judgment itself, only the citation/record's
# presence, per the same "enforceable rather than honor-system" design as
# the asset gate's checks.
ledger="docs/agent/ledgers/OPEN_EXPERIMENTS.md"
if [ -f "$ledger" ]; then
  exp_field() { # exp_field <id> <label>
    awk -v id="$1" -v label="$2" '
      /<!--/ { comment=1 } comment { if (/-->/) comment=0; next }
      $0 ~ "^## \\[" id "\\]" { found=1; next }
      found && $0 ~ ("\\*\\*" label ":\\*\\*") {
        sub(/^.*\*\*[^*]+:\*\*[[:space:]]*/, ""); print; exit
      }
      found && /^## / { exit }
    ' "$ledger"
  }
  exp_body() { # exp_body <id> — full entry text, for free-text citation scans
    awk -v id="$1" '
      /<!--/ { comment=1 } comment { if (/-->/) comment=0; next }
      $0 ~ "^## \\[" id "\\]" { found=1; next }
      found && /^## / { exit }
      found { print }
    ' "$ledger"
  }
  exp_field_block() { # exp_field_block <id> <label> — field value incl. wrapped continuation lines
    awk -v id="$1" -v label="$2" '
      /<!--/ { comment=1 } comment { if (/-->/) comment=0; next }
      $0 ~ "^## \\[" id "\\]" { found=1; next }
      found && capturing {
        if ($0 ~ /^- \*\*/ || $0 ~ /^## /) { exit }
        print; next
      }
      found && $0 ~ ("^- \\*\\*" label ":\\*\\*") {
        sub(/^- \*\*[^*]+:\*\*[[:space:]]*/, ""); print; capturing=1; next
      }
      found && /^## / { exit }
    ' "$ledger"
  }
  for id in $(grep -oE '^## \[EXP-[0-9]+\]' "$ledger" | grep -oE 'EXP-[0-9]+'); do
    status="$(exp_field "$id" Status)"
    vclass="$(exp_field "$id" "Verification class")"
    body="$(exp_body "$id")"
    case "$status" in
      resolved*)
        case "$vclass" in
          experiential*)
            resolution="$(exp_field_block "$id" "Resolution note")"
            note_path="$(printf '%s\n' "$resolution" | grep -oE 'docs/agent/reviews/[A-Za-z0-9._-]+\.md' | head -1)"
            if [ -z "$note_path" ]; then
              fail "$id is experiential-class and resolved but its resolution does not cite a review note (docs/agent/reviews/*.md)"
            elif [ ! -f "$note_path" ]; then
              fail "$id cites review note '$note_path' but that file does not exist"
            fi
            ;;
        esac
        ;;
    esac
    budget="$(exp_field "$id" "Attempt budget" | grep -oE '^[0-9]+')"
    used="$(exp_field "$id" "Attempts used" | grep -oE '^[0-9]+')"
    if [ -n "$budget" ] && [ -n "$used" ] && [ "$used" -ge "$budget" ]; then
      printf '%s\n' "$body" | grep -q '\*\*Pivot note:\*\*' ||
        fail "$id has used $used/$budget attempts (budget exhausted) with no Pivot note recorded — stop-and-present-tradeoff was skipped"
    fi
  done
fi

# -------------------------------------------------------- 5. asset gate
# ASSET_LEDGER.md entries are parsed for three things: (a) a non-superseded
# entry's recorded asset path must exist on disk — a mechanical drift signal
# distinguishing a real gap from a stale record; (b) an `accepted` entry's
# Experiential verification field must cite a review note; (c) that cited
# file must actually exist. None of this verifies the judgment itself —
# only the citation's presence and the cited file's existence, per the
# spec's explicit "enforceable rather than honor-system" design.
as_ledger="docs/agent/ledgers/ASSET_LEDGER.md"
if [ -f "$as_ledger" ]; then
  as_field() { # as_field <id> <label>
    awk -v id="$1" -v label="$2" '
      /<!--/ { comment=1 } comment { if (/-->/) comment=0; next }
      $0 ~ "^## \\[" id "\\]" { found=1; next }
      found && $0 ~ ("\\*\\*" label ":\\*\\*") {
        sub(/^.*\*\*[^*]+:\*\*[[:space:]]*/, ""); print; exit
      }
      found && /^## / { exit }
    ' "$as_ledger"
  }
  for id in $(grep -oE '^## \[AS-[0-9]+\]' "$as_ledger" | grep -oE 'AS-[0-9]+'); do
    status="$(as_field "$id" Status)"
    case "$status" in
      superseded*) : ;; # asset may legitimately be gone
      *)
        whatitis="$(as_field "$id" "What it is")"
        path="$(printf '%s\n' "$whatitis" | grep -oE '`[^`]+`' | head -1 | tr -d '`')"
        if [ -n "$path" ] && [ ! -e "$path" ]; then
          fail "$id (status: $status) references asset path '$path' which does not exist on disk"
        fi
        ;;
    esac
    case "$status" in
      accepted*)
        exp="$(as_field "$id" "Experiential verification")"
        echo "$exp" | grep -q '^accepted' ||
          fail "$id has Status: accepted but its Experiential verification field does not itself state accepted"
        note_path="$(printf '%s\n' "$exp" | grep -oE 'docs/agent/reviews/[A-Za-z0-9._-]+\.md' | head -1)"
        if [ -z "$note_path" ]; then
          fail "$id is accepted but its Experiential verification field does not cite a review note (docs/agent/reviews/*.md)"
        elif [ ! -f "$note_path" ]; then
          fail "$id cites review note '$note_path' but that file does not exist"
        fi
        ;;
    esac
  done
else
  fail "$as_ledger not found — run kit-sync.sh"
fi

# ------------------------------------------------ 5b. ensemble registry existence
# Existence-only — like CONCEPTUAL_MODEL.md, this registry carries no
# closure semantics to lint; only its presence matters mechanically.
ensembles="docs/agent/ensembles.md"
[ -f "$ensembles" ] || fail "$ensembles not found — run kit-sync.sh"

# ------------------------------------------------ 5c. instruments registry existence
# Existence-only — like ensembles.md, this registry carries no closure
# semantics to lint; only its presence matters mechanically.
instruments="docs/agent/instruments.md"
[ -f "$instruments" ] || fail "$instruments not found — run kit-sync.sh"

# -------------------------------------------------------------------- result
if [ "$fail_count" -gt 0 ]; then
  echo "check-drift: $fail_count issue(s) found." >&2
  exit 1
fi
echo "check-drift: OK"
