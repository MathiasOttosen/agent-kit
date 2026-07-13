# Instruments

Registry of tools built to replace repeated manual judgment with a
measurement — a debug overlay, a comparison harness, a metrics probe. The
instrument itself is always Tier 0 infrastructure (`agent-context.md` Part
2); whatever it produces is tiered and gated on its own merits, not
inherited from the instrument's Tier 0 status — an instrument that renders
reference images still puts those images through the normal AI-usage tiers.

<!-- FORMAT SPEC — read before writing an entry.

Adjudicated like `ensembles.md`: an instrument is proposed by the agent when
the trigger rule fires (N repeated adjustments of the same class — the
agent's own or an observed human's — pending Slice 0 for N; see
`agent-operations.md`'s Instrumentation section) and confirmed by Mathias
before being built and entered here.

IDs: IN-# — short, non-padded (`IN-1`, not `IN-001`), edited live like
`EN-#`/`CM-#` — deliberately lighter-weight than the zero-padded ledger IDs.

Entry = one `## [IN-#] short name` heading + these bold fields:
  - **Purpose:** <what repeated manual judgment this replaces>
  - **Trigger:** <the specific repeated-adjustment pattern that prompted it>
  - **Location:** <path to the instrument's code/tool>
  - **Feeds:** <ledger entries or verification classes whose evidence this
    instrument now supplies; omit if none yet>

Lifecycle: entries are never resolved or removed — like `ensembles.md`, they
mature in place. Git history is the changelog; there is no separate
resolution note.

Example entry:

## [IN-1] Loop-point silence probe
- **Purpose:** replacing repeated by-ear loop-seam checks on ambient audio
  candidates with a measured silence-gap report
- **Trigger:** three ambient `AS-###` candidates in a row needed a manual
  re-listen for an audible seam before mechanical verification could pass
- **Location:** `tools/instruments/loop_silence_probe.py`
- **Feeds:** `ASSET_LEDGER.md` mechanical verification for audio assets
-->

## Instruments
