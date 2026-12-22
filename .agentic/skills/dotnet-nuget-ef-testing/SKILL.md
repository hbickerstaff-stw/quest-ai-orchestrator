---
name: dotnet-nuget-ef-testing
description: Build, modify, review, debug, and maintain .NET applications using NuGet, Entity Framework Core, and .NET unit testing, including project files, package restore, dependency management, DbContext design, migrations, EF query shape, test frameworks, mocks, fixtures, and integration tests. C# language standards belong to csharp-expert.
---

# .NET NuGet EF Testing

## Purpose

Deliver maintainable .NET applications with predictable package management, correct Entity Framework data access, and meaningful automated tests.

## Use When

- Creating or changing .NET projects, solution files, project references, package references, build properties, or target frameworks.
- Managing NuGet packages, feeds, restore behavior, lock files, version conflicts, private packages, or package publishing.
- Working with Entity Framework Core DbContexts, entities, configurations, migrations, queries, transactions, seeding, or database providers.
- Writing or debugging unit tests, integration tests, test fixtures, mocks, assertions, coverage, or test runner behavior.
- Diagnosing .NET runtime errors, dependency conflicts, EF query issues, migration failures, database behavior, or test failures.

Use `csharp-expert` for C# language idiom, async, nullability, and error-handling standards. Layering and dependency injection architecture belong to the `dotnet-expert` agent.

`D:\dotnet\sample-orchestration` is the exemplar application. Paths below are relative to its `src\` folder with the `SampleOrchestrator.` project prefix omitted; where the target repository is silent, copy the exemplar's shape.

## Inputs

- .NET SDK/runtime version, target framework, and project type
- `.sln` and `.csproj` files, plus any `Directory.Build.props`, `Directory.Packages.props`, `nuget.config`, or lock files
- EF Core version, provider, DbContext, migrations, and connection configuration
- Test project, MSTest and Moq usage, integration test base class, and test data
- Logs, stack traces, failing tests, generated SQL, migration output, and CI build output

## Process

1. Confirm .NET SDK, target framework, package management style, EF Core version, database provider, and test setup before changing code.
2. Find the equivalent project, migration, or test in the target repository and the exemplar, and follow its shape.
3. Apply the standards below.
4. Verify with targeted `dotnet restore`, `dotnet build`, `dotnet test`, EF migration commands, or generated SQL inspection.

## Standards

### Projects and NuGet

- Projects target `net10.0` with `Nullable` enabled. Keep new projects consistent with their siblings.
- Package versions are set per `.csproj`; the exemplar does not use central package management. Do not introduce `Directory.Packages.props` unless the target repository already uses it.
- Internal company libraries (`Exceptions`, `Logging`, `Utilities`, ...) are referenced as the target repository already references them; do not swap their mechanism.
- New project references must respect the layer direction defined by `dotnet-expert`; a reference from `Repository` to `Domains` or `Glue` is a defect.
- Do not add packages that duplicate an existing capability (mapping, validation, result types, mediators, alternative test frameworks) without explicit approval. Run `dotnet-package-vulnerability-audit` when adding or updating a package.

### Entity Framework Core

- One DbContext (Npgsql) in `Repository\Context\`, registered with `AddDbContext` (scoped) in `Repository\Infrastructure\RegisterDb.cs`.
- Entities live in `Repository\Models\` and never leave the repository layer.
- Model configuration uses the fluent API in the DbContext's `OnModelCreating`, matching existing entries. Do not add data-annotation attributes or switch to `IEntityTypeConfiguration` classes piecemeal.
- Migrations live in `Repository\Migrations\`, generated with `dotnet ef migrations add <PascalCaseDescription>` so names follow `yyyyMMddHHmmss_PascalCaseDescription`. They are applied at startup; never hand-edit a generated migration that has shipped.
- Use `AsNoTracking()` for new read-only queries that map straight to DTOs.
- Multi-step writes use an explicit `await using var transaction = await _dbContext.Database.BeginTransactionAsync();`. Delete dependents explicitly with `ExecuteDeleteAsync`; never rely on cascade deletion.
- Repositories own the DbContext. No other layer injects it.

### Testing

- One test project (`Glue.Tests`) on `MSTest.Sdk` with Moq. Do not add xUnit, NUnit, NSubstitute, or FluentAssertions.
- Folders: `Services\` for service tests, `Mappers\` for mapping tests, `ProxyEndpointsTests\` for endpoint tests, `TestData\` for fakes (`Test*ApiClient`, `TestCacheService`) and shared data.
- Use `[TestClass]`, `[TestMethod]`, `[DataRow]` for parameterised cases, and `[TestInitialize]`/`[TestCleanup]` for setup. Bodies follow `// Arrange`, `// Act`, `// Assert` with MSTest `Assert.*`.
- Name tests `Method_Scenario_Expected`, e.g. `ValidateBudgetBeforeExecutionAsync_WhenSuccess_DoesNotThrow`.
- Unit tests mock interfaces with `new Mock<IXxx>()` and assert interactions with `.Verify(...)`. Do not mock the DbContext or EF query behavior.
- Integration tests inherit `BaseIntegrationTest`: a shared Testcontainers PostgreSQL instance, `WebApplicationFactory<Program>` with `IntegrationTests=true`, a unique database per test, in-memory Hangfire, and replaced cache services. Override its virtual hooks (`OverwriteRedis`, `OverwriteAuth`, `AdditionalOverrides`, ...) rather than building a new host.
- Use integration tests for EF queries, migrations, transactions, and endpoint behavior; unit tests for isolated service logic.
- Assert error paths by expected `ServiceCore*` exception type and error code.

## Outputs

- .NET implementation or patch
- NuGet package, project, or build configuration changes
- EF Core entity, DbContext, migration, or query changes
- Unit or integration test additions or updates
- Verification commands and remaining risk

## Documentation

- [.NET documentation](https://learn.microsoft.com/en-us/dotnet/)
- [.NET CLI documentation](https://learn.microsoft.com/en-us/dotnet/core/tools/)
- [NuGet documentation](https://learn.microsoft.com/en-us/nuget/)
- [NuGet package references](https://learn.microsoft.com/en-us/nuget/consume-packages/package-references-in-project-files)
- [Entity Framework Core documentation](https://learn.microsoft.com/en-us/ef/core/)
- [EF Core migrations](https://learn.microsoft.com/en-us/ef/core/managing-schemas/migrations/)
- [EF Core testing](https://learn.microsoft.com/en-us/ef/core/testing/)
- [.NET testing documentation](https://learn.microsoft.com/en-us/dotnet/core/testing/)
- [MSTest documentation](https://learn.microsoft.com/en-us/dotnet/core/testing/unit-testing-mstest-intro)
