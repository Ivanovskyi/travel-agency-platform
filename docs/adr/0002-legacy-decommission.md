# ADR 0002: Legacy decommission

- **Status:** accepted
- **Decision owners:** architecture owner and legacy-system owner

## Context
The repository is expected to coexist with historical behaviour while new capabilities are implemented in the target modules.

## Decision
Treat the `legacy` area as frozen. New behaviour is implemented in the appropriate target module using the strangler approach. New modules must not depend on legacy implementation details. Any temporary access to legacy behaviour must go through one explicitly approved bridge API, whose exact package and contract must be confirmed during bootstrap.

## Consequences
- Do not edit, format, move, rename or delete frozen legacy files as part of ordinary feature work.
- Characterization/parity tests live outside the frozen area.
- No new code may query legacy tables directly.
- Decommissioning is complete only when required parity is demonstrated, data migration is complete and consumers have been removed. The exit criteria and timeline are still to be decided (OD-016).
- This ADR does not authorize creation of a legacy bridge package before its API is approved.
