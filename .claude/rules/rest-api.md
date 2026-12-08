---
paths:
  - "src/main/java/**/internal/web/**"
---

# REST conventions
- Contract-first: the endpoint must already exist in `api-contracts/openapi.yaml`. If not, stop and ask a human to add it.
- Controllers are thin: validate, call ONE service method, map the result. No business logic, repositories or `@Transactional`.
- Request/response DTOs are records with `jakarta.validation` annotations. Mapping via MapStruct (`unmappedTargetPolicy = ERROR`).
- Paths start with `/api/v1`. Lists are paginated (`Pageable`, max page size 100) with a stable sort.
- Retried mutating endpoints (booking creation, payments) accept an `Idempotency-Key`.
- Errors are `ProblemDetail`; add new error codes to the module's `ErrorCodes`.
