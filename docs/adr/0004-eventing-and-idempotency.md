# ADR 0004: Internal events and idempotent consumers

- **Status:** accepted
- **Decision owners:** architecture owner

## Context
Booking/payment and external supplier workflows include retries, duplicate delivery and partial failures. Internal modules should not be coupled through Kafka topics or each other's implementation packages.

## Decision
Use in-process application events for internal module facts. Use Kafka only where an external supplier/partner integration requires it. Event consumers must be idempotent. Event names, payloads, schema versions and delivery guarantees must be documented in the event contract catalogue before implementation.

## Consequences
- Do not claim exactly-once delivery. Ensure one business effect despite duplicate delivery.
- Use a durable publication mechanism where the selected framework/runtime requires it; choose and test the mechanism during bootstrap.
- External messages are validated and mapped inside the supplier boundary.
- Retry and dead-letter policy is defined per integration contract and failure classification, not copied blindly to every consumer.
