---
name: design-pattern-documentation
description: Document design patterns in use with developer-confirmed justification, and enforce mandatory dependency injection and entry point separation checks for .NET applications.
workflow: application-documentation
---

# Design Pattern Documentation

Follow the shared conventions in `documentation-workflow-conventions.md`.

## Goal

Document the design patterns in use, where they are used, in which files, and why. This includes a mandatory, non-negotiable check on dependency injection usage and lifetime choices, and a mandatory check on entry point separation of concerns.

## Inputs

- Full repository.
- `architecture.md` and the per-project READMEs, for project context.
- The functional area files, to anchor pattern locations.

## Detection Logic

1. Scan for structural signals of common patterns:
   - **Semi-CQRS**: separate read-only and write-capable repository interfaces or classes for the same entity.
   - **Gang-of-Four patterns**: Strategy, where multiple classes implement a common interface selected at runtime; Visitor, via `Accept` and `Visit` method pairs; and similarly recognisable structural signatures. Detection is signature-based, on interface and method shape, not name-based alone. A class named `*Strategy` is a hint, not proof.
2. This list is a floor, not a ceiling. Flag any other clearly identifiable pattern recognised, rather than limiting to the baseline examples.
3. **Dependency injection check. .NET, mandatory, non-negotiable.**
   - Confirm the application uses standard .NET DI, meaning `Microsoft.Extensions.DependencyInjection` with `IServiceCollection` and constructor injection, as its mechanism for obtaining dependencies. This is a hard requirement, not a pattern a developer can simply not be using without it being treated as a defect. Manual instantiation of dependencies inside a consuming class, service locator usage, or any other mechanism in place of standard .NET DI is **not a soft finding**. It receives the same flag-and-justify treatment as a security anomaly, not the general confirm-this-pattern question used for other patterns.
   - For every service registration found, via `AddScoped`, `AddSingleton`, `AddTransient`, or their equivalents inside extension methods, record the registered type and its lifetime.
   - **Scoped is the expected default.** Every Singleton and Transient registration must be individually flagged. These may be legitimate, for example a genuinely stateless cheap-to-construct helper as Transient, or a cache or configuration provider as Singleton, but each requires developer confirmation rather than being assumed correct. Do not batch these into one generic question; flag each non-Scoped registration individually so the justification is traceable to the specific service.
4. **Entry point separation of concerns check. .NET, mandatory.**
   - Locate the application entry point, `Program.cs` or `Startup.cs` under the older hosting model, and assess how much configuration and wiring logic is written inline versus delegated to named setup methods such as `AddApplicationServices` or `ConfigureDatabase`, or extension methods on `IServiceCollection` or `WebApplicationBuilder`.
   - The expectation is a **thin entry point**: a short, readable sequence of calls to well-named setup methods each handling one concern, rather than a long block of inline registrations, configuration reads, and conditional logic.
   - Flag the entry point where it contains a significant amount of inline wiring rather than delegating. Use roughly thirty to forty lines of direct service or middleware configuration not wrapped in a named method call as a starting heuristic, while applying judgment. A handful of short, genuinely one-off lines is normal and not worth flagging; a long undifferentiated block of configuration is what this check looks for.

## Developer Questions

### Per detected pattern

- *"I found what looks like the `<pattern>` pattern in `<key files>`. Can you confirm that's intentional, and explain why it's used here / what problem it solves?"*

- Always asked once per application: *"Are there any other design patterns or architectural decisions in this codebase I should have caught but didn't?"*

### Dependency injection, mandatory, separate from the general pattern questions

- If standard .NET DI is not in consistent use: *"I found `<manual instantiation / service locator usage / other>` in `<files>`, rather than standard .NET dependency injection. This is expected to be used consistently across our .NET applications — can you explain why this deviates, and whether this should be corrected?"*

  Treated with the same seriousness as the security checks. Pressed for a specific, concrete answer, not accepted as a stylistic choice without explanation.

- Per non-Scoped registration found: *"`<ServiceType>` is registered as `<Singleton/Transient>` rather than the expected Scoped lifetime. Can you confirm this is intentional and explain why — e.g. is it genuinely stateless, or does it need to persist across the application's lifetime?"*

  Each asked individually, never batched.

### Entry point separation of concerns, mandatory, only where flagged

