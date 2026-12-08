# Glossary — canonical domain terms

Use these terms consistently in documentation, contracts, code and database names. Definitions marked **TBD** need product/architect approval.

- **Customer** — person purchasing travel products; may or may not be a traveller.
- **Travel agent / Agent** — staff user who manages bookings for customers.
- **Traveller** — person who will travel; may differ from the customer/payer.
- **Catalog** — TripWise normalized search/read model for travel offers.
- **Offer** — a supplier-backed option presented for selection; exact identity/validity contract is TBD.
- **Supplier** — external inventory/fulfilment provider (tour operator, GDS, hotel channel manager, etc.).
- **Quote** — supplier/TripWise price and availability response with a validity window; exact fields TBD.
- **Booking** — customer's reservation workflow and record for one or more travel items.
- **BookingItem** — one travel component within a booking (flight, hotel stay, tour, etc.).
- **Hold** — temporary reservation of supplier inventory before final confirmation; TTL and extension policy require approval.
- **Price snapshot** — immutable record of the price inputs/components agreed for a booking at the defined booking milestone; exact schema TBD.
- **Markup** — agency margin applied to supplier price; calculation policy TBD.
- **Payment intent** — TripWise record of an intended payment operation with amount, currency and PSP reference.
- **Capture** — PSP operation that collects an authorized/approved payment amount.
- **Refund** — PSP operation returning some or all captured funds.
- **Ledger entry** — append-only accounting record of a payment-related debit/credit; accounting model requires approval.
- **Voucher** — customer-facing document/artefact associated with a confirmed booking; contents and issuance rules TBD.
- **PSP** — payment service provider.
- **OIDC** — OpenID Connect identity protocol used with an external identity provider, if approved.
- **PII** — personally identifiable information; examples include passport number, date of birth, phone and e-mail.
- **Application event** — in-process fact published between modules.
- **External integration event** — message exchanged with a supplier/partner, potentially over Kafka.
- **Legacy** — frozen historical implementation being replaced; not a target domain module.
