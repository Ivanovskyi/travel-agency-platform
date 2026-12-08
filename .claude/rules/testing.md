---
paths:
  - "src/test/**"
  - "src/integrationTest/**"
  - "src/testFixtures/**"
---

# Testing conventions
- Every new public service method has a unit test (Mockito, no Spring context).
- Every new endpoint or non-trivial query has an integration test extending `AbstractIntegrationTest` (real PostgreSQL via Testcontainers). H2 is forbidden.
- Keep `@ApplicationModuleTest` and `ModularityTest` green for every module.
- Mock external HTTP suppliers with WireMock. Never call real third-party APIs.
- Names: `methodName_condition_expectedResult`. Use AssertJ. One behaviour per test.
- Test data comes from builders in `src/testFixtures`. Fake data only.