- *"`<Program.cs / Startup.cs>` has a significant amount of configuration wired up directly rather than delegated to named setup methods (e.g. `ConfigureServices()`, `ConfigureDatabase()`). Is there a specific reason it's structured this way, or is this something worth refactoring?"*

  Pressed for a concrete answer per the ambiguity convention. "It just grew that way" is an honest and acceptable answer where that is genuinely the reason, but it is recorded as an acknowledged gap rather than as a justification. A specific technical reason, such as ordering constraints that make extraction awkward, is recorded as the actual justification. The distinction matters.

## Output Template

### Per pattern

Written to `<resolved-root>/architecture-patterns/<pattern-name>.md`.

```
Generated: <date>
Skill: design-pattern-documentation
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# <Pattern Name>

## Where Used
<location(s) in the codebase>

## Key File(s)
- <path>

## Justification
<developer response, verbatim>
```

### Dependency injection

Written to `<resolved-root>/architecture-patterns/dependency-injection.md`. Always generated for .NET applications, distinct from the per-pattern files.

```
Generated: <date>
Skill: design-pattern-documentation
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# Dependency Injection

## Standard .NET DI Usage
- Status: Confirmed / Deviation found
- <If deviation:> Details: <files/description>
- <If deviation:> Justification: <developer response, verbatim, or "STATUS: awaiting developer response">

## Service Registrations
| Service Type | Lifetime | Justification (if not Scoped) |
|---|---|---|
| <Type> | Scoped | — |
| <Type> | Singleton | <developer response, or "STATUS: awaiting developer response"> |
| <Type> | Transient | <developer response, or "STATUS: awaiting developer response"> |
```

### Entry point

Written to `<resolved-root>/architecture-patterns/entry-point.md`. Always generated for .NET applications.

```
Generated: <date>
Skill: design-pattern-documentation
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# Entry Point Structure

## Assessment
- Status: Thin/well-factored / Flagged — significant inline wiring
- Entry point file: <path>

## Setup Methods Found
- <method name> — <what it configures>

<If flagged:>
## Inline Wiring Concern
- Description: <what's inline and roughly how much>
- Justification / Status: <developer response, verbatim, or "STATUS: awaiting developer response, acknowledged as gap">
```

## Acceptance Criteria

- No pattern file is written without a developer-confirmed justification. A pattern the agent suspects but the developer has not confirmed is marked `STATUS: awaiting confirmation`, never asserted as fact.
- `dependency-injection.md` and `entry-point.md` are always generated for .NET applications, never skipped even when both checks pass cleanly. In that case they confirm compliance, consistent with the no-findings-still-writes-a-file convention.
- Every non-Scoped registration has an individually captured justification or an explicit awaiting-response status. None are batched or silently accepted.
- Every flagged entry point concern has a captured justification or an explicit awaiting-response status, with an acknowledged gap recorded as a gap rather than reframed as a justification.
- Pattern detection is signature-based, with naming used only as a supporting hint.

## Edge Cases

- **A non-.NET application.** The dependency injection and entry point checks are .NET-specific and do not apply. Record that they were not applicable rather than omitting the files silently, so a reader knows the check was considered.
- **Registrations built dynamically**, for example by assembly scanning or a convention-based registration helper. The individual types may not be statically enumerable. Record the registration mechanism and its default lifetime, and note that the full list is not statically determinable rather than presenting a partial list as complete.
- **Registrations inside extension methods across several files.** Follow them through rather than recording only the top-level call in the entry point, since that is where most registrations legitimately live in a well-factored application.
- **A thin entry point that delegates to a single enormous setup method.** This passes the line-count heuristic while failing its intent. Apply judgment and flag it, since the concern is undifferentiated configuration, not the specific file it lives in.
- **A pattern the developer does not recognise or cannot justify**, often in inherited code. Record it as `unknown - follow-up needed` rather than accepting a speculative justification.
- **A suspected pattern that the developer says is accidental** rather than deliberate. This is a valid and useful answer. Record it as accidental rather than discarding the finding.
- **A Singleton registration that is genuinely required**, such as a configuration provider or a cache. Record the confirmation. The check exists to surface the decision, not to treat non-Scoped as inherently wrong.
- **An application using a third-party container** such as Autofac or Lamar alongside standard .NET DI. This is a deviation requiring justification, but distinguish it from manual instantiation, which is a materially different concern.

## Frequency

Low to moderate. Re-run after a significant architectural change, or when new service registrations are added.
