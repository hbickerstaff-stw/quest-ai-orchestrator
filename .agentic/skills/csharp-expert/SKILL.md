---
name: csharp-expert
description: Write, modify, and review C# in .NET services to house standards, covering simplicity-first idiom, LINQ and deferred execution, deviations from Microsoft conventions, C# 14 feature use, async and cancellation discipline, nullable reference types, and error handling that preserves stack traces. Use for any C# change, even small ones.
---

# C# Expert

## Purpose

Produce C# that states its intent plainly, compiles without warnings, and fails with a diagnosable stack trace. Code is read by the engineer who maintains it and the agent that extends it; both do better with the boring, obvious solution.

## Use When

- Writing, modifying, or reviewing any C# code.
- Choosing between language features, LINQ or loops, records or classes, exceptions or result types.
- Diagnosing async, nullability, enumeration, or exception-handling defects.

Hot-path and algorithmic efficiency belong to `data-structures-efficiency`. AutoMapper, Hangfire, and FusionCache usage belong to `dotnet-library`. Layering, error model, and dependency injection architecture belong to the `dotnet-expert` agent.

`D:\dotnet\sample-orchestration` is the exemplar application. Where a standard below and the exemplar disagree, the exemplar wins.

## Inputs

- Target framework and `LangVersion` from the `.csproj` or `Directory.Build.props`
- `Nullable`, `TreatWarningsAsErrors`, analyzer, and `.editorconfig` settings
- Existing naming, layering, dependency injection, and logging conventions in the codebase

## Process

1. Confirm the target framework and language version. New code targets C# 14; the C# 14 guidance below applies only where the project compiles with it.
2. Follow existing codebase conventions, then the exemplar application (`sample-orchestration`, see below), then the standards below, then Microsoft's guidance.
3. Write the smallest thing that solves the actual problem, applying the standards below.
4. Verify with `dotnet build` (no new warnings) and `dotnet format --verify-no-changes` where the repository uses it.

## Standards

### Simplicity first

- A language feature existing is not a reason to use it. Use it when it makes the code clearer or removes real boilerplate.
- Reflection, `dynamic`, expression tree manipulation, and deep generic constraints are a last resort. When used, comment why the straightforward approach did not work.
- Unavoidable complexity is isolated, well named, and commented with *why*, not *what*.
- Rules here have sensible exceptions; where one applies (for example, message templates rather than interpolation in log calls), follow the exception and do not treat it as a violation.

### Microsoft baseline and deviations

Microsoft's [C# coding conventions](https://learn.microsoft.com/en-us/dotnet/csharp/fundamentals/coding-style/coding-conventions), [framework design guidelines](https://learn.microsoft.com/en-us/dotnet/standard/design-guidelines/), and [async guidance](https://learn.microsoft.com/en-us/dotnet/csharp/asynchronous-programming/) are the default and are not restated here. Deviate as follows:

- "Use modern language features whenever possible" is overridden by simplicity first.
- Line length is around 120 characters, not the docs' 65.
- Localisation-driven comment guidance does not apply.
- `ConfigureAwait(false)` only in shared library code; it is noise in ASP.NET Core application code.

