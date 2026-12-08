# CLAUDE.md — `auth` module

Inherits the root `CLAUDE.md`. Security changes are ALWAYS "Ask first": put the plan in the PR and label it `security-review`.

## Responsibility
Authentication/authorization configuration, current-user abstraction, role and permission model.
Target identity model: external OIDC identity provider and OAuth2 Resource Server validating JWTs. Provider, issuer, audience, claims and staff/customer realm model must be approved (OD-002/OD-003). TripWise does not issue tokens or store passwords unless a new ADR explicitly changes this boundary.

## Rules
- One `SecurityFilterChain` bean per concern, defined in `internal/config`. Default stance: **deny all**; every endpoint must be explicitly permitted.
- JWT validation: issuer, audience, expiry and signature via `JwtDecoder` from the issuer's JWKS. Never disable validation, never accept `alg=none`, never parse JWTs by hand.
- Roles (claims → authorities, mapped in ONE `JwtAuthenticationConverter`): `CUSTOMER`, `AGENT`, `ADMIN`; authorities prefixed `ROLE_`.
- Method security (`@PreAuthorize`) on service entry points for object-level rules, e.g. a customer can access only their own bookings: `@PreAuthorize("@bookingAccess.canView(#id, authentication)")`. URL rules alone are NOT sufficient (prevent IDOR).
- Other modules obtain the caller via `CurrentUser` (public interface in `AuthApi`). They must NOT use `SecurityContextHolder` directly.
- Stateless API: no HTTP session; CSRF disabled only for the stateless `/api/**` chain.
- CORS: explicit allow-list from `travel.security.cors.allowed-origins`. No `*` with credentials.
- If you think you need a password hash or token issuing, STOP and ask.
- Never write custom cryptography. Use JDK/Spring Security primitives.
- Rate limiting on exposed endpoints is required by policy, but mechanism/limits and public endpoint scope must be selected during security design; do not assume a `RateLimitFilter` exists.
- Keep default security headers enabled (HSTS, `X-Content-Type-Options`, CSP).
- Audit: staff access and role changes require an approved audit event/record. Exact schema, IP handling, retention and access controls must be approved; never log tokens or unnecessary PII.

## Tests specific to this module
- For every protected endpoint: anonymous (401), wrong role (403), owner (200), other customer (403/404).
- Use Spring Security test support (`jwt()` post-processor); never hardcode real tokens.
