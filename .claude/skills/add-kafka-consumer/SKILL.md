---
name: add-kafka-consumer
description: Adds an idempotent Kafka consumer with retry and dead-letter topic for events from external systems. Use when consuming messages from Kafka.
---


Kafka is for external systems only. Between our own modules use Spring Modulith events.

## Naming
- Topic: `<domain>.<entity>.<event>.v<N>` e.g. `supplier.availability.changed.v1`. DLT: `<topic>.dlt`.
- Consumer group: `tripwise-<module>-<purpose>`.
- Listener class: `internal/messaging/<Something>Consumer.java` inside the owning module.

## Steps
1. Confirm the message schema (JSON schema/Avro in `api-contracts/events/`). No schema → stop and ask.
2. Define the incoming message as a record in the module's `internal/messaging/dto`. Validate with `jakarta.validation`; unknown JSON properties are ignored.
3. Implement the listener:
```java
@RetryableTopic(attempts = "4", backOff = @BackOff(delay = 1000, multiplier = 2.0))
@KafkaListener(topics = "supplier.availability.changed.v1", groupId = "tripwise-supplier-availability")
public void on(SupplierAvailabilityChanged msg, @Header(KafkaHeaders.RECEIVED_KEY) String key) { ... }
```
4. **Idempotency is mandatory** (delivery is at-least-once): insert `message_id` into `<module>.processed_message` (unique) in the SAME transaction as the business change; on duplicate key → skip silently.
5. Offsets are committed only after the transaction succeeds (`AckMode.RECORD`, `enable.auto.commit=false`).
6. Error handling: retryable errors (timeouts, deadlocks) → retry topic; non-retryable (validation, unknown schema version) → straight to DLT with `@DltHandler` that logs the key and error code (no payload with PII) and increments a metric.
7. Translate the external message to a public domain event (`InventoryChanged`) via `ApplicationEventPublisher`; do not expose Kafka types outside `internal`.
8. Configuration belongs in the selected application configuration under a documented prefix; do not create or assume `application.yml` before the Initializr project is merged. No hardcoded brokers.
9. Migration for `processed_message` → follow the `/create-liquibase-migration` skill.
10. Tests (Testcontainers Kafka, KRaft mode): happy path · duplicate message processed once · poison message → DLT · listener recovers after exception.
11. Run only checks configured in the actual build. If the project skeleton is absent, do not generate application code or claim verification.

## Common mistakes
- Calling HTTP services inside the listener transaction.
- Using the message timestamp as identity instead of a message id.
- Letting one poison message block the partition (always configure DLT).
