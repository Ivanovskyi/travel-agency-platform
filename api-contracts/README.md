# API and integration contracts

This directory is the architect-owned contract boundary. Contracts are written and approved before implementation.

## Ownership
- `openapi.yaml` — REST API contract. Human/architect owned.
- `events/` — external integration message schemas and the event catalogue. Human/architect owned.
- Implementation agents MUST NOT create or modify contracts unless a task explicitly assigns contract authoring to an architect. If a required operation/schema is absent, stop and request it.

## Contract rules
- Do not invent endpoints, HTTP methods, request/response fields, error codes, event payloads, topic names or schema versions.
- Every breaking REST change requires explicit API versioning/compatibility review.
- Every external event schema has an owner, direction, producer, consumer, versioning policy and PII review.
- Internal application events are not automatically Kafka contracts. Document their semantic event definitions in `docs/event-catalog.md`; create JSON Schema here only when an external wire contract is needed.
- Contract tests/validators are configured after the Initializr project and build tool are merged. Until then, no build task is assumed to exist.

## Current status
No approved endpoint or event payload definitions are present yet. The absence is intentional: create them only after product/API decisions are made. See `docs/open-decisions.md`.
