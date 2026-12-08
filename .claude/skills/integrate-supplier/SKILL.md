---
name: integrate-supplier
description: Adds a new supplier adapter (tour operator, GDS, hotel channel manager) behind SupplierGateway with resilience and WireMock tests. Use when integrating an external inventory source.
---


Read `src/main/java/com/example/travel/supplier/CLAUDE.md` first.

## Steps
1. Obtain from the task: API docs/sandbox URL, auth method, rate limits, status mapping table, error codes. Missing → stop and ask.
2. Create package `supplier/internal/<name>/` with: `<Name>Client` (HTTP via Spring `RestClient`), `<Name>Gateway implements SupplierGateway`, `<Name>Mapper`, `dto/`.
3. Configuration properties record `<Name>Properties` bound to `travel.supplier.<name>` (base-url, credentials from env, timeouts). After bootstrap, provide local profile values pointing to WireMock in the configuration format selected by the owner. Do not assume YAML profiles exist yet.
4. Configure approved resilience policies in the application configuration selected at bootstrap. Do not assume `application.yml` exists.
5. Map every supplier status/enum to a domain status explicitly; unknown → `UNKNOWN` + warning metric.
6. Register in `SupplierRegistry` via the supplier code constant.
7. Record sandbox responses as WireMock stubs; write tests for success, 4xx, 5xx, timeout, malformed payload, duplicate booking.
8. Add metrics (`supplier.call.duration`, tags: supplier, operation, outcome) and a health indicator.
9. Run only checks configured in the actual build; if no build exists, report verification unavailable.
