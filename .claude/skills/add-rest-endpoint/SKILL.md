---
name: add-rest-endpoint
description: Implements a REST endpoint from the OpenAPI contract (controller, DTOs, service, mapper, tests). Use when asked to add or change an API endpoint.
---


## Pre-check
The endpoint MUST already exist in `api-contracts/openapi.yaml`. If not → stop, ask a human to add it (agents never edit the contract).

## Steps
1. Identify the owning module and read its `CLAUDE.md`.
2. DTOs: create request/response `record`s in `internal/web/dto`, field names and constraints exactly as in the contract (`@NotNull`, `@Size`, `@Valid`, ...). Never expose entities.
3. Controller in `internal/web`: `@RestController`, path `/api/v1/...`, thin — validates, calls ONE service method, maps result. No business logic, no repositories, no `@Transactional`.
4. Service method in `internal/service` with `@Transactional` (read-only for queries). Object-level authorization with `@PreAuthorize` (see `auth/CLAUDE.md`).
5. Mapper: MapStruct interface in `internal/mapper` (`componentModel = "spring"`, `unmappedTargetPolicy = ERROR`).
6. Errors: throw `BusinessException` subclasses; add error codes to the module's `ErrorCodes` and document them in the contract only via a human request.
7. Pagination for lists (`Pageable`, max 100); stable sort order.
8. Mutating endpoints that can be retried by clients (payments, booking creation) accept `Idempotency-Key`.
9. Tests:
   - Unit: service with Mockito.
   - Integration: `@SpringBootTest` + `AbstractIntegrationTest` + MockMvc/RestTestClient — success, validation error (400), unauthorized (401), forbidden (403), not found (404), conflict (409) where relevant.
   - Contract check: Run the configured OpenAPI contract validator if one exists. Do not assume an `openApiContractTest` task exists before the build/validator is configured.
10. Run the formatter and checks configured in the actual build. If no build exists yet, stop after contract/design review and report verification as unavailable.

## Common mistakes
- Returning entities or lazy collections (N+1, LazyInitializationException).
- Business rules inside controllers.
- Catching exceptions in the controller instead of using the global advice.
