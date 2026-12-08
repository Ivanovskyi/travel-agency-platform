---
name: create-liquibase-migration
description: Creates a safe, reversible Liquibase changeset for any DB schema or reference-data change. Use before touching tables, columns, indexes or constraints.
---

Create a Liquibase migration for: $ARGUMENTS

## Rules
- Never edit a changeset that is already committed (a hook blocks it). Always add a new file.
- Target location after application bootstrap: `src/main/resources/db/changelog/changes/`. If the generated application has not been merged, do not create a migration in a speculative path.
- File name: `YYYYMMDD-HHmm-<module>-<short-description>.yaml` (UTC timestamp).
- Register the file at the END of the actual configured Liquibase master changelog; do not assume its path before bootstrap.
- One logical change per changeset; `id` = file name without extension; `author` = `claude`.
- A module touches only its own schema (`booking.*`, `payment.*`, ...). No cross-schema foreign keys.

## Steps
1. Copy `${CLAUDE_SKILL_DIR}/templates/changeset.yaml` to the new file and fill it in.
2. Every changeset needs a `rollback` block (a documented empty rollback is acceptable for data-only changes).
3. Keep it zero-downtime:
   - Add columns as NULLable or with a constant default; backfill in a separate changeset.
   - NOT NULL on a populated table takes 3 releases: add nullable, backfill, add the constraint.
   - Create indexes `CONCURRENTLY` (`runInTransaction: false`).
   - Never drop or rename a column the deployed version still uses; deprecate first.
4. Put constraints in the database (NOT NULL, UNIQUE, CHECK, in-schema FK).
5. Update the JPA entity and mapper in the same change; `ddl-auto=validate` must pass.
6. Verify using the actual configured migration/integration-test tasks after bootstrap. Never report a migration verified if no executable build/database test exists.

## Common mistakes
- Forgetting the schema name.
- Mixing data fixes and DDL in one changeset.
- Editing an old changeset (checksum failure in every environment).
