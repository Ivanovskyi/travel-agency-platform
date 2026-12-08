# ADR 0003: Contract-first API and integration development

- **Status:** accepted
- **Decision owners:** API/integration architect

## Context
Parallel implementation against undocumented endpoints or external messages causes incompatible assumptions between modules and clients.

## Decision
REST contracts are authored and approved in `api-contracts/openapi.yaml` before endpoint implementation. External message schemas are authored and approved in `api-contracts/events/` before a consumer/producer is implemented. Implementation agents treat these contracts as read-only unless the task explicitly assigns contract authoring to an architect.

## Consequences
- A missing or incomplete contract blocks implementation; agents ask for the contract rather than inventing paths, fields or payloads.
- Contract changes include compatibility analysis, versioning and consumer impact.
- Contract validation tooling is selected and configured only after application bootstrap; this ADR does not assume an `openApiContractTest` task already exists.
