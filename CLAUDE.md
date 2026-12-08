# TripWise — travel agency platform

<!-- Keep this file concise. Product and architecture facts live here; detailed decisions live in docs/. -->

## Product
TripWise is a backend for an online travel agency. Customers search tours, flights and hotels, create bookings, pay online and receive vouchers. Travel agents manage bookings for customers. Inventory and fulfilment are provided by external suppliers.

The repository is an **architecture and Claude Code template**, not yet a generated Spring Boot application. The owner will generate the application skeleton separately with Spring Initializr and merge it into this repository. Until then, do not assume build files, application configuration, source code, Docker services or executable tests exist.

## Sources of truth
- Module boundaries and dependency direction: `docs/architecture.md`.
- Domain lifecycle and cross-module scenarios: `docs/domain-flows.md`.
- Terms: `docs/glossary.md`.
- Accepted decisions: `docs/adr/`.
- Human-owned API/event contracts: `api-contracts/`.
- Open business/architecture decisions: `docs/open-decisions.md`.
- Module-specific constraints: `<module>/CLAUDE.md`.

If two documents conflict, do not choose arbitrarily. Follow the precedence rules in `docs/document-governance.md`, report the conflict and request an architect decision.

## Target architecture (not an implementation claim)
- Modular monolith; Spring Modulith is the intended boundary-verification mechanism.
- Modules: `auth`, `catalog`, `booking`, `payment`, `supplier`, `notification`, `shared`; `legacy` is frozen and transitional.
- Public module API is the module root package. `internal/**` is private to that module.
- Module dependencies must match `docs/architecture.md`; no cycles and no imports from another module's `internal` package.
- Modules own their data. No cross-module database joins or foreign keys.
- In-process module communication uses application events where asynchronous coupling is appropriate. Kafka is reserved for external-system messaging, not as an internal substitute for module APIs/events.

## Technology policy
The intended technology family is Java + Spring Boot, PostgreSQL, Liquibase, and Gradle. Exact Java, Spring Boot, Spring Modulith, PostgreSQL, Gradle and library versions are **not pinned in this template**. The owner selects compatible versions when generating/merging the application skeleton. Do not invent version numbers or claim a version is LTS without verification.

The detailed target stack and optional capabilities are documented in `docs/target-stack.md`. A library is not approved merely because it appears there; additions still require human approval under Autonomy.

## Autonomy
### Do without asking
- Read and improve documentation when explicitly requested.
- Implement a task that is fully specified, within one approved module, and uses existing approved dependencies and contracts.
- Add tests for the behaviour being implemented.

### Ask first
- More than one module or more than five files.
- Any new module, public module API/event, API contract, or business rule.
- Any database schema change or migration.
- A new dependency, infrastructure component, or external supplier integration.
- Any security, authorization, CORS, payment, money, tax, cancellation, refund, visa or passport policy change.
- Any change to frozen `legacy` content or its bridge.

### Never
- Invent business rules, supplier behaviour, legal requirements, API fields or event payloads.
- Edit human-owned contracts in `api-contracts/` unless the task explicitly asks for contract authoring/revision by an architect.
- Modify, format, move or delete frozen `legacy` content.
- Commit secrets, tokens, real traveller/payment data or customer PII.
- Weaken or skip tests/checks to make a build pass.

## Cross-cutting rules
- Money uses the approved domain `Money` value type; never binary floating point. Currency and rounding rules are specified in `docs/domain-flows.md` and the payment module spec.
- Never return persistence entities from HTTP controllers or public module APIs.
- No PII or secrets in logs, events, metrics, fixtures or error messages.
- Remote calls must not be made while holding a database transaction open.
- State transitions are performed through domain operations, not arbitrary status setters.
- Retries require idempotency; distinguish at-least-once delivery from exactly-once business effects.

## Workflow
1. Read the task and relevant module spec, contracts, ADRs and open decisions.
2. Check whether required business/architecture decisions are resolved. If not, stop with `blocked: needs-spec` and list the exact questions.
3. Check relevant skill under `.claude/skills/` and follow it.
4. Propose a plan before any work requiring approval.
5. Implement only the requested scope; do not generate unrelated application code or scaffolding.
6. Run only checks that actually exist in the repository. If the application skeleton/build is absent, report verification as not runnable rather than inventing commands or claiming success.
7. Before a PR, use `architecture-reviewer` and `/pr-description` when the relevant Git/build setup exists.

## Definition of done
- Requirements and acceptance criteria are met.
- Contracts, architecture map and module specs remain consistent.
- Tests/checks that exist have run; unavailable checks are explicitly identified.
- No unresolved business rule has been silently guessed.

## When blocked
Mark `blocked: needs-spec` (business/contract ambiguity) or `blocked: needs-human` (approval/security/architecture boundary). State what is known, what conflicts, and the smallest decision needed to proceed.
