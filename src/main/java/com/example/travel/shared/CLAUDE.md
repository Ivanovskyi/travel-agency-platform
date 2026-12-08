# CLAUDE.md — `shared` module

Inherits root `CLAUDE.md`; `docs/architecture.md` defines module boundaries.

## Responsibility
Contains small, stable, cross-cutting technical/domain primitives that genuinely need to be shared, such as money representation, identifier abstractions, common error primitives and approved cryptographic field-protection interfaces.

## Rules
- `shared` must not depend on business modules. It must not become a home for business workflows, repositories, module-specific DTOs or convenience services.
- Keep APIs minimal and backwards-compatible. A type belongs here only when multiple modules need the same semantics and one module cannot own it cleanly.
- Money must use decimal arithmetic and explicit ISO-4217 currency. No `float`/`double`. Rounding policy is governed by approved pricing/accounting decisions, not silently chosen by shared utility code.
- Cryptography must use reviewed platform primitives; do not invent algorithms. Key management, rotation and encryption scope require security approval.
- Avoid a generic `CommonUtils`/`BaseService` layer.

## Tests to require after bootstrap
- Money arithmetic/currency invariants and edge cases.
- Identifier uniqueness/format properties where specified.
- Cryptographic adapters tested without real secrets or production keys.
- Architecture tests prove `shared` has no dependency on business modules.
