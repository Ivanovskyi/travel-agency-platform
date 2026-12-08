---
paths:
  - "src/main/resources/db/**"
  - "src/main/java/**/persistence/**"
  - "src/main/java/**/domain/**"
---

# Database conventions
- Schema changes only through Liquibase: use the `/create-liquibase-migration` skill. Committed changesets are immutable (a hook blocks edits).
- A module touches only its own schema. No cross-schema JOINs or foreign keys.
- Money: `numeric(19,4)` + `currency char(3)`. Instants: `timestamptz`. IDs: `uuid`. Never `float`.
- Put constraints (NOT NULL, UNIQUE, CHECK, in-schema FK) in the database, not only in Java.
- Native SQL needs a plan approved first ("Ask first" in the root `CLAUDE.md`).
- `spring.jpa.hibernate.ddl-auto=validate` must pass.
