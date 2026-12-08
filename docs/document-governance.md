# Document governance and conflict resolution

## Sources of truth
| Subject | Authoritative document | Who approves changes |
|---|---|---|
| Module ownership/dependencies | `docs/architecture.md` | Architect |
| Business lifecycle and policies | Approved product/domain specification and `docs/domain-flows.md` | Product owner + domain architect |
| Architecture decisions | `docs/adr/` | Architect |
| REST request/response contract | `api-contracts/openapi.yaml` | API architect/owner |
| External message schemas | `api-contracts/events/` | Integration architect/owner |
| Module implementation constraints | `<module>/CLAUDE.md` | Module owner + architect |
| Claude workflow and permissions | `CLAUDE.md`, `.claude/` | Repository owner |

## Conflict precedence
1. Explicit, current task acceptance criteria approved by the responsible owner.
2. Accepted ADR or approved API/event contract for its scope.
3. Approved domain specification.
4. `docs/architecture.md` and module `CLAUDE.md` files.
5. Root `CLAUDE.md`, skills and scoped rules.
6. Informal examples, comments and generated code.

A lower-level document cannot silently override a higher-level decision. If two sources at the same level conflict, stop and request an architect decision. Do not resolve conflicts by guessing.

## Change procedure
- A change to module dependencies requires updating architecture map and ADR (when rationale changes), plus module instructions and boundary tests after bootstrap.
- A change to an event requires compatibility/versioning review, event schema update and consumer impact analysis.
- A change to REST requires an approved OpenAPI change before implementation.
- A business rule change requires updating the domain spec and affected module docs before implementation.
- Mark undecided items explicitly in `docs/open-decisions.md`; do not bury decisions in code comments or agent memory.

## Status vocabulary
- `proposed`: suggested, not approved for implementation.
- `accepted`: approved decision.
- `deprecated`: do not use for new work; migration path documented.
- `superseded`: replaced by a newer ADR/specification.
- `TBD`: decision required; implementation depending on it is blocked.
