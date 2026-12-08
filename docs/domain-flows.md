# Domain flows and lifecycle baseline

This document records only rules already stated in the template and highlights unresolved transitions. It is not permission to invent missing business policy.

## 1. Search and offer selection
1. `catalog` exposes normalized search/read operations.
2. `catalog` may use the public `supplier` API to obtain supplier availability/quotes.
3. Supplier-specific request/response types remain inside `supplier`.
4. The selected offer must carry enough provenance to identify supplier, product/item, currency, price components, validity and applicable policy. The exact contract is an open decision.

## 2. Booking and supplier hold
The booking module owns the booking lifecycle. The current intended states are:

```text
DRAFT -> HELD -> PENDING_PAYMENT -> CONFIRMED -> COMPLETED
          |             |               |
          v             v               v
        EXPIRED      CANCELLED       CANCELLED
```

This diagram is a conceptual baseline, not a complete transition table. In particular, payment failure, supplier confirmation failure, customer cancellation timing, partial cancellation and refund outcomes require decisions in `open-decisions.md`.

Known constraints:
- A supplier hold must succeed before a booking is considered `HELD`.
- Default hold TTL currently proposed in the module instruction is 15 minutes (`travel.booking.hold-ttl`); the product owner must confirm the value and when the clock starts.
- Hold release must be idempotent.
- Booking state changes occur through domain operations, not arbitrary status setters.
- A booking stores a price snapshot at hold time. The snapshot must include enough detail to reproduce the agreed customer price; exact components and FX source/precision remain to be approved.
- Cancellation policy is the policy attached to the booked item at booking time, not a subsequently changed catalog policy. The policy variants presently named are `Flexible`, `Partial`, `NonRefundable`; their actual formulas and deadlines are not defined here.
- At least one adult is required. The current module note says an infant is younger than two on the travel date. Definition of adult/child/infant bands and date/time-zone edge cases require product/legal confirmation.
- Traveller names must match travel-document spelling. Passport numbers and dates of birth are sensitive PII and must be encrypted at rest if stored.
- Human-readable booking reference format `TW-XXXXXX` is a proposal in the module note; generation, alphabet, collision handling and public exposure need confirmation.

## 3. Payment lifecycle
`booking` requests payment by publishing `BookingPaymentRequested`; `payment` consumes that event without a compile-time dependency on the booking implementation. Payment results are published as `PaymentCaptured` or `PaymentFailed`.

Known constraints from the payment module note:
- Payment amount/currency originate from the booking's agreed price snapshot; payment must not recalculate the booking price.
- Capture currency must equal intent currency.
- Mutating operations and PSP requests must be idempotent.
- PSP calls must not run inside an open database transaction.
- Refund total must not exceed captured amount.
- The ledger is append-only; corrections are compensating entries.
- Raw card number/CVV must never enter TripWise. Use PSP-hosted collection/tokenization; TripWise stores PSP references only.

The precise relationship between authorization and capture, whether capture precedes supplier confirmation, and the recovery workflow for ambiguous PSP outcomes are unresolved.

## 4. Supplier confirmation and compensation
The high-level target flow places supplier confirmation after successful payment, then booking confirmation and notification. This creates a distributed workflow: a payment can succeed while supplier confirmation fails or times out. The system must not pretend this is an atomic database transaction.

Before implementation, the architect must decide:
- Whether payment is authorized first and captured only after supplier confirmation, or captured before it.
- How an uncertain supplier response is reconciled before retrying `book`.
- Whether failed supplier confirmation triggers void, refund, manual review, or another action, and the retry/deadline policy.
- How duplicate/out-of-order payment and supplier callbacks affect the booking state.

Until decided, agents must stop rather than invent a saga/compensation policy.

## 5. Cancellation and refund
`booking` owns the cancellation request and applicable cancellation policy snapshot. `payment` owns refund execution and ledger entries. `BookingCancelled` can inform payment that a refund may be required, but the event must carry an explicit, architect-approved refund instruction/amount/currency or a stable reference to an approved calculation result. `payment` must not independently recalculate cancellation fees.

Partial cancellation, multiple booking items, refund deadlines, fee/tax treatment, supplier cancellation response and refund failure/retry rules remain open.

## 6. Notifications and vouchers
`notification` reacts to confirmed/cancelled booking facts. It does not decide whether a booking is confirmed and does not mutate booking/payment state. Voucher contents, issuance timing, re-issuance, language, delivery channels, retries and retention are open decisions.

## 7. Money representation
- Never use `float` or `double` for money.
- Persist monetary amount and ISO-4217 currency separately; the existing technical proposal is `numeric(19,4)` plus `char(3)`, subject to database/precision review.
- The payment module currently proposes `HALF_EVEN` and rounding to the currency's minor-unit scale only at the final calculation step. The business owner/accounting expert must confirm this policy, especially for markup, taxes, FX and multi-item totals.
- Store the price components and calculation inputs needed for audit/reconciliation. Exact snapshot schema is not defined.

## 8. Event safety
Events must carry identifiers and the minimum data needed by consumers. Never include passport numbers, date of birth, phone, e-mail, card data, access tokens or supplier raw payloads containing PII. Event names/payloads/versioning are not complete until recorded in `api-contracts/events/` and approved by an architect.
