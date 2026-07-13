#!/usr/bin/env bash
# kit-sync.sh — instantiate or update the agent-kit in a project.
#
# Usage: kit-sync.sh [--dry-run] <project-path>
#
# What it does, idempotently:
#   1. Regenerates the three mode-file sets in the kit's templates/ from
#      templates/mode-contracts/ (single source for contract text).
#   2. Kit-managed files (always overwritten in the project):
#        docs/agent/agent-context.md, docs/agent/agent-operations.md,
#        docs/agent/inception-checklist.md, .claude/commands/mode/*.md,
#        .opencode/agent/*.md, tools/agent/check-drift.sh
#   3. Fillable/accumulating files (created only if absent — never clobbers
#      filled placeholders or ledger entries):
#        AGENTS.md, CLAUDE.md, opencode.json, docs/agent/design-context.md,
#        docs/agent/ensembles.md, docs/agent/instruments.md,
#        docs/agent/reviews/README.md, docs/agent/ledgers/*.md
#      Exception: CLAUDE.md's <!-- BEGIN SUPERPOWERS PRECEDENCE --> block is
#      kit-managed like the mode contracts above — refreshed in place on
#      every sync if the block is already present; everything else in an
#      existing CLAUDE.md is left untouched. New projects get the block for
#      free (it ships inside templates/CLAUDE.md); projects instantiated
#      before this existed need a one-time manual backfill.
#   4. Writes docs/agent/.kit-manifest (sha256 per kit-managed file) so
#      check-drift.sh can distinguish hand-edits from kit updates.
#   5. Installs Codex mode prompts to ~/.codex/prompts/ (per-machine).
#   6. Installs a pre-commit drift hook if the project has none.

set -euo pipefail

dry_run=0
project=""
for arg in "$@"; do
  case "$arg" in
    --dry-run) dry_run=1 ;;
    -*) echo "unknown option: $arg" >&2; exit 2 ;;
    *) project="$arg" ;;
  esac
done
[ -n "$project" ] || { echo "usage: kit-sync.sh [--dry-run] <project-path>" >&2; exit 2; }

kit="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$project"
project="$(cd "$project" && pwd)"

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

note() { printf '%s\n' "$1"; }

# ------------------------------------------------ 1. regenerate from fragments
# Splice each mode contract between the BEGIN/END MODE CONTRACT markers of the
# generated files, so editing a contract stays a one-file edit.
modes="deliberation experimentation solidification maintenance implementation"
regen() { # regen <generated-file> <fragment>
  local file="$1" frag="$2" tmp
  tmp="$(mktemp)"
  awk -v frag="$frag" '
    /<!-- BEGIN MODE CONTRACT/ {
      print
      while ((getline line < frag) > 0) print line
      close(frag); skipping=1; next
    }
    /<!-- END MODE CONTRACT/ { skipping=0 }
    !skipping { print }
  ' "$file" > "$tmp"
  if ! cmp -s "$tmp" "$file"; then
    if [ "$dry_run" -eq 1 ]; then
      note "regen   (kit) ${file#"$kit"/}"
    else
      mv "$tmp" "$file"; return
    fi
  fi
  rm -f "$tmp"
}
for m in $modes; do
  frag="$kit/templates/mode-contracts/$m.md"
  regen "$kit/templates/claude-commands/mode/$m.md" "$frag"
  regen "$kit/templates/opencode-agents/$m.md" "$frag"
  regen "$kit/templates/codex-prompts/mode-$m.md" "$frag"
done

# --------------------------------------------------------- 2. kit-managed copies
# pairs of <kit-relpath> -> <project-relpath>
managed_src=(
  "docs/agent-context.md"
  "docs/agent-operations.md"
  "docs/inception-checklist.md"
  "tools/check-drift.sh"
)
managed_dst=(
  "docs/agent/agent-context.md"
  "docs/agent/agent-operations.md"
  "docs/agent/inception-checklist.md"
  "tools/agent/check-drift.sh"
)
for m in $modes; do
  managed_src+=("templates/claude-commands/mode/$m.md")
  managed_dst+=(".claude/commands/mode/$m.md")
  managed_src+=("templates/opencode-agents/$m.md")
  managed_dst+=(".opencode/agent/$m.md")
done

copy_managed() { # copy_managed <kit-rel> <proj-rel>
  local src="$kit/$1" dst="$project/$2"
  if [ "$dry_run" -eq 1 ]; then
    if [ ! -f "$dst" ]; then note "create  $2"
    elif ! cmp -s "$src" "$dst"; then note "update  $2"
    else note "ok      $2"; fi
    return
  fi
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
}
for i in "${!managed_src[@]}"; do
  copy_managed "${managed_src[$i]}" "${managed_dst[$i]}"
done
[ "$dry_run" -eq 1 ] || chmod +x "$project/tools/agent/check-drift.sh"

