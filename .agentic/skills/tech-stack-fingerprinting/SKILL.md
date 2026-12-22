---
name: tech-stack-fingerprinting
description: Identify the core technologies, languages, frameworks, and runtime versions of an application from its manifests and container configuration, without developer input.
workflow: application-documentation
---

# Tech Stack Fingerprinting

Follow the shared conventions in `documentation-workflow-conventions.md`.

## Goal

Identify the core technologies in use for the application, reliably and without developer input. Every version claimed must be traceable to a specific file.

## Inputs

- Repository root and immediate subdirectories.
- `*.csproj`, `*.sln`, `global.json`, `Directory.Build.props`.
- `composer.json`.
- `package.json`.
- `.tool-versions`.
- `Dockerfile` and any variants.
- `documentation-intake.md`, where it exists, for hand-written documentation that states a stack.

## Detection Logic

1. Walk the repository root and immediate subdirectories for solution and project files.
   - `.sln` and `*.csproj`: parse `<TargetFramework>` or `<TargetFrameworks>` for the .NET version. Parse `<LangVersion>` for the C# version when present.
   - `composer.json`: parse `require.php` for the PHP version constraint. Record the Composer package name and type.
   - `package.json`: check `dependencies` and `devDependencies` for `vue`, `react`, and `react-dom`. Check `engines.node`.
   - `global.json`: record the pinned SDK version where present, since it can differ from the target framework.
   - `.tool-versions`: record any runtime versions declared for asdf-managed toolchains.
2. If both a .NET project and a `composer.json` are found in the same repository, record **both**. Mixed-stack repositories exist and must not be collapsed into a single answer. The same applies to any other combination, such as a Go module alongside a .NET project.
3. Determine the frontend framework version from the `package.json` dependency version string, not merely from the dependency's presence. Record the declared constraint, and the resolved version from the lock file when one exists.
4. Record the Docker base image tag from every `Dockerfile` `FROM` line as secondary confirmation of the runtime version. Flag any disagreement with the manifest-derived version, for example a project targeting `net8.0` while the Dockerfile pulls a .NET 6 base image.
5. Where `documentation-intake.md` records an existing hand-written document stating the stack, compare it against what was detected. Record agreement or disagreement. Do not treat the hand-written statement as authoritative over the manifests.
6. For each recorded version, retain the source file path so the claim can be cited on request.

## Developer Questions

None. This step must not block on developer input.

If detection is ambiguous or fails, write the output with a `## Detection Gaps` section listing what could not be determined and why, rather than asking the developer to fill it in at this stage. Functional gaps of this kind are the exception to the no-interview rule and are surfaced, not blocked on.

## Output Template

Written to `<resolved-root>/tech-stack.md`.

```
Generated: <date>
Skill: tech-stack-fingerprinting
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# Tech Stack

## Backend
- Language/Framework: <e.g. C# / .NET 8>
- Confirmed via: <csproj TargetFramework | Dockerfile base image | both (agree|disagree)>
- Source: <file path>

<repeat per backend stack found in a mixed-stack repository>

## Frontend
- Framework: <Vue 3.x | React 18.x | none>
- Confirmed via: package.json dependency version
- Source: <file path>

## Runtime And Tooling Versions
| Component | Version | Source |
|---|---|---|
| <e.g. Node> | <version> | <file path> |

## Container Base Images
| Dockerfile | Base image | Agrees with manifest |
|---|---|---|
| <path> | <image:tag> | Yes / No — <detail> |

<or "No Dockerfile found.">

## Version Disagreements
- <description of the conflict, with both sources cited>

<or "None.">

## Existing Documentation Cross-Check
- <hand-written file> states <claim> — <agrees | disagrees, with detail>

<or "No existing documentation states a technology stack.">

## Detection Gaps
<list, or "None">
```

## Acceptance Criteria

- The file exists after the skill runs, including when detection was partly unsuccessful.
- Every claimed version is traceable to a specific source file that the agent can cite if asked.
- Mixed-stack repositories show all stacks found, not only the first one.
- A frontend framework version is taken from the dependency version string, never inferred from presence alone.
- Any disagreement between a manifest and a Dockerfile base image appears under `## Version Disagreements`, not silently resolved in favor of either source.
- No developer question is asked by this skill under any circumstance.

## Edge Cases

- **Multiple target frameworks** in one project, via `<TargetFrameworks>`. Record all of them, not just the first.
- **Version ranges rather than pinned versions**, common in `composer.json` and `package.json`. Record the constraint as written, and the resolved version from the lock file where one exists. Do not present a constraint as though it were a resolved version.
- **No lock file present.** Record the declared constraint and note the absence of a lock file under detection gaps, since the deployed version cannot be determined from the repository alone.
- **A monorepo containing several applications.** Record each application's stack separately, keyed by its path, rather than merging them into one answer.
- **A Dockerfile using a build-stage and runtime-stage pair** with different base images. Record the runtime stage as the authoritative runtime, and note the build stage separately.
- **A base image that does not encode a version**, such as `latest`. Record it as unversioned and add a detection gap, since it provides no confirmation value.
- **Generated or vendored directories** such as `node_modules` or `vendor` containing their own manifests. Exclude them; only first-party manifests are in scope.
- **A stack present in the Dockerfile but with no corresponding manifest**, for example a Python runtime installed for tooling. Record it, but distinguish it from the application's primary stack.

## Frequency

Write once. Re-run only on a declared technology migration, or when a runtime version changes.