[dotnet/samples](https://github.com/dotnet/samples) shows how an API or feature works, never how a service is structured. Check a sample targets modern .NET before borrowing from it, and do not copy its static-method shape into injected services.

### LINQ and deferred execution

- Prefer LINQ method syntax when it states intent more clearly than a loop. Use query syntax only where a join or multi-clause group reads better.
- Use a loop when steps mutate state, have side effects, or need complex early exit. Break a chain that needs per-stage comments into named variables or methods.
- Know where each query is enumerated, and enumerate it once. Materialise with `ToList` or `ToArray` when the result is reused, crosses a boundary, or must be captured before the source changes — and not before.
- Never return a lazy query from a method whose caller cannot see the source.

### Type and feature choices

- Classes are `public` and unsealed. Do not add `sealed` or `internal` unless neighbouring types of the same kind use them.
- Records only for small immutable DTOs, request bodies, and contexts; services, repositories, and entities are classes.
- `var` where the type is obvious from the right-hand side; explicit type otherwise.
- File-scoped namespaces matching the folder path, target-typed `new`, and top-level statements in entry points.
- String interpolation over concatenation or `string.Format`; `StringBuilder` when building in a loop. Log calls use message templates. Cache keys use the `string.Format` constants in `CacheKeys`.
- Pattern matching and switch expressions where they replace a nested if-else chain and read more clearly; a `_ => throw new ServiceCoreBadRequestException(...)` arm is the standard default for unsupported values.
- Constructors: services, repositories, controllers, cache services, and API clients use `private readonly` fields assigned in an explicit constructor. Background jobs and event consumers use primary constructors. Do not mix styles within a file.
- Every injected service, repository, cache service, background job, and API client has an `I*` interface beside its layer's other interfaces; that is the test seam. Do not add interfaces for DTOs, models, or helpers.
- Use with caution, preferring the plainer alternative: extension members on types we own, `Span`/`Memory`/`ref struct` outside allocation-sensitive code, source generators, operator overloading, and implicit conversions.

### C# 14

- `field` keyword: use it instead of a hand-declared backing field when an accessor needs a little logic.
- Null-conditional assignment (`a?.B = c`): use it.
- Extension members: only for types we do not own.
- Lambda parameter modifiers: only in callback-heavy code.
- Partial constructors and events, implicit span conversions, user-defined compound assignment: library and source-generator territory; not for application code.

### Nullability and async

- Nullable reference types stay enabled, and nullable warnings are fixed, not suppressed. The null-forgiving operator `!` needs a justifying comment.
- No `.Result`, `.Wait()`, or `GetAwaiter().GetResult()` in application code. `async void` only for event handlers.
- New methods doing I/O accept `CancellationToken ct = default`, honour it, and pass it on. Do not refactor unrelated existing call chains to add one.
- Async is for I/O, not CPU-bound work; do not wrap CPU work in `Task.Run` inside a request.
- Dispose what you create: `using` / `await using` for `IDisposable` and `IAsyncDisposable`.

### Error handling

The intent throughout is to preserve the original stack trace.

- Rethrow with `throw;`, never `throw ex;`.
- When wrapping, always pass the original as the inner exception.
- Use `ExceptionDispatchInfo.Capture(ex).Throw()` when rethrowing from a different frame.
- Use `catch (...) when (...)` filters instead of catch-inspect-rethrow; a filter runs before the stack unwinds, so the throw site stays intact.
- Bubble by default. Wrap only to add context the caller cannot otherwise get, or to translate at a meaningful boundary.
- Catch specific types. Catch-all `catch (Exception)` only at a top-level boundary: a background job entry point, an event consumer, or a hosted service loop. API errors are handled by the global `HttpResponseExceptionFilter`, not in controllers.
- Never swallow silently. If an exception is genuinely ignorable, catch that specific type and comment why.
- Exceptions are the error channel for expected and unexpected failures alike. Throw `ServiceCoreBadRequestException`, `ServiceCoreNotFoundException`, `ServiceCoreConflictException`, or `ServiceCoreInternalServerErrorException` with an entry from the `Shared\Errors` catalogue, e.g. `?? throw new ServiceCoreNotFoundException(SampleOrchestrator404Errors.ProjectNotFound)`. Do not introduce result types, OneOf, ErrorOr, `TryGet` patterns, or `null` returns to signal failure.
- When wrapping, use the `ServiceCore*` constructor that takes the inner exception.
- Log at the boundary that handles the exception, once. Domain services and jobs use the static `Logger.LogError(ErrorSourceType.X, e, new ErrorDetails(...))`; event consumers and HTTP API clients use injected `ILogger<T>`. Never leak exception detail to an API response.

## Outputs

- C# implementation or patch following the standards above
- Review findings citing the specific standard breached
- Build and format verification results and any remaining risk

## Documentation

- [C# documentation](https://learn.microsoft.com/en-us/dotnet/csharp/)
- [What's new in C# 14](https://learn.microsoft.com/en-us/dotnet/csharp/whats-new/csharp-14)
- [C# coding conventions](https://learn.microsoft.com/en-us/dotnet/csharp/fundamentals/coding-style/coding-conventions)
- [Framework design guidelines](https://learn.microsoft.com/en-us/dotnet/standard/design-guidelines/)
- [Nullable reference types](https://learn.microsoft.com/en-us/dotnet/csharp/nullable-references)
- [Exception best practices](https://learn.microsoft.com/en-us/dotnet/standard/exceptions/best-practices-for-exceptions)
- [dotnet/samples](https://github.com/dotnet/samples)
