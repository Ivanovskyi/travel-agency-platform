---
name: add-new-module
description: "Scaffolds a new business module (package layout, schema, module CLAUDE.md, tests). Manual only: run /add-new-module <name> after the module is approved in docs/architecture.md."
disable-model-invocation: true
argument-hint: "[module-name]"
---

Scaffold the module `$ARGUMENTS`.

Stop first if `docs/architecture.md` has no row for it: new modules need human approval.

1. Create `src/main/java/com/example/travel/$ARGUMENTS/` with:
   - `package-info.java`: `@ApplicationModule(allowedDependencies = {...})` and `@NullMarked`. Dependencies must equal the row in `docs/architecture.md`. Never `legacy`.
   - `<Module>Api.java` (public facade) plus public DTO records and events in the module root.
   - `internal/{web,service,domain,persistence,mapper}/`
2. Create the module's schema with `/create-liquibase-migration`.
3. Create `$ARGUMENTS/CLAUDE.md` (under ~80 lines): responsibility and non-responsibilities, allowed dependencies, aggregates and invariants, business rules copied from the spec (do not invent), module-specific technical rules and tests.
4. Add an `@ApplicationModuleTest` smoke test and make `ModularityTest` pass.
5. Run `/verify`. Label the PR `claude-md-change` so a human reviews the new CLAUDE.md.
