# CLAUDE.md — `supplier` module (external inventory integrations)

Inherits the root `CLAUDE.md`. Playbook for new adapters: the `/integrate-supplier` skill.

## Responsibility
Anti-corruption layer between TripWise and external suppliers (tour operators, GDS, hotel channel managers).
Public API (`SupplierApi`): `search`, `quote`, `hold`, `releaseHold`, `book`, `cancel` — expressed ONLY in our domain types.
Allowed dependencies: `shared`. Other modules call `SupplierApi`; they never see supplier classes.

## Rules
- One adapter per supplier in `internal/<supplier-name>/`, implementing `SupplierGateway`. Selection via `SupplierRegistry` (strategy pattern), not `if/else` on names.
- Supplier DTOs live in the adapter package and MUST NOT leak outside. Map to domain types in a dedicated mapper.
- Every outbound call has explicit connect/read timeouts and bounded resource use. The current 5 s/10 s limits are proposals, not universal facts; set per supplier contract. Circuit breaker/bulkhead/retry are selected after stack bootstrap. Retry ONLY operations proven idempotent by the supplier contract.
- `book` and `hold` must be made idempotent where the supplier supports a stable client reference. Do not treat "already exists" as success until identity and payload equivalence are verified.
- Treat supplier data as untrusted: validate prices, dates, currencies. Unknown enum values map to `UNKNOWN`, never throw into callers.
- Credentials via configuration (`travel.supplier.<name>.*`), never in code/tests. Log request ids and supplier error codes, NOT full payloads (traveller PII).
- Supplier outage degrades gracefully: `search` returns partial results with `warnings`; `book` returns a typed failure (`SupplierUnavailable`).
- Supplier-pushed availability updates may arrive via Kafka only where a selected supplier protocol requires it. Translate validated external messages into the approved public `InventoryChanged` semantic event; do not assume every supplier supports push updates.

## Tests specific to this module
- WireMock stubs recorded from the supplier sandbox live in `src/test/resources/wiremock/<supplier>/`. Cover: success, 4xx, 5xx, timeout, malformed JSON, unknown enum, duplicate booking.
- A contract test per adapter verifies mapping of EVERY supplier status to a domain status.
