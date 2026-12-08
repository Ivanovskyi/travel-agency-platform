# Target technology stack (non-binding until bootstrap)

This is a technology direction, not a generated build file or a version lock. The repository currently has no Gradle/Maven build, dependency catalog or Spring configuration. The owner generates the application separately and chooses compatible supported versions at that time.

| Concern | Intended direction | Status / guardrail |
|---|---|---|
| Language/runtime | Java | Exact release and toolchain level TBD at bootstrap. Do not assume Java 25 or describe it as required by this template. |
| Application framework | Spring Boot / Spring MVC | Exact Spring Boot line and starter set TBD. |
| Module boundaries | Spring Modulith, optionally ArchUnit | Add only after checking compatibility with selected Spring Boot version. |
| Database | PostgreSQL | Major version and operational target TBD. |
| Schema migrations | Liquibase, YAML changelogs | Adopt if selected by owner; migrations are append-only once committed. |
| Build | Gradle (Kotlin DSL was previously suggested) | Owner chooses Gradle or Maven at Initializr. Do not write build commands before this choice. |
| REST contract | OpenAPI | Contract-first; exact generator/validator is TBD. |
| Mapping | MapStruct (candidate) | Optional dependency; approve during bootstrap. |
| Messaging | Spring application events internally; Kafka at external boundaries | Kafka is not a default requirement until supplier integration needs it. |
| Resilience | Resilience4j (candidate) | Configure only around actual remote integrations. |
| Scheduled coordination | ShedLock (candidate) | Only if multi-instance scheduled jobs require distributed locking. |
| Observability | Micrometer; OpenTelemetry integration (candidate) | Agree on metrics, traces, log policy and exporter per environment. |
| Testing | JUnit, Mockito, AssertJ, Testcontainers, WireMock | Select compatible versions through the chosen build/dependency management. |

## Version policy
1. Use supported stable releases at bootstrap; do not pin preview/SNAPSHOT versions for production.
2. Let the selected Spring Boot dependency management/BOM control compatible Spring ecosystem versions unless there is a documented reason not to.
3. Pin plugin/toolchain versions in one build-level source of truth (Gradle version catalog or Maven properties/BOM), not scattered across documentation or source files.
4. Record the chosen versions and deviations in `docs/decisions/stack-baseline.md` or an ADR after the generated project is merged.
5. Recheck compatibility of Spring Boot, Spring Modulith, Java, Liquibase, Testcontainers and build plugins together. Never infer compatibility from a major number alone.
