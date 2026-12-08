# CLAUDE.md — `notification` module

Inherits root `CLAUDE.md`; `docs/architecture.md` defines the allowed dependency matrix.

## Responsibility
Owns outbound customer/staff notifications and voucher artefact generation/delivery triggered by approved booking lifecycle events.

Does not own booking/payment state, cancellation decisions, identity policy or supplier integration.

## Dependencies
Allowed compile-time dependency: `shared` only. Consume approved public event contracts; never import booking/payment internals or access their tables.

## Rules
- A notification is a side effect, not proof that a booking is confirmed. Only act on the authoritative booking event.
- Consumers and delivery attempts must be idempotent; retry policy must avoid duplicate customer messages where possible.
- Do not include passport numbers, dates of birth, payment credentials, tokens or unnecessary PII in message content, logs or metrics.
- Templates, languages, channels, voucher content, delivery retry/dead-letter policy, re-issuance and retention are unresolved (OD-014). Do not invent them.
- Store only the minimum delivery/audit state needed for retries and support, subject to approved retention rules.

## Tests to require after bootstrap
- Duplicate event does not create duplicate business delivery.
- Delivery failure/retry and terminal failure follow approved policy.
- Voucher generation uses confirmed booking data and does not mutate booking state.
- Module boundary tests enforce `shared` only.
