# Architecture map — source of truth for module boundaries

**Status:** proposed baseline. ADR 0001 accepts the modular-monolith style; the exact module API surface and detailed business contracts remain subject to the decisions in `open-decisions.md`.

## Module ownership and dependencies

| Module | Owns | May depend on | Publishes (conceptual events) | Consumes (conceptual events) |
|---|---|---|---|---|
| `shared` | Cross-cutting value types and technical primitives with no business-module ownership | — | — | — |
| `auth` | Authentication integration, caller identity abstraction, authorization policy and security audit | `shared` | — | — |
| `catalog` | Search/read model for tours, flights and accommodation; normalized offer and display/pricing data | `shared`, `supplier` | `CatalogItemChanged` (meaning/schema TBD) | `InventoryChanged` |
| `supplier` | External supplier adapters, supplier-specific protocol mapping, external inventory/booking calls | `shared` | `InventoryChanged` (meaning/schema TBD) | External supplier messages (e.g. Kafka), where supported |
| `booking` | Booking lifecycle, traveller association, selected offer snapshot, supplier hold orchestration and cancellation workflow | `shared`, `catalog`, `supplier` | `BookingHeld`, `BookingPaymentRequested`, `BookingConfirmed`, `BookingCancelled`, `BookingExpired` | `PaymentCaptured`, `PaymentFailed`, `RefundCompleted` |
| `payment` | Payment intents, capture/refund orchestration, PSP integration, payment ledger and webhook deduplication | `shared` | `PaymentCaptured`, `PaymentFailed`, `RefundCompleted` | `BookingPaymentRequested`, `BookingCancelled` |
| `notification` | Delivery of booking-related customer/staff notifications and voucher artefacts | `shared` | — | `BookingConfirmed`, `BookingCancelled` |
| `legacy` | Frozen historical implementation during decommissioning | No new dependencies; access only through the approved bridge | — | — |

`May depend on` describes compile-time dependency on another module's **public API only**. Event publication/consumption does not itself authorize importing another module's internal packages. Event payloads are contracts and must be documented before implementation.

## Dependency rules
1. A module may import only its own packages and the root/public API package of modules listed in its row.
2. No import from another module's `internal` package.
3. No dependency cycles.
4. `payment` must not depend directly on `booking`; it reacts to a booking-owned public event contract. `booking` must not depend directly on `payment`; it reacts to payment events.
5. `notification` is a consumer of booking lifecycle facts, not an owner of booking state.
6. `supplier` is an anti-corruption boundary. Supplier-specific DTOs, status enums and SDK types never leave that module.
7. `legacy` is not a valid dependency for new modules. The bridge is the sole explicitly approved transitional access point; its final package/API must be settled when the application skeleton is merged.

## Data ownership
Each business module owns its tables/schema and is the only module allowed to write them. Cross-module reads go through public module APIs or published events/read models. No cross-schema foreign keys or joins. A reporting/read-model exception requires an ADR and an explicit owner.

Suggested schema names (`auth`, `catalog`, `booking`, `payment`, `supplier`, `notification`) are logical names, not a command to create every schema immediately. `shared` should not become a dumping ground for business tables.

## Communication policy
- Use a synchronous public module API when the caller needs an immediate answer to continue a use case (e.g. obtain a supplier quote or place/release a hold).
- Use an in-process application event for facts that have occurred and can be handled asynchronously (e.g. payment captured, booking confirmed).
- Use Kafka only at external integration boundaries where the supplier/partner protocol requires it. Do not use Kafka for internal module-to-module calls.
- Event handlers must be idempotent. Event publication and durable delivery semantics must be configured and tested in the generated application; the template does not assume exactly-once delivery.

## High-level use-case flow
See `domain-flows.md`. In short: search → select/quote → supplier hold → payment request → payment result → supplier confirmation → booking confirmation → notification. The exact compensation behaviour when a remote step fails is an open decision and must not be invented by an implementation agent.

## Package convention (target)
For each module, public API types live in the module root package. Implementation details live under `internal/` (e.g. `web`, `service`, `domain`, `persistence`, `mapper`, `messaging`, `config`). The final package layout and `@ApplicationModule` declarations are created after Spring Initializr merge and must match this map.

## Enforcement target
After the application skeleton is merged, add Spring Modulith/ArchUnit tests that assert allowed dependencies, no cycles, and no access to another module's internals. Until those tests exist, this document is the human-reviewed architecture contract.
