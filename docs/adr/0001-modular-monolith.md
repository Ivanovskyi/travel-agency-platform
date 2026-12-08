# ADR 0001: Modular monolith

- **Status:** accepted
- **Decision owners:** architecture owner

## Context
TripWise needs strong consistency within booking/payment workflows while allowing a small team and multiple agents to work on separate business capabilities. Starting with distributed services would add operational and data-consistency complexity before boundaries are proven.

## Decision
Use one deployable modular monolith with explicit business modules and enforced dependency boundaries. Each module exposes a public API in its root package and keeps implementation in `internal/**`. Modules own their data. Use in-process application events for asynchronous facts between modules. Use synchronous public APIs where an immediate answer is required. Kafka is reserved for external integration protocols.

## Consequences
- Module boundaries must be verified by automated architecture tests after application bootstrap.
- Modules must not access another module's internal packages or tables.
- Extraction to services is a future option, not a current requirement or guarantee; it requires explicit contracts and an ADR.
- Event delivery is not assumed to be exactly once. Consumers must be idempotent and failure/replay behaviour must be tested.
- The dependency matrix is maintained in `docs/architecture.md`.
