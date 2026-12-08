# Spring Initializr integration checklist

The repository owner generates the application skeleton independently at [start.spring.io](https://start.spring.io). Spring Initializr generates a project based on the owner's selected build system, language/runtime, coordinates, packaging, Spring Boot version and dependencies; this architecture template deliberately does not choose those values.

## Before merging
- Decide the project coordinates and root package. The current documentation examples use `com.example.travel` only as a placeholder; replace it with the actual package chosen by the owner.
- Choose Maven or Gradle. If Gradle, choose Kotlin or Groovy DSL.
- Choose a supported Java toolchain and stable Spring Boot version.
- Select only dependencies needed for the first implementation slice. Review `docs/target-stack.md`; it is not a mandatory dependency list.
- Keep the generated wrapper and build files from Initializr.

## Merge
1. Generate and extract the Initializr archive outside this repository.
2. Review its generated build/configuration files and package path.
3. Merge the generated build files, wrapper, application entry point, resources and tests into this repository without overwriting `CLAUDE.md`, `.claude/`, `docs/` or `api-contracts/`.
4. Align the root package in `src/main/java/**` and module instruction locations with the chosen coordinates. Replace every `com.example.travel` placeholder consistently.
5. Add approved dependencies and pin versions in one build-level source of truth. Check Spring Boot/Spring Modulith compatibility before adding Modulith.
6. Create only the application configuration profiles and infrastructure files required by the agreed first slice. This template does not prescribe their content.
7. Add CI and executable checks. Update root `CLAUDE.md` with commands only after confirming those exact tasks exist.
8. Add architecture tests for the module dependency matrix and no-internal-import rule.
9. Run the generated project's baseline build before adding application features.

## Do not do
- Do not copy the generated sample controller/demo feature as a product requirement.
- Do not treat Initializr's selected dependencies as architecture decisions.
- Do not generate business Java code merely to make this template appear complete.
- Do not claim that this template builds until the generated project has been merged and its checks have passed.

Official Initializr usage reference: https://github.com/spring-io/start.spring.io/blob/main/USING.adoc
