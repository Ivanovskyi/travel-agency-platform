# ADR 0005: Booking, payment and supplier orchestration

- **Status:** proposed — implementation blocked pending OD-004 through OD-008
- **Decision owners:** product owner, payment owner and architecture owner

## Context
A booking needs an external supplier hold, a payment operation and final supplier confirmation. These operations span independent systems and cannot be made atomic with one local database transaction.

## Decision
No final orchestration/compensation pattern is accepted yet. The current target flow is documented in `docs/domain-flows.md` as an intended sequence only. Do not treat it as a complete saga design.

## Required decision
Approve authorization/capture order, supplier confirmation timing, idempotency keys, timeout reconciliation, duplicate/out-of-order callback handling, cancellation/refund behaviour and manual-review states.

## Consequences
Until this ADR is superseded with an accepted decision, implementation tasks that depend on those choices are `blocked: needs-spec`.
