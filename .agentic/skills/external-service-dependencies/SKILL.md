---
name: external-service-dependencies
description: Identify external service dependencies from environment configuration and capture integration points and critical dependencies that scanning cannot reveal.
workflow: application-documentation
---

# External Service Dependencies

Follow the shared conventions in `documentation-workflow-conventions.md`.

## Goal

Identify external services from environment configuration, and capture what the automated scan cannot infer through developer questions. A scan that finds nothing is not a reason to skip the interview.

## Inputs

- `.env` files referenced by the container composition.
- Application configuration files such as `appsettings.json` and its environment-specific variants.
- `infrastructure.md`, for the list of the application's own services.

## Detection Logic

1. Parse all environment files for values matching a URL pattern, and for common service-endpoint key conventions such as `*_HOST`, `*_URL`, `*_ENDPOINT`, `*_URI`, and `*_BASE_ADDRESS`, even where the value is not a full URL.
2. Deduplicate by host. Multiple variables pointing at the same host are grouped as one entry, with all referencing variable names recorded.
3. Exclude URLs pointing at the application's own composition services, cross-referenced against `infrastructure.md`. These are internal, not external dependencies.
4. Record the environment file and variable name for each discovered host, so the reference is traceable.
5. Never record a credential, token, key, or password value. Record only the variable name where a value is clearly a secret.

## Developer Questions

- Per discovered external URL or host: *"I found a reference to `<host>` in the environment configuration (`<var-name>`). What service is this, what's it used for, and why does this application depend on it?"*

- Always asked once per application, regardless of scan findings: *"Are there any other integration points this application depends on that wouldn't show up from scanning the `.env` file — e.g. service discovery, hardcoded lookups, or anything similar?"*

- Always asked once: *"Are there any particular libraries or services — beyond what's already been catalogued — that are especially critical to this application and deserve special attention from anyone (or any agent) working on it?"*

## Output Template

Written to `<resolved-root>/external-dependencies.md`.

```
Generated: <date>
Skill: external-service-dependencies
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# External Service Dependencies

## Discovered via Environment Configuration
### <host>
- Referenced as: <env var name(s)>
- Found in: <file path(s)>
- Purpose: <developer response>

<or "None discovered by scanning.">

## Additional Integration Points (developer-identified)
<developer response, or "None identified">

## Critical Dependencies (developer-flagged)
<developer response, or "None flagged">
```

## Acceptance Criteria

- Both standing questions are always asked, even when the automated scan finds zero URLs. A zero-result scan is not a reason to skip the interview.
- Every discovered host has a captured purpose, or an explicit `STATUS: awaiting developer response`.
- Internal composition services are excluded from the external list, with the exclusion based on `infrastructure.md` rather than on guesswork about the hostname.
- No secret value appears anywhere in the output.
- The file is written even when nothing is discovered and nothing is identified.

## Edge Cases

- **No environment file exists.** The scan finds nothing, but both standing questions are still asked and the file is still written. This is the most likely case where an interview matters most, since nothing is discoverable by scanning.
- **Environment files are gitignored**, so only an example file such as `.env.example` is available. Scan the example, and record that values reflect an example rather than the deployed configuration.
- **A host that is environment-dependent**, for example differing between staging and production. Record all variants as one logical dependency with the environments noted, rather than as separate services.
- **A URL pointing at a service that is internal to the organisation but external to this application.** Record it as external to the application, and note that it is internally operated, since this affects how a failure is escalated rather than whether it is a dependency.
- **A variable whose value is a placeholder** such as `changeme` or an empty string. Record the variable and that no real endpoint is configured, rather than omitting it.
- **Hardcoded endpoints in source rather than configuration.** These will not appear in the scan. The standing integration-points question exists for exactly this case; record any so identified and cite the source file.
- **A dependency the developer flags as critical that is also in the composition**, such as a database. Record it under critical dependencies with a cross-reference to `infrastructure.md`, rather than excluding it on the grounds that it is not external.

## Frequency

Re-run when new integrations are added, or periodically alongside the dependency inventory skill.
