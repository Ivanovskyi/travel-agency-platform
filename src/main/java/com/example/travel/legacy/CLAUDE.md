# CLAUDE.md — `legacy` package — READ-ONLY / FROZEN

**Do NOT modify, refactor, format, move, rename or delete anything under this package.**
It is being decommissioned (see `docs/adr/0002-legacy-decommission.md`). Spotless excludes this package on purpose; do not "fix" that.

## Allowed
- Reading code to understand historical behaviour.
- Writing NEW code in proper modules that reproduces the needed behaviour (strangler pattern).
- Adding characterization tests OUTSIDE this package (`src/test/.../legacyparity/`) that document legacy behaviour.

## Forbidden
- New imports of `..legacy..` from any module except the single adapter `shared/legacybridge/LegacyBridge`. If you need legacy data/logic, ask a human to extend the bridge.
- Copy-pasting legacy classes into new modules (rewrite following current rules).
- Using `legacy_*` tables in new migrations or queries.

If a task requires a change here, STOP: mark the task `blocked: needs-human` and explain why.
