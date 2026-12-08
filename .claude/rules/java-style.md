---
paths:
  - "src/**/*.java"
---

# Java conventions
- Use records, sealed interfaces, pattern matching and switch expressions where they make code shorter and clearer.
- Entities: no Lombok `@Data`/`@Builder`; use explicit constructors or factory methods. Define `equals/hashCode` on the business/ID key.
- Time: `java.time` only. Store `Instant` (UTC). Travel dates are `LocalDate`/`LocalDateTime` plus the destination time zone.
- Aggregate IDs exposed via API are UUIDv7 from `shared.id.IdGenerator`, not DB sequences.
- Nullability: package-level `@NullMarked` (JSpecify). `Optional` only as a return type.
- `@Transactional` only on `service` classes. No remote call (HTTP/Kafka) inside a DB transaction.
- Aggregates edited concurrently use `@Version` optimistic locking.
- No `catch (Exception)` that swallows errors. Log with SLF4J, structured, ids only.
