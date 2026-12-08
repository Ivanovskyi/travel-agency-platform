# How this Claude Code architecture template is organized

This repository is deliberately prepared before application code. It contains product/architecture context, contracts governance, agent rules and repeatable workflows. The owner generates the Spring Boot project separately through Spring Initializr; see `initializr-integration.md`.

## 1. Put each instruction in the right place
| Need | Location | Purpose |
|---|---|---|
| Facts/rules needed every session | root `CLAUDE.md` | Product context, source-of-truth links, autonomy and safety boundaries |
| Module ownership/dependencies | `docs/architecture.md` | Human-reviewed architecture contract |
| Business workflows and unresolved policy | `docs/domain-flows.md`, `docs/open-decisions.md` | Prevent agents from inventing business rules |
| Durable architecture decisions | `docs/adr/` | Context, decision and consequences |
| REST/external event contracts | `api-contracts/` | Architect-owned implementation contract |
| Module-specific instructions | `<module>/CLAUDE.md` | Local invariants and responsibilities |
| File-scoped coding rules | `.claude/rules/` | Rules loaded for matching paths |
| Multi-step procedures | `.claude/skills/<name>/SKILL.md` | Repeatable workflows |
| Specialist review | `.claude/agents/` | Read-only architecture review |
| Enforced restrictions | `.claude/settings.json`, hooks | Permissions and guardrails, subject to Claude Code version support |

## 2. Recommended preparation order
1. Agree product scope and resolve relevant entries in `docs/open-decisions.md`.
2. Approve module boundaries and ADRs.
3. Write REST/event contracts before implementation tasks depend on them.
4. Add module-specific instructions from approved rules, not guesses.
5. Generate the application skeleton separately with Spring Initializr and merge it using `initializr-integration.md`.
6. Pin compatible runtime/build/dependency versions in the generated build system.
7. Add CI, architecture tests, migration tests and executable verification commands.
8. Pilot one small task; convert repeated corrections into the smallest durable rule or skill.

## 3. Keep one source of truth
Use `docs/document-governance.md` for precedence and change control. Do not duplicate business rules in several files with slightly different wording. Link to the authoritative document instead. If a conflict is found, stop and report it.

## 4. Important template limitation
CLAUDE.md is contextual guidance, not a substitute for executable enforcement. Permissions/hooks only enforce what the installed Claude Code version supports and what is correctly configured. Validate hooks and permissions in the actual client. A documentation-only repository has no meaningful application build gate; do not claim tests/build pass until the generated project exists.

## 5. Pilot checklist after bootstrap
- Confirm nested module `CLAUDE.md` files are discovered when working in those folders.
- Confirm skills appear and are invoked as intended.
- Inspect permission patterns and hook registration in Claude Code.
- Test the migration-protection hook with a harmless fixture in a disposable Git repository.
- Add architecture tests for allowed module dependencies and forbidden internal imports.
- Verify every command in root `CLAUDE.md` exists in the selected build.
- Run a small documentation-only task and a small implementation task; confirm Claude does not invent missing contracts or business rules.
