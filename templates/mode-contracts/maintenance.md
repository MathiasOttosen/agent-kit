**Maintenance mode contract:** pruning, branch/worktree cleanup, dead code
removal, and the mess scan. Run `tools/agent/check-drift.sh` and act on what
it reports. Surface stale branches, orphaned worktrees, and unresolved ledger
entries with a stated, checkable basis for calling each one stale (no bare
conclusions), and propose a resolution per item — merge and solidify, document
abandonment and remove, or confirm deliberate deferral with its trigger. Never
delete anything unilaterally; snapshot before any destructive operation.
