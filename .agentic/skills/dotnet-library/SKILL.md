---
name: dotnet-library
description: Use the standard .NET libraries in our services correctly, covering AutoMapper mapping between entity, DTO, and API models, Hangfire background jobs, and FusionCache caching over Redis, following the sample-orchestration exemplar. Use when adding, changing, or reviewing code that maps models, runs background or scheduled work, or caches data.
---

# .NET Library

## Purpose

Apply the house rules for the third-party libraries every .NET service adopts, so mapping, background work, and caching behave consistently and fail safely.

## Use When

- Mapping between entity, DTO, and request/response models.
- Adding or changing background, recurring, or scheduled work.
- Adding, changing, or reviewing cached data.

C# language standards belong to `csharp-expert`. Layering, model boundaries, error handling, and dependency injection architecture belong to the `dotnet-expert` agent. NuGet, EF Core, and testing belong to `dotnet-nuget-ef-testing`. General Redis design belongs to `redis`.

`D:\dotnet\sample-orchestration` is the exemplar application. Paths below are relative to its `src\` folder with the `SampleOrchestrator.` project prefix omitted; copy its shape when adding to these areas.

## Inputs

- Installed AutoMapper, Hangfire, and FusionCache package versions
- Existing mapping profiles, job interfaces, recurring job configuration, and cache key constants
- Layer structure of the service (Glue, Domains, Repository, Models, Shared)

## Process

1. Confirm which of the libraries the service uses and find the equivalent construct in the target repository and the exemplar.
2. Apply the standards below for the library being touched.
3. Verify with `dotnet build`, the mapper tests in `Tests\Mappers\`, and targeted tests for jobs and cache-miss paths.

## Standards

### AutoMapper

Which models exist in which layer is defined by the `dotnet-expert` agent; these rules cover the mapping mechanics.

- AutoMapper is the standard mapping mechanism, registered once in `Glue\Infrastructure\RegisterService.cs` via `AddAutoMapper` over the solution assemblies. Do not hand-roll mapping methods or add another mapper.
- Profiles are owned by the layer that performs the mapping:
  - Repository: `Repository\Profiles\DbProfile.cs` maps entity <-> DTO.
  - Domains: `Domains\Profiles\MainProfile.cs` maps DTO <-> DTO; integration folders (`QuestIc\Profiles`, `PureSpectrumSample\Profiles`, ...) map DTO <-> external API model.
  - API: `Glue\Mapper\Profiles\ApiProfile.cs` maps DTO <-> controller model.
- Add mappings to the existing profile for the layer; do not create a profile per type.
- Map in the owning layer: repositories return `_mapper.Map<XxxDto>(entity)`, controllers return `Ok(_mapper.Map<XxxModel>(result))`. Never map an entity straight to a controller model.
- Keep profiles declarative. Business logic in `ForMember` belongs in a domain service.
- Every new mapping gets a test in `Tests\Mappers\` using `GetTestMapper()`, with test data in `TestData\Mappers\`, asserting the fields map as expected.

### Hangfire

Hangfire is the standard for work that should not run on the request thread. Storage is PostgreSQL, configured in `Glue\Infrastructure\RegisterService.cs`.

- Never use fire-and-forget `Task.Run` or an unawaited task for background work; it dies with the process, without retry or visibility.
- Job interfaces live in `Domains\Interfaces\BackgroundJobs\` and implementations in `Domains\Services\BackgroundJobs\`, using primary constructors.
- Put `[Queue(...)]` and `[AutomaticRetry(Attempts = n)]` on the interface method. Queue names come from `Models.Constants.Hangfire`; never inline a queue name.
- Follow the process/retry pair: `ProcessXxxAsync` runs with `Attempts = 0`, catches at the boundary, logs with `Logger.LogError(ErrorSourceType.Hangfire, ...)`, and enqueues `RetryProcessXxxAsync`, which has a deliberate retry count.
- Enqueue through an injected `IBackgroundJobClient` (`Enqueue<IXxx>(x => x.ProcessXxxAsync(message))`). Never use the static `BackgroundJob` API.
- Jobs are idempotent; Hangfire retries and a job may run more than once.
- Pass identifiers or small message objects, not entity graphs. Arguments are serialised and may be stale when the job runs.
- Keep the job thin: call a domain service for the work.
- Recurring jobs are registered only in `Glue\Infrastructure\RecurringJobConfigurator.cs` with explicit, stable string ids, and stay skipped when `IntegrationTests` is set.

### Caching with FusionCache and Redis

Redis is used only as a cache; the `redis` skill carries that rule and its consequences.

- FusionCache over Redis with the Redis backplane is registered once in `RegisterService.AddRedis()`. Do not inject `IDistributedCache` or `IConnectionMultiplexer` into business code.
- Caching lives in a dedicated cache service in `Domains\Cache\` (`IXxxCacheService` / `XxxCacheService`), not inside repositories or domain services.
- Read with `_cache.GetOrSetAsync(key, async _ => <load from repository>, o => o.SetDuration(TimeSpan.FromMinutes(CacheMinutes)))`, with `CacheMinutes` a `const` on the cache service. The loader always reads the authoritative store.
- Cache keys are format-string constants in `Models\Constants\CacheKeys.cs`, built from `KeyPrefix` (`so-`) and used via `string.Format`. Never inline a key.
- Write to the authoritative store first, then invalidate with a `RemoveXxxAsync` method on the cache service. Define invalidation when adding the entry.
- Cache what is expensive and stable; caching a cheap lookup adds a hop and staleness for nothing.
- Circuit breaker, auto-recovery, and duration tuning are performance work; measure before changing them.

## Outputs

- Mapping profiles, job definitions, or cache usage following the standards above
- Review findings citing the specific standard breached
- Verification results and remaining risk

## Documentation

- [AutoMapper documentation](https://docs.automapper.io/)
- [Hangfire documentation](https://docs.hangfire.io/)
- [FusionCache documentation](https://github.com/ZiggyCreatures/FusionCache/tree/main/docs)
- [Redis documentation](https://redis.io/docs/latest/)
