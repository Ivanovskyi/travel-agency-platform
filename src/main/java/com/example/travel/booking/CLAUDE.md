# CLAUDE.md — `booking` module

Inherits the root `CLAUDE.md`. `docs/architecture.md`, `docs/domain-flows.md` and accepted ADRs are authoritative. This file adds booking-specific constraints; it cannot override an accepted contract or decision.

## Responsibility
Owns the booking lifecycle: itinerary, travellers, price snapshot, inventory holds, cancellation.
Does NOT own: payments (`payment`), supplier calls (`supplier`), catalog data (`catalog`), notifications (`notification`).
Allowed dependencies: `catalog`, `supplier` (via `SupplierApi`), `shared`. Talks to `payment` ONLY through events.

## Aggregate and state machine
`Booking` is the single aggregate root (`Booking` → `BookingItem[]`, `Traveller[]`, `PriceSnapshot`).
```
DRAFT → HELD → PENDING_PAYMENT → CONFIRMED → COMPLETED
          ↓          ↓               ↓
        EXPIRED   CANCELLED       CANCELLED (with refund)
```
- Transitions live ONLY in `Booking` domain methods (`hold()`, `confirm()`, `cancel(reason)`...). No setters for status.
- Illegal transition → throw `IllegalBookingStateException` (errorCode `BOOKING_ILLEGAL_STATE`).
- Every transition publishes a public event (`BookingHeld`, `BookingConfirmed`, `BookingCancelled`, `BookingExpired`) from the aggregate via `AbstractAggregateRoot` / Modulith event publication registry.

## Business rules (do not invent others)
- **Price snapshot**: on `hold()` store the supplier price, markup, taxes, currency and FX rate used. The customer pays the snapshot price, never a recalculated one.
- **Hold TTL**: default 15 minutes (`travel.booking.hold-ttl`). Expired holds are released by a scheduled job guarded with ShedLock. Release must call `SupplierApi.releaseHold` (idempotent).
- **Overbooking is forbidden**: a hold must succeed at the supplier BEFORE the booking moves to `HELD`.
- **Cancellation fee** is computed by `CancellationPolicy` (sealed interface: `Flexible`, `Partial`, `NonRefundable`) using the policy stored with the item at booking time — never the current catalog policy.
- **Travellers**: at least 1 adult; infants must be < 2 years at the time of travel (compare against the travel date, not today); names stored as given on the passport.
- **Booking reference** (`TW-XXXXXX`, human-readable) is generated once by `BookingReferenceGenerator`; unique index required.

## Technical rules
- Optimistic locking (`@Version`) on `Booking`. Map `OptimisticLockingFailureException` → HTTP 409 `BOOKING_CONCURRENT_MODIFICATION`.
- Traveller PII (passport no., DOB) is encrypted at rest with the `shared.crypto.FieldEncryptor` JPA converter. Never log it, never put it in events.
- Events carry only the minimum approved identifiers and financial references (no traveller data). Event payloads must match `docs/event-catalog.md` and approved contracts; breaking changes require versioning and consumer impact review.
- Handlers of events from other modules use the selected framework mechanism and MUST be idempotent (check state before acting). Do not assume a specific annotation exists until the Spring Modulith version is selected.
- No supplier DTOs in this module — only `supplier` public API types.

## Tests specific to this module
- State-machine test covers EVERY legal and illegal transition (parameterized).
- Changing the catalog price after `hold()` must not change the booking total.
- Concurrency test: two simultaneous confirmation attempts cannot produce duplicate supplier/payment side effects. Exact expected transition depends on approved workflow (OD-004–OD-007).
