# TripWise — architecture and Claude Code template

This repository prepares the **architecture, domain documentation and Claude Code working rules** for a travel-agency backend. It intentionally does not contain the generated Spring Boot application.

## Project bootstrap is a separate owner step
Generate the application skeleton yourself at [start.spring.io](https://start.spring.io), then merge the generated project into this repository. This template does not prescribe a build tool, Java/Spring version or starter selection. See `docs/initializr-integration.md` for the merge checklist.

Do not ask Claude to generate Java/Spring implementation while the task is to complete or maintain this architecture template. The current repository is not expected to compile or run before the generated skeleton is merged.

## What is included
- `CLAUDE.md` — product context, architecture invariants and agent workflow.
- `.claude/` — Claude Code settings, scoped rules, skills, hook and architecture reviewer.
- `docs/` — architecture map, domain flows, event catalogue, target stack, glossary, ADRs, open decisions, governance and templates.
- `api-contracts/` — location and governance for architect-owned REST and external event contracts.
- `src/main/java/com/example/travel/*/CLAUDE.md` — module-specific instructions only; these are not Java application code.

## Important status
This is an **architecture baseline**, not a fully decided product specification. Items listed in `docs/open-decisions.md` must be resolved by the product owner/architect before implementation depends on them. Claude must not fill those gaps by guessing.

## Suggested order
1. Review `docs/open-decisions.md` and make the decisions relevant to the first release.
2. Review/accept the ADRs and module boundaries.
3. Generate the Spring Boot skeleton at Spring Initializr and merge it using `docs/initializr-integration.md`.
4. Select and pin compatible dependency versions in the generated build configuration.
5. Author API/event contracts before asking agents to implement endpoints or external consumers.
6. Add CI, architecture tests and executable verification commands after the build skeleton exists.
