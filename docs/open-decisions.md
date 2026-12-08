# Open decisions — architect/product owner backlog

**Rule:** Claude and other implementation agents must not invent answers to these questions. A task depending on an unresolved item is `blocked: needs-spec`.

| ID | Area | Decision required | Why it matters |
|---|---|---|---|
| OD-001 | Product scope | Which product types are in release 1: tours, flights, hotels, or a subset? | Catalog model, search and booking item structure. |
| OD-002 | Identity | Which OIDC provider/environments, issuer and audience model are used? | JWT validation and deployment configuration. |
| OD-003 | Customer/staff | Are customer and agent identities in one IdP realm/tenant? How are agent-to-customer permissions granted? | Authorization and audit. |
| OD-004 | Booking | Confirm state machine, including payment failure, supplier failure, expiry, cancellation and completion transitions. | Prevents illegal or unrecoverable states. |
| OD-005 | Hold | Confirm TTL (15 minutes is only a current proposal), start point, extension policy and expiry race behaviour. | Inventory safety and scheduled release. |
| OD-006 | Payment sequence | Choose authorize/capture order relative to supplier confirmation. Define ambiguous PSP timeout recovery. | Distributed transaction/saga and customer charge safety. |
| OD-007 | Supplier failure | Define retry, reconciliation, manual review, void/refund compensation and deadlines after hold/book failures. | Avoids paid-but-unconfirmed or duplicate supplier bookings. |
| OD-008 | Cancellation | Define policy variants, formulas, deadlines, partial cancellation and source of refund amount. | Financial correctness and customer terms. |
| OD-009 | Pricing | Define markup, taxes, fees, FX source/time/precision, rounding and price validity. | Price snapshot and ledger correctness. |
| OD-010 | Travellers | Define adult/child/infant age bands, document fields, retention, deletion and jurisdictional privacy requirements. | Validation, PII handling and legal compliance. |
| OD-011 | Booking reference | Approve `TW-XXXXXX` or alternative, character set, uniqueness and collision handling. | Customer-facing identifier. |
| OD-012 | Supplier strategy | Identify initial suppliers, protocols, rate limits, auth, idempotency semantics and sandbox contracts. | Adapter design and external event needs. |
| OD-013 | Event transport | Confirm which external supplier events require Kafka and schema format/registry/version policy. | Avoids unnecessary infrastructure. |
| OD-014 | Notifications | Channels, templates, languages, delivery retry, voucher generation and retention. | Notification module scope. |
| OD-015 | Catalog ownership | Decide source of truth and refresh strategy for static product data vs live availability/pricing. | Catalog consistency and caching. |
| OD-016 | Legacy | Identify legacy system boundary, bridge API, data migration and decommission exit criteria. | Safe strangler migration. |
| OD-017 | Deployment | Environments, secrets manager, observability backend, availability/backup/DR objectives. | Operational configuration and security. |
| OD-018 | API policy | Authentication for public search, pagination/filter limits, idempotency header semantics, API error catalogue and versioning policy. | OpenAPI contract consistency. |
| OD-019 | Data ownership | Confirm schema-per-module physical schema strategy and whether any reporting/read-model exception is needed. | Prevents cross-module database coupling. |
| OD-020 | Compliance | Confirm PCI scope with PSP integration model and applicable privacy/travel regulations. | Avoids unsupported compliance claims. |

Resolve each item by recording the decision in an ADR or approved domain/API contract, then update this table with status and reference. Do not delete the audit trail of the decision.