# ------------------------------------------- 3. create-if-absent (fillable)
fillable_src=(
  "templates/AGENTS.md"
  "templates/CLAUDE.md"
  "templates/opencode.json"
  "templates/design-context.md"
  "templates/ensembles.md"
  "templates/instruments.md"
  "templates/reviews/README.md"
  "templates/ledgers/ASSET_LEDGER.md"
  "templates/ledgers/OPEN_EXPERIMENTS.md"
  "templates/ledgers/INPUT_WORKAROUNDS.md"
  "templates/ledgers/CONCEPTUAL_MODEL.md"
)
fillable_dst=(
  "AGENTS.md"
  "CLAUDE.md"
  "opencode.json"
  "docs/agent/design-context.md"
  "docs/agent/ensembles.md"
  "docs/agent/instruments.md"
  "docs/agent/reviews/README.md"
  "docs/agent/ledgers/ASSET_LEDGER.md"
  "docs/agent/ledgers/OPEN_EXPERIMENTS.md"
  "docs/agent/ledgers/INPUT_WORKAROUNDS.md"
  "docs/agent/ledgers/CONCEPTUAL_MODEL.md"
)
for i in "${!fillable_src[@]}"; do
  src="$kit/${fillable_src[$i]}"; dst="$project/${fillable_dst[$i]}"
  if [ -f "$dst" ]; then
    [ "$dry_run" -eq 1 ] && note "keep    ${fillable_dst[$i]} (exists; never overwritten)"
    continue
  fi
  if [ "$dry_run" -eq 1 ]; then
    note "create  ${fillable_dst[$i]} (fill <placeholders> after sync)"
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
  fi
  if [ "${fillable_dst[$i]}" = "docs/agent/design-context.md" ]; then
    note "          -> new project? see docs/agent/inception-checklist.md and this kit's templates/design-contexts/ preset library before filling it in"
  fi
done

# --------------------------------------------- 3b. superpowers precedence block
# templates/CLAUDE.md carries a SUPERPOWERS PRECEDENCE marker block that is
# kit-managed even though CLAUDE.md itself is fillable (see §3 above): it
# establishes agent-kit Mode precedence over the Claude-Code-only superpowers
# plugin's auto-invoke behavior, and needs to track kit edits the same way
# the mode-contract fragments do — without disturbing anything else in a
# project's already-created CLAUDE.md. Only fires if the destination already
# has the markers; a CLAUDE.md instantiated before this feature existed needs
# a one-time manual backfill first.
extract_block() { # extract_block <source-file> <marker>
  awk -v marker="$2" '
    $0 ~ ("<!-- BEGIN " marker) { f=1; next }
    $0 ~ ("<!-- END " marker) { f=0 }
    f { print }
  ' "$1"
}
splice_block() { # splice_block <generated-file> <fragment-file> <marker> <label>
  local file="$1" frag="$2" marker="$3" label="$4" tmp
  tmp="$(mktemp)"
  awk -v frag="$frag" -v marker="$marker" '
    $0 ~ ("<!-- BEGIN " marker) {
      print
      while ((getline line < frag) > 0) print line
      close(frag); skipping=1; next
    }
    $0 ~ ("<!-- END " marker) { skipping=0 }
    !skipping { print }
  ' "$file" > "$tmp"
  if ! cmp -s "$tmp" "$file"; then
    if [ "$dry_run" -eq 1 ]; then
      note "regen   $label"
    else
      mv "$tmp" "$file"; return
    fi
  fi
  rm -f "$tmp"
}
cc_dst="$project/CLAUDE.md"
if [ -f "$cc_dst" ] && grep -q "<!-- BEGIN SUPERPOWERS PRECEDENCE" "$cc_dst"; then
  cc_frag="$(mktemp)"
  extract_block "$kit/templates/CLAUDE.md" "SUPERPOWERS PRECEDENCE" > "$cc_frag"
  splice_block "$cc_dst" "$cc_frag" "SUPERPOWERS PRECEDENCE" "CLAUDE.md (superpowers precedence block)"
  rm -f "$cc_frag"
fi

# ---------------------------------------------------------------- 4. manifest
# Line format: <sha256>  <project-relpath>  <kit-relpath>
if [ "$dry_run" -eq 1 ]; then
  note "write   docs/agent/.kit-manifest"
else
  manifest="$project/docs/agent/.kit-manifest"
  mkdir -p "$(dirname "$manifest")"
  {
    echo "# kit-path: $kit"
    echo "# synced: $(date +%Y-%m-%d) — regenerate with kit-sync.sh; do not hand-edit"
    for i in "${!managed_src[@]}"; do
      echo "$(sha256 "$project/${managed_dst[$i]}")  ${managed_dst[$i]}  ${managed_src[$i]}"
    done
  } > "$manifest"
fi

# ------------------------------------------------------------ 5. codex prompts
for m in $modes; do
  src="$kit/templates/codex-prompts/mode-$m.md"
  dst="$HOME/.codex/prompts/mode-$m.md"
  if [ "$dry_run" -eq 1 ]; then
    note "install ~/.codex/prompts/mode-$m.md"
  else
    mkdir -p "$HOME/.codex/prompts"
    cp "$src" "$dst"
  fi
done

# --------------------------------------------------------------- 6. git hook
hook="$project/.git/hooks/pre-commit"
if [ -d "$project/.git" ] && [ ! -e "$hook" ]; then
  if [ "$dry_run" -eq 1 ]; then
    note "install .git/hooks/pre-commit (drift check; skip with --no-verify)"
  else
    cat > "$hook" <<'EOF'
#!/bin/sh
# agent-kit drift check — exists to be noticed, not to gate.
# Skip with: git commit --no-verify
tools/agent/check-drift.sh
EOF
    chmod +x "$hook"
  fi
fi

if [ "$dry_run" -eq 1 ]; then
  echo "(dry run — nothing written)"
else
  echo "kit-sync: done → $project"
fi
