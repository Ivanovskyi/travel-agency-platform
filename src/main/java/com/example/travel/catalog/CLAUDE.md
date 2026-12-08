# CLAUDE.md — `catalog` module

Inherits root `CLAUDE.md`; `docs/architecture.md` defines the allowed dependency matrix.

## Responsibility
Owns the normalized product/search read model for tours, flights and accommodation, including the presentation of supplier-backed offers and catalog refresh/read behaviour.

Does not own supplier protocols/credentials (`supplier`), booking lifecycle/holds (`booking`), payment (`payment`), identity (`auth`) or customer notifications (`notification`).

## Dependencies
Allowed compile-time dependencies: `shared` and `supplier` public API only. Never import supplier adapter DTOs or any module's `internal` package. `catalog` is the consumer of the normalized `InventoryChanged` concept from `supplier` if that flow is approved.

## Rules
- Treat supplier data as untrusted; validation and supplier-specific normalization belong at the `supplier` boundary.
- Do not treat search availability or a displayed price as a guaranteed reservation. Booking must obtain a fresh quote/hold through the approved supplier workflow.
- Define cache freshness, offer expiry, price provenance and search partial-result behaviour only from approved product/integration specifications.
- Do not invent ranking, deduplication, markup, tax, FX or availability semantics. See OD-001, OD-009, OD-012 and OD-015.
- `CatalogItemChanged` currently has no declared consumer. Do not publish it until a concrete consumer/use is approved.
- Do not store traveller PII in catalog records or search events.

## Tests to require after bootstrap
- Supplier responses normalize correctly, including malformed/unknown values.
- Stale/expired offers are not represented as guaranteed inventory.
- Cache refresh and partial supplier failure follow approved rules.
- Module boundary tests enforce only `shared` and `supplier` dependencies.
