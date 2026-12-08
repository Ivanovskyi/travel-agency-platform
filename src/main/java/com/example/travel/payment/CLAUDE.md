# CLAUDE.md — `payment` module

Inherits the root `CLAUDE.md`. `docs/domain-flows.md` and accepted ADRs govern cross-module workflow. Money handling is high risk: when unsure, STOP and ask.

## Responsibility
Owns payment intents, captures, refunds and the payment ledger. Integrates with the PSP (payment service provider) via an adapter.
Allowed dependencies: `shared` only. Communicates with `booking` through events (`BookingPaymentRequested` in; `PaymentCaptured` / `PaymentFailed` / `RefundCompleted` out).

## Money rules
- Use `shared.money.Money` everywhere. Rounding: the current proposal is `HALF_EVEN` at ISO-4217 minor-unit scale (e.g. JPY=0, EUR=2, KWD=3), rounded once at the final calculation step. This is not approved accounting policy until OD-009 is resolved.
- DB: `numeric(19,4)` + `currency char(3)`. Never `float`/`double`/`real`.
- The amount/currency must come from the approved booking price snapshot/payment request contract, never be independently recalculated by payment. Contract details remain TBD until OD-006/OD-009 are resolved.
- Currency of capture must equal currency of the intent. Mismatch → `PAYMENT_CURRENCY_MISMATCH`.

## Idempotency (mandatory)
- Every mutating operation (`createIntent`, `capture`, `refund`) requires an `Idempotency-Key`. Persist `(key, request_hash, response)` in `payment.idempotency_record` with a unique index on `key`.
- Same key + same request hash → return the stored response. Same key + different hash → HTTP 422 `IDEMPOTENCY_KEY_REUSED`.
- Outbound PSP calls also carry an idempotency key derived from `payment_id` (not random per retry).
- Webhook handlers dedupe by PSP event id (`payment.processed_webhook`) and MUST tolerate duplicate and out-of-order events.

## State machine
`CREATED → REQUIRES_ACTION → AUTHORIZED → CAPTURED → (PARTIALLY_)REFUNDED`; `FAILED` / `CANCELLED` from non-terminal states.
Terminal states are immutable. Transitions only through domain methods.

## Ledger
- `payment.ledger_entry` is **append-only**: no UPDATE, no DELETE (enforce with a DB trigger in the migration). Corrections are new compensating entries.
- Double-entry: each business operation writes balanced debit/credit entries in one transaction.
- Sum of refunds can never exceed the captured amount (check inside the transaction with a row lock on the payment).

## Security & payment data boundary (do not claim a PCI scope until confirmed)
- NEVER receive, store, log or transmit raw card numbers/CVV. Only PSP tokens/ids. The frontend uses PSP-hosted fields.
- Verify webhook signatures (HMAC) BEFORE parsing the body; reject with 401 on failure. Constant-time comparison.
- PSP secrets only from configuration/secret store (`travel.payment.psp.*`), never in code, tests or logs.
- Do not return PSP error messages verbatim to clients; map to our `errorCode`s.

## Technical rules
- No remote PSP call inside a DB transaction. Pattern: persist intent (tx) → call PSP → persist result (tx), plus a reconciliation job (ShedLock) for intents stuck > 10 min.
- PSP client: Resilience4j timeout (5 s), retry only idempotent calls with backoff, circuit breaker.

## Tests specific to this module
- Rounding tests for 0-, 2- and 3-decimal currencies.
- Idempotency: replay same request → single PSP call, identical response.
- Webhook: duplicate, out-of-order and bad-signature scenarios.
- Concurrency: two parallel refunds whose sum exceeds the captured amount → one is rejected.
