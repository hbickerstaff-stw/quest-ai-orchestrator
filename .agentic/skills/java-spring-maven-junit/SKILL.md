---
name: java-spring-maven-junit
description: Build, modify, review, debug, and maintain Java applications using Spring, Spring Boot, Maven, and JUnit, including dependency management, application configuration, controllers, services, data access, security, tests, builds, packaging, and runtime troubleshooting.
---

# Java Spring Maven JUnit

## Purpose

Deliver maintainable Java applications that follow Spring conventions, use Maven builds predictably, and verify behavior with JUnit-based tests.

## Use When

- Creating or changing Spring or Spring Boot controllers, services, configuration, beans, repositories, scheduled jobs, events, security, or application properties.
- Managing Maven dependencies, plugins, profiles, modules, lifecycle phases, packaging, or build failures.
- Writing or debugging JUnit unit tests, integration tests, Spring Boot tests, parameterized tests, mocks, or test fixtures.
- Diagnosing Java runtime errors, dependency conflicts, application startup failures, bean wiring, transaction behavior, database access, HTTP APIs, or deployment issues.

## Inputs

- Java, Spring, Spring Boot, Maven, and JUnit versions
- `pom.xml`, parent POMs, module structure, Maven profiles, and dependency tree
- Application configuration, environment variables, profiles, logs, stack traces, and failing tests
- Controllers, services, repositories, entities, migrations, configuration classes, test classes, and build output
- Runtime target, database, messaging, cache, security, and deployment constraints

## Process

1. Confirm Java, Spring, Spring Boot, Maven, and JUnit versions before changing code or build files.
2. Follow existing package structure, bean configuration style, dependency injection patterns, and test conventions.
3. Prefer constructor injection and explicit configuration over hidden global state.
4. Keep business logic out of controllers when it belongs in services, handlers, domain objects, or repositories.
5. Use Maven dependency management intentionally; inspect dependency conflicts with the dependency tree before changing versions.
6. Keep build plugins, profiles, generated sources, annotation processors, and packaging behavior explicit.
7. Choose the smallest useful test scope: plain JUnit for isolated logic, slice tests for Spring layers, and full application tests only when integration is required.
8. Treat transactions, validation, serialization, authentication, authorization, and external system boundaries explicitly.
9. Verify changes with focused Maven goals and relevant tests.

## Outputs

- Java or Spring implementation patch
- Maven dependency, plugin, profile, module, or packaging changes
- JUnit test additions or updates
- Verification commands and results
- Notes on configuration, profiles, runtime behavior, deployment, and remaining risk

## Documentation

- [Java documentation](https://docs.oracle.com/en/java/)
- [Spring Framework](https://spring.io/projects/spring-framework/)
- [Spring Boot](https://spring.io/projects/spring-boot/)
- [Spring guides](https://spring.io/guides)
- [Spring Initializr](https://start.spring.io/)
- [Apache Maven guides](https://maven.apache.org/guides/)
- [Maven POM reference](https://maven.apache.org/pom.html)
- [Maven lifecycle reference](https://maven.apache.org/guides/introduction/introduction-to-the-lifecycle.html)
- [JUnit user guide](https://junit.org/junit5/docs/current/user-guide/)
