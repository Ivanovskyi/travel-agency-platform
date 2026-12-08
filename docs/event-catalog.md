# Event catalogue — semantic inventory

This catalogue lists event concepts referenced by the architecture. It is **not** a payload schema or permission to implement a producer/consumer. Payload fields, delivery requirements and ownership must be approved in `api-contracts/events/` where an external wire schema is required, and in the owning module specification for internal events.

| Event name | Producer | Consumer(s) | Meaning / unresolved contract |
|---|---|---|---|
| `CatalogItemChanged` | `catalog` | None currently specified | Catalog item/read-model change. Consumer and payload purpose TBD; remove or define before implementation. |
| `InventoryChanged` | `supplier` | `catalog` | Supplier inventory/availability change normalized by supplier adapter. Ordering, identity, freshness and source event mapping TBD. |
| `BookingHeld` | `booking` | None currently specified | Booking has obtained a supplier hold. Whether this event is externally exposed TBD. |
| `BookingPaymentRequested` | `booking` | `payment` | Request payment for an approved booking price snapshot. Amount/currency/reference/idempotency semantics TBD in contract. |
| `PaymentCaptured` | `payment` | `booking` | Payment capture succeeded. Duplicate/out-of-order handling and PSP reconciliation reference TBD. |
| `PaymentFailed` | `payment` | `booking` | Payment operation failed. Distinguish definitive failure from unknown/pending PSP outcome. |
| `RefundCompleted` | `payment` | `booking` | Refund operation completed. Partial/multiple refund representation TBD. |
| `BookingConfirmed` | `booking` | `notification` | Booking reached confirmed state after required supplier/payment steps. Confirmation evidence TBD. |
| `BookingCancelled` | `booking` | `payment`, `notification` | Booking cancellation recorded. Refund instruction must be explicit and approved; payment must not recalculate fees. |
| `BookingExpired` | `booking` | None currently specified | Booking hold/booking expired. Downstream consumers and semantics TBD. |

## Rules
- Event names describe past-tense facts, except explicit command/request events such as `BookingPaymentRequested`.
- Do not publish PII, card data, secrets, raw supplier payloads or full customer contact details.
- Include stable event identity and aggregate/business identity in approved schemas; exact field names are TBD.
- Consumers must be idempotent and tolerate duplicate delivery. Ordering guarantees must be explicit rather than assumed.
- Renaming or changing an event payload requires impact analysis. Breaking external schemas require a new version and migration plan.
- Revisit `CatalogItemChanged` and `BookingHeld` because the current map lists no consumers; unused events should not be implemented speculatively.
